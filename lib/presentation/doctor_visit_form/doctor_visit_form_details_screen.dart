import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import '../../Database/Database_helper.dart';
import '../../Database/db_tables/db_tables.dart';
import '../../constants/Theme.dart';
import '../../constants/utils.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/bottom_buttons.dart';
import '../../widgets/medicine_prescription_widget.dart';
import '../../widgets/multi_select_radio_form.dart';
import '../home_screen/home.dart';
import '../patient_registration/model/patientDetails.dart';
import 'doctor_visit_preview_screen.dart';
import 'model/medicine_prescription_widget.dart'
    hide MedicinePrescriptionWidget;
import 'nurse_notes_screen.dart';

class DoctorVisitFormDetailsScreen extends StatefulWidget {
  final Patient patient;

  const DoctorVisitFormDetailsScreen({super.key, required this.patient});

  @override
  State<DoctorVisitFormDetailsScreen> createState() =>
      _DoctorVisitFormDetailsScreenState();
}

class _DoctorVisitFormDetailsScreenState
    extends State<DoctorVisitFormDetailsScreen> {
  final TextEditingController notesController = TextEditingController();
  final TextEditingController diagnosisController = TextEditingController();
  final TextEditingController adviceTestsController = TextEditingController();
  final TextEditingController pastHistoryController = TextEditingController();
  final TextEditingController additionalNotesController =
      TextEditingController();
  final TextEditingController provisionalDiagnosisController =
      TextEditingController();
  final TextEditingController investigationController = TextEditingController();
  final TextEditingController treatmentController = TextEditingController();
  final TextEditingController mmuDoctorNameController = TextEditingController();
  final TextEditingController placeController = TextEditingController();
  final TextEditingController dateController = TextEditingController();
  List<String>? dentalValue;
  List<String>? counsellingValue;
  List<String>? contraceptiveValue;
  List<String>? actualIllnessValue;
  List<String>? referToHigherCenterValue;
  List<String>? patientTypeValue;
  List<String>? referralCenterValue;
  List<String>? referredFor;
  List<String>? counsellingOralCancer;
  List<String>? counsellingBreastCancer;
  List<String>? counsellingCervicalCancer;

  bool isReferToHigher = false;
  final GlobalKey<MedicinePrescriptionWidgetState> _prescriptionKey =
      GlobalKey();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    patientTypeValue = [];
    referToHigherCenterValue = [];
    actualIllnessValue = [];
    contraceptiveValue = [];
    counsellingValue = [];
    dentalValue = [];
    counsellingOralCancer =[];
    counsellingBreastCancer =[];
    counsellingCervicalCancer= [];
    placeController.dispose();
    mmuDoctorNameController.dispose();
    treatmentController.dispose();
    investigationController.dispose();
    provisionalDiagnosisController.dispose();
    additionalNotesController.dispose();
    pastHistoryController.dispose();
    adviceTestsController.dispose();
    notesController.dispose();
    diagnosisController.dispose();
    dateController.dispose();

    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    dateController.text = DateFormat('yyyy-MM-dd').format(DateTime.now());
    _loadFormData();
  }

  Future<void> _loadFormData() async {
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
          notesController.text = decoded["notes"] ?? "";
          diagnosisController.text = decoded["diagnosis"] ?? "";
          adviceTestsController.text = decoded["advice_tests"] ?? "";
          try {
            final templateGrid = decoded["template_grid"];

            // Prepare the final list
            List<Map<String, dynamic>> prescriptionList = [];

            if (templateGrid is String) {
              // Decode only if it's a string
              prescriptionList = List<Map<String, dynamic>>.from(
                jsonDecode(templateGrid),
              );
            } else if (templateGrid is List) {
              // Already a list, no need to decode
              prescriptionList = List<Map<String, dynamic>>.from(templateGrid);
            }

            _prescriptionKey.currentState?.setPrescriptionList(
              prescriptionList,
            );
          } catch (e, stackTrace) {
            print("Error setting prescription list: $e");
            print(stackTrace);
          }

          pastHistoryController.text = decoded["past_history"] ?? "";
          counsellingOralCancer = (decoded["counselling_oral_cancer"] as String?)?.split(", ") ?? [];
          counsellingBreastCancer = (decoded["counselling_breast_cancer"] as String?)?.split(", ") ?? [];
          counsellingCervicalCancer= (decoded["counselling_cervical_cancer"] as String?)?.split(", ") ??  [];

          dentalValue = (decoded["dental"] as String?)?.split(", ") ?? [];

          counsellingValue =
              (decoded["counselling_done_on_family_planning"] as String?)
                  ?.split(", ") ??
              [];
          contraceptiveValue =
              (decoded["contraceptive_distribution"] as String?)?.split(", ") ??
              [];
          additionalNotesController.text = decoded["additional_notes"] ?? "";
          actualIllnessValue =
              (decoded["acute_illness"] as String?)?.split(", ") ?? [];
          provisionalDiagnosisController.text =
              decoded["provisional_diagnosis"] ?? "";
          investigationController.text =
              decoded["investigation_required"] ?? "";
          treatmentController.text = decoded["treatment"] ?? "";
          referToHigherCenterValue =
              (decoded["referral_to_higher_center"] as String?)?.split(", ") ??
              [];
          try {
            if (referToHigherCenterValue!.contains("Yes")) {
              isReferToHigher = true;
            } else {
              isReferToHigher = false;
            }

            referralCenterValue =
                (decoded["referral_center_list"] as String?)?.split(", ") ?? [];
          } catch (e) {}
          try {
            referredFor =
                (decoded["referred_for"] as String?)?.split(", ") ?? [];
          } catch (e) {}
          mmuDoctorNameController.text = decoded["mmu_doctor_name"] ?? "";
          placeController.text = decoded["place"] ?? "";
          dateController.text = decoded["date"] ?? "";
          patientTypeValue =
              (decoded["patient_type"] as String?)?.split(", ") ?? [];
        });
      } else {
        //Utils.showToastMessage("No data found for record ID: ${widget.patient.recordId}");
      }
    } catch (e) {
      // Utils.showToastMessage("Error loading data: $e");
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
            localText.doctorVisitForm,
            style: const TextStyle(color: ArgonColors.white),
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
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
                                    widget.patient.name.isNotEmpty
                                        ? widget.patient.name
                                        : "----",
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
                                    widget.patient.recordId.isNotEmpty
                                        ? widget.patient.recordId
                                        : "----",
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
                                    widget.patient.gender.isNotEmpty
                                        ? widget.patient.gender
                                        : "----",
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
                                    widget.patient.dob != null &&
                                            widget.patient.dob!.isNotEmpty
                                        ? widget.patient.dob!
                                        : "----",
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

                  SizedBox(height: 12.h),
                  _buildContainer(
                    Utils.buildLabeledTextField(
                      label: localText.notes,
                      labelImage: AssetImage('asset/image/registration.png'),
                      hintText: localText.enterNotes,
                      maxLines: 5,
                      showAsterisk: true,
                      controller: notesController,
                      validator: (value) {
                        if (value == null || value.isEmpty)
                          return localText.enterNotes;
                        return null;
                      },
                    ),
                  ),
                  _buildContainer(
                    Utils.buildLabeledTextField(
                      label: localText.diagnosis,
                      labelImage: AssetImage('asset/image/registration.png'),
                      hintText: localText.enterDiagnosis,
                      controller: diagnosisController,
                      showAsterisk: true,
                      validator: (value) {
                        if (value == null || value.isEmpty)
                          return localText.enterDiagnosis;
                        return null;
                      },
                    ),
                  ),
                  _buildContainer(
                    Utils.buildLabeledTextField(
                      label: localText.adviceTests,
                      labelImage: AssetImage('asset/image/registration.png'),
                      hintText: localText.enterAdviceTests,
                      controller: adviceTestsController,
                      showAsterisk: true,
                      validator: (value) {
                        if (value == null || value.isEmpty)
                          return localText.enterAdviceTests;
                        return null;
                      },
                    ),
                  ),
                  _buildContainer(
                    MedicinePrescriptionWidget(key: _prescriptionKey),
                  ),
                  _buildContainer(
                    Utils.buildLabeledTextField(
                      label: localText.pastHistory,
                      labelImage: AssetImage('asset/image/registration.png'),
                      hintText: localText.enterPastHistory,
                      maxLines: 5,
                      showAsterisk: true,
                      controller: pastHistoryController,
                      validator: (value) {
                        if (value == null || value.isEmpty)
                          return localText.enterPastHistory;
                        return null;
                      },
                    ),
                  ),
                  Text(
                    "Screening Form:",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  _buildContainer(
                    MultiSelectRadioForm(
                      label: "Counselling done for Oral cancer screening",
                      initialSelected: counsellingOralCancer,
                      labelImage: AssetImage('asset/image/registration.png'),
                      showAsterisk: false ,
                      options: [localText.yes, localText.no],
                      // validator: (value) {
                      //   if ((value == null || value.isEmpty) &&
                      //       (counsellingOralCancer == null || counsellingOralCancer!.isEmpty))
                      //     return "Please select option for Counselling done for Oral cancer screening ";
                      //   return null;
                      // },
                      onChanged: (value) {
                        setState(() {
                          counsellingOralCancer = value;
                        });
                      },
                    ),
                  ),
                  _buildContainer(
                    MultiSelectRadioForm(
                      label: "Counselling done for Breast cancer screening",
                      initialSelected: counsellingBreastCancer,
                      labelImage: AssetImage('asset/image/registration.png'),
                      showAsterisk: true,
                      options: [localText.yes, localText.no],
                      validator: (value) {
                        if ((value == null || value.isEmpty) &&
                            (counsellingBreastCancer == null || counsellingBreastCancer!.isEmpty))
                              return "Please select option for Counselling done for Breast cancer screening ";
                        return null;
                      },
                      onChanged: (value) {
                        setState(() {
                          counsellingBreastCancer = value;
                        });
                      },
                    ),
                  ),
                  _buildContainer(
                    MultiSelectRadioForm(
                      label: "Counselling done for Cervical cancer screening",
                      initialSelected: counsellingCervicalCancer,
                      labelImage: AssetImage('asset/image/registration.png'),
                      showAsterisk: true,
                      options: [localText.yes, localText.no],
                      validator: (value) {
                        if ((value == null || value.isEmpty) &&
                            (counsellingCervicalCancer == null || counsellingCervicalCancer!.isEmpty))
                          return "Please select option for Counselling done for Cervical cancer screening ";
                        return null;
                      },
                      onChanged: (value) {
                        setState(() {
                          counsellingCervicalCancer = value;
                        });
                      },
                    ),
                  ),
                  _buildContainer(
                    MultiSelectRadioForm(
                      label: localText.dental,
                      initialSelected: dentalValue,

                      labelImage: AssetImage('asset/image/vision.png'),
                      showAsterisk: true,
                      options: [localText.normal, localText.abnormal],
                      validator: (value) {
                        if ((value == null || value.isEmpty) &&
                            (dentalValue == null || dentalValue!.isEmpty))
                          return localText.enterDental;
                        return null;
                      },
                      onChanged: (value) {
                        setState(() {
                          dentalValue = value;
                        });
                      },
                    ),
                  ),
                  _buildContainer(
                    MultiSelectRadioForm(
                      label: localText.counsellingFamilyPlanning,
                      labelImage: AssetImage('asset/image/vision.png'),
                      initialSelected: counsellingValue,
                      options: [localText.yes, localText.no],
                      showAsterisk: true,
                      validator: (value) {
                        if ((value == null || value.isEmpty) &&
                            (counsellingValue == null ||
                                counsellingValue!.isEmpty))
                          return localText.enterCounsellingFamilyPlanning;
                        return null;
                      },
                      onChanged: (value) {
                        setState(() {
                          counsellingValue = value;
                        });
                      },
                    ),
                  ),
                  _buildContainer(
                    MultiSelectRadioForm(
                      label: localText.contraceptiveDistribution,
                      labelImage: AssetImage('asset/image/vision.png'),
                      options: [localText.yes, localText.no],
                      showAsterisk: true,
                      initialSelected: contraceptiveValue,
                      validator: (value) {
                        if ((value == null || value.isEmpty) &&
                            (contraceptiveValue == null ||
                                contraceptiveValue!.isEmpty))
                          return localText.enterContraceptiveDistribution;
                        return null;
                      },
                      onChanged: (value) {
                        setState(() {
                          contraceptiveValue = value;
                        });
                      },
                    ),
                  ),
                  _buildContainer(
                    Utils.buildLabeledTextField(
                      label: localText.additionalNotes,
                      labelImage: AssetImage('asset/image/registration.png'),
                      hintText: localText.enterAdditionalNotes,
                      maxLines: 5,
                      showAsterisk: true,
                      controller: additionalNotesController,
                      validator: (value) {
                        if (value == null || value.isEmpty)
                          return localText.enterAdditionalNotes;
                        return null;
                      },
                    ),
                  ),
                  _buildContainer(
                    MultiSelectRadioForm(
                      label: localText.acuteIllness,
                      showAsterisk: true,
                      labelImage: AssetImage('asset/image/vision.png'),
                      options: [localText.yes, localText.no],
                      initialSelected: actualIllnessValue,
                      validator: (value) {
                        if ((value == null || value.isEmpty) &&
                            (actualIllnessValue == null ||
                                actualIllnessValue!.isEmpty))
                          return localText.enterAcuteIllness;
                        return null;
                      },
                      onChanged: (value) {
                        setState(() {
                          actualIllnessValue = value;
                        });
                      },
                    ),
                  ),
                  _buildContainer(
                    Utils.buildLabeledTextField(
                      label: localText.provisionalDiagnosis,
                      labelImage: AssetImage('asset/image/registration.png'),
                      hintText: localText.enterProvisionalDiagnosis,
                      showAsterisk: true,
                      controller: provisionalDiagnosisController,
                      validator: (value) {
                        if (value == null || value.isEmpty)
                          return localText.enterProvisionalDiagnosis;
                        return null;
                      },
                    ),
                  ),
                  _buildContainer(
                    Utils.buildLabeledTextField(
                      label: localText.investigationRequired,
                      labelImage: AssetImage('asset/image/registration.png'),
                      showAsterisk: true,
                      hintText: localText.enterInvestigationRequired,
                      controller: investigationController,
                      validator: (value) {
                        if (value == null || value.isEmpty)
                          return localText.enterInvestigationRequired;
                        return null;
                      },
                    ),
                  ),
                  _buildContainer(
                    Utils.buildLabeledTextField(
                      label: localText.treatment,
                      labelImage: AssetImage('asset/image/registration.png'),
                      showAsterisk: true,
                      hintText: localText.enterTreatment,
                      controller: treatmentController,
                      validator: (value) {
                        if (value == null || value.isEmpty)
                          return localText.enterTreatment;
                        return null;
                      },
                    ),
                  ),
                  _buildContainer(
                    MultiSelectRadioForm(
                      label: localText.referToHigherCenter,
                      labelImage: AssetImage('asset/image/vision.png'),
                      showAsterisk: true,
                      options: [localText.yes, localText.no],
                      initialSelected: referToHigherCenterValue,
                      validator: (value) {
                        if ((value == null || value.isEmpty) &&
                            (referToHigherCenterValue == null ||
                                referToHigherCenterValue!.isEmpty))
                          return localText.enterReferToHigherCenter;
                        return null;
                      },
                      onChanged: (value) {
                        setState(() {
                          if (value.contains("Yes")) {
                            isReferToHigher = true;
                          } else {
                            isReferToHigher = false;
                          }
                          referToHigherCenterValue = value;
                        });
                      },
                    ),
                  ),
                  if (isReferToHigher)
                    _buildContainer(
                      MultiSelectRadioForm(
                        label: localText.referralCenter,
                        labelImage: AssetImage('asset/image/vision.png'),
                        showAsterisk: true,
                        options: [
                          'PHC',
                          'CHC',
                          'DH',
                          'Trust Hospital',
                          'Cancer Facility',
                          'Other',
                        ],
                        initialSelected: referralCenterValue,
                        validator: (value) {
                          if ((value == null || value.isEmpty) &&
                              (referralCenterValue == null ||
                                  referralCenterValue!.isEmpty))
                            return localText.enterReferralCenter;
                          return null;
                        },
                        onChanged: (value) {
                          setState(() {
                            referralCenterValue = value;
                          });
                        },
                      ),
                    ),
                  if (isReferToHigher)
                    Utils.buildLabeledTextField(
                      label: localText.referredFor,
                      showAsterisk: true,
                      controller: TextEditingController(
                        text: referredFor?.join(", "),
                      ),
                      readOnly: true,
                      onTap: () {
                        _showCheckboxDialog(
                          context: context,
                          title: localText.referredFor,
                          options: [
                            "ANC",
                            "Adolescent (HB)",
                            "TB",
                            "Covid-19",
                            "Malaria",
                            "Typhoid",
                            "Cervical Cancer",
                            "Breast Cancer",
                            "Oral Cancer",
                            "Hypertension",
                            "Diabetes",
                            "Asthma/COPD",
                            "Dental check-ups",
                            "Eye Check up",
                            "Acute illness",
                          ],
                          selectedValues: referredFor ?? [],
                          onSelected: (selectedList) {
                            setState(() {
                              referredFor = selectedList;
                            });
                          },
                        );
                      },
                      validator: (val) => val == null || val.isEmpty
                          ? localText.selectReferredFor
                          : null,
                    ),

                  Text(
                    localText.confirmationForm,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  SizedBox(height: 10),
                  _buildContainer(
                    Utils.buildLabeledTextField(
                      label: localText.mmuDoctorsName,
                      labelImage: AssetImage('asset/image/registration.png'),
                      hintText: localText.enterMmuDoctorsName,
                      controller: mmuDoctorNameController,
                      showAsterisk: true,
                      validator: (value) {
                        if (value == null || value.isEmpty)
                          return localText.enterMmuDoctorsName;
                        return null;
                      },
                    ),
                  ),
                  _buildContainer(
                    Utils.buildLabeledTextField(
                      label: localText.place,
                      labelImage: AssetImage('asset/image/registration.png'),
                      hintText: localText.enterPlace,
                      showAsterisk: true,
                      controller: placeController,
                      validator: (value) {
                        if (value == null || value.isEmpty)
                          return localText.enterPlace;
                        return null;
                      },
                    ),
                  ),
                  _buildContainer(
                    Utils.buildLabeledDateField(
                      context: context,
                      label: localText.endDate,
                      labelIcon: Icons.calendar_today,
                      controller: dateController,
                      isEditable: false,
                    ),
                  ),
                  _buildContainer(
                    MultiSelectRadioForm(
                      label: localText.patientType,
                      showAsterisk: true,
                      initialSelected: patientTypeValue,
                      labelImage: AssetImage('asset/image/vision.png'),
                      options: ['NCD', 'Primary', 'RMNCH+A'],
                      validator: (value) {
                        if ((value == null || value.isEmpty) &&
                            (patientTypeValue == null ||
                                patientTypeValue!.isEmpty))
                          return localText.enterPatientType;
                        return null;
                      },
                      onChanged: (value) {
                        setState(() {
                          patientTypeValue = value;
                        });
                      },
                    ),
                  ),
                  SizedBox(height: 20.h),
                ],
              ),
            ),
          ),
        ),
        bottomNavigationBar: BottomActionButtons(
          leftText: localText.nurseNotes,
          leftIcon: Icons.note,
          leftColor: ArgonColors.green,
          onLeftPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => NurseNotesScreen(patient: widget.patient),
              ),
            );
          },
          rightText: localText.submit,
          rightIcon: Icons.save,
          rightColor: ArgonColors.primary,
          onRightPressed: _validateAndSave,
        ),
      ),
    );
  }
  /* void _validateAndSave() {
    final localText = AppLocalizations.of(context)!;
    if (_formKey.currentState!.validate()) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) =>  HomeScreen()),
      );
    } else {
      Utils.showToastMessage(localText.masterPleaseFillAllMandatoryFields);

    }
  }*/

  void _validateAndSave() async {
    final localText = AppLocalizations.of(context)!;

    final prescriptions = _prescriptionKey.currentState
        ?.getCollectedPrescriptions();

    // Prepare list of maps
    List<Map<String, dynamic>> prescriptionList = [];

    if (prescriptions != null && prescriptions.isNotEmpty) {
      for (var p in prescriptions) {
        if (p.drug.isNotEmpty && p.drug != "Drug") {
          prescriptionList.add({
            "drug_name": p.drug,
            "frequency": p.frequency,
            "number_of_days": p.days,
            "drug_instruction": p.instruction,
          });
        }
      }
    } else {
      prescriptionList = [];
    }

    if (_formKey.currentState!.validate()) {
      try {
        final hasInternet = await Utils.isConnected();
        final formJson = {
          "patient_id": widget.patient.recordId ?? "",
          "notes": notesController.text.trim(),
          "diagnosis": diagnosisController.text.trim(),
          "advice_tests": adviceTestsController.text.trim(),
          "template_grid": prescriptionList,
          "past_history": pastHistoryController.text.trim(),
          "counselling_oral_cancer":counsellingOralCancer?.join(', ') ?? "",
          "counselling_breast_cancer":counsellingBreastCancer?.join(', ') ?? "",
          "counselling_cervical_cancer":counsellingCervicalCancer?.join(', ') ?? "",
          "dental": dentalValue?.join(', ') ?? "",
          "counselling_done_on_family_planning": counsellingValue?.join(', ') ?? "",
          "contraceptive_distribution": contraceptiveValue?.join(', ') ?? "",
          "additional_notes": additionalNotesController.text.trim(),
          "acute_illness": actualIllnessValue?.join(', ') ?? "",
          "provisional_diagnosis": provisionalDiagnosisController.text.trim(),
          "investigation_required": investigationController.text.trim(),
          "treatment": treatmentController.text.trim(),
          "referral_to_higher_center": referToHigherCenterValue?.join(', ') ?? "",
          "referred_for": referredFor?.join(', ') ?? "",
          "referral_center_list": referralCenterValue?.join(', ') ?? "",
          "mmu_doctor_name": mmuDoctorNameController.text.trim(),
          "place": placeController.text.trim(),
          "date": dateController.text.trim(),
          "patient_type": patientTypeValue?.join(', ') ?? "",
        };
        final recordUniqueId = widget.patient.recordId;

        /*
        debugPrint("📄 Form JSON: ${jsonEncode(formJson)}");


        final data = {
          'form_id': 286,
          'category_id': 3,
          'is_synced': hasInternet ? 1 : 0,
          'form_json': jsonEncode(formJson),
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
          whereArgs: [recordUniqueId, 286],
        );

        if (existing.isNotEmpty) {
          // ✅ Update
          await DatabaseHelper.instance.update(
            DbTables.appFormSavedData,
            data,
            'record_unique_id = ? AND form_id = ?',
            [recordUniqueId, 286],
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

        */
        /*await DatabaseHelper.instance.insert(DbTables.appFormSavedData, data);
*/ /*

        Utils.showToastMessage(
          hasInternet
              ? "Doctor visit form synced & saved!"
              : "Offline: doctor visit form saved locally!",
        );
        await DatabaseHelper.instance.printTableInfoAndData(
          DbTables.appFormSavedData,
        );
*/

        // Navigate to CheckupDetailsScreen with form data

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DoctorVisitPreviewScreen(
              recordId: recordUniqueId,
              formData: formJson,
            ),
          ),
        );

        /*   Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) =>  HomeScreen()),
        );*/
      } catch (e) {
        Utils.showToastMessage("Save failed: $e");
      }
    } else {
      Utils.showToastMessage(localText.masterPleaseFillAllMandatoryFields);
    }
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

  Future<void> _showCheckboxDialog({
    required BuildContext context,
    required String title,
    required List<String> options,
    required List<String> selectedValues,
    required ValueChanged<List<String>> onSelected,
  }) async {
    final tempSelected = List<String>.from(selectedValues);
    final localText = AppLocalizations.of(context)!;

    await showDialog(

      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text(title),
          content: StatefulBuilder(
            builder: (ctx, setState) {
              return SingleChildScrollView(
                child: Column(
                  children: options.map((option) {
                    final isSelected = tempSelected.contains(option);
                    return CheckboxListTile(
                      title: Text(option),
                      value: isSelected,
                      onChanged: (checked) {
                        setState(() {
                          if (checked == true) {
                            tempSelected.add(option);
                          } else {
                            tempSelected.remove(option);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child:  Text(localText.cancel),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                onSelected(tempSelected);
              },
              child:  Text(localText.ok),
            ),
          ],
        );
      },
    );
  }
}
