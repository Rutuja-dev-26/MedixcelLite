import 'dart:convert';
import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:medixcellite/presentation/patient_checkup_form/patient_checkup_preview_screen.dart';
import '../../Database/Database_helper.dart';
import '../../Database/db_tables/db_tables.dart';
import '../../constants/Theme.dart';
import '../../constants/utils.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/bottom_buttons.dart';
import '../../widgets/multi_select_radio_form.dart';
import '../home_screen/home.dart';
import '../patient_registration/model/patientDetails.dart';

class PatientCheckupFormScreen extends StatefulWidget {
  final Patient patient;

  const PatientCheckupFormScreen({Key? key, required this.patient})
    : super(key: key);

  @override
  _PatientCheckupFormScreenState createState() =>
      _PatientCheckupFormScreenState();
}

class _PatientCheckupFormScreenState extends State<PatientCheckupFormScreen> {
  final TextEditingController temperatureController = TextEditingController();
  final TextEditingController spo2Controller = TextEditingController();
  final TextEditingController bpSystolicController = TextEditingController();
  final TextEditingController bpDiastolicController = TextEditingController();
  final TextEditingController pulseController = TextEditingController();
  final TextEditingController respirationController = TextEditingController();
  final TextEditingController bslRController = TextEditingController();
  final TextEditingController ncdController = TextEditingController();
  final TextEditingController complaintsController = TextEditingController();
  final TextEditingController nikshayNumberController = TextEditingController();
  final TextEditingController nurseNotesController = TextEditingController();
  TextEditingController hbController = TextEditingController();
  TextEditingController lmpController = TextEditingController();
  List<String>? uptValue;

  final _formKey = GlobalKey<FormState>();
  List<String>? cataractValues;
  List<String>? visionValue;
  List<String>? colourVisionValue;
  List<String>? rsValue;
  List<String>? cvsValue;
  List<String>? cnsValue;
  List<String>? paValue;

  @override
  void initState() {
    super.initState();
    _loadFormData();
  }
  Future<void> _loadFormData() async {
    try {
      final db = await DatabaseHelper.instance.database;
      final result = await db.query(
        DbTables.appFormSavedData,
        where: "record_unique_id = ? AND form_id = ?",
        whereArgs: [widget.patient.recordId, 285],
      );

      if (result.isNotEmpty) {
        final row = result.first;
        final decoded = jsonDecode(row['form_json'] as String) as Map<String, dynamic>;

        setState(() {
          temperatureController.text = decoded["temperature"] ?? "";
          spo2Controller.text = decoded["spo2"] ?? "";
          bpSystolicController.text = decoded["bp_systolic"] ?? "";
          bpDiastolicController.text = decoded["bp_diastolic"] ?? "";
          pulseController.text = decoded["pulse"] ?? "";
          respirationController.text = decoded["respiration_rate"] ?? "";
          bslRController.text = decoded["bsl_r"] ?? "";
          ncdController.text = decoded["ncd_number"] ?? "";
          complaintsController.text = decoded["complaint"] ?? "";
          nurseNotesController.text = decoded["nurse_notes"] ?? "";
          nikshayNumberController.text = decoded["nikshay_number"] ?? "";

          // Multi-select values (split back to List<String>)
          visionValue = (decoded["vision"] as String?)?.split(", ") ?? [];
          colourVisionValue = (decoded["colour_vision"] as String?)?.split(", ") ?? [];
          cataractValues = (decoded["cataract"] as String?)?.split(", ") ?? [];
          rsValue = (decoded["rs"] as String?)?.split(", ") ?? [];
          cvsValue = (decoded["cvs"] as String?)?.split(", ") ?? [];
          cnsValue = (decoded["cns"] as String?)?.split(", ") ?? [];
          paValue = (decoded["p_a"] as String?)?.split(", ") ?? [];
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
    final patient = widget.patient;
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
        body: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Patient Info Card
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
                                    patient.name.isNotEmpty
                                        ? patient.name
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
                                    patient.recordId.isNotEmpty
                                        ? patient.recordId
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
                                    patient.gender.isNotEmpty
                                        ? patient.gender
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
                                    patient.dob != null &&
                                            patient.dob!.isNotEmpty
                                        ? patient.dob!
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
                      label: localText.temperature,
                      labelImage: AssetImage('asset/image/thermometer.png'),
                      hintText: "${localText.enterTemperature} (°F)",
                      controller: temperatureController,
                      keyboardType: TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty)
                          return null; // optional
                        final temp = double.tryParse(value);
                        if (temp == null) return localText.validTemp;
                        if (temp < 90 || temp > 106) {
                          return localText.rangeTemp;
                        }
                        return null;
                      },
                    ),
                  ),
                  _buildContainer(
                    Utils.buildLabeledTextField(
                      label: localText.spo2,
                      labelImage: AssetImage('asset/image/pulse-oximeter.png'),
                      hintText: localText.enterSpO2,
                      controller: spo2Controller,
                      keyboardType: TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) return null;
                        final val = int.tryParse(value);
                        if (val == null) return localText.validSpO2;
                        if (val < 70 || val > 100) {
                          return localText.rangeSpO2;
                        }
                        return null;
                      },
                    ),
                  ),
                  _buildContainer(
                    Utils.buildLabeledTextField(
                      label: localText.bpSystolic,
                      labelImage: AssetImage(
                        'asset/image/blood-pressure-meter.png',
                      ),
                      hintText: localText.enterBPSystolic,
                      controller: bpSystolicController,
                      keyboardType: TextInputType.numberWithOptions(
                        decimal: true,
                      ),

                      validator: (value) {
                        if (value == null || value.isEmpty) return null;
                        final val = int.tryParse(value);
                        if (val == null) return localText.validSystolicBp;
                        if (val < 70 || val > 240) {
                          return localText.systolicBpRange;
                        }
                        return null;
                      },
                    ),
                  ),
                  _buildContainer(
                    Utils.buildLabeledTextField(
                      label: localText.bpDiastolic,
                      labelImage: AssetImage(
                        'asset/image/blood-pressure-meter.png',
                      ),
                      hintText: localText.enterBPDiastolic,
                      controller: bpDiastolicController,
                      keyboardType: TextInputType.numberWithOptions(
                        decimal: true,
                      ),

                      validator: (value) {
                        if (value == null || value.isEmpty) return null;
                        final val = int.tryParse(value);
                        if (val == null) return localText.validDiastolicBp;
                        if (val < 50 || val > 130) {
                          return localText.diastolicBpRange;
                        }
                        return null;
                      },
                    ),
                  ),
                  _buildContainer(
                    Utils.buildLabeledTextField(
                      label: localText.pulse,
                      labelImage: AssetImage('asset/image/heart-rate.png'),
                      hintText: localText.enterPulse,
                      controller: pulseController,
                      keyboardType: TextInputType.numberWithOptions(
                        decimal: true,
                      ),

                      validator: (value) {
                        if (value == null || value.isEmpty) return null;
                        final val = int.tryParse(value);
                        if (val == null) return localText.validPulse;
                        if (val < 50 || val > 240) {
                          return localText.pulseRange;
                        }
                        return null;
                      },
                    ),
                  ),
                  _buildContainer(
                    Utils.buildLabeledTextField(
                      label: localText.respiration,
                      labelImage: AssetImage('asset/image/breath-in.png'),
                      hintText: localText.enterRespiration,
                      controller: respirationController,
                      keyboardType: TextInputType.numberWithOptions(
                        decimal: true,
                      ),

                      validator: (value) {
                        if (value == null || value.isEmpty) return null;
                        final val = int.tryParse(value);
                        if (val == null) return localText.validRaspiration;
                        if (val < 8 || val > 24) {
                          return localText.raspirationRange;
                        }
                        return null;
                      },
                    ),
                  ),
                  _buildContainer(
                    Utils.buildLabeledTextField(
                      label: localText.bslR,
                      labelImage: AssetImage('asset/image/diabetes-test.png'),
                      hintText: localText.enterBSLR,
                      controller: bslRController,
                      keyboardType: TextInputType.numberWithOptions(
                        decimal: true,
                      ),

                      validator: (value) {
                        if (value == null || value.isEmpty) return null;
                        final val = int.tryParse(value);
                        if (val == null) return localText.validBSLR;
                        if (val < 50 || val > 600) {
                          return localText.bslRange;
                        }
                        return null;
                      },
                    ),
                  ),
                  _buildContainer(
                    MultiSelectRadioForm(
                      label: localText.vision,
                      initialSelected: visionValue,
                      labelImage: AssetImage('asset/image/vision.png'),
                      options: [localText.normal, localText.abnormal],
                      validator: (value) {
                        return null;
                      },
                      onChanged: (value) {
                        setState(() {
                          visionValue = value;
                        });
                      },
                    ),
                  ),
                  _buildContainer(
                    MultiSelectRadioForm(
                      label: localText.colourVision,
                      initialSelected: colourVisionValue,
                      labelImage: AssetImage('asset/image/registration.png'),
                      options: [localText.normal, localText.abnormal],
                      validator: (value) {
                        return null;
                      },
                      onChanged: (value) {
                        setState(() {
                          colourVisionValue = value;
                        });
                      },
                    ),
                  ),
                  _buildContainer(
                    MultiSelectRadioForm(
                      label: localText.cataract,
                      initialSelected: cataractValues,
                      labelImage: AssetImage('asset/image/registration.png'),
                      options: [localText.yes, localText.no],
                      validator: (value) {
                        return null;
                      },
                      onChanged: (value) {
                        setState(() {
                          cataractValues = value;
                        });
                      },
                    ),
                  ),
                  _buildContainer(
                    MultiSelectRadioForm(
                      label: localText.rs,
                      initialSelected: rsValue,
                      labelImage: AssetImage('asset/image/registration.png'),
                      options: [localText.normal, localText.abnormal],
                      onChanged: (value) {
                        setState(() {
                          rsValue = value;
                        });
                      },
                      validator: (value) {
                        return null;
                      },
                    ),
                  ),
                  _buildContainer(
                    MultiSelectRadioForm(
                      label: localText.cvs,
                      initialSelected: cvsValue,
                      labelImage: AssetImage('asset/image/registration.png'),
                      options: [localText.normal, localText.abnormal],
                      onChanged: (value) {
                        setState(() {
                          cvsValue = value; // Corrected to use cvsValue
                        });
                      },
                      validator: (value) {
                        return null;
                      },
                    ),
                  ),
                  _buildContainer(
                    MultiSelectRadioForm(
                      label: localText.cns,
                      initialSelected: cnsValue,
                      labelImage: AssetImage('asset/image/registration.png'),
                      options: [localText.normal, localText.abnormal],
                      validator: (value) {
                        return null;
                      },
                      onChanged: (value) {
                        setState(() {
                          cnsValue = value; // Corrected to use cnsValue
                        });
                      },
                    ),
                  ),
                  _buildContainer(
                    MultiSelectRadioForm(
                      label: localText.pa,
                      initialSelected: paValue,
                      labelImage: AssetImage('asset/image/registration.png'),
                      options: [localText.normal, localText.abnormal],
                      validator: (value) {
                        return null;
                      },
                      onChanged: (value) {
                        setState(() {
                          paValue = value; // Corrected to use paValue
                        });
                      },
                    ),
                  ),
                  _buildContainer(
                    Utils.buildLabeledTextField(
                      label:"NCD Number",
                      keyboardType: TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      labelImage: AssetImage('asset/image/registration.png'),
                      hintText: localText.enterNCDNumber,
                      controller: ncdController,
                      validator: (value) {
                        return null;
                      },
                    ),
                  ),
                  // Conditional fields for female patients
                  if (patient.gender.toLowerCase() == 'female') ...[
                    // HB Field (TextField)
                    _buildContainer(
                      Utils.buildLabeledTextField(
                        label: localText.hb,
                        labelImage: AssetImage('asset/image/registration.png'),
                        hintText: localText.enterHb,
                        keyboardType: TextInputType.numberWithOptions(decimal: true),
                        controller: hbController,
                        validator: (value) {
                          if (value == null || value.isEmpty) return localText.enterHb;
                          final val = double.tryParse(value);
                          if (val == null) return localText.enterHb;
                          if (val < 3 || val > 18) return localText.hbRange;
                          return null;
                        },
                      ),
                    ),
                    // LMP Field (Date Picker)
                    _buildContainer(
                      Utils.buildLabeledDateField(
                        context: context,
                        label: localText.lmp,
                        labelIcon: Icons.calendar_today,
                        controller: lmpController,
                        onDateSelected: (DateTime selectedDate) {
                          setState(() {
                            lmpController.text = DateFormat('dd/MM/yyyy').format(selectedDate);
                          });
                        },
                      ),
                    ),
                    // UPT Field (Radio Buttons)
                    _buildContainer(
                      MultiSelectRadioForm(
                        label: localText.upt,
                        labelImage: AssetImage('asset/image/registration.png'),
                        options: [
                          localText.positive,
                          localText.negative,
                          localText.na,
                          localText.notRequired,
                         localText.done_positive,
                        ],
                        initialSelected: uptValue,
                        onChanged: (value) {
                          setState(() {
                            uptValue = value;
                          });
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty) return localText.selectUpt;
                          return null;
                        },
                      ),
                    ),
                  ],
                  _buildContainer(
                    Utils.buildLabeledTextField(
                      label: localText.complaints,
                      labelImage: AssetImage('asset/image/registration.png'),
                      hintText: localText.enterComplaints,
                      maxLines: 5,
                      showAsterisk: true,
                      controller: complaintsController,
                      validator: (value) {
                        if (value == null || value.isEmpty)
                          return localText.enterComplaints;
                        return null;
                      },
                    ),
                  ),
                  _buildContainer(
                    Utils.buildLabeledTextField(
                      label: localText.nurseNotes,
                      labelImage: AssetImage('asset/image/registration.png'),
                      hintText: localText.nurseNotes,
                      controller: nurseNotesController,
                      validator: (value) {
                        return null;
                      },
                    ),
                  ),
                  _buildContainer(
                    Utils.buildLabeledTextField(
                      label: localText.nikshayNumber,
                      keyboardType: TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      labelImage: AssetImage('asset/image/registration.png'),
                      hintText: localText.enterNikshayNumber,
                      controller: nikshayNumberController,
                      validator: (value) {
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
              "temperature": temperatureController.text.trim(),
              "spo2": spo2Controller.text.trim(),
              "bp_systolic": bpSystolicController.text.trim(),
              "bp_diastolic": bpDiastolicController.text.trim(),
              "pulse": pulseController.text.trim(),
              "hb": hbController.text.trim(),
              "lmp": lmpController.text.trim(),
              "upt": uptValue?.join(', ') ?? "",
              "respiration_rate": respirationController.text.trim(),
              "bsl_r": bslRController.text.trim(),
              "vision": visionValue?.join(', ') ?? "",
              "colour_vision": colourVisionValue?.join(', ') ?? "",
              "cataract": cataractValues?.join(', ') ?? "",
              "rs": rsValue?.join(', ') ?? "",
              "cvs": cvsValue?.join(', ') ?? "",
              "cns": cnsValue?.join(', ') ?? "",
              "p_a": paValue?.join(', ') ?? "",
              "ncd_number": ncdController.text.trim(),
              "complaint": complaintsController.text.trim(),
              "nurse_notes": nurseNotesController.text.trim(),
              "nikshay_number": nikshayNumberController.text.trim(),
            };
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => CheckupDetailsScreen(
                  formJson: formJson,
                  recordUniqueId: widget.patient.recordId,                ),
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
