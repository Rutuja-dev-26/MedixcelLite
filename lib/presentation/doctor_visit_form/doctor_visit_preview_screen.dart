import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../Database/Database_helper.dart';
import '../../Database/db_tables/db_tables.dart';
import '../../constants/Constant.dart';
import '../../constants/Theme.dart';
import '../../constants/utils.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/bottom_buttons.dart';
import '../home_screen/home.dart';
import 'package:get_storage/get_storage.dart';

import '../home_screen/models/StoreAllFormDataResponce.dart';
import '../login_screen/controller/login_controller.dart';
import '../login_screen/models/login_response.dart';
import 'package:intl/intl.dart';

import '../patient_registration/controller/patient_registration_controller.dart';
import '../patient_registration/model/FormEntryResponce.dart';

class DoctorVisitPreviewScreen extends StatefulWidget {
  final String recordId;
  final Map<String, Object> formData;

  const DoctorVisitPreviewScreen({
    super.key,
    required this.recordId,
    required this.formData,
  });

  @override
  State<DoctorVisitPreviewScreen> createState() =>
      _DoctorVisitPreviewScreenState();
}

class _DoctorVisitPreviewScreenState extends State<DoctorVisitPreviewScreen> {
  Map<String, dynamic>? formData;
  List prescriptionList = [];

  final box = GetStorage();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Use passed formData if available, otherwise load from database
    if (widget.formData.isNotEmpty) {
      formData = widget.formData;
    } else {
      _loadFormData();
    }
  }

  void _validateAndSave() async {
    final localText = AppLocalizations.of(context)!;
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
    });
    LoginResponse? loginRes;

    final box = GetStorage();
    final int userId = box.read(Constant.userId) ?? 0;
    try {
      try {
        try {
          var login_Res = box.read(Constant.loginRes);
          if (login_Res != null && loginRes != "") {
            loginRes = LoginResponse.fromJson(login_Res);
          }
          print("e");
        } catch (e) {
          print(e);
        }
      } catch (e) {
        print(e);
      }
      final db = await DatabaseHelper.instance.database;

      // 🔹 Check if record already exists
      final existing = await db.query(
        DbTables.appFormSavedData,
        where:
        "form_id = ? AND category_id = ? AND record_unique_id = ? AND isactive = ?",
        whereArgs: [286, 3, widget.recordId, 1],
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
        'form_id': 286,
        'category_id': "3",
        'is_synced': 0,
        'form_json': jsonEncode(widget.formData),
        'added_by': userId,
        'added_on': DateTime.now().toIso8601String(),
        'status': 1,
        'remote_form_id': null,
        'case_struct_id': null,
        'case_id': null,
        'case_temp_id': info.caseTempId,
        'app_version': info.appVersion,
        'form_version': '1.0',
        'device_id': info.deviceId,
        'mmu_unit_id': 'unit-1',
        'record_unique_id': widget.recordId,
        'record_case_unique_id': '',
        'remote_record': 0,
        'isactive': 1,
        'created_by': 'system',
        'created_dt': DateTime.now().toIso8601String(),
      };

      try {

        if (existing.isNotEmpty) {
          // 🔁 UPDATE (do NOT touch entry_id)
          await DatabaseHelper.instance.update(
            DbTables.appFormSavedData,
            data,
            'entry_id = ?',
            [entryId],
          );
        } else {
          // ➕ INSERT (entry_id only here)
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
            apiResponse.success == true) {
          if (apiResponse.recordUniqueId == widget.recordId) {
            await DatabaseHelper.instance.update(
              DbTables.appFormSavedData,
              {
                'is_synced': 1,
              },
              'form_id = ? AND record_unique_id = ?',
              [286, widget.recordId],
            );

            print("Record synced successfully");
          } else {
            print("record_unique_id mismatch. Sync not updated");
            print("API: ${apiResponse.recordUniqueId}");
            print("LOCAL: ${widget.recordId}");
          }
        } else {
          print("API submission failed");
        }

        _showSubmitDialog();
      } catch (e) {
        Utils.showToastMessage("${localText.saveFailed} $e");
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      Utils.showToastMessage("${localText.saveFailed} $e");
    }
  }

  String getCurrentDateTime() {
    final now = DateTime.now();
    final formatter = DateFormat('yyyy-MM-dd HH:mm:ss');
    return formatter.format(now);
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
  /// Load data from database safely
  Future<void> _loadFormData() async {
    final localText = AppLocalizations.of(context)!;

    try {
      final db = await DatabaseHelper.instance.database;
      final result = await db.query(
        DbTables.appFormSavedData,
        where: "record_unique_id = ? AND form_id = ?",
        whereArgs: [widget.recordId, 286],
      );

      if (result.isNotEmpty) {
        final row = result.first;
        dynamic formJson = row['form_json'];

        // ✅ Handle both String and Map formats
        if (formJson is String) {
          formJson = jsonDecode(formJson);
        }

        if (formJson is Map<String, dynamic>) {
          final parsed = formJson.map(
            (k, v) => MapEntry(k, v?.toString() ?? ""),
          );
          setState(() {
            formData = parsed;
          });
        } else {
          Utils.showToastMessage(localText.invalidDataFormat);
        }
      } else {
        Utils.showToastMessage(
          "${localText.noDataFound}: ${widget.recordId}",
        );
      }
    } catch (e) {
      Utils.showToastMessage("${localText.failedToLoad}: $e");
    }
  }




  @override
  Widget build(BuildContext context) {
    final localText = AppLocalizations.of(context)!;

    if (formData == null) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: ArgonColors.primary,
          title: Text(
            localText.doctorVisitForm,
            style: const TextStyle(color: Colors.white),
          ),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    /// Form Fields
    final fields = [
      {"label": localText.notes, "key": "notes", "unit": ""},
      {"label": localText.diagnosis, "key": "diagnosis", "unit": ""},
      {"label": localText.adviceTests, "key": "advice_tests", "unit": ""},
      {"label": "", "key": "template_grid", "unit": ""},
      {"label": localText.pastHistory, "key": "past_history", "unit": ""},
      {"label": "Counselling done for Oral cancer screening", "key": "counselling_oral_cancer", "unit": ""},
      {"label": "Counselling done for Breast cancer screening", "key": "counselling_breast_cancer", "unit": ""},
      {"label": "Counselling done for Cervical cancer screening", "key": "counselling_cervical_cancer", "unit": ""},

      {"label": localText.dental, "key": "dental", "unit": ""},
      {
        "label": localText.counsellingFamilyPlanning,
        "key": "counselling_done_on_family_planning",
        "unit": "",
      },
      {
        "label": localText.contraceptiveDistribution,
        "key": "contraceptive_distribution",
        "unit": "",
      },
      {
        "label": localText.additionalNotes,
        "key": "additional_notes",
        "unit": "",
      },
      {"label": localText.acuteIllness, "key": "acute_illness", "unit": ""},
      {
        "label": localText.provisionalDiagnosis,
        "key": "provisional_diagnosis",
        "unit": "",
      },
      {
        "label": localText.investigationRequired,
        "key": "investigation_required",
        "unit": "",
      },
      {"label": localText.treatment, "key": "treatment", "unit": ""},
      {
        "label": localText.referToHigherCenter,
        "key": "referral_to_higher_center",
        "unit": "",
      },
      {
        "label": localText.referralCenter,
        "key": "referral_center_list",
        "unit": "",
      },
      {"label": localText.referredFor, "key": "referred_for", "unit": ""},
      {"label": localText.mmuDoctorsName, "key": "mmu_doctor_name", "unit": ""},
      {"label": localText.place, "key": "place", "unit": ""},
      {"label": localText.date, "key": "date", "unit": ""},
      {"label": localText.patientType, "key": "patient_type", "unit": ""},
    ];

    /// Parse prescription data safely
    try {
      if (formData?['template_grid'] != null) {
        final gridData = formData!['template_grid'];

        if (gridData is String && gridData.isNotEmpty) {
          prescriptionList = jsonDecode(gridData);
        } else if (gridData is List) {
          prescriptionList = gridData;
        }
      }
    } catch (e) {
      prescriptionList = [];
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: ArgonColors.primary,
        iconTheme: const IconThemeData(color: Colors.white, size: 30),
        title: Text(
          localText.doctorVisitForm,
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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Vitals Table
                          _buildDetailTable(fields),

                          SizedBox(height: 20.h),

                          /* // Prescription Table Section
                          if (prescriptionList.isNotEmpty)
                            _buildPrescriptionTable(prescriptionList)
                          else
                            Center(
                              child: Text(
                                "No Prescription Data Available",
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 14.sp,
                                ),
                              ),
                            ),*/
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 20.h),
              Row(
                children: [
                  Expanded(
                    child: Utils.buildButton(
                      text: localText.cancel,
                      color: ArgonColors.cancelRed,
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  SizedBox(width: 12.w),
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
      ),
      /* bottomNavigationBar: BottomActionButtons(
        leftText: localText.cancel,
        leftColor: ArgonColors.cancelRed,
        onLeftPressed: () => Navigator.pop(context),
        rightText: localText.confirm,
        rightColor: ArgonColors.confirmGreen,
        onRightPressed: _showSubmitDialog,
      ),*/
    );
  }

  Widget _buildDetailTable(List<Map<String, String>> fields) {
    final rows = <Widget>[];

    for (var i = 0; i < fields.length; i++) {
      final field = fields[i];
      final key = field["key"] ?? "";

      if (key == "template_grid" && prescriptionList.isNotEmpty) {
        // ✅ If it's a prescription table, show it on a separate full-width row
        rows.add(
          Padding(
            padding: EdgeInsets.symmetric(vertical: 8.h),
            child: _buildPrescriptionTable(prescriptionList),
          ),
        );
      } else {
        // ✅ Otherwise, handle normal two-column layout
        if (i % 2 == 0) {
          final left = field;
          final right =
              i + 1 < fields.length && fields[i + 1]["key"] != "template_grid"
              ? fields[i + 1]
              : null;

          rows.add(
            Padding(
              padding: EdgeInsets.symmetric(vertical: 6.h),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _buildDetailCell(
                      left["label"] ?? "",
                      formData?[left["key"] ?? ""]?.toString(),
                      left["unit"] ?? "",
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: right != null
                        ? _buildDetailCell(
                            right["label"] ?? "",
                            formData?[right["key"] ?? ""]?.toString(),
                            right["unit"] ?? "",
                          )
                        : const SizedBox(),
                  ),
                ],
              ),
            ),
          );
        }
      }
    }

    return Column(children: rows);
  }

  Widget _buildDetailCell(String label, String? value, String unit) {
    final displayValue = (value == null || value.trim().isEmpty)
        ? "----"
        : "$value $unit".trim();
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

  /// Prescription Table
  Widget _buildPrescriptionTable(List prescriptions) {
    final localText = AppLocalizations.of(context)!;

    return prescriptions.isNotEmpty
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// Section Title
              Text(
                localText.prescription,
                style: TextStyle(color: Colors.grey, fontSize: 12.sp),
              ),
              SizedBox(height: 12.h),

              /// Table Header
              Container(
                padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 8.w),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 2.w),
                        child: Text(
                          localText.drug,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14.sp,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 2.w),
                        child: Text(
                          localText.frequency,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14.sp,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 2.w),
                        child: Text(
                          localText.days,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14.sp,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 2.w),
                        child: Text(
                          localText.instruction,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14.sp,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              /// Divider under header
              Divider(color: Colors.grey.shade300, thickness: 1),
              SizedBox(height: 4.h),

              /// Dynamic Prescription Rows
              ...prescriptions.map((item) {
                return Padding(
                  padding: EdgeInsets.symmetric(vertical: 4.h),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      vertical: 8.h,
                      horizontal: 8.w,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 2.w),
                            child: Text(
                              item['drug_name'] ?? "----",
                              style: TextStyle(fontSize: 14.sp),
                              overflow: TextOverflow.visible,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 3,
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 2.w),
                            child: Text(
                              item['frequency'] ?? "----",
                              style: TextStyle(fontSize: 14.sp),
                              overflow: TextOverflow.visible,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 2.w),
                            child: Text(
                              item['number_of_days'] ?? "----",
                              style: TextStyle(fontSize: 14.sp),
                              overflow: TextOverflow.visible,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 2.w),
                            child: Text(
                              item['drug_instruction'] ?? "----",
                              style: TextStyle(fontSize: 14.sp),
                              overflow: TextOverflow.visible,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ],
          )
        : Center(
            child: Text(
              localText.noPrescriptions,
              style: TextStyle(color: Colors.grey, fontSize: 14.sp),
            ),
          );
  }

  /// Confirmation dialog
  void _showSubmitDialog() {
    final localText = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title:  Text(localText.doctorVisitForm),
        content:  Text(
          localText.doctorDetailsSaved,
        ),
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
