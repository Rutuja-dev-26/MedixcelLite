import 'dart:convert';
import 'dart:io';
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
import 'package:intl/intl.dart';
import 'package:get_storage/get_storage.dart';

import '../patient_registration/controller/patient_registration_controller.dart';
import '../patient_registration/model/FormEntryResponce.dart';

class VillageInfoPreviewScreen extends StatefulWidget {
  final Map<String, Object> formData;

  const VillageInfoPreviewScreen({super.key, required this.formData});

  @override
  State<VillageInfoPreviewScreen> createState() =>
      _VillageInfoPreviewScreenState();
}

class _VillageInfoPreviewScreenState extends State<VillageInfoPreviewScreen> {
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

      // 🔹 Check existing record
      final existing = await db.query(
        DbTables.appFormSavedData,
        where: "form_id = ? AND category_id = ? AND isactive = ?",
        whereArgs: [290, 7, 1],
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
        'form_id': 290,
        'category_id': 7,
        'is_synced':0,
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
        'record_unique_id': "",
        'record_case_unique_id': '',
        'remote_record': 0,
        'isactive': 1,
        'created_by': 'system',
        'created_dt': DateTime.now().toIso8601String(),
      };

      try {
        if (existing.isEmpty) {
          // ➕ INSERT (entry_id only here)
          await DatabaseHelper.instance.insert(
            DbTables.appFormSavedData,
            {
              'entry_id': entryId,
              ...data,
            },
          );
        } else {
          // 🔁 UPDATE (do NOT touch entry_id)
          await DatabaseHelper.instance.update(
            DbTables.appFormSavedData,
            data,
            "entry_id = ?",
            [entryId],
          );
        }

        final apiResponse = await submitFormEntryAPI(data);

        if (apiResponse != null &&
            apiResponse.success == true) {

          final apiRecordUniqueId = apiResponse.recordUniqueId!;

          await DatabaseHelper.instance.update(
            DbTables.appFormSavedData,
            {
              'record_unique_id': apiRecordUniqueId,
              'is_synced': 1,
            },
            'entry_id = ? AND form_id = ?',
            [entryId, 290],
          );

          await DatabaseHelper.instance.printTableInfoAndData(
            DbTables.appFormSavedData,
          );
          print("Record synced successfully");
          print("API record_unique_id: $apiRecordUniqueId");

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


  /// Load data from database safely
  Future<void> _loadFormData() async {
    final localText = AppLocalizations.of(context)!;

    try {
      final db = await DatabaseHelper.instance.database;
      final result = await db.query(
        DbTables.appFormSavedData,
        where: "form_id = ?",
        whereArgs: [290],
      );

      if (result.isNotEmpty) {
        final row = result.first;
        dynamic formJson = row['form_json'];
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
        Utils.showToastMessage(localText.invalidDataFormat);
      }
    } catch (e) {
      Utils.showToastMessage("${localText.failedToLoad} $e");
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
            localText.villageInfo,
            style: const TextStyle(color: Colors.white),
          ),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    /// Form Fields
    final fields = [
      {"label": "Take Photo", "key": "capture_photo", "unit": ""},
      // {"label": "Take Photo","key": "capture_photo_base64", "unit": ""},
      {"label": localText.state, "key": "state", "unit": ""},
      {"label": localText.district, "key": "district", "unit": ""},
      {"label": localText.block, "key": "block", "unit": ""},
      {
        "label": localText.plannedVillage,
        "key": "is_this_Planned_village",
        "unit": "",
      },
      {"label":  "Village Name", "key": "village_name", "unit": ""},
      {"label":  "Planned Village Name", "key":  "planned_village_name", "unit": ""},

      {
        "label": localText.currentlyRegisteredAnc,
        "key": "currently_registered_anc_in_village",
        "unit": "",
      },
      {"label": localText.anmName, "key": "name_of_anm", "unit": ""},
      {"label": localText.anmContact, "key": "contact_of_anm", "unit": ""},
      {"label": localText.ashaName, "key": "name_of_asha_worker", "unit": ""},
      {"label": localText.ashaContact, "key": "contact_of_asha_worker", "unit": "",},
      {"label": localText.sarpanchName, "key": "name_of_sarpanch", "unit": ""},
      {"label": localText.sarpanchContact, "key": "contact_of_sarpanch", "unit": "",},
      {"label": localText.mukhiyaName, "key": "name_of_mukhiya", "unit": ""},
      {"label": localText.mukhiyaContact, "key": "contact_of_mukhiya", "unit": "",
      },
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: ArgonColors.primary,
        iconTheme: const IconThemeData(color: Colors.white, size: 30),
        title: Text(
          localText.villageInfo,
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
    final localText = AppLocalizations.of(context)!;

    for (var i = 0; i < fields.length; i++) {
      final field = fields[i];
      final key = field["key"] ?? "";
      final value = formData?[field["key"] ?? ""]?.toString();
      final myFile = File(value!);

      // ✅ If it's a capture_photo key, display the image
      if (key == "capture_photo" && value.isNotEmpty) {
        rows.add(
          Text(
            localText.takePhoto,
            textAlign: TextAlign.left,
            style: TextStyle(color: Colors.grey, fontSize: 12.sp),
          ),
        );
        if (myFile.existsSync()) {
          rows.add(
            Padding(
              padding: EdgeInsets.symmetric(vertical: 8.h),
              child: _buildImageView(myFile), // Your existing image widget
            ),
          );
        } else {
          // If file does not exist, show placeholder text
          rows.add(
            Padding(
              padding: EdgeInsets.symmetric(vertical: 8.h),
              child: Center(
                child: Text(
                  localText.imageNotFound,
                  style: TextStyle(color: Colors.grey, fontSize: 14.sp),
                ),
              ),
            ),
          );
        }
      } else {
        // ✅ Otherwise, handle normal two-column layout
        if (i % 2 == 0) {
          final left = field;
          final right =
          i + 1 < fields.length &&
              fields[i + 1]["key"] != "template_grid" &&
              fields[i + 1]["key"] != "capture_photo"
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
  // Widget _buildDetailTable(List<Map<String, String>> fields) {
  //   final rows = <Widget>[];
  //   final localText = AppLocalizations.of(context)!;
  //
  //   for (var i = 0; i < fields.length; i++) {
  //     final field = fields[i];
  //     final key = field["key"] ?? "";
  //     final value = formData?[key]?.toString();
  //
  //     /// ✅ BASE64 IMAGE HANDLING
  //     if (key == "capture_photo_base64") {
  //       rows.add(
  //         Text(
  //           localText.takePhoto,
  //           style: TextStyle(color: Colors.grey, fontSize: 12.sp),
  //         ),
  //       );
  //
  //       if (value != null && value.trim().isNotEmpty) {
  //         try {
  //           final bytes = base64Decode(value);
  //
  //           rows.add(
  //             Padding(
  //               padding: EdgeInsets.symmetric(vertical: 8.h),
  //               child: ClipRRect(
  //                 borderRadius: BorderRadius.circular(8.r),
  //                 child: Image.memory(
  //                   bytes,
  //                   width: 120.w,
  //                   height: 120.h,
  //                   fit: BoxFit.cover,
  //                 ),
  //               ),
  //             ),
  //           );
  //         } catch (e) {
  //           rows.add(
  //             Padding(
  //               padding: EdgeInsets.symmetric(vertical: 8.h),
  //               child: Text(
  //                 localText.imageNotFound,
  //                 style: TextStyle(color: Colors.grey, fontSize: 14.sp),
  //               ),
  //             ),
  //           );
  //         }
  //       } else {
  //         rows.add(
  //           Padding(
  //             padding: EdgeInsets.symmetric(vertical: 8.h),
  //             child: Text(
  //               localText.imageNotFound,
  //               style: TextStyle(color: Colors.grey, fontSize: 14.sp),
  //             ),
  //           ),
  //         );
  //       }
  //
  //       continue; // 🔴 IMPORTANT: skip normal layout
  //     }
  //
  //     /// ✅ NORMAL TWO COLUMN FIELDS
  //     if (i % 2 == 0) {
  //       final left = field;
  //       final right =
  //       i + 1 < fields.length &&
  //           fields[i + 1]["key"] != "capture_photo_base64"
  //           ? fields[i + 1]
  //           : null;
  //
  //       rows.add(
  //         Padding(
  //           padding: EdgeInsets.symmetric(vertical: 6.h),
  //           child: Row(
  //             crossAxisAlignment: CrossAxisAlignment.start,
  //             children: [
  //               Expanded(
  //                 child: _buildDetailCell(
  //                   left["label"] ?? "",
  //                   formData?[left["key"] ?? ""]?.toString(),
  //                   left["unit"] ?? "",
  //                 ),
  //               ),
  //               SizedBox(width: 12.w),
  //               Expanded(
  //                 child: right != null
  //                     ? _buildDetailCell(
  //                   right["label"] ?? "",
  //                   formData?[right["key"] ?? ""]?.toString(),
  //                   right["unit"] ?? "",
  //                 )
  //                     : const SizedBox(),
  //               ),
  //             ],
  //           ),
  //         ),
  //       );
  //     }
  //   }
  //
  //   return Column(children: rows);
  // }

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
  Widget _buildImageView(File file) {
    final localText = AppLocalizations.of(context)!;

    if (file.path.isEmpty || !file.existsSync()) {
      return Center(
        child: Text(
          "-",
          style: TextStyle(color: Colors.grey, fontSize: 14.sp),
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(8.r),
      child: Image.file(
        file,
        width: 80.w, // ✅ Don't use double.infinity inside Row
        height: 80.h,
        fit: BoxFit.cover,
      ),
    );
  }

  /// Confirmation dialog
  void _showSubmitDialog() {
    final localText = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title:  Text(localText.villageInfo),
        content:  Text(localText.saveVillageData),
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
