import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:medixcellite/presentation/home_screen/home.dart';
import '../../Database/Database_helper.dart';
import '../../Database/db_tables/db_tables.dart' show DbTables;
import '../../constants/Constant.dart';
import '../../constants/Theme.dart';
import '../../constants/utils.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/bottom_buttons.dart';
import '../home_screen/models/StoreAllFormDataResponce.dart';
import 'package:intl/intl.dart';
import 'package:get_storage/get_storage.dart';

import '../login_screen/controller/login_controller.dart';
import '../login_screen/models/login_response.dart';
import '../patient_registration/controller/patient_registration_controller.dart';
import '../patient_registration/model/FormEntryResponce.dart';


class PharmacyFormPreview extends StatefulWidget {
  final String recordId;
  final List prescriptionList;
  const PharmacyFormPreview({
    super.key,
    required this.recordId,
    required this.prescriptionList,
  });

  @override
  State<PharmacyFormPreview> createState() => _PharmacyFormPreviewState();
}

class _PharmacyFormPreviewState extends State<PharmacyFormPreview> {
  List prescriptionList = [];
  final box = GetStorage();
  bool _isLoading = false;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    prescriptionList = widget.prescriptionList;
  }

  void _validateAndSave() async {
    final localText = AppLocalizations.of(context)!;
    if (_isLoading) return;
    final box = GetStorage();
    final int userId = box.read(Constant.userId) ?? 0;
    setState(() {
      _isLoading = true;
    });
    LoginResponse? loginRes;


    try {
      final hasInternet = await Utils.isConnected();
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

      // 🔹 Check existing record (VERY IMPORTANT)
      final existing = await db.query(
        DbTables.appFormSavedData,
        where:
        "form_id = ? AND category_id = ? AND record_unique_id = ? AND isactive = ?",
        whereArgs: [287, 4, widget.recordId, 1],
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
        'form_id': 287,
        'category_id': 4,
        'is_synced': hasInternet ? 1 : 0,
        'form_json': jsonEncode(widget.prescriptionList),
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

        Utils.showToastMessage(
          hasInternet
              ? localText.formOnlineSynced
              : localText.formOfflineSynced,
        );
        final apiResponse = await submitFormEntryAPI(data);
        if (apiResponse != null && apiResponse.success == true) {
          if (apiResponse.recordUniqueId == widget.recordId) {
            print("Mongo ID: ${apiResponse.mongoId}");

            await DatabaseHelper.instance.update(
              DbTables.appFormSavedData,
              {
                'is_synced': 1,
              },
              'record_unique_id = ? AND form_id = ?',
              [widget.recordId, 287],
            );

            print("Record synced successfully");
          } else {
            print("record_unique_id mismatch. Sync not updated");
            print("API ID: ${apiResponse.recordUniqueId}");
            print("LOCAL ID: ${widget.recordId}");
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
  /// Confirmation dialog
  void _showSubmitDialog() {
    final localText = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title:  Text(localText.pharmacyForm),
        content:  Text(
          localText.savePharmacyForm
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
  @override
  Widget build(BuildContext context) {
    final localText = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: ArgonColors.primary,
        iconTheme: const IconThemeData(color: ArgonColors.white, size: 30),
        title: Text(
          localText.pharmacyForm,
          style: const TextStyle(color: ArgonColors.white),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  elevation: 2,
                  child: Padding(
                    padding: EdgeInsets.all(12.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                         localText.formPreview,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Table(
                          columnWidths: const {
                            0: FlexColumnWidth(2),
                            1: FlexColumnWidth(2),
                            2: FlexColumnWidth(2),
                            3: FlexColumnWidth(2),
                          },
                          border: const TableBorder(
                            horizontalInside: BorderSide(
                              color: Colors.grey,
                              width: 0.8,
                            ), // Divider between rows
                            borderRadius: BorderRadius.all(Radius.circular(4)),
                            top: BorderSide.none,
                            bottom: BorderSide.none,
                            left: BorderSide.none,
                            right: BorderSide.none,
                          ),
                          children: [
                            TableRow(
                              children: [
                                Center(
                                  child: Text(
                                    localText.drug,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                                Center(
                                  child: Text(
                                    localText.frequency,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                                Center(
                                  child: Text(
                                    localText.days,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                                Center(
                                  child: Text(
                                    localText.dispensedQuantity,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            ...prescriptionList.map((item) {
                              return TableRow(
                                children: [
                                  Center(
                                    child: Padding(
                                      padding: const EdgeInsets.only(top: 6),
                                      child: Text(item['drug_name'] ?? "----"),
                                    ),
                                  ),
                                  Center(
                                    child: Padding(
                                      padding: const EdgeInsets.only(top: 6),
                                      child: Text(item['frequency'] ?? "----"),
                                    ),
                                  ),
                                  Center(
                                    child: Padding(
                                      padding: const EdgeInsets.only(top: 6),
                                      child: Text(
                                        item['number_of_days'] ?? "----",
                                      ),
                                    ),
                                  ),
                                  Center(
                                    child: Padding(
                                      padding: const EdgeInsets.only(top: 6),
                                      child: Text(
                                        item['_dispensed_quantity'] ?? "----",
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            }).toList(),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: 20),

                /* SizedBox(height: 20.h),
                Align(
                  alignment: Alignment.bottomRight,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Utils.buildButton(
                        text: localText.cancel,
                        prefixIcon: Icons.description,
                        color: ArgonColors.cancelRed,
                        onPressed: () {
                          Navigator.pop(context);
                        },
                      ),
                      const Spacer(),
                      Utils.buildButton(
                        text: localText.confirm,
                        prefixIcon: Icons.save,
                        color: ArgonColors.confirmGreen,
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => HomeScreen(),
                            ),
                          );                      },
                      ),
                    ],
                  ),
                )*/
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Row(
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
      ),

      /* BottomActionButtons(
        leftText: localText.cancel,
        leftIcon: Icons.description,
        leftColor: ArgonColors.cancelRed,
        onLeftPressed: () {
          Navigator.pop(context);
        },
        rightText: localText.confirm,
        rightIcon: Icons.save,
        rightColor: ArgonColors.success,
        onRightPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => HomeScreen()),
          );
        },
      ),*/
    );
  }
}
