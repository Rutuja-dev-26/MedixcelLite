import 'dart:convert';
import 'package:intl/intl.dart';

import 'package:flutter/material.dart';
import 'package:medixcellite/presentation/patient_registration/model/patientDetails.dart';
import '../../Database/Database_helper.dart';
import '../../Database/db_tables/db_tables.dart';
import '../../constants/Theme.dart';
import '../../l10n/app_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class NurseNoteScreen extends StatefulWidget {
  final Patient patient;

  const NurseNoteScreen({Key? key, required this.patient});

  @override
  State<NurseNoteScreen> createState() => _NurseNoteScreenState();
}

class _NurseNoteScreenState extends State<NurseNoteScreen> {
  // Map of form IDs to human-readable names
  static const Map<int, String> formNames = {
    285: "Patient Check-up Form",
    };

  Future<List<Map<String, dynamic>>> getPatientForms(String recordUniqueId) async {
    final db = await DatabaseHelper.instance.database;

    final result = await db.query(
      DbTables.appFormSavedData,
      where: "record_unique_id = ? AND form_id = ?",
      whereArgs: [recordUniqueId,285],
      orderBy: "added_on DESC",
    );

    return result.map((row) {
      final formId = row["form_id"] as int;
      final formJson = jsonDecode(row["form_json"] as String);
      return {
        "form_id": formId,
        "form_name": formNames[formId] ?? "Unknown Form",
        "form_json": formJson,
        "added_on": row["added_on"],
      };
    }).toList();
  }

  String formatDateTime(String? dateTimeString) {
    if (dateTimeString == null || dateTimeString.isEmpty) return "----";
    try {
      final dateTime = DateTime.parse(dateTimeString);
      final formatter = DateFormat('yyyy-MM-dd hh:mm a');
      return formatter.format(dateTime);
    } catch (e) {
      return dateTimeString;
    }
  }

  int _expandedTileIndex = -1;
  void _toggleExpansion(int index) {
    setState(() {
      if (_expandedTileIndex == index) {
        _expandedTileIndex = -1;
      } else {
        _expandedTileIndex = index;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final patient = widget.patient;
    final localText = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: ArgonColors.primary,
        iconTheme: IconThemeData(color: ArgonColors.white, size: 30),
        title: Text(
          localText.nurseNotes,
          style: TextStyle(color: ArgonColors.white),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
           /* Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  localText.nurseNotes,
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 12),*/
            Card(
              elevation: 3,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Name, Gender, DOB
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(localText.patientName),
                              Text(
                                patient.name.isNotEmpty ? patient.name : "---",
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(localText.gender),
                              Text(
                                patient.gender.isNotEmpty ? patient.gender : "---",
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                               Text(localText.dateOfBirth),
                              Text(
                                patient.dob?.isNotEmpty == true ? patient.dob! : "---",
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Aadhaar and ABHA Id
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                               Text(localText.adhar),
                              Text(
                                patient.aadhaar?.isNotEmpty == true ? patient.aadhaar! : "---",
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                               Text(localText.abhaId),
                              Text(
                                patient.abhaId?.isNotEmpty == true ? patient.abhaId! : "---",
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Address
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                         Text(localText.address),
                        Text(
                          patient.address?.isNotEmpty == true ? patient.address! : "---",
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              elevation: 3,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FutureBuilder<List<Map<String, dynamic>>>(
                      future: getPatientForms(patient.recordId),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) {
                          return const Center(child: CircularProgressIndicator());
                        }

                        final forms = snapshot.data!;
                        if (forms.isEmpty) {
                          return Center(child:  Text(localText.formNotFilled));
                        }

                        return Column(
                          children: List.generate(forms.length, (index) {
                            final form = forms[index];




                            return Theme(
                              data: Theme.of(context).copyWith(
                                dividerColor: Colors.transparent, // makes the line invisible
                              ),
                              child: ExpansionTile(
                                tilePadding: EdgeInsets.zero,
                                childrenPadding: EdgeInsets.zero,
                                backgroundColor: Colors.transparent,
                                collapsedBackgroundColor: Colors.transparent,
                                title: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        form["form_name"],
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                      ),
                                    ),
                                    Text(
                                      formatDateTime(form["added_on"]),
                                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                                    ),
                                  ],
                                ),
                                initiallyExpanded: _expandedTileIndex == index,
                                onExpansionChanged: (expanded) => _toggleExpansion(index),
                                children: [
                                  buildFormDetailsCard(form["form_json"]),
                                ],
                              ),
                            );
                          }),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget buildFormDetailsCard(dynamic formData) {
    final localText = AppLocalizations.of(context)!;

    if (formData is Map<String, dynamic>) {
      // ✅ Normal form (Map)
      final entries = formData.entries.toList();

      List<Widget> rows = [];
      for (var i = 0; i < entries.length; i += 2) {
        final left = entries[i];
        final right = i + 1 < entries.length ? entries[i + 1] : null;
        List prescriptionList = [];
        if (left.key == "template_grid") {
          try {
            final gridData = left.value;

            if (gridData is String && gridData.isNotEmpty) {
              prescriptionList = jsonDecode(gridData);
            } else if (gridData is List) {
              prescriptionList = gridData;
            }
          }
          catch(e){

          }
          rows.add(
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: _buildPrescriptionTable(prescriptionList), // Show your table
            ),
          );
        }else if (right != null &&
            right.key == "template_grid") {
          try {
            final gridData = right.value;

            if (gridData is String && gridData.isNotEmpty) {
              prescriptionList = jsonDecode(gridData);
            } else if (gridData is List) {
              prescriptionList = gridData;
            }
          }
          catch(e){

          }
          rows.add(
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: _buildPrescriptionTable(prescriptionList),
            ),
          );
        }
        else {
          rows.add(
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Left Column
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          left.key.replaceAll("_", " "),
                          style: const TextStyle(
                              fontSize: 12, color: Colors.grey),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          left.value
                              ?.toString()
                              .isNotEmpty == true
                              ? left.value.toString()
                              : "---",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Right Column
                  if (right != null)
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            right.key.replaceAll("_", " "),
                            style:
                            const TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            right.value
                                ?.toString()
                                .isNotEmpty == true
                                ? right.value.toString()
                                : "---",
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: Colors.black,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          );
        }
      }

      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: rows,
        ),
      );
    } else if (formData is List) {
      return Column(
        children: formData.map<Widget>((item) {
          if (item is Map<String, dynamic>) {
            return Card(
              elevation: 2,
              margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: item.entries.map((entry) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 2,
                            child: Text(
                              entry.key.replaceAll("_", " "),
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 3,
                            child: Text(
                              entry.value?.toString().isNotEmpty == true
                                  ? entry.value.toString()
                                  : "---",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            );
          } else {
            return const SizedBox.shrink();
          }
        }).toList(),
      );
    } else {
      // Fallback if data type is unexpected
      return  Text(localText.invalidDataFormat);
    }
  }

  Widget _buildPrescriptionTable(List prescriptions) {
    final localText = AppLocalizations.of(context)!;

    return prescriptions.isNotEmpty
        ? Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// Section Title
        Text(
          localText.prescription,
          style: TextStyle(color: Colors.grey, fontSize: 12),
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
                    style: TextStyle(color: Colors.grey, fontSize: 12),

                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 2.w),
                  child: Text(
                    localText.frequency,
                    style: TextStyle(color: Colors.grey, fontSize: 12),

                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 2.w),
                  child: Text(
                    localText.days,
                    style: TextStyle(color: Colors.grey, fontSize: 12),

                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 2.w),
                  child: Text(
                    localText.instruction,
                    style: TextStyle(color: Colors.grey, fontSize: 12),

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
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: Colors.black,
                        ),                        overflow: TextOverflow.visible,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 2.w),
                      child: Text(
                        item['frequency'] ?? "----",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: Colors.black,
                        ),                        overflow: TextOverflow.visible,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 2.w),
                      child: Text(
                        item['number_of_days'] ?? "----",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: Colors.black,
                        ),                        overflow: TextOverflow.visible,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 2.w),
                      child: Text(
                        item['drug_instruction'] ?? "----",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: Colors.black,
                        ),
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
        : Column(
      children: [
        Text(
          localText.prescription,
          style: TextStyle(color: Colors.grey, fontSize: 12),
        ),
        SizedBox(height: 12.h),

        Center(
          child: Text(
            localText.noPrescriptions,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: Colors.black,
            ),                  ),
        ),
      ],
    );
  }

/* Widget buildFormDetailsCard(Map<String, dynamic> formJson) {
    final entries = formJson.entries.toList();

    // Split entries into pairs for 2-column layout
    List<Widget> rows = [];
    for (var i = 0; i < entries.length; i += 2) {
      final left = entries[i];
      final right = i + 1 < entries.length ? entries[i + 1] : null;

      rows.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left Column
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      left.key.replaceAll("_", " "),
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      left.value?.toString().isNotEmpty == true
                          ? left.value.toString()
                          : "---",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
              ),
              // Right Column
              if (right != null)
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        right.key.replaceAll("_", " "),
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        right.value?.toString().isNotEmpty == true
                            ? right.value.toString()
                            : "---",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      );
    }

    // Instead of Card, use just a Column with padding
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: rows,
      ),
    );
  }
*/
}
