import 'package:flutter/material.dart';
import 'package:medixcellite/presentation/patient_registration/patient_registration_details_screen.dart';
import '../../../constants/Theme.dart';
import '../../../constants/utils.dart';
import '../../../l10n/app_localizations.dart';
import '../../../widgets/bottom_buttons.dart';
import '../../../widgets/multi_select_radio_form.dart';
import '../../../widgets/number_textfield.dart';
import 'package:get_storage/get_storage.dart';

import '../patient_checkup_form/patient_checkup_screen.dart';



class PatientRegistrationScreen extends StatefulWidget {
  final String? registrationType;
  final String? salutation;
  final String? fullName;
  final String? dob;
  final String? gender;
  final String? mobileNo;
  final String? address;

  const PatientRegistrationScreen({
    super.key,
    this.registrationType,
    this.salutation,
    this.fullName,
    this.dob,
    this.gender,
    this.mobileNo,
    this.address,
  });

  @override
  State<PatientRegistrationScreen> createState() =>
      _PatientRegistrationScreenState();
}

class _PatientRegistrationScreenState extends State<PatientRegistrationScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final box = GetStorage();
  bool _isLoading = false;
  final dobController = TextEditingController();
  final ageController = TextEditingController();
  final firstNameController = TextEditingController();
  final middleNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final mobileController = TextEditingController();
  final addressController = TextEditingController();
  final TextEditingController heightController = TextEditingController();
  final TextEditingController IdController = TextEditingController();
  final TextEditingController weightController = TextEditingController();
  final TextEditingController bmiController = TextEditingController();
  final TextEditingController abhaIdController = TextEditingController();
  final TextEditingController ncdNumberController = TextEditingController();
  final TextEditingController nikshayNumberController = TextEditingController();
  final TextEditingController blockController = TextEditingController();
  final TextEditingController villageController = TextEditingController();
  final TextEditingController pinController = TextEditingController();
  List<String> selectedMaritalStatus = [];
  List<String> selectedOccupation = [];
  List<String> selectedIdProof = [];
  String? selectedState;
  String? selectedDistrict;
  List<String> selectedRegistrationType = [];
  List<String> selectedSalutation = [];
  List<String> selectedGender = [];
  // 1) Helpers
  int _ageFrom(DateTime dob) {
    final today = DateTime.now();
    var age = today.year - dob.year;
    if (today.month < dob.month ||
        (today.month == dob.month && today.day < dob.day)) {
      age--;
    }
    return age;
  }

  void _calculateBmi() {
    final heightText = heightController.text.trim();
    final weightText = weightController.text.trim();

    if (heightText.isEmpty || weightText.isEmpty) return;

    final heightCm = double.tryParse(heightText);
    final weightKg = double.tryParse(weightText);

    if (heightCm == null || weightKg == null || heightCm == 0) return;

    final heightM = heightCm / 100;
    final bmi = weightKg / (heightM * heightM);

    setState(() {
      bmiController.text = bmi.toStringAsFixed(2);
    });
  }

  DateTime? _parseDob(String s) {
    // Try ISO-8601 (e.g., 2012-08-13)
    final iso = DateTime.tryParse(s);
    if (iso != null) return iso;

    // Try dd/MM/yyyy or dd-MM-yyyy
    final m = RegExp(r'^(\d{1,2})[/-](\d{1,2})[/-](\d{4})$').firstMatch(s);
    if (m != null) {
      final d = int.parse(m.group(1)!);
      final mo = int.parse(m.group(2)!);
      final y = int.parse(m.group(3)!);
      return DateTime(y, mo, d);
    }
    return null;
  }

  void _computeAgeFromDobText() {
    final s = dobController.text.trim();
    if (s.isEmpty) return;
    final dob = _parseDob(s);
    if (dob == null) return;

    final newAge = _ageFrom(dob).toString();
    if (ageController.text != newAge) {
      setState(() {
        ageController.text = newAge;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    dobController.text = widget.dob ?? "";
    mobileController.text = widget.mobileNo ?? "";
    addressController.text = widget.address ?? "";
    heightController.addListener(_calculateBmi);
    weightController.addListener(_calculateBmi);
    _computeAgeFromDobText();
    dobController.addListener(_computeAgeFromDobText);
    if (widget.registrationType != null &&
        widget.registrationType!.isNotEmpty) {
      selectedRegistrationType = [widget.registrationType!];
    }
    if (widget.salutation != null && widget.salutation!.isNotEmpty) {
      selectedSalutation = [widget.salutation!];
    }
    if (widget.gender != null && widget.gender!.isNotEmpty) {
      selectedGender = [widget.gender!];
    }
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
            localText.patientRegistrationForm,
            style: const TextStyle(color: ArgonColors.white),
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  _buildContainer(
                    MultiSelectRadioForm(
                      label: localText.registrationType,
                      labelIcon: Icons.person,
                      options: [localText.newText, localText.followup],
                      initialSelected: selectedRegistrationType,
                      showAsterisk: true,
                      onChanged: (values) {
                        setState(() {
                          selectedRegistrationType = values;
                        });

                        if (values.contains(localText.followup)) {
                          // Schedule navigation after build completes
                          Future.microtask(() {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => PatientCheckupScreen(),
                              ),
                            );
                          });
                        }
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return localText.masterPleaseSelectRegistrationType;
                        }
                        return null;
                      },
                    ),

                  ),
                  _buildContainer(
                    MultiSelectRadioForm(
                      label: localText.salutation,
                      labelIcon: Icons.person,
                      options: [
                        localText.master,
                        localText.mr,
                        localText.miss,
                        localText.mrs,
                      ],
                      initialSelected: selectedSalutation,
                      onChanged: (value) {
                        selectedSalutation = value;
                      },
                      showAsterisk: true,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return localText.masterPleaseSelectSalutation;
                        }
                        return null;
                      },
                    ),
                  ),

                  // Full Name
                  _buildContainer(
                    Utils.buildLabeledTextField(
                      label: localText.firstName,
                      labelIcon: Icons.person,
                      hintText: localText.enterFirstName,
                      controller: firstNameController,
                      showAsterisk: true,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return localText.masterPleaseEnterFirstName;
                        }
                        return null;
                      },
                    ),
                  ),
                  _buildContainer(
                    Utils.buildLabeledTextField(
                      label: localText.middleName,
                      labelIcon: Icons.person,
                      hintText: localText.enterMiddleName,
                      controller: middleNameController,
                      // showAsterisk: true,
                      validator: (value) {
                        /*if (value == null || value.trim().isEmpty) {
                          return localText.masterPleaseEnterMiddleName;
                        }
                        return null;*/
                      },
                    ),
                  ),
                  _buildContainer(
                    Utils.buildLabeledTextField(
                      label: localText.lastName,
                      labelIcon: Icons.person,
                      hintText: localText.enterLastName,
                      controller: lastNameController,
                      showAsterisk: true,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return localText.masterPleaseEnterLastName;
                        }
                        return null;
                      },
                    ),
                  ),
                  // Date of Birth
                  _buildContainer(
                    Utils.buildLabeledDateField(
                      context: context,
                      label: localText.dateOfBirth,
                      labelIcon: Icons.calendar_today,
                      controller: dobController,
                      showAsterisk: true,
                      onDateSelected: (DateTime selectedDate) {
                        final newAge = _ageFrom(selectedDate).toString();
                        if (ageController.text != newAge) {
                          setState(() {
                            ageController.text = newAge;
                          });
                        }
                      },
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return "Please Enter Date Of Birth";
                        }
                        return null;
                      },
                    ),
                  ),
                  _buildContainer(
                    Utils.buildLabeledTextField(
                      label: localText.age,
                      labelIcon: Icons.person,
                      keyboardType: TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      hintText: localText.enterAge,
                      controller: ageController,
                    ),
                  ),
                  _buildContainer(
                    Utils.buildLabeledTextField(
                      label: localText.height,
                      labelIcon: Icons.height,
                      hintText: localText.enterHeight,
                      keyboardType: TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      controller: heightController,
                      showAsterisk: true,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return localText.enterHeight;
                        }
                        return null;
                      },
                    ),
                  ),
                  _buildContainer(
                    Utils.buildLabeledTextField(
                      label: localText.weight,
                      labelIcon: Icons.monitor_weight,
                      hintText: localText.enterWeight,
                      keyboardType: TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      showAsterisk: true,
                      controller: weightController,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return localText.enterWeight;
                        }
                        return null;
                      },
                    ),
                  ),
                  _buildContainer(
                    Utils.buildLabeledTextField(
                      label: localText.bmi,
                      labelIcon: Icons.calculate,
                      hintText: localText.enterBmi,
                      controller: bmiController,
                      showAsterisk: true,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return localText.enterBmi;
                        }
                        return null;
                      },
                    ),
                  ),
                  // Gender
                  _buildContainer(
                    MultiSelectRadioForm(
                      label: localText.gender,
                      labelIcon: Icons.person,
                      showAsterisk: true,
                      options: [
                        localText.male,
                        localText.female,
                        localText.other,
                      ],
                      initialSelected: selectedGender,
                      onChanged: (values) {
                        selectedGender = values;
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return localText.selectGender;
                        }
                        return null;
                      },
                    ),
                  ),
                  // Marital Status
                  _buildContainer(
                    MultiSelectRadioForm(
                      label: localText.maritalStatus,
                      labelIcon: Icons.family_restroom,
                      options: [localText.married, localText.unmarried],
                      initialSelected: selectedMaritalStatus,
                      showAsterisk: true,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return localText.selectMaritalStatus;
                        }
                        return null;
                      },
                      onChanged: (values) {
                        selectedMaritalStatus = values;
                      },
                    ),
                  ),
                  // Occupation
                  _buildContainer(
                    MultiSelectRadioForm(
                      label: localText.occupation,
                      labelIcon: Icons.work,
                      showAsterisk: true,
                      options: [
                        localText.student,
                        localText.homeMaker,
                        localText.farmer,
                        localText.worker,
                        localText.business,
                        localText.salaried,
                      ],
                      initialSelected: selectedOccupation,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return localText.selectOccupation;
                        }
                        return null;
                      },
                      onChanged: (values) {
                        selectedOccupation = values;
                      },
                    ),
                  ),
                  // ABHA ID
                  _buildContainer(
                    Utils.buildLabeledTextField(
                      label: localText.abhaId,
                      labelIcon: Icons.perm_identity,
                      hintText: localText.enterAbhaId,
                      controller: abhaIdController,
                    ),
                  ),
                  // ID Proof
                  _buildContainer(
                    MultiSelectRadioForm(
                      label: localText.idProof,
                      labelIcon: Icons.badge,
                      showAsterisk: true,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return localText.selectIdProof;
                        }
                        return null;
                      },
                      options: [
                        localText.adhar,
                        localText.voterCard,
                        localText.drivingLicence,
                        localText.panCard,
                        localText.passport,
                        localText.rationCard,
                        localText.other,
                      ],
                      initialSelected: selectedIdProof,
                      onChanged: (values) {
                        setState(() {
                          selectedIdProof = values;
                        });
                      },
                    ),
                  ),
                  if (selectedIdProof.isNotEmpty)
                    _buildContainer(
                      Utils.buildLabeledTextField(
                        label:
                            selectedIdProof.first, // show first selected option
                        labelIcon: Icons.perm_identity,
                        hintText: "Enter ${selectedIdProof.first}",
                        controller: IdController,
                      ),
                    ),
                  // NCD Number
                  _buildContainer(
                    Utils.buildLabeledTextField(
                      label: localText.ncdNumber,
                      keyboardType: TextInputType.numberWithOptions(
                        decimal: true,
                      ),

                      labelImage: AssetImage('asset/image/registration.png'),
                      hintText: localText.enterNCDNumber,
                      controller: ncdNumberController,
                    ),
                  ),
                  // Nikshay Number
                  _buildContainer(
                    Utils.buildLabeledTextField(
                      label: localText.nikshayNumber,
                      keyboardType: TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      labelImage: AssetImage('asset/image/registration.png'),
                      hintText: localText.enterNikshayNumber,
                      controller: nikshayNumberController,
                    ),
                  ),
                  // Mobile Number
                  _buildContainer(
                    LabeledNumberField(
                      label: localText.mobileNo,
                      showAsterisk: true,
                      controller: mobileController,
                      maxLength: 10,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return localText.enterMobileNo; // from arb
                        }
                        if (value.length != 10) {
                          return localText.enterValidMobileNo; // from arb
                        }
                        return null;
                      },
                    ),
                  ),
                  // State
                  _buildContainer(
                    Utils.buildLabeledDropdown<String>(
                      label: localText.state,
                      labelIcon: Icons.location_on,
                      value: selectedState,
                      showAsterisk: true,
                      items: const [
                        DropdownMenuItem(
                          value: "Maharashtra",
                          child: Text("Maharashtra"),
                        ),
                        DropdownMenuItem(
                          value: "Gujarat",
                          child: Text("Gujarat"),
                        ),
                        DropdownMenuItem(
                          value: "Karnataka",
                          child: Text("Karnataka"),
                        ),
                        DropdownMenuItem(
                          value: "Tamil Nadu",
                          child: Text("Tamil Nadu"),
                        ),
                        DropdownMenuItem(value: "Delhi", child: Text("Delhi")),
                      ],
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return localText.selectState;
                        }
                        return null;
                      },
                      onChanged: (value) {
                        setState(() {
                          selectedState = value;
                        });
                      },
                    ),
                  ),
                  // District
                  _buildContainer(
                    Utils.buildLabeledDropdown<String>(
                      label: localText.district,
                      labelIcon: Icons.map,
                      value: selectedDistrict,
                      showAsterisk: true,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return localText.selectDistrict;
                        }
                        return null;
                      },
                      items: const [
                        DropdownMenuItem(
                          value: "Mumbai",
                          child: Text("Mumbai"),
                        ),
                        DropdownMenuItem(value: "Pune", child: Text("Pune")),
                        DropdownMenuItem(
                          value: "Nagpur",
                          child: Text("Nagpur"),
                        ),
                        DropdownMenuItem(
                          value: "Nashik",
                          child: Text("Nashik"),
                        ),
                        DropdownMenuItem(
                          value: "Aurangabad",
                          child: Text("Aurangabad"),
                        ),
                      ],
                      onChanged: (value) {
                        setState(() {
                          selectedDistrict = value;
                        });
                      },
                    ),
                  ),
                  // Block
                  _buildContainer(
                    Utils.buildLabeledTextField(
                      label: localText.block,
                      labelIcon: Icons.location_city,
                      hintText: localText.enterBlock,
                      controller: blockController,
                      showAsterisk: true,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return localText.enterBlock;
                        }
                        return null;
                      },
                    ),
                  ),
                  // Village
                  _buildContainer(
                    Utils.buildLabeledTextField(
                      label: localText.village,
                      labelIcon: Icons.home,
                      hintText: localText.enterVillage,
                      controller: villageController,
                      showAsterisk: true,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return localText.enterVillage;
                        }
                        return null;
                      },
                    ),
                  ),
                  // Pin
                  _buildContainer(
                    LabeledNumberField(
                      label: localText.pin,
                      labelIcon: Icons.pin_drop,
                      hintText: localText.enterPin,
                      controller: pinController,
                      showAsterisk: true,
                      maxLength: 6,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return localText.enterPin;
                        } else if (value.length != 6) {
                          return localText.pin_Validation;
                        }
                        return null;
                      },
                    ),
                  ),

                  // Address
                  _buildContainer(
                    Utils.buildLabeledTextField(
                      label: localText.address,
                      labelIcon: Icons.location_on,
                      hintText: localText.enterAddress,
                      controller: addressController,
                      showAsterisk: true,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return localText.masterPleaseEnterAddress;
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        bottomNavigationBar: BottomActionButtons(
          rightText: localText.submit,
          rightIcon: Icons.save,
          rightColor: ArgonColors.primary,
          onRightPressed: () async {
            final localText = AppLocalizations.of(context)!;
            if (!_formKey.currentState!.validate()) {
              Utils.showToastMessage(
                localText.masterPleaseFillAllMandatoryFields,
              );
              return;
            }
            final formJson = {
              "registration_type": selectedRegistrationType.join(', '),
              "salutation": selectedSalutation.join(', '),
              "first_name": firstNameController.text.trim(),
              "middle_name": middleNameController.text.trim(),
              "last_name": lastNameController.text.trim(),
              "date_of_birth": dobController.text.trim(),
              "age": ageController.text.trim(),
              "gender": selectedGender.join(', '),
              "marital_status": selectedMaritalStatus.join(', '),
              "occupation": selectedOccupation.join(', '),
              "height_cm": heightController.text.trim(),
              "weight_kg": weightController.text.trim(),
              "bmi": bmiController.text.trim(),
              "contact_number": mobileController.text.trim(),
              "aabha_id": abhaIdController.text.trim(),
              "id_proof": selectedIdProof.join(', '),
              "id_proof_value": IdController.text.trim(),
              "ncd_number": ncdNumberController.text.trim(),
              "nikshay_number": nikshayNumberController.text.trim(),
              "state": selectedState ?? "",
              "district": selectedDistrict ?? "",
              "block": blockController.text.trim(),
              "village": villageController.text.trim(),
              "pin": pinController.text.trim(),
              "address": addressController.text.trim(),
            };
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => PatientRegistrationDetailsScreen(
                  formJson: formJson,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildContainer(Widget child) {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }
}
