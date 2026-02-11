import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:medixcellite/presentation/patient_registration/model/patientDetails.dart';
import 'package:medixcellite/presentation/pharmacy_form/pharmacy_form_preview.dart';
import '../../Database/Database_helper.dart';
import '../../Database/db_tables/db_tables.dart';
import '../../constants/Theme.dart';
import '../../constants/utils.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/bottom_buttons.dart';
import '../../widgets/number_textfield.dart';

class PharmacyFormScreen extends StatefulWidget {
  final Patient patient;
  const PharmacyFormScreen({super.key, required this.patient});

  @override
  State<PharmacyFormScreen> createState() => _PharmacyFormScreenState();
}

class _PharmacyFormScreenState extends State<PharmacyFormScreen> {
  final List<TextEditingController> dispensedQuantityControllers = [];
  Map<String, dynamic>? formData;
  List prescriptionList = [];
  late AppLocalizations localText;

  @override
  void initState() {
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    localText = AppLocalizations.of(context)!;   // ← safe here

    _loadFilledFormData();   // now it's safe to call
  }

  Future<void> _loadFormData() async {
    final localText = AppLocalizations.of(context)!;
    try {
      final db = await DatabaseHelper.instance.database;
      final result = await db.query(
        DbTables.appFormSavedData,
        where: "record_unique_id = ? AND form_id = ?",
        whereArgs: [widget.patient.recordId, 286],
      );

      if (result.isNotEmpty) {
        final row = result.first;
        final decoded =
            jsonDecode(row['form_json'] as String) as Map<String, dynamic>;

        setState(() {
          try {
            if (decoded['template_grid'] != null) {
              final gridData = decoded['template_grid'];

              if (gridData is String && gridData.isNotEmpty) {
                prescriptionList = jsonDecode(gridData);
              } else if (gridData is List) {
                prescriptionList = gridData;
              }
            }
          } catch (e) {
            prescriptionList = [];
          }

          dispensedQuantityControllers.clear();
          for (int i = 0; i < prescriptionList.length; i++) {
            dispensedQuantityControllers.add(TextEditingController());
          }
        });
      } else {
        //Utils.showToastMessage("Invalid data format in form_json");
      }
    } catch (e) {
      Utils.showToastMessage("${localText.failedToLoad} $e");
    }
  }

  Future<void> _loadFilledFormData() async {
    final localText = AppLocalizations.of(context)!;

    try {
      final db = await DatabaseHelper.instance.database;
      final result = await db.query(
        DbTables.appFormSavedData,
        where: "record_unique_id = ? AND form_id = ?",
        whereArgs: [widget.patient.recordId, 287],
      );

      if (result.isNotEmpty) {
        final row = result.first;
        final decoded = jsonDecode(row['form_json'] as String);

        setState(() {
          if (decoded is List) {
            prescriptionList = decoded;
          } else {
            prescriptionList = [];
          }

          dispensedQuantityControllers.clear();
          for (int i = 0; i < prescriptionList.length; i++) {
            dispensedQuantityControllers.add(TextEditingController());
            dispensedQuantityControllers[i].text=prescriptionList[i]['_dispensed_quantity'];

          }
        });
      } else {
        //Utils.showToastMessage("Invalid data format in form_json");
      }

    } catch (e) {
      Utils.showToastMessage("${localText.failedToLoad} $e");
    }
    finally{
      if(prescriptionList.isEmpty){
        _loadFormData();
      }
    }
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
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  localText.patientName,
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    color: Colors.grey,
                                  ),
                                ),
                                Text(
                                  widget.patient.name ?? '',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14.sp,
                                  ),
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  localText.regId,
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    color: Colors.grey,
                                  ),
                                ),
                                Text(
                                  widget.patient.recordId ?? '',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14.sp,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        SizedBox(height: 8.h),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  localText.gender,
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    color: Colors.grey,
                                  ),
                                ),
                                Text(
                                  widget.patient.gender ?? "",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14.sp,
                                  ),
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  localText.dateOfBirth,
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    color: Colors.grey,
                                  ),
                                ),
                                Text(
                                  widget.patient.dob ?? '',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14.sp,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 20),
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
                        /* Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  localText.drugName,
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    color: Colors.grey,
                                  ),
                                ),
                                Text(
                                  "paracetamol",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14.sp,
                                  ),
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  localText.frequency,
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    color: Colors.grey,
                                  ),
                                ),
                                Text(
                                  "1-0-1",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14.sp,
                                  ),
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "NO. of days",
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    color: Colors.grey,
                                  ),
                                ),
                                Text(
                                  "25",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14.sp,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        SizedBox(height: 8.h),
                        LabeledNumberField(
                          label: localText.dispensedQuantity,
                          labelImage: AssetImage('asset/image/dispense.png'),
                          hintText: localText.dispensedQuantity,
                          controller: dispensedQuantityController,
                        ),
                   */
                        if (prescriptionList.isEmpty)
                          Center(
                            child: Text(
                              'Doctor yet to prescribe',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14.sp,
                              ),
                            ),
                          ),
                        if (prescriptionList.isNotEmpty)
                          /*ListView.builder(
                            shrinkWrap: true,
                            physics:
                                NeverScrollableScrollPhysics(), // so it doesn't conflict with parent scroll
                            itemCount: prescriptionList.length,
                            itemBuilder: (context, index) {
                              final item = prescriptionList[index];
                              final dispensedQuantityController =
                                  TextEditingController();

                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            localText.drugName,
                                            style: TextStyle(
                                              fontSize: 12.sp,
                                              color: Colors.grey,
                                            ),
                                          ),
                                          Text(
                                            item['drug_name'] ?? '',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14.sp,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            localText.frequency,
                                            style: TextStyle(
                                              fontSize: 12.sp,
                                              color: Colors.grey,
                                            ),
                                          ),
                                          Text(
                                            item['frequency'] ?? '',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14.sp,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            "No. of Days",
                                            style: TextStyle(
                                              fontSize: 12.sp,
                                              color: Colors.grey,
                                            ),
                                          ),
                                          Text(
                                            item['number_of_days']
                                                    ?.toString() ??
                                                '',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14.sp,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 8.h),
                                  LabeledNumberField(
                                    label: localText.dispensedQuantity,
                                    labelImage: const AssetImage(
                                      'asset/image/dispense.png',
                                    ),
                                    hintText: localText.dispensedQuantity,
                                    controller: dispensedQuantityController,
                                  ),
                                  Divider(
                                    thickness: 1,
                                    color: Colors.grey.shade300,
                                  ),
                                ],
                              );
                            },
                          )*/
                          ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: prescriptionList.length,
                            itemBuilder: (context, index) {
                              final item = prescriptionList[index];

                              final controller =
                                  dispensedQuantityControllers[index];

                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            localText.drugName,
                                            style: TextStyle(
                                              fontSize: 12.sp,
                                              color: Colors.grey,
                                            ),
                                          ),
                                          Text(
                                            item['drug_name'] ?? '',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14.sp,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            localText.frequency,
                                            style: TextStyle(
                                              fontSize: 12.sp,
                                              color: Colors.grey,
                                            ),
                                          ),
                                          Text(
                                            item['frequency'] ?? '',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14.sp,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            localText.numberOfDays,
                                            style: TextStyle(
                                              fontSize: 12.sp,
                                              color: Colors.grey,
                                            ),
                                          ),
                                          Text(
                                            item['number_of_days']
                                                    ?.toString() ??
                                                '',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14.sp,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 8.h),

                                  // Input for Dispensed Quantity
                                  LabeledNumberField(
                                    label: localText.dispensedQuantity,
                                    labelImage: const AssetImage(
                                      'asset/image/dispense.png',
                                    ),
                                    hintText: localText.dispensedQuantity,
                                    controller: controller,
                                  ),

                                  Divider(
                                    thickness: 1,
                                    color: Colors.grey.shade300,
                                  ),
                                ],
                              );
                            },
                          ),
                      ],
                    ),
                  ),
                ),
                /*SizedBox(height: 20.h),
                Align(
                  alignment: Alignment.bottomRight,
                  child: Utils.buildButton(
                    text: localText.submit,
                    prefixIcon: Icons.save,
                    color: ArgonColors.green,
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => PharmacyFormPreview(),
                        ),
                      );
                    },
                  ),
                ),*/
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: BottomActionButtons(
        rightText: localText.submit,
        rightIcon: Icons.save,
        rightColor: ArgonColors.confirmGreen,
        onRightPressed: () {
          for (int i = 0; i < prescriptionList.length; i++) {
            final enteredValue = dispensedQuantityControllers[i].text.trim();
            prescriptionList[i]['_dispensed_quantity'] = enteredValue.isNotEmpty
                ? enteredValue
                : "";
          }

          _validateAndSave();
        },
      ),
    );
  }

  void _validateAndSave() async {
    final localText = AppLocalizations.of(context)!;
    bool hasEmptyFields  = prescriptionList.any((item) {
      final qty = item['_dispensed_quantity']?.toString().trim() ?? '';
      return qty.isEmpty;
    });
    if (!hasEmptyFields ) {
      try {
        final hasInternet = await Utils.isConnected();

        final recordUniqueId = widget.patient.recordId;

        /*final data = {
          'form_id': 287,
          'category_id': 4,
          'is_synced': hasInternet ? 1 : 0,
          'form_json': jsonEncode(prescriptionList),
          'added_by': 1,
          'added_on': DateTime.now().toIso8601String(),
          'status': 1,
          'remote_form_id': null,
          'case_struct_id': null,
          'case_id': null,
          'case_temp_id': null,
          'app_version': '1.0.0',
          'form_version': '1.0',
          'device_id': 'device-123',
          'mmu_unit_id': 'unit-1',
          'record_unique_id': recordUniqueId,
          'record_case_unique_id': '',
          'remote_record': 0,
          'isactive': 1,
          'created_by': 'system',
          'created_dt': DateTime.now().toIso8601String(),
        };
        // 🔍 Check if a record already exists for same patient + form_id 285

        final db = await DatabaseHelper.instance.database;
        final existing = await db.query(
          DbTables.appFormSavedData,
          where: "record_unique_id = ? AND form_id = ?",
          whereArgs: [recordUniqueId, 287],
        );

        if (existing.isNotEmpty) {
          // ✅ Update
          await DatabaseHelper.instance.update(
            DbTables.appFormSavedData,
            data,
            'record_unique_id = ? AND form_id = ?',
            [recordUniqueId, 287],
          );

          Utils.showToastMessage(
            hasInternet
                ? "Doctor visit form updated & synced!"
                : "Offline: doctor visit form updated locally!",
          );
        } else {
          // ➕ Insert
          await DatabaseHelper.instance.insert(DbTables.appFormSavedData, data);
          Utils.showToastMessage(
            hasInternet
                ? "Doctor visit form synced & saved!"
                : "Offline: doctor visit form saved locally!",
          );
        }

        *//*await DatabaseHelper.instance.insert(DbTables.appFormSavedData, data);
*//*
        Utils.showToastMessage(
          hasInternet
              ? "Doctor visit form synced & saved!"
              : "Offline: doctor visit form saved locally!",
        );
        await DatabaseHelper.instance.printTableInfoAndData(
          DbTables.appFormSavedData,
        );

        // Navigate to CheckupDetailsScreen with form data
*/
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PharmacyFormPreview(
              recordId: widget.patient.recordId,
              prescriptionList: prescriptionList,
            ),
          ),
        );


      } catch (e) {
        Utils.showToastMessage("${localText.saveFailed} $e");
      }
    } else {
      Utils.showToastMessage(localText.masterPleaseFillAllMandatoryFields);
    }
  }
}
