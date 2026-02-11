import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../constants/Theme.dart';
import '../../constants/utils.dart';
import '../../l10n/app_localizations.dart';

class AncFormScreen extends StatefulWidget {
  const AncFormScreen({super.key});

  @override
  State<AncFormScreen> createState() => _AncFormScreenState();
}

class _AncFormScreenState extends State<AncFormScreen> {
  final _searchFormKey = GlobalKey<FormState>();
  bool _showSearchContainer = false;
  String _selectedGender = 'Male';
  final TextEditingController _patientNameController = TextEditingController();
  String? selectedGender;
  List<Map<String, String>> patients = [];

  List<Map<String, String>> filteredPatients = [];
  @override
  @override
  Widget build(BuildContext context) {
    final localText = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: ArgonColors.primary,
        iconTheme: const IconThemeData(color: ArgonColors.white, size: 30),
        title: Text(
          localText.ancForm,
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
                        icon: Icon(
                          Icons.refresh,
                          color: Colors.white,
                          size: 20,
                        ),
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
                        color: _showSearchContainer
                            ? Colors.red
                            : ArgonColors.primary,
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
                      border: Border.all(
                        color: const Color(0xFFD3D3D3),
                        width: 0.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFD3D3D3),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Form(
                      key: _searchFormKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Utils.buildLabeledTextField(
                            label: localText.patientName,
                            labelIcon: Icons.person,
                            hintText: localText.enterFullName,
                            controller: _patientNameController,
                            validator: (value) {
                              if ((value == null || value.trim().isEmpty) &&
                                  (selectedGender == null ||
                                      selectedGender!.isEmpty)) {
                                return localText.enterFullName;
                              }
                              return null;
                            },
                          ),
                          Utils.buildLabeledDropdown<String>(
                            label: localText.gender,
                            labelIcon: Icons.transgender_rounded,
                            value: selectedGender,
                            items: [
                              DropdownMenuItem(
                                value: localText.male,
                                child: Text(localText.male),
                              ),
                              DropdownMenuItem(
                                value: localText.female,
                                child: Text(localText.female),
                              ),
                              DropdownMenuItem(
                                value: localText.other,
                                child: Text(localText.other),
                              ),
                            ],
                            onChanged: (value) {
                              setState(() {
                                selectedGender = value;
                              });
                            },
                            validator: (value) {
                              if ((_patientNameController.text
                                      .trim()
                                      .isEmpty) &&
                                  (value == null || value.isEmpty)) {
                                return localText.gender;
                              }
                              return null;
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
                                  icon: Icon(
                                    Icons.refresh,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _patientNameController.clear();
                                      selectedGender = null;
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
                                  icon: Icon(
                                    Icons.search,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                  onPressed: () {
                                    if (_searchFormKey.currentState
                                            ?.validate() ??
                                        false) {
                                      setState(() {
                                        String nameQuery =
                                            _patientNameController.text
                                                .toLowerCase();
                                        String? genderQuery = selectedGender;
                                        filteredPatients = patients.where((
                                          patient,
                                        ) {
                                          bool nameMatch =
                                              nameQuery.isEmpty ||
                                              patient["name"]!
                                                  .toLowerCase()
                                                  .contains(nameQuery);
                                          bool genderMatch =
                                              genderQuery == null ||
                                              patient["gender"] == genderQuery;
                                          return nameMatch && genderMatch;
                                        }).toList();
                                      });
                                    }
                                  },
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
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
                    side: const BorderSide(
                      color: Color(0xFFD3D3D3),
                      width: 0.5,
                    ),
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
                              horizontalInside: BorderSide(
                                color: const Color(0xffececec),
                                width: 1.5.w,
                              ),
                              left: BorderSide(
                                color: const Color(0xffececec),
                                width: 1.5.w,
                              ),
                              right: BorderSide(
                                color: const Color(0xffececec),
                                width: 1.5.w,
                              ),
                              top: BorderSide(
                                color: const Color(0xffececec),
                                width: 1.5.w,
                              ),
                              bottom: BorderSide(
                                color: const Color(0xffececec),
                                width: 1.5.w,
                              ),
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
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                ),
                                children: [
                                  _buildHeaderCell(''),
                                  _buildHeaderCell(localText.patientName),
                                  _buildHeaderCell(localText.gender),
                                  _buildHeaderCell(localText.regDate),
                                  _buildHeaderCell(localText.action),
                                ],
                              ),
                              ...filteredPatients
                                  // CORRECTED FILTER: Parse form_json to get the 'gender' and check if it's 'Female'.
                                  .where((patient) {
                                    try {
                                      // Decode the JSON string from the 'form_json' key
                                      final formData = json.decode(
                                        patient['form_json']!,
                                      );
                                      // Check if the gender matches the localized 'female' text
                                      return formData['gender'] == 'Female';
                                    } catch (e) {
                                      return false;
                                    }
                                  })
                                  .map((patient) {
                                    // Extract necessary values from form_json for display
                                    final formData = json.decode(
                                      patient['form_json']!,
                                    );
                                    final patientName =
                                        "${formData["first_name"]} ${formData["last_name"]}";
                                    final patientGender = formData["gender"];
                                    // Using 'added_on' from top-level map as 'regDate'
                                    final regDate =
                                        patient['added_on']?.split(' ')[0] ??
                                        '';

                                    return TableRow(
                                      children: [
                                        _buildIconCell(
                                          'asset/image/synced.png',
                                        ),
                                        _buildTextCell(patientName),
                                        _buildTextCell(patientGender),
                                        _buildTextCell(regDate),
                                        _buildActionCell(),
                                      ],
                                    );
                                  })
                                  .toList(),
                            ],
                          ),
                  ),
                ),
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

  Widget _buildActionCell() {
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
            // Navigator.push(
            //   context,
            //   MaterialPageRoute(
            //     builder: (context) => PatientCheckupFormScreen(),
            //   ),
            // );
          },
        ),
      ),
    );
  }
}
