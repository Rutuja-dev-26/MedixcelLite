import 'dart:convert';
import 'package:flutter/material.dart';
import '../../../Database/Database_helper.dart';
import '../../../Database/db_tables/db_tables.dart';
import '../../../constants/Theme.dart';
import '../../../constants/utils.dart';
import '../../../l10n/app_localizations.dart';

import '../../../constants/Constant.dart';
import 'package:get_storage/get_storage.dart';
import 'dart:convert';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:intl/intl.dart';
import '../home_screen/home.dart';
import '../home_screen/models/StoreAllFormDataResponce.dart';
import '../login_screen/controller/login_controller.dart';
import '../login_screen/models/login_response.dart';
import 'controller/patient_registration_controller.dart';
import 'model/FormEntryResponce.dart';


class PatientRegistrationDetailsScreen extends StatefulWidget {
  final Map<String, dynamic>? formJson;

  const PatientRegistrationDetailsScreen({super.key,this.formJson});

  @override
  State<PatientRegistrationDetailsScreen> createState() =>
      _PatientRegistrationDetailsScreenState();
}

class _PatientRegistrationDetailsScreenState
    extends State<PatientRegistrationDetailsScreen> {
  bool _isLoading = false;
  String? selectedDistrict;
  final box = GetStorage();
  late Map<String, dynamic> formData;
  String getCurrentDateTime() {
    final now = DateTime.now();
    final formatter = DateFormat('yyyy-MM-dd HH:mm:ss');
    return formatter.format(now);
  }
  void _validateAndSave() async {
    final localText = AppLocalizations.of(context)!;
    if (_isLoading) return;
    setState(() {
      _isLoading = true;
    });
    final box = GetStorage();
    final int userId = box.read(Constant.userId) ?? 0;
    LoginResponse? loginRes;
    var recordUniqueId ;
    try {
      try {
        var login_Res = box.read(Constant.loginRes);
        if (login_Res != null && loginRes != "")
          loginRes = LoginResponse.fromJson(login_Res);
        print("e");
      } catch (e) {
        print(e);
      }
      recordUniqueId = await Utils.createPatientRegId(
        formData["district"]?.toString() ?? '',
        1,
        userId,
      );
      print("is:$recordUniqueId");
    } catch (e) {
      print(e);
    }

    final entryId = await DatabaseHelper.instance.getNextEntryId();
    final info = await Utils.getDeviceAppInfo(entryId);

    final data = {
      'entry_id': entryId,
      'form_id': 284,
      'category_id': "1",
      'is_synced': 0,
      'form_json': jsonEncode(formData),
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
    try {
      await DatabaseHelper.instance.insert(
        DbTables.appFormSavedData,
        data,
      );

      await DatabaseHelper.instance.printTableInfoAndData(
        DbTables.appFormSavedData,
      );

      _showSubmitDialog(recordUniqueId);

      final apiResponse = await submitFormEntryAPI(data);

      if (apiResponse != null &&
          apiResponse.success == true ) {
        if (apiResponse.recordUniqueId == recordUniqueId) {
          final db = await DatabaseHelper.instance.database;

          final rows = await db.update(
            DbTables.appFormSavedData,
            {'is_synced': 1},
            where: 'record_unique_id = ?',
            whereArgs: [recordUniqueId],
          );

          print("Rows updated: $rows");
          print("Record synced successfully");
        } else {
          print("Record unique ID mismatch");
        }

      } else {
        print("API submission failed");
      }


    } catch (e) {
      Utils.showToastMessage("${localText.saveFailed} $e");
    } finally {
      setState(() {
        _isLoading = false;
      });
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
  void initState() {
    super.initState();
    formData = widget.formJson ?? {};
  }


  @override
  Widget build(BuildContext context) {
    final localText = AppLocalizations.of(context)!;

    if (formData == null) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: ArgonColors.primary,
          title: Text(localText.patientRegistrationForm,
              style: const TextStyle(color: Colors.white)),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    /// Static labels mapped to JSON keys
    final fields = [
      {"label": localText.registrationType, "key": "registration_type"},
      {"label": localText.salutation, "key": "salutation"},
      {"label": localText.firstName, "key": "first_name"},
      {"label": localText.middleName, "key": "middle_name"},
      {"label": localText.lastName, "key": "last_name"},
      {"label": localText.dateOfBirth, "key": "date_of_birth"},
      {"label": localText.age, "key": "age"},
      {"label": localText.gender, "key": "gender"},
      {"label": localText.maritalStatus, "key": "marital_status"},
      {"label": localText.occupation, "key": "occupation"},
      {"label": localText.height, "key": "height_cm"},
      {"label": localText.weight, "key": "weight_kg"},
      {"label": localText.bmi, "key": "bmi"},
      {"label": localText.mobileNo, "key": "contact_number"},
      {"label": localText.abhaId, "key": "aabha_id"},
      {"label": localText.idProof, "key": "id_proof"},
      {"label": 'idProofValue', "key": "id_proof_value"},
      {"label": localText.ncdNumber, "key": "ncd_number"},
      {"label": localText.nikshayNumber, "key": "nikshay_number"},
      {"label": localText.state, "key": "state"},
      {"label": localText.district, "key": "district"},
      {"label": localText.block, "key": "block"},
      {"label": localText.village, "key": "village"},
      {"label": localText.pin, "key": "pin"},
      {"label": localText.address, "key": "address"},
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: ArgonColors.primary,
        iconTheme: const IconThemeData(color: ArgonColors.white, size: 30),
        title: Text(localText.patientRegistrationForm,
            style: const TextStyle(color: Colors.white)),
      ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 4,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              localText.formPreview,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),
                            _buildDetailTable(fields),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: Utils.buildButton(
                        text: localText.cancel,
                        color: ArgonColors.cancelRed,
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : Utils.buildButton(
                        text: localText.confirm,
                        color: ArgonColors.confirmGreen,
                        onPressed: _validateAndSave,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        )
    );
  }

  /// Build table in 2-column layout with static labels
  Widget _buildDetailTable(List<Map<String, String>> fields) {
    final rows = <Widget>[];

    for (var i = 0; i < fields.length; i += 2) {
      final left = fields[i];
      final right = i + 1 < fields.length ? fields[i + 1] : null;

      rows.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _buildDetailCell(left["label"]!, formData?[left["key"] ?? ""])),
              const SizedBox(width: 12),
              Expanded(
                child: right != null
                    ? _buildDetailCell(right["label"]!, formData?[right["key"] ?? ""])
                    : const SizedBox(),
              ),
            ],
          ),
        ),
      );
    }

    return Column(children: rows);
  }

  /// Single cell with label and value
  Widget _buildDetailCell(String label, String? value) {
    final displayValue =
    (value == null || value.trim().isEmpty) ? "----" : value;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          displayValue,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  void _showSubmitDialog(String recordId) {
    final localText = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) => AlertDialog(
        title: Text(localText.patientRegistered),
        content: Text(
          "${localText.registrationNumberOf} "
              "${formData?["first_name"] ?? ""} "
              "${formData?["last_name"] ?? ""} "
              "is $recordId", ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const HomeScreen()),
                    (route) => false,
              );
            },
            child: Text(localText.ok),
          ),
        ],
      ),
    );
  }
}
