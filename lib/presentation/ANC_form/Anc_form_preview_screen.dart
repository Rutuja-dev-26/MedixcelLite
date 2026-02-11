import 'dart:convert';
import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import '../../Database/Database_helper.dart';
import '../../Database/db_tables/db_tables.dart';
import '../../constants/Constant.dart';
import '../../constants/Theme.dart';
import '../../constants/utils.dart';
import '../../l10n/app_localizations.dart';
import '../home_screen/home.dart';
import '../home_screen/models/StoreAllFormDataResponce.dart';
import '../login_screen/controller/login_controller.dart';
import '../login_screen/models/login_response.dart'; // Assuming this exists
import 'package:get_storage/get_storage.dart';

import '../patient_registration/controller/patient_registration_controller.dart';
import '../patient_registration/model/FormEntryResponce.dart';

class AncFormPreviewScreen extends StatefulWidget {
  final Map<String, dynamic> formJson;
  final String recordUniqueId;
  const AncFormPreviewScreen({
    super.key,
    required this.formJson,
    required this.recordUniqueId,
  });

  @override
  State<AncFormPreviewScreen> createState() => _AncFormPreviewScreenState();
}

class _AncFormPreviewScreenState extends State<AncFormPreviewScreen> {
  bool _isLoading = false;
  final box = GetStorage();
  Map<String, dynamic>? formData;
  String getCurrentDateTime() {
    final now = DateTime.now();
    final formatter = DateFormat('yyyy-MM-dd HH:mm:ss');
    return formatter.format(now);
  }

  @override
  void initState() {
    super.initState();
    debugPrint("ANC Form JSON: ${widget.formJson}");
    formData = Map<String, dynamic>.from(widget.formJson);
  }

  void _validateAndSave() async {
    final box = GetStorage();
    final int userId = box.read(Constant.userId) ?? 0;
    try {
      final hasInternet = await Utils.isConnected();
      final recordUniqueId = widget.recordUniqueId;
      LoginResponse? loginRes;
      try {
        var login_Res = box.read(Constant.loginRes);
        if (login_Res != null && login_Res != "") {
          loginRes = LoginResponse.fromJson(login_Res);
        }
      } catch (e) {
        print("Login parse error: $e");
      }

      final db = await DatabaseHelper.instance.database;

      // 🔹 Check if record exists
      final existing = await db.query(
        DbTables.appFormSavedData,
        where: "record_unique_id = ? AND form_id = ? AND isactive = ?",
        whereArgs: [recordUniqueId, 289, 1],
        limit: 1,
      );

      int entryId;

      if (existing.isNotEmpty) {
        // ✅ reuse existing entry_id
        entryId = existing.first['entry_id'] as int;
      } else {
        // ✅ generate new entry_id
        entryId = await DatabaseHelper.instance.getNextEntryId();
      }
      final info = await Utils.getDeviceAppInfo(entryId);

      final data = {
        'form_id': 289,
        'category_id': 2,
        'is_synced': 0,
        'form_json': jsonEncode(widget.formJson),
        'added_by': userId,
        'added_on': getCurrentDateTime(),
        'status': 1,
        'remote_form_id': null,
        'case_struct_id': null,
        'case_id': null,
        'case_temp_id': info.caseTempId,
        'app_version': info.appVersion,
        'form_version': '1.0',
        'device_id':  info.deviceId,
        'mmu_unit_id': 'unit-1',
        'record_unique_id': recordUniqueId,
        'record_case_unique_id': '',
        'remote_record': 0,
        'isactive': 1,
        'created_by': 'system',
        'created_dt': DateTime.now().toIso8601String(),
      };

      if (existing.isNotEmpty) {
        // 🔁 UPDATE (do NOT touch entry_id)
        await DatabaseHelper.instance.update(
          DbTables.appFormSavedData,
          data,
          'entry_id = ?',
          [entryId],
        );

        Utils.showToastMessage(
          hasInternet
              ? "Checkup form updated & synced!"
              : "Offline: checkup form updated locally!",
        );
      } else {
        await DatabaseHelper.instance.insert(
          DbTables.appFormSavedData,
          {
            'entry_id': entryId,
            ...data,
          },
        );
      }
      final apiResponse = await submitFormEntryAPI(data);

      if (apiResponse != null &&
          apiResponse.success == true ) {
        if (apiResponse.recordUniqueId == recordUniqueId) {
          await DatabaseHelper.instance.update(
            DbTables.appFormSavedData,
            {
              'is_synced': 1,
            },
            'record_unique_id = ? AND form_id = ?',
            [recordUniqueId, 289],
          );

          print("Record synced successfully");
        } else {
          print("record_unique_id mismatch, sync not updated");
          print("API: ${apiResponse.recordUniqueId}");
          print("LOCAL: $recordUniqueId");
        }

      } else {
        print("API submission failed");
      }

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()),
            (route) => false,
      );
      await DatabaseHelper.instance.printTableInfoAndData(
        DbTables.appFormSavedData,
      );
    } catch (e) {
      Utils.showToastMessage("Save failed: $e");
    }
  }

  Future<FormEntryResponce?> submitFormEntryAPI(
      Map<String, dynamic> body,
      ) async {
    try {
      // 🔍 PRINT REQUEST BODY (what Flutter sends)
      print("===== FORM ENTRY REQUEST BODY =====");
      print(const JsonEncoder.withIndent('  ').convert(body));
      print("==================================");

      final response =
      await PatientRegistrationController().addForms(body);

      if (response != null) {
        print("STATUS CODE: ${response.statusCode}");
        print("RAW RESPONSE: ${response.data}");
      }

      if (response != null && (response.statusCode == 200 || response.statusCode == 201)) {
        return FormEntryResponce.fromJson(response.data);
      }
    } catch (e) {
      print("submitFormEntry error: $e");
    }
    return null;
  }
  @override
  Widget build(BuildContext context) {
    final localText = AppLocalizations.of(context)!;

    if (widget.formJson.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: ArgonColors.primary,
          title: Text(
            localText.ancForm,
            style: const TextStyle(color: Colors.white),
          ),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final simpleFields = [
      {"label": localText.tb, "key": "tb"},
      {"label": localText.htn, "key": "htn"},
      {"label": localText.cardiacDisease, "key": "cardiac_disease"},
      {"label": localText.dm, "key": "dm"},
      {"label": localText.asthma, "key": "asthma"},
      {"label": localText.other, "key": "others"},
      {"label": "Menstrual History", "key": "menstrual_history"},
      {"label": localText.lmp, "key": "lmp"},
      {"label": localText.upt, "key": "upt"},
      {"label": localText.trimester, "key": "trimester"},
      {"label": localText.obsHistory, "key": "obs_history"},
      {"label": localText.g, "key": "g"},
      {"label": localText.p, "key": "p"},
      {"label": localText.l, "key": "l"},
      {"label": localText.a, "key": "a"},
      {"label": localText.previousObsHistory, "key": "previous_obs_history"},
      {"label": localText.aph, "key": "aph"},
      {"label": localText.eclampsia, "key": "eclampsia"},
      {"label": localText.pih, "key": "pih"},
      {"label": localText.pph, "key": "pph"},
      {"label": localText.anemia, "key": "anemia"},
      {"label": localText.delayedLabour, "key": "delayed_labour"},
      {"label": "Still Birth Abortion IUD", "key": "still_birth_abortion_iud"},
      {"label": localText.lscs, "key": "lscs"},
    ];

    final ancVisits = widget.formJson['ancVisits'] as List<dynamic>? ?? [];
    final paForms = widget.formJson['paForms'] as List<dynamic>? ?? [];
    final investigations =
        widget.formJson['investigationForms'] as List<dynamic>? ?? [];
    final previewFormJson = Map<String, dynamic>.from(widget.formJson);
    if (previewFormJson["refer_to_higher_center"] == "Yes") {
      previewFormJson["referral_center"] ??= '';
      previewFormJson["referral_center_other"] ??= '';
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: ArgonColors.primary,
        iconTheme: const IconThemeData(color: ArgonColors.white, size: 30),
        title: Text(
          localText.ancForm,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        elevation: 4,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 6,
                    color: Colors.white,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildHeader("Form Preview"),
                          const SizedBox(height: 20),
                          _buildSection(
                            localText.pastHistoryAnc,
                            _buildDetailList(simpleFields),
                          ),
                          if (ancVisits.isNotEmpty) ...[
                            const SizedBox(height: 20),
                            _buildSection(
                              localText.ancHistory,
                              _buildAncHistoryTable(
                                ancVisits.cast<Map<String, dynamic>>(),
                                localText,
                              ),
                            ),
                          ],

                          if (paForms.isNotEmpty) ...[
                            const SizedBox(height: 20),
                            _buildSection(
                              localText.pa,
                              _buildPaFormsTable(
                                paForms.cast<Map<String, dynamic>>(),
                                localText,
                              ),
                            ),
                          ],

                          if (investigations.isNotEmpty) ...[
                            const SizedBox(height: 20),
                            _buildSection(
                              localText.investigations,
                              _buildInvestigationTable(
                                investigations.cast<Map<String, dynamic>>(),
                                localText,
                              ),
                            ),
                          ],
                          const SizedBox(height: 20),
                          _buildSection(
                            localText.findingsForm,

                            _buildDetailList([
                              {"label": localText.findings, "key": "findings"},
                              {
                                "label": localText.treatments,
                                "key": "treatments",
                              },
                              {
                                "label": localText.provisionalDiagnosis,
                                "key": "provisional_diagnosis",
                              },
                              {
                                "label": localText.referToHigherCenter,
                                "key": "refer_to_higher_center",
                              },
                              {
                                "label": localText.referralCenter,
                                "key": "referral_center",
                              },
                              {
                                "label": localText.otherspecify,
                                "key": "referral_center_other",
                              },
                            ]),
                          ),

                          const SizedBox(height: 20),
                          _buildSection(
                            localText.confirmationFormAnc,
                            _buildDetailList([
                              {
                                "label": localText.doctorName,
                                "key": "doctor_name",
                              },
                              {"label": localText.place, "key": "place"},
                              {"label": localText.date, "key": "date"},
                            ]),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ArgonColors.cancelRed,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        localText.cancel,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: ArgonColors.confirmGreen,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            onPressed: _validateAndSave,
                            child: Text(
                              localText.confirm,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                              ),
                            ),
                          ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: ArgonColors.black,
      ),
    );
  }

  Widget _buildSection(String title, Widget content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: ArgonColors.primary,
          ),
        ),
        const SizedBox(height: 12),
        content,
      ],
    );
  }

  Widget _buildDetailList(List<Map<String, String>> fields) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: fields.map((field) {
        final value = widget.formJson[field['key']]?.toString() ?? '----';
        return _buildTableCell(field['label']!, value);
      }).toList(),
    );
  }

  Widget _buildTableCell(String label, String value) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.grey,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value.isEmpty ? '----' : value,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildInvestigationTable(
    List<Map<String, dynamic>> investigations,
    AppLocalizations localText,
  ) {
    // Column headers → Visit numbers
    final visitCount = investigations.length;

    return Table(
      border: TableBorder.all(color: Colors.grey.shade300, width: 1),
      columnWidths: {
        0: const FlexColumnWidth(2), // Label column wider
        for (int i = 1; i <= visitCount; i++) i: const FlexColumnWidth(1),
      },
      children: [
        // Header row
        TableRow(
          children: [
            const Padding(padding: EdgeInsets.all(8.0), child: Text("")),
            for (int i = 0; i < visitCount; i++)
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  "${i + 1}",
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
          ],
        ),

        // Hb row example
        _buildInvestigationRow(localText.hb, investigations, "hb"),
        _buildInvestigationRow(localText.bsl, investigations, "bsl"),
        _buildInvestigationRow(
          localText.urineAlbumin,
          investigations,
          "urine_ulbumin",
        ),
        _buildInvestigationRow(
          localText.urineSugar,
          investigations,
          "urine_sugar",
        ),
        _buildInvestigationRow(localText.hiv, investigations, "hiv"),
        _buildInvestigationRow(localText.hbsag, investigations, "hbsag"),
        _buildInvestigationRow(localText.hcv, investigations, "hcv"),
        _buildInvestigationRow(localText.syphilis, investigations, "syphilis"),
        _buildInvestigationRow(
          localText.bloodGroup,
          investigations,
          "blood_group",
        ),
        _buildInvestigationRow(localText.other, investigations, "other"),
      ],
    );
  }

  TableRow _buildInvestigationRow(
    String label,
    List<Map<String, dynamic>> data,
    String key,
  ) {
    return TableRow(
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
        ),
        for (var visit in data)
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              visit[key]?.toString().isNotEmpty == true
                  ? visit[key].toString()
                  : "-",
              textAlign: TextAlign.center,
            ),
          ),
      ],
    );
  }

  Widget _buildPaFormsTable(
    List<Map<String, dynamic>> paForms,
    AppLocalizations localText,
  ) {
    final visitCount = paForms.length;

    return Table(
      border: TableBorder.all(color: Colors.grey.shade300, width: 1),
      columnWidths: {
        0: const FlexColumnWidth(2),
        for (int i = 1; i <= visitCount; i++) i: const FlexColumnWidth(1),
      },
      children: [
        // Header row
        TableRow(
          children: [
            const Padding(padding: EdgeInsets.all(8.0), child: Text("")),
            for (int i = 0; i < visitCount; i++)
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  "${i + 1}", // Visit number
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
          ],
        ),

        _buildPaRow(localText.heightOfUterus, paForms, "height_of_uterus"),
        _buildPaRow(localText.fetalLie, paForms, "fetal_lie"),
        _buildPaRow(localText.fetalMovement, paForms, "fetal_movement"),
        _buildPaRow(localText.fhs, paForms, "fhs"),
        _buildPaRow(localText.pv, paForms, "pv"),
      ],
    );
  }

  TableRow _buildPaRow(
    String label,
    List<Map<String, dynamic>> data,
    String key,
  ) {
    return TableRow(
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
        ),
        for (var visit in data)
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              visit[key]?.toString().isNotEmpty == true
                  ? visit[key].toString()
                  : "-",
              textAlign: TextAlign.center,
            ),
          ),
      ],
    );
  }

  Widget _buildAncHistoryTable(
    List<Map<String, dynamic>> ancHistory,
    AppLocalizations localText,
  ) {
    final visitCount = ancHistory.length;

    return Table(
      border: TableBorder.all(color: Colors.grey.shade300, width: 1),
      columnWidths: {
        0: const FlexColumnWidth(2), // Label column
        for (int i = 1; i <= visitCount; i++) i: const FlexColumnWidth(1),
      },
      children: [
        // Header row
        TableRow(
          children: [
            const Padding(padding: EdgeInsets.all(8.0), child: Text("")),
            for (int i = 0; i < visitCount; i++)
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  "${i + 1}", // Visit number
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
          ],
        ),

        _buildAncRow(localText.date, ancHistory, "date"),
        _buildAncRow(localText.gestationalAge, ancHistory, "gestational_age"),
        _buildAncRow(localText.pulse, ancHistory, "pulse"),
        _buildAncRow(localText.bp, ancHistory, "bp"),
        _buildAncRow(localText.weight, ancHistory, "weight"),
        _buildAncRow(localText.pallorIcterus, ancHistory, "pdlar_lcterus"),
        _buildAncRow(localText.pedalOedema, ancHistory, "peddl_oedema"),
        _buildAncRow(localText.injectionTt, ancHistory, "injection_tt"),
      ],
    );
  }

  TableRow _buildAncRow(
    String label,
    List<Map<String, dynamic>> data,
    String key,
  ) {
    return TableRow(
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
        ),
        for (var visit in data)
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              visit[key]?.toString().isNotEmpty == true
                  ? visit[key].toString()
                  : "-",
              textAlign: TextAlign.center,
            ),
          ),
      ],
    );
  }
}
