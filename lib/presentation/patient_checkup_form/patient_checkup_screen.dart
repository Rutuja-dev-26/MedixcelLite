import 'package:flutter/material.dart';
import 'package:medixcellite/presentation/patient_checkup_form/patient_checkup_form_screen.dart';
import '../../Database/Database_helper.dart';
import '../../Database/db_tables/db_tables.dart';
import '../../constants/Theme.dart';
import '../../constants/utils.dart';
import '../../l10n/app_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../patient_registration/model/patientDetails.dart';

class PatientCheckupScreen extends StatefulWidget {
  const PatientCheckupScreen({super.key});

  @override
  State<PatientCheckupScreen> createState() => _PatientCheckupScreenState();
}

class _PatientCheckupScreenState extends State<PatientCheckupScreen> {
  String? selectedGender;
  bool _showSearchContainer = false;
  final TextEditingController _patientNameController = TextEditingController();
  List<Patient> patientsTodays = [];
  List<Patient> patientsAll = [];
  List<Patient> filteredPatients = [];
  /*Future<void> _loadPatients(bool toDate) async {
    final db = await DatabaseHelper.instance.database;

    String? where;
    List<Object?>? whereArgs;
    if (toDate) {
      // Today in YYYY-MM-DD format
      final today = DateTime.now();
      final todayStr =
          "${today.year.toString().padLeft(4, '0')}-"
          "${today.month.toString().padLeft(2, '0')}-"
          "${today.day.toString().padLeft(2, '0')}";

      where = 'form_id = ? AND added_on LIKE ?';
      whereArgs = [284, "$todayStr%"];
    } else {
      // Load all data for this form_id
      where = 'form_id = ?';
      whereArgs = [284];
    }

    final rows = await db.query(
      DbTables.appFormSavedData,
      where: where,
      whereArgs: whereArgs,
    );

    final loaded = rows.map((row) => Patient.fromDb(row)).toList();

    setState(() {
      patients = loaded;
      filteredPatients = List.from(loaded);
    });
  }
*/

  @override
  void initState() {
    super.initState();
     // all patients
    loaddata();
  }

  loaddata() async {
    patientsTodays = await Utils.loadPatients(true);   // today only
    patientsAll   = await Utils.loadPatients(false);

    setState(() {
      filteredPatients = patientsTodays;
    });
  }


  @override
  Widget build(BuildContext context) {
    final localText = AppLocalizations.of(context)!;
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: ArgonColors.primary,
          iconTheme: const IconThemeData(color: ArgonColors.white, size: 30),
          title: Text(
            localText.patientCheckupForm,
            style: const TextStyle(color: ArgonColors.white),
          ),
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      localText.todaysVisit(filteredPatients.length),
                      style: const TextStyle(
                        color: ArgonColors.black,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Spacer(),
                    Container(
                      height: 40,
                      width: 40,
                      decoration: BoxDecoration(
                        color: ArgonColors.primary,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        icon: Icon(Icons.refresh, color: Colors.white, size: 20),
                        onPressed: () {
                          // Refresh logic
                        },
                      ),
                    ),
                    SizedBox(width: 8),
                    Container(
                      height: 40,
                      width: 40,
                      decoration: BoxDecoration(
                        color: _showSearchContainer ? Colors.red : ArgonColors.primary,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        icon: Icon(
                          _showSearchContainer ? Icons.close : Icons.search,
                          color: Colors.white,
                          size: 20,
                        ),
                        onPressed: () {
                          setState(() {
                            _showSearchContainer = !_showSearchContainer;
                          });
                        },
                      ),
                    ),
                  ],
                ),
                // Search container
                if (_showSearchContainer) ...[
                  SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10.0),
                      border: Border.all(color: const Color(0xFFD3D3D3), width: 0.5),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFD3D3D3),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Utils.buildLabeledTextField(
                          label: localText.patientName,
                          labelIcon: Icons.person,
                          hintText: localText.enterFullName,
                          controller: _patientNameController,
                          validator: (value) {
                            if (value == null || value.isEmpty)
                              return localText.enterFullName;
                            return null;
                          },
                        ),
                        Utils.buildLabeledDropdown<String>(
                          label: localText.gender,
                          labelIcon: Icons.transgender_rounded,
                          value: selectedGender,
                          items: [
                            DropdownMenuItem(value:  localText.male, child: Text(localText.male)),
                            DropdownMenuItem(value:  localText.female, child: Text( localText.female)),
                            DropdownMenuItem(value: localText.other, child: Text(localText.other)),
                          ],
                          onChanged: (value) {
                            setState(() {
                              selectedGender = value;
                            });
                          },
                        ),
                         SizedBox(height: 12),
                        // Buttons
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Container(
                              height: 40,
                              width: 40,
                              decoration: BoxDecoration(
                                color: ArgonColors.primary,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: IconButton(
                                padding: EdgeInsets.zero,
                                icon: Icon(Icons.refresh, color: Colors.white, size: 20),
                                onPressed: () {
                                  setState(() {
                                    _patientNameController.clear();
                                    selectedGender = null;
                                    filteredPatients = List.from(patientsTodays);
                                  });
                                },
                              ),
                            ),
                            SizedBox(width: 8),
                            Container(
                              height: 40,
                              width: 40,
                              decoration: BoxDecoration(
                                color: ArgonColors.primary,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: IconButton(
                                padding: EdgeInsets.zero,
                                icon: Icon(Icons.search, color: Colors.white, size: 20),
                                onPressed: () {
                                  setState(() {
                                    String nameQuery = _patientNameController.text.toLowerCase();
                                    String genderQuery = selectedGender ?? '';

                                    if (nameQuery.isNotEmpty || genderQuery.isNotEmpty) {
                                      filteredPatients = patientsAll.where((patient) {
                                        // both filters given → must match both
                                        if (nameQuery.isNotEmpty && genderQuery.isNotEmpty) {
                                          return patient.name.toLowerCase().contains(nameQuery) &&
                                              patient.gender == genderQuery;
                                        }

                                        // only name given
                                        if (nameQuery.isNotEmpty) {
                                          return patient.name.toLowerCase().contains(nameQuery);
                                        }

                                        // only gender given
                                        if (genderQuery.isNotEmpty) {
                                          return patient.gender == genderQuery;
                                        }

                                        return false; // fallback
                                      }).toList();
                                    }



                                  });
                                },

                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
                SizedBox(height: 20),
                Card(
                  elevation: 2,
                  clipBehavior: Clip.antiAliasWithSaveLayer,
                  shadowColor: const Color(0xFFD3D3D3),
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    side: const BorderSide(color: Color(0xFFD3D3D3), width: 0.5),
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                  child: SizedBox(
                    child: filteredPatients.isEmpty
                        ? Container(
                      padding: EdgeInsets.all(16),
                      alignment: Alignment.center,
                      child: Text(
                        localText.noDataFound,
                        style: TextStyle(
                          color: ArgonColors.muted,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    )
                        : Table(
                      border: TableBorder(
                        horizontalInside:
                        BorderSide(color: const Color(0xffececec), width: 1.5.w),
                        left: BorderSide(color: const Color(0xffececec), width: 1.5.w),
                        right: BorderSide(color: const Color(0xffececec), width: 1.5.w),
                        top: BorderSide(color: const Color(0xffececec), width: 1.5.w),
                        bottom:
                        BorderSide(color: const Color(0xffececec), width: 1.5.w),
                      ),
                      columnWidths: {
                        0: FixedColumnWidth(40.0.w),
                        1: FixedColumnWidth(100.0.w),
                        2: FixedColumnWidth(50.0.w),
                        3: FixedColumnWidth(90.0.w),
                        4: FixedColumnWidth(70.0.w),
                      },
                      children: [
                        // Header Row
                        TableRow(
                          decoration: const BoxDecoration(color: Colors.white),
                          children: [
                            _buildHeaderCell(''),
                            _buildHeaderCell( localText.patientName),
                            _buildHeaderCell( localText.gender),
                            _buildHeaderCell( localText.regDate),
                            _buildHeaderCell( localText.action),
                          ],
                        ),
                        // Data Rows
                        ...filteredPatients.map((patient) {
                          return TableRow(
                            children: [
                              _buildIconCell('asset/image/synced.png'),
                              _buildTextCell(patient.name.isEmpty ? "" : patient.name),
                              _buildTextCell(patient.gender.isEmpty ? "" : patient.gender),
                              _buildTextCell(patient.regDate.isEmpty ? "" : patient.regDate),
                              _buildActionCell(patient),                            ],
                          );
                        }).toList(),

                      ],
                    ),
                  ),
                )

              ],
            ),
          ),
        ),
      ),
    );
  }
  Widget _buildHeaderCell(String text) {
    return Center(
      child: Container(
        height: 50.h,
        alignment: Alignment.center,
        child: Text(
          text,
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 10.sp,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _buildTextCell(String text) {
    return Center(
      child: Container(
        height: 50.h,
        alignment: Alignment.center,
        child: Text(
          text,
          style: TextStyle(color: Colors.black, fontSize: 11.sp),
        ),
      ),
    );
  }

  Widget _buildIconCell(String assetPath) {
    return Center(
      child: Container(
        height: 50.h,
        alignment: Alignment.center,
        child: Image.asset(
          assetPath,
          height: 20.h,
          width: 20.w,
          color: ArgonColors.primary,
        ),
      ),
    );
  }

  Widget _buildActionCell(Patient patient) {
    return Center(
      child: Container(
        height: 50.h,
        alignment: Alignment.center,
        child: IconButton(
          icon: Image.asset(
            'asset/image/registration.png',
            height: 24.h,
            width: 24.w,
            color: ArgonColors.primary,
          ),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => PatientCheckupFormScreen(
                  patient: patient,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

}
