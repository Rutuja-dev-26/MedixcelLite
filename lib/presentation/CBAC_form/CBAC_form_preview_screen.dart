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
import '../home_screen/models/StoreAllFormDataResponce.dart';
import '../login_screen/controller/login_controller.dart';
import '../login_screen/models/login_response.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';

import '../patient_registration/controller/patient_registration_controller.dart';
import '../patient_registration/model/FormEntryResponce.dart';

class CbacFormPreviewScreen extends StatefulWidget {
  final String recordId;
  final Map<String, Object> formData;

  const CbacFormPreviewScreen({
    super.key,
    required this.recordId,
    required this.formData,
  });

  @override
  State<CbacFormPreviewScreen> createState() => _CbacFormPreviewScreenState();
}

class _CbacFormPreviewScreenState extends State<CbacFormPreviewScreen> {
  Map<String, dynamic>? formData;
  List<Map<String, dynamic>> list = [];
  final box = GetStorage();
  bool _isLoading = false;

  Widget _buildDetailTable(List<Map<String, String>> fields) {
    final rows = <Widget>[];
    final localText = AppLocalizations.of(context)!;
    // Extract the oral_examination_details_ list once
    final oralDetailsRaw = formData?["oral_examination_details_"];
    List<dynamic> oralDetailsList = [];

    if (oralDetailsRaw != null && oralDetailsRaw.isNotEmpty) {
      try {
        oralDetailsList = jsonDecode(oralDetailsRaw);
      } catch (e) {
        debugPrint("Failed to parse oral_examination_details_: $e");
      }
    }

    for (var i = 0; i < fields.length; i++) {
      final field = fields[i];
      final key = field["key"] ?? "";

      if (key.contains("oral_examination_details_") &&
          oralDetailsList.isNotEmpty) {
        rows.add(
          Padding(
            padding: EdgeInsets.symmetric(vertical: 8.h),
            child: Table(
              border: TableBorder(
                top: BorderSide(color: Colors.grey.shade400),
                left: BorderSide(color: Colors.grey.shade400),
                right: BorderSide(color: Colors.grey.shade400),
                bottom: BorderSide(color: Colors.grey.shade400),
                horizontalInside: BorderSide(
                  color: Colors.grey.shade300,
                  width: 1,
                ),
                verticalInside: BorderSide(
                  color: Colors.grey.shade300,
                  width: 1,
                ),
              ),
              columnWidths: const {
                0: FlexColumnWidth(1),
                1: FlexColumnWidth(2),
                2: FlexColumnWidth(1),
              },
              defaultVerticalAlignment: TableCellVerticalAlignment.middle,
              children: [
                // Header Row 1
                TableRow(
                  decoration: const BoxDecoration(
                    // No bottom border here to remove horizontal line
                    border: Border(bottom: BorderSide.none),
                  ),
                  children: [
                    TableCell(
                      verticalAlignment: TableCellVerticalAlignment.middle,
                      child: Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Text(
                          "Disease",
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    TableCell(
                      verticalAlignment: TableCellVerticalAlignment.middle,
                      child: Center(
                        child: Text(
                         localText.lesion,
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    TableCell(
                      verticalAlignment: TableCellVerticalAlignment.middle,
                      child: Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Text(
                          localText.size,
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                // Header Row 2 (for Location 1 and 2)
                TableRow(
                  children: [
                    // Empty under "Disease"
                    SizedBox(),
                    // Two columns for Location 1 and 2 with vertical divider
                    Container(
                      decoration: BoxDecoration(
                        border: Border(
                          left: BorderSide(color: Colors.grey.shade300),
                          right: BorderSide(color: Colors.grey.shade300),
                        ),
                      ),
                      child: Row(
                        children: [
                          // Location 1
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.all(6.0),
                              child: Text(
                                localText.location1,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          // Vertical Divider
                          Container(width: 1, color: Colors.grey.shade300),
                          // Location 2
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.all(6.0),
                              child: Text(
                                localText.location2,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Empty under "Size"
                    SizedBox(),
                  ],
                ),

                // Data Rows
                ...oralDetailsList.map((item) {
                  final disease = item["disease"] ?? "";
                  final location1 = item["location"] ?? "";
                  final location2 = item["side"] ?? "";
                  final size = item["size"] ?? "";

                  return TableRow(
                    children: [
                      Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Text(disease, style: TextStyle(fontSize: 14.sp)),
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.all(6.0),
                              child: Text(
                                location1,
                                style: TextStyle(fontSize: 13.sp),
                              ),
                            ),
                          ),
                          Container(width: 1, color: Colors.grey.shade300),
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.all(6.0),
                              child: Text(
                                location2,
                                style: TextStyle(fontSize: 13.sp),
                              ),
                            ),
                          ),
                        ],
                      ),
                      Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Text(size, style: TextStyle(fontSize: 14.sp)),
                      ),
                    ],
                  );
                }).toList(),
              ],
            ),
          ),
        );
      } else {
        // Normal two-column layout
        if (i % 2 == 0) {
          final left = field;
          final right =
              (i + 1 < fields.length &&
                  fields[i + 1]["key"] != "oral_examination_details_")
              ? fields[i + 1]
              : null;

          if (left["unit"]!.isNotEmpty || fields[i + 1]["unit"]!.isNotEmpty) {
            rows.add(
              Padding(
                padding: EdgeInsets.symmetric(vertical: 20.h),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      (left["unit"]!.isNotEmpty
                              ? left["unit"]!
                              : fields[i + 1]["unit"]!) ??
                          "",
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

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
                      "",
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: right != null
                        ? _buildDetailCell(
                            right["label"] ?? "",
                            formData?[right["key"] ?? ""]?.toString(),
                            "",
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

      final existing = await db.query(
        DbTables.appFormSavedData,
        where:
        "form_id = ? AND category_id = ? AND record_unique_id = ? AND isactive = ?",
        whereArgs: [288, 5, widget.recordId, 1],
        limit: 1,
      );

      // 🔹 ADD: decide entryId safely
      int entryId;
      if (existing.isNotEmpty) {
        entryId = existing.first['entry_id'] as int;
      } else {
        entryId = await DatabaseHelper.instance.getNextEntryId();
      }
      final info = await Utils.getDeviceAppInfo(entryId);

      final data = {
        'form_id': 288,
        'category_id': 5,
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
        'device_id':  info.deviceId,
        'mmu_unit_id': 'unit-1',
        'record_unique_id': widget.recordId,
        'record_case_unique_id': '',
        'remote_record': 0,
        'isactive': 1,
        'created_by': 'system',
        'created_dt': DateTime.now().toIso8601String(),
      };
      try {
        if (existing.isEmpty) {
          await DatabaseHelper.instance.insert(
            DbTables.appFormSavedData,
            {
              'entry_id': entryId,
              ...data,
            },
          );
        } else {
          await DatabaseHelper.instance.update(
            DbTables.appFormSavedData,
            data,
            "entry_id = ?",
            [entryId],
          );
        }

        await DatabaseHelper.instance.printTableInfoAndData(
          DbTables.appFormSavedData,
        );
        final apiResponse = await submitFormEntryAPI(data);

        if (apiResponse != null &&
            apiResponse.success == true) {
          if (apiResponse.recordUniqueId == widget.recordId) {
            await DatabaseHelper.instance.update(
              DbTables.appFormSavedData,
              {
                'is_synced': 1,
              },
              'record_unique_id = ? AND form_id = ?',
              [widget.recordId, 288],
            );

            print("Record synced successfully");
          } else {
            print("record_unique_id mismatch, sync not updated");
            print("API: ${apiResponse.recordUniqueId}");
            print("LOCAL: ${widget.recordId}");
          }

        } else {
          print("API submission failed");
        }

        _showSubmitDialog();
      } catch (e) {
        Utils.showToastMessage("${localText.saveFailed}: $e");
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      Utils.showToastMessage("${localText.saveFailed}: $e");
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
        whereArgs: [widget.recordId, 288],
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
            localText.cbacForm,
            style: const TextStyle(color: Colors.white),
          ),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    /// Form Fields
    final fields = [
      {
        "label": localText.age,
        "key": "what_is_your_age_",
        "unit": localText.riskAssessment,
      },
      {"label": localText.smoke, "key": "do_you_smoke_", "unit": ""},
      {
        "label": localText.alcohol,
        "key": "do_you_consume_alcohol_daily_",
        "unit": "",
      },
      {"label": localText.waist, "key": "measurement_of_waist_", "unit": ""},
      {
        "label": localText.physicalActivity,
        "key": "physical_activity_for_minimum_150_min_in_a_week_",
        "unit": "",
      },
      {
        "label": localText.familyHistory,
        "key": "do_you_have_a_family_history_",
        "unit": "",
      },
      {
        "label": localText.shortnessOfBreath,
        "key": "shortness_of_breath_",
        "unit": "Part B Form",
      },
      {
        "label": localText.coughing,
        "key": "coughing_more_than_2_weeks_blood_in_sputum_",
        "unit": "",
      },
      {
        "label": localText.fever,
        "key": "fever_more_than_two_weeks_",
        "unit": "",
      },
      {
        "label": localText.difficultyOpeningMouth,
        "key": "difficulty_while_opening_mouth_",
        "unit": "",
      },
      {
        "label": localText.ulcerPatch,
        "key": "ulcer_in_mouth_that_has_not_healed_in_two_weeks_",
        "unit": "",
      },
      {
        "label": localText.changeInVoice,
        "key": "any_change_in_voice_",
        "unit": "",
      },
      {
        "label": localText.difficultySwallowing,
        "key": "difficulty_in_swallowing_",
        "unit": "",
      },
      {
        "label": localText.burningSensation,
        "key": "burning_sensation_in_mouth_",
        "unit": "",
      },
      {
        "label": localText.weightLoss,
        "key": "unexpected_weightloss_and_appetite_",
        "unit": "",
      },
      {
        "label": localText.bowelChange,
        "key": "change_in_bowel_habbit_",
        "unit": "",
      },
      {
        "label": localText.bleeding,
        "key": "bleeding_from_any_site_of_body_",
        "unit": "",
      },

      {"label": localText.typhoid, "key": "typhoid_", "unit": ""},
      {"label": localText.malaria, "key": "maleria_", "unit": ""},
      {"label": localText.tbTest, "key": "tb_test_if_required_", "unit": ""},
      {"label": localText.tb, "key": "tb_", "unit": ""},
      {"label": localText.covid, "key": "covid_", "unit": ""},
      {"label": "", "key": "oral_examination_", "unit": "Oral Examination"},
      {"label": "", "key": "oral_examination_details_", "unit": ""},
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: ArgonColors.primary,
        iconTheme: const IconThemeData(color: Colors.white, size: 30),
        title: Text(
          localText.cbacForm,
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
  Widget _buildPrescriptionTable(List<Map<String, dynamic>> prescriptions) {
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
        title: Text(localText.cbacForm), // remove const
        content: Text(localText.cbacSubmission), // remove const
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
