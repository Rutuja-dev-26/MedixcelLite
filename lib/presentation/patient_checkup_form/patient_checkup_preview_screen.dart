import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:medixcellite/constants/utils.dart';
import '../../Database/Database_helper.dart';
import '../../Database/db_tables/db_tables.dart';
import '../../constants/Constant.dart';
import '../../constants/Theme.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/bottom_buttons.dart';
import '../home_screen/home.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';

import '../home_screen/models/StoreAllFormDataResponce.dart';
import '../login_screen/controller/login_controller.dart';
import '../login_screen/models/login_response.dart';
import '../patient_registration/controller/patient_registration_controller.dart';
import '../patient_registration/model/FormEntryResponce.dart';



class CheckupDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> formJson;
  final String recordUniqueId;

  const CheckupDetailsScreen({super.key,
    required this.formJson,
    required this.recordUniqueId,});

  @override
  State<CheckupDetailsScreen> createState() => _CheckupDetailsScreenState();
}

class _CheckupDetailsScreenState extends State<CheckupDetailsScreen> {
  Map<String, dynamic>? formData;
  bool _isLoading = false;
  String getCurrentDateTime() {
    final now = DateTime.now();
    final formatter = DateFormat('yyyy-MM-dd HH:mm:ss');
    return formatter.format(now);
  }
  final box = GetStorage();
  @override
  void initState() {
    super.initState();
    debugPrint("checkup Form JSON: ${widget.formJson}");
    formData = Map<String, dynamic>.from(widget.formJson);
  }
  void _validateAndSave() async {
    final localText = AppLocalizations.of(context)!;

    try {
      final recordUniqueId = widget.recordUniqueId;

      final box = GetStorage();
      final int userId = box.read(Constant.userId) ?? 0;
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

      // 🔹 Check if record already exists
      final existing = await db.query(
        DbTables.appFormSavedData,
        where: "record_unique_id = ? AND form_id = ?",
        whereArgs: [recordUniqueId, 285],
        limit: 1,
      );

      int entryId;

      if (existing.isNotEmpty) {
        entryId = existing.first['entry_id'] as int;
      } else {
        entryId = await DatabaseHelper.instance.getNextEntryId();
      }

      final info = await Utils.getDeviceAppInfo(entryId);

      final data = {
        'form_id': 285,
        'category_id': "2",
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
        'device_id': info.deviceId,
        'mmu_unit_id': 'unit-1',
        'record_unique_id': recordUniqueId,
        'record_case_unique_id': '',
        'remote_record': 0,
        'isactive': 1,
        'created_by': 'system',
        'created_dt': DateTime.now().toIso8601String(),
      };

      if (existing.isNotEmpty) {
        // 🔁 UPDATE (keep same entry_id)
        await DatabaseHelper.instance.update(
          DbTables.appFormSavedData,
          data,
          'entry_id = ?',
          [entryId],
        );
      } else {
        // ➕ INSERT (add entry_id only here)
        await DatabaseHelper.instance.insert(
          DbTables.appFormSavedData,
          {
            'entry_id': entryId,
            ...data,
          },
        );
      }

      // 🔹 API submit
      final apiResponse = await submitFormEntryAPI({
        'entry_id': entryId,
        ...data,
      });

      if (apiResponse != null &&
          apiResponse.success == true ){
        if (apiResponse?.recordUniqueId == recordUniqueId) {

          await DatabaseHelper.instance.update(
            DbTables.appFormSavedData,
            {
              'is_synced': 1,
            },
            'record_unique_id = ? AND form_id = ?',
            [recordUniqueId, 285],
          );

          print("Record synced successfully");
        } else {
          print("record_unique_id mismatch. Not updating sync flag");
        }
      }


      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
            (route) => false,
      );

      await DatabaseHelper.instance.printTableInfoAndData(
        DbTables.appFormSavedData,
      );
    } catch (e) {
      Utils.showToastMessage("${localText.saveFailed} $e");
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
    if (formData == null) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: ArgonColors.primary,
          title: Text(
            localText.patientCheckupForm,
            style: const TextStyle(color: Colors.white),
          ),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    final fields = [
      {"label": localText.temperature, "key": "temperature", "unit": "°F"},
      {"label": localText.spo2, "key": "spo2", "unit": "%"},
      {"label": localText.bpSystolic, "key": "bp_systolic", "unit": "mmHg"},
      {"label": localText.bpDiastolic, "key": "bp_diastolic", "unit": "mmHg"},
      {"label": localText.pulse, "key": "pulse", "unit": "bpm"},
      {"label": localText.respiration, "key": "respiration_rate", "unit": "per min"},
      {"label": localText.bslR, "key": "bsl_r", "unit": "mg/dL"},
      {"label": localText.vision, "key": "vision", "unit": ""},
      {"label": localText.colourVision, "key": "colour_vision", "unit": ""},
      {"label": localText.cataract, "key": "cataract", "unit": ""},
      {"label": localText.rs, "key": "rs", "unit": ""},
      {"label": localText.cvs, "key": "cvs", "unit": ""},
      {"label": localText.cns, "key": "cns", "unit": ""},
      {"label": localText.pa, "key": "p_a", "unit": ""},
      {"label": localText.ncdNumber, "key": "ncd_number", "unit": ""},
      {"label": "HB", "key": "hb", "unit": ""},
      {"label": "LMP", "key": "lmp", "unit": ""},
      {"label": "UPT", "key": "upt", "unit": ""},
      {"label": localText.complaints, "key": "complaint", "unit": ""},
      {"label": localText.nurseNotes, "key": "nurse_notes", "unit": ""},
      {"label": localText.nikshayNumber, "key": "nikshay_number", "unit": ""},
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: ArgonColors.primary,
        iconTheme: const IconThemeData(color: Colors.white, size: 30),
        title: Text(
          localText.patientCheckupForm,
          style: const TextStyle(color: Colors.white),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(12.w),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    elevation: 4,
                    child: Padding(
                      padding: EdgeInsets.all(16.w),
                      child: _buildDetailTable(fields),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 20.h),
              Row(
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
                  SizedBox(width: 12.w),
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

  Widget _buildDetailTable(List<Map<String, String>> fields) {
    final rows = <Widget>[];
    for (var i = 0; i < fields.length; i += 2) {
      final left = fields[i];
      final right = i + 1 < fields.length ? fields[i + 1] : null;

      rows.add(
        Padding(
          padding: EdgeInsets.symmetric(vertical: 6.h),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _buildDetailCell(left["label"]!, formData?[left["key"] ?? ""], left["unit"]!)),
              SizedBox(width: 12.w),
              Expanded(
                child: right != null
                    ? _buildDetailCell(right["label"]!, formData?[right["key"] ?? ""], right["unit"]!)
                    : const SizedBox(),
              ),
            ],
          ),
        ),
      );
    }
    return Column(children: rows);
  }

  Widget _buildDetailCell(String label, String? value, String unit) {
    final displayValue = (value == null || value.trim().isEmpty) ? "----" : "$value $unit".trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(color: Colors.grey, fontSize: 12.sp),
        ),
        SizedBox(height: 4.h),
        Text(
          displayValue,
          style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  void _showSubmitDialog() {
    final localText = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(localText.patient_check_details),
        content:  Text(localText.save_patient_checkup),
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