import 'dart:convert';
import 'package:intl/intl.dart';

import 'package:flutter/material.dart';
import '../../Database/Database_helper.dart';
import '../../Database/db_tables/db_tables.dart';
import '../../constants/Theme.dart';
import '../../l10n/app_localizations.dart';

import '../patient_registration/model/patientDetails.dart';

class PatientHistoryScreen extends StatefulWidget {
  final Patient patient;

  const PatientHistoryScreen({Key? key, required this.patient});

  @override
  State<PatientHistoryScreen> createState() => _PatientHistoryScreenState();
}

class _PatientHistoryScreenState extends State<PatientHistoryScreen> {
  static const Map<int, String> formNames = {
    284: "Patient Registration Form",
    285: "Patient Check-up Form",
    286: "Doctor Visit Form",
    287: "Pharmacy Form",
    288: "CBAC Form",
    289: "ANC Form",
    290: "Village Info",
  };

  Future<List<Map<String, dynamic>>> getPatientForms(
    String recordUniqueId,
  ) async {
    final db = await DatabaseHelper.instance.database;

    final result = await db.query(
      DbTables.appFormSavedData,
      where: "record_unique_id = ?",
      whereArgs: [recordUniqueId],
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
          localText.history,
          style: TextStyle(color: ArgonColors.white),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  localText.patientHistory,
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 12),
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
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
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
                                patient.gender.isNotEmpty
                                    ? patient.gender
                                    : "---",
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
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
                                patient.dob?.isNotEmpty == true
                                    ? patient.dob!
                                    : "---",
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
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
                                patient.aadhaar?.isNotEmpty == true
                                    ? patient.aadhaar!
                                    : "---",
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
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
                                patient.abhaId?.isNotEmpty == true
                                    ? patient.abhaId!
                                    : "---",
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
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
                          patient.address?.isNotEmpty == true
                              ? patient.address!
                              : "---",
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
                     Text(
                      localText.patientVisit,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    SizedBox(height: 8),
                    FutureBuilder<List<Map<String, dynamic>>>(
                      future: getPatientForms(patient.recordId),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }

                        final forms = snapshot.data!;
                        if (forms.isEmpty) {
                          return  Text(localText.noHistory);
                        }

                        return Column(
                          children: List.generate(forms.length, (index) {
                            final form = forms[index];
                            final String title = form["form_name"];
                            final dynamic rawData = form["form_json"];
                            Map<String, dynamic>? formJson;
                            List<dynamic>? formJsonArray;
                            if (rawData is String) {
                              final decoded = jsonDecode(rawData);
                              if (decoded is Map<String, dynamic>) {
                                formJson = decoded;
                              } else if (decoded is List) {
                                formJsonArray = decoded;
                              }
                            } else if (rawData is Map<String, dynamic>) {
                              formJson = rawData;
                            } else if (rawData is List) {
                              formJsonArray = rawData;
                            }
                            final String addedOn = form["added_on"];
                            return Theme(
                              data: Theme.of(context).copyWith(
                                dividerColor: Colors
                                    .transparent, // makes the line invisible
                              ),
                              child: ExpansionTile(
                                tilePadding: EdgeInsets.zero,
                                childrenPadding: EdgeInsets.zero,
                                backgroundColor: Colors.transparent,
                                collapsedBackgroundColor: Colors.transparent,
                                title: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        form["form_name"],
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      formatDateTime(form["added_on"]),
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                                initiallyExpanded: _expandedTileIndex == index,
                                onExpansionChanged: (expanded) =>
                                    _toggleExpansion(index),
                                children: [
                                  buildFormDetailsCard(form["form_json"]),
                                ],
                              ),
                            );
                          }),
                        );
                      },
                    ),
                    const SizedBox(height: 10),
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
      final entries = formData.entries.toList();
      List<Widget> rows = [];

      for (var i = 0; i < entries.length; i++) {
        var entry = entries[i];
        const fullWidthKeys = {
          "ancVisits",
          "paForms",
          "investigationForms",
          "oral_examination_details_",
        };

        if (fullWidthKeys.contains(entry.key)) {
          rows.add(
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: _buildKeyValueWidget(entry.key, entry.value),
            ),
          );
        } else {
          MapEntry<String, dynamic>? nextEntry;

          if (i + 1 < entries.length &&
              !fullWidthKeys.contains(entries[i + 1].key)) {
            nextEntry = entries[i + 1];
            i++;
          }

          rows.add(
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _buildKeyValueWidget(entry.key, entry.value)),
                  if (nextEntry != null)
                    Expanded(
                      child: _buildKeyValueWidget(
                        nextEntry.key,
                        nextEntry.value,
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
      return _buildArrayTable(formData);
    } else {
      return  Text(localText.invalidDataFormat);
    }
  }

  Widget _buildKeyValueWidget(String key, dynamic value) {
    final localText = AppLocalizations.of(context)!;

    const keysForTitle = {
      "what_is_your_age_",
      "shortness_of_breath_",
      "oral_examination_",
    };
    List<Map<String, dynamic>> valuedecode = [];

    if (key == "oral_examination_details_" && value != null) {
      if (value != null && value.toString().trim().isNotEmpty) {
        final decoded = jsonDecode(value.toString());
        valuedecode = (decoded as List)
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      }
    }

    if (value is List) {
      // Show as nested table with title
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            key == "template_grid" ? "Prescription" : key.replaceAll("_", " "),
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 4),
          _buildArrayTable(value),
        ],
      );
    } else if (valuedecode.isNotEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: Table(
          border: TableBorder(
            top: BorderSide(color: Colors.grey.shade400),
            left: BorderSide(color: Colors.grey.shade400),
            right: BorderSide(color: Colors.grey.shade400),
            bottom: BorderSide(color: Colors.grey.shade400),
            horizontalInside: BorderSide(color: Colors.grey.shade300, width: 1),
            verticalInside: BorderSide(color: Colors.grey.shade300, width: 1),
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
                      localText.disease,
                      style: TextStyle(
                        fontSize: 14,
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
                        fontSize: 14,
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
                        fontSize: 14,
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
                              fontSize: 13,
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
                              fontSize: 13,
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
            ...valuedecode.map((item) {
              final disease = item["disease"] ?? "";
              final location1 = item["location"] ?? "";
              final location2 = item["side"] ?? "";
              final size = item["size"] ?? "";

              return TableRow(
                children: [
                  Padding(
                    padding: EdgeInsets.all(8.0),
                    child: Text(disease, style: TextStyle(fontSize: 14)),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.all(6.0),
                          child: Text(
                            location1,
                            style: TextStyle(fontSize: 13),
                          ),
                        ),
                      ),
                      Container(width: 1, color: Colors.grey.shade300),
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.all(6.0),
                          child: Text(
                            location2,
                            style: TextStyle(fontSize: 13),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: EdgeInsets.all(8.0),
                    child: Text(size, style: TextStyle(fontSize: 14)),
                  ),
                ],
              );
            }).toList(),
          ],
        ),
      );
    } else if (value is Map) {
      // Render map recursively
      return buildFormDetailsCard(value);
    } else {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            key.replaceAll("_", " "),
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
          const SizedBox(height: 2),
          Text(
            value?.toString().isNotEmpty == true ? value.toString() : "---",
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: Colors.black,
            ),
          ),
        ],
      );
    }
  }

  Widget _buildArrayTable(
    List<dynamic> data, {
    double tableWidth = double.infinity,
  }) {
    if (data.isEmpty || data.first is! Map) {
      return const Text("---");
    }

    final List<Map<String, dynamic>> rows = data.cast<Map<String, dynamic>>();
    final headers = List.generate(
      rows.length,
      (index) => (index + 1).toString(),
    );

    final allKeys = <String>{};
    for (final row in rows) {
      allKeys.addAll(row.keys);
    }

    return Container(
      width: tableWidth, // Fixed width or full parent width
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Table(
        border: TableBorder.all(color: Colors.grey.shade300),
        columnWidths: {
          0: const FlexColumnWidth(1.6), // First column wider for field names
          for (int i = 1; i <= rows.length; i++) i: const FlexColumnWidth(1),
        },
        children: [
          // Header row
          TableRow(
            children: [
              const Padding(
                padding: EdgeInsets.all(6),
                child: Text(
                  "",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
              ),
              ...headers.map(
                (h) => Padding(
                  padding: const EdgeInsets.all(6),
                  child: Text(
                    h,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                ),
              ),
            ],
          ),
          // Data rows
          ...allKeys.map((key) {
            return TableRow(
              children: [
                Padding(
                  padding: const EdgeInsets.all(6),
                  child: Text(
                    key.replaceAll("_", " "),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: Colors.black,
                    ),
                  ),
                ),
                ...rows.map((row) {
                  final value = row[key];
                  return Padding(
                    padding: const EdgeInsets.all(6),
                    child: Text(
                      value?.toString().isNotEmpty == true
                          ? value.toString()
                          : "---",
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 13),
                    ),
                  );
                }),
              ],
            );
          }).toList(),
        ],
      ),
    );
  }
}
