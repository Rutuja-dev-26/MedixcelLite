import 'dart:convert';

import 'package:flutter/material.dart';

import '../../Database/Database_helper.dart';
import '../../Database/db_tables/db_tables.dart';
import '../../constants/Theme.dart';
import '../../constants/utils.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/bottom_buttons.dart';
import '../../widgets/multi_select_radio_form.dart';
import '../home_screen/home.dart';
import '../patient_registration/model/patientDetails.dart';
import 'Anc_form_preview_screen.dart';

class AncFormdetailsScreen extends StatefulWidget {
  final Patient patient;

  const AncFormdetailsScreen({super.key,required this.patient});

  @override
  State<AncFormdetailsScreen> createState() => _AncFormdetailsScreenState();
}

class _AncFormdetailsScreenState extends State<AncFormdetailsScreen>
    with SingleTickerProviderStateMixin {
  List<String>? referToHigherCenterValue;
  List<String>? referralCenterValue;
  bool isLmpPrefilled = false;
  bool isUptPrefilled = false;
  final TextEditingController referralOtherController = TextEditingController();
  final TextEditingController tbController = TextEditingController();
  final TextEditingController htnController = TextEditingController();
  final TextEditingController cardiacDiseaseController = TextEditingController();
  final TextEditingController dmController = TextEditingController();
  final TextEditingController asthmaController = TextEditingController();
  final TextEditingController otherController = TextEditingController();
  final TextEditingController lmpController = TextEditingController();
  final TextEditingController gController = TextEditingController();
  final TextEditingController pController = TextEditingController();
  final TextEditingController lController = TextEditingController();
  final TextEditingController aController = TextEditingController();
  final TextEditingController aphController = TextEditingController();
  final TextEditingController eclampsiaController = TextEditingController();
  final TextEditingController pihController = TextEditingController();
  final TextEditingController pphController = TextEditingController();
  final TextEditingController anemiaController = TextEditingController();
  final TextEditingController delayedLabourController = TextEditingController();
  final TextEditingController lscsController = TextEditingController();
  final TextEditingController menstrualHistoryController = TextEditingController();
  final TextEditingController obsHistoryController = TextEditingController();
  final TextEditingController previousObsHistoryController = TextEditingController();
  final TextEditingController stillBirthAbortionIudController = TextEditingController();
  List<String>? uptValue;
  List<String>? trimesterValue;
  final _pastHistoryFormKey = GlobalKey<FormState>();
  final _findingsFormKey = GlobalKey<FormState>();
  final _confirmationFormKey = GlobalKey<FormState>();
  final List<GlobalKey<FormState>> _investigationFormKeys = List.generate(5, (index) => GlobalKey<FormState>(),);
  final hbControllers = List.generate(5, (index) => TextEditingController());
  final bslControllers = List.generate(5, (index) => TextEditingController());
  final urineAlbuminControllers = List.generate(5, (index) => TextEditingController(),);
  final urineSugarControllers = List.generate(5,
    (index) => TextEditingController(),
  );
  final bloodGroupControllers = List.generate(
    5,
    (index) => TextEditingController(),
  );
  final otherInvestigationControllers = List.generate(5, (index) => TextEditingController(),);
  List<String?> hivValues = List.generate(5, (index) => null);
  List<String?> hbsagValues = List.generate(5, (index) => null);
  List<String?> hcvValues = List.generate(5, (index) => null);
  List<String?> syphilisValues = List.generate(5, (index) => null);

  Future<void> _prefillLmpAndUpt(String patientRecordId) async {
    final db = await DatabaseHelper.instance.database;

    // Fetch latest patient checkup record (form_id: 285) for this patient
    final result = await db.query(
      DbTables.appFormSavedData,
      where: 'form_id = ? AND record_unique_id = ?',
      whereArgs: [285, patientRecordId],
      orderBy: 'added_on DESC',
      limit: 1,
    );

    if (result.isNotEmpty) {
      final formJson = jsonDecode(result.first['form_json'] as String);

      // Extract LMP & UPT
      final String? lmp = formJson['lmp'];
      final String? upt = formJson['upt'];

      if (mounted) {
        setState(() {
          if (lmp != null && lmp.isNotEmpty) {
            lmpController.text = lmp;
            isLmpPrefilled = true;
          }
          if (upt != null && upt.isNotEmpty) {
            uptValue = [upt];
            isUptPrefilled = true;
          }
        });
      }
    }
  }

  final List<GlobalKey<FormState>> _paFormKeys = List.generate(
    5,
    (index) => GlobalKey<FormState>(),
  );

  final List<TextEditingController> paHeightControllers = List.generate(
    5,
    (_) => TextEditingController(),
  );
  final List<TextEditingController> paFetalLieControllers = List.generate(
    5,
    (_) => TextEditingController(),
  );
  final List<TextEditingController> paFetalMovementControllers = List.generate(5,
    (_) => TextEditingController(),
  );
  final List<TextEditingController> paFhsControllers = List.generate(
    5,
    (_) => TextEditingController(),
  );
  final List<TextEditingController> paPvControllers = List.generate(
    5,
    (_) => TextEditingController(),
  );

  late TabController _tabController;
  final TextEditingController findingsController = TextEditingController();
  final TextEditingController teatmentsController = TextEditingController();
  final TextEditingController provisionalDiagnosisController =
      TextEditingController();
  final TextEditingController doctorNameController = TextEditingController();
  final TextEditingController placeController = TextEditingController();
  final TextEditingController dateController = TextEditingController();
  final List<TextEditingController> dateControllers = List.generate(
    5,
    (_) => TextEditingController(),
  );
  final List<TextEditingController> gestationalAgeControllers = List.generate(
    5,
    (_) => TextEditingController(),
  );
  final List<TextEditingController> pulseControllers = List.generate(
    5,
    (_) => TextEditingController(),
  );
  final List<TextEditingController> bpControllers = List.generate(
    5,
    (_) => TextEditingController(),
  );
  final List<TextEditingController> weightControllers = List.generate(
    5,
    (_) => TextEditingController(),
  );
  final List<TextEditingController> pallorControllers = List.generate(
    5,
    (_) => TextEditingController(),
  );
  final List<TextEditingController> oedemaControllers = List.generate(
    5,
    (_) => TextEditingController(),
  );
  final List<TextEditingController> injectionControllers = List.generate(
    5,
    (_) => TextEditingController(),
  );

  final _formKeys = List.generate(5, (_) => GlobalKey<FormState>());
  Future<void> _showRadioDialog({
    required BuildContext context,
    required String title,
    required List<String> options,
    required String? selectedValue,
    required Function(String) onSelected,
  }) async {
    String? tempValue = selectedValue;

    await showDialog(
      context: context,
      builder: (context) {
        final localText = AppLocalizations.of(context)!;
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          title: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          content: StatefulBuilder(
            builder: (context, setState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: options.map((option) {
                  return RadioListTile<String>(
                    title: Text(option),
                    value: option,
                    groupValue: tempValue,
                    onChanged: (value) {
                      setState(() {
                        tempValue = value;
                      });
                    },
                  );
                }).toList(),
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                localText.cancel,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: ArgonColors.cancelRed,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                if (tempValue != null) {
                  onSelected(tempValue!);
                }
                Navigator.pop(context);
              },
              child: Text(
                localText.ok,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: ArgonColors.primary,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Map<String, dynamic> buildPatientJson() {
    String? referHigherCenter = referToHigherCenterValue?.first;
    String? referralCenter = referralCenterValue?.first;
    String? referralOtherText;
    if (referralCenter == "Other please specify") {
      referralOtherText = referralOtherController.text.trim();
    }
    return {
      "patient_id":widget.patient.recordId ?? "",
      "tb": tbController.text.trim(),
      "htn": htnController.text.trim(),
      "cardiac_disease": cardiacDiseaseController.text.trim(),
      "dm": dmController.text.trim(),
      "asthma": asthmaController.text.trim(),
      "others": otherController.text.trim(),
      "menstrual_history": menstrualHistoryController.text.trim(),
      "lmp": lmpController.text.trim(),
      "upt": uptValue ?? "",
      "trimester": trimesterValue ?? "",
      "obs_history":obsHistoryController.text.trim(),
      "previous_obs_history":previousObsHistoryController.text.trim(),
      "g": gController.text.trim(),
      "p": pController.text.trim(),
      "l": lController.text.trim(),
      "a": aController.text.trim(),
      "aph": aphController.text.trim(),
      "eclampsia": eclampsiaController.text.trim(),
      "pih": pihController.text.trim(),
      "pph": pphController.text.trim(),
      "anemia": anemiaController.text.trim(),
      "delayed_labour": delayedLabourController.text.trim(),
      "still_birth_abortion_iud":stillBirthAbortionIudController.text.trim(),
      "lscs": lscsController.text.trim(),
      "ancVisits": List.generate(5, (index) {
        return {
          "date": dateControllers[index].text.trim(),
          "gestational_age": gestationalAgeControllers[index].text.trim(),
          "pulse": pulseControllers[index].text.trim(),
          "bp": bpControllers[index].text.trim(),
          "weight": weightControllers[index].text.trim(),
          "pdlar_lcterus": pallorControllers[index].text.trim(),
          "peddl_oedema": oedemaControllers[index].text.trim(),
          "injection_tt": injectionControllers[index].text.trim(),
        };
      }),

      "paForms": List.generate(5, (index) {
        return {
          "height_of_uterus": paHeightControllers[index].text.trim(),
          "fetal_lie": paFetalLieControllers[index].text.trim(),
          "fetal_movement": paFetalMovementControllers[index].text.trim(),
          "fhs": paFhsControllers[index].text.trim(),
          "pv": paPvControllers[index].text.trim(),
        };
      }),

      "investigationForms": List.generate(5, (index) {
        return {
          "hb": hbControllers[index].text.trim(),
          "bsl": bslControllers[index].text.trim(),
          "urine_ulbumin": urineAlbuminControllers[index].text.trim(),
          "urine_sugar": urineSugarControllers[index].text.trim(),
          "hiv": hivValues[index] ?? "",
          "hbsag": hbsagValues[index] ?? "",
          "hcv": hcvValues[index] ?? "",
          "syphilis": syphilisValues[index] ?? "",
          "blood_group": bloodGroupControllers[index].text.trim(),
          "other": otherInvestigationControllers[index].text.trim(),
        };
      }),
      "findings": findingsController.text.trim(),
      "treatments": teatmentsController.text.trim(),
      "provisional_diagnosis": provisionalDiagnosisController.text.trim(),
      "refer_to_higher_center": referHigherCenter ?? "",
      "referral_center": referralCenter ?? "",
      "referral_center_other": referralOtherText ?? "",
      "doctor_name": doctorNameController.text.trim(),
      "place": placeController.text.trim(),
      "date": dateController.text.trim(),
    };
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 6, vsync: this);
    dateController.text =
        "${DateTime.now().day}-${DateTime.now().month}-${DateTime.now().year}";
    // _loadFormData();
    if (widget.patient.gender.toLowerCase() == "female") {
      _prefillLmpAndUpt(widget.patient.recordId);    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    for (var c in [
      ...dateControllers,
      ...gestationalAgeControllers,
      ...pulseControllers,
      ...bpControllers,
      ...weightControllers,
      ...pallorControllers,
      ...oedemaControllers,
      ...injectionControllers,
    ]) {
      c.dispose();
    }
    super.dispose();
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
            localText.ancForm,
            style: const TextStyle(color: ArgonColors.white),
          ),
          bottom: TabBar(
            isScrollable: true,
            controller: _tabController,
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: [
              Tab(text: localText.pastHistoryAnc),
              Tab(text: localText.ancHistory),
              Tab(text: localText.pa),
              Tab(text: localText.investigations),
              Tab(text: localText.findingsForm),
              Tab(text: localText.confirmationFormAnc),
            ],
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
            _buildPastHistoryForm(localText),
            _buildAncVisitForms(localText),
            _buildPaForms(localText),
            _buildInvestigationForms(localText),
            _buildFindingsForm(localText),
            _buildConfirmationForm(localText),
          ],
        ),
      ),
    );
  }
  bool validateMandatoryFields() {
    final localText = AppLocalizations.of(context)!;

    // ---------- Past History Form ----------
    if (tbController.text.isEmpty) {
      Utils.showToastMessage(localText.enterTb);
      return false;
    }
    if (htnController.text.isEmpty) {
      Utils.showToastMessage(localText.enterHtn);
      return false;
    }
    if (cardiacDiseaseController.text.isEmpty) {
      Utils.showToastMessage(localText.enterCardiacDisease);
      return false;
    }
    if (dmController.text.isEmpty) {
      Utils.showToastMessage(localText.enterDm);
      return false;
    }
    if (asthmaController.text.isEmpty) {
      Utils.showToastMessage(localText.enterAsthma);
      return false;
    }
    if (otherController.text.isEmpty) {
      Utils.showToastMessage(localText.enterOthers);
      return false;
    }
    // if (menstrualHistoryController.text.isEmpty) {
    //   Utils.showToastMessage("Enter Menstrual History");
    //   return false;
    // }
    if (lmpController.text.isEmpty) {
      Utils.showToastMessage(localText.enterLmp);
      return false;
    }
    if (uptValue == null || uptValue!.isEmpty) {
      Utils.showToastMessage(localText.selectUpt);
      return false;
    }
    if (trimesterValue == null || trimesterValue!.isEmpty) {
      Utils.showToastMessage(localText.selectTrimester);
      return false;
    }
    // if (obsHistoryController.text.trim().isEmpty) {
    //   Utils.showToastMessage("Enter Obs History");
    //   return false;
    // }
    if (gController.text.isEmpty) {
      Utils.showToastMessage(localText.enterG);
      return false;
    }
    if (pController.text.isEmpty) {
      Utils.showToastMessage(localText.enterP);
      return false;
    }
    if (lController.text.isEmpty) {
      Utils.showToastMessage(localText.enterL);
      return false;
    }
    if (aController.text.isEmpty) {
      Utils.showToastMessage(localText.enterA);
      return false;
    }
    // if (previousObsHistoryController.text.trim().isEmpty) {
    //   Utils.showToastMessage(localText.enterPreviousObsHistory);
    //   return false;
    // }
    if (aphController.text.isEmpty) {
      Utils.showToastMessage(localText.enterAph);
      return false;
    }
    if (eclampsiaController.text.isEmpty) {
      Utils.showToastMessage(localText.enterEclampsia);
      return false;
    }
    if (pihController.text.isEmpty) {
      Utils.showToastMessage(localText.enterPih);
      return false;
    }
    if (pphController.text.isEmpty) {
      Utils.showToastMessage(localText.enterPph);
      return false;
    }
    if (anemiaController.text.isEmpty) {
      Utils.showToastMessage(localText.enterAnemia);
      return false;
    }
    if (delayedLabourController.text.isEmpty) {
      Utils.showToastMessage(localText.enterDelayedLabour);
      return false;
    }
    if (stillBirthAbortionIudController.text.isEmpty) {
      Utils.showToastMessage(localText.enterStillBirthAbortionIUD);
      return false;
    }
    if (lscsController.text.isEmpty) {
      Utils.showToastMessage(localText.enterLscs);
      return false;
    }

    // ---------- Findings Form ----------
    if (findingsController.text.isEmpty) {
      Utils.showToastMessage(localText.enterFindings);
      return false;
    }
    if (teatmentsController.text.isEmpty) {
      Utils.showToastMessage(localText.enterTreatments);
      return false;
    }
    if (provisionalDiagnosisController.text.isEmpty) {
      Utils.showToastMessage(localText.enterProvisionalDiagnosis);
      return false;
    }
    if (referToHigherCenterValue == null || referToHigherCenterValue!.isEmpty) {
      Utils.showToastMessage(localText.pleaseSelectReferOption);
      return false;
    }
    if (referToHigherCenterValue?.first == "Yes") {
      if (referralCenterValue == null || referralCenterValue!.isEmpty) {
        Utils.showToastMessage(localText.pleaseReferalCenter);
        return false;
      }
      if (referralCenterValue?.first == "Other please specify" &&
          referralOtherController.text.isEmpty) {
        Utils.showToastMessage(localText.pleasespecifyReferalCenter);
        return false;
      }
    }

    // ---------- Confirmation Form ----------
    if (doctorNameController.text.isEmpty) {
      Utils.showToastMessage(localText.enterDoctorName);
      return false;
    }
    if (placeController.text.isEmpty) {
      Utils.showToastMessage(localText.enterPlace);
      return false;
    }
    if (dateController.text.isEmpty) {
      Utils.showToastMessage(localText.pleaseSelectDate);
      return false;
    }

    return true; // All mandatory fields are filled
  }

  Widget _buildPastHistoryForm(AppLocalizations localText) {
    return Scaffold(
      body: Form(
        key: _pastHistoryFormKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              _buildContainer([
                Utils.buildLabeledTextField(
                  label: localText.tb,
                  hintText: localText.enterTb,
                  controller: tbController,
                  showAsterisk: true,
                  validator: (value) {
                    if (value == null || value.isEmpty) return localText.enterTb;
                    return null;
                  },
                ),
                Divider(height: 4, thickness: 0, color: ArgonColors.muted),
                Utils.buildLabeledTextField(
                  label: localText.htn,
                  hintText: localText.enterHtn,
                  controller: htnController,
                  showAsterisk: true,
                  validator: (value) {
                    if (value == null || value.isEmpty) return localText.enterHtn;
                    return null;
                  },
                ),
                Divider(height: 4, thickness: 0, color: ArgonColors.muted),

                Utils.buildLabeledTextField(
                  label: localText.cardiacDisease,
                  hintText: localText.enterCardiacDisease,
                  controller: cardiacDiseaseController,
                  showAsterisk: true,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return localText.enterCardiacDisease;
                    }
                    return null;
                  },
                ),
                Divider(height: 4, thickness: 0, color: ArgonColors.muted),

                Utils.buildLabeledTextField(
                  label: localText.dm,
                  hintText: localText.enterDm,
                  controller: dmController,
                  showAsterisk: true,
                  validator: (value) {
                    if (value == null || value.isEmpty) return localText.enterDm;
                    return null;
                  },
                ),
                Divider(height: 4, thickness: 0, color: ArgonColors.muted),

                Utils.buildLabeledTextField(
                  label: localText.asthma,
                  hintText: localText.enterAsthma,
                  controller: asthmaController,
                  showAsterisk: true,
                  validator: (value) {
                    if (value == null || value.isEmpty) return localText.enterAsthma;
                    return null;
                  },
                ),
                Divider(height: 4, thickness: 0, color: ArgonColors.muted),

                Utils.buildLabeledTextField(
                  label: localText.other,
                  hintText: localText.enterOthers,
                  controller: otherController,
                  showAsterisk: true,
                  validator: (value) {
                    if (value == null || value.isEmpty) return localText.enterOthers;
                    return null;
                  },
                ),
                Divider(height: 4, thickness: 0, color: ArgonColors.muted),

                SizedBox(height: 10),
                Text(
                  localText.menstrualHistory,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                SizedBox(height: 10),
                // Divider(height: 4, thickness: 0, color: ArgonColors.muted),
                // Utils.buildLabeledTextField(
                //   label: "Menstrual History ",
                //   hintText: "Enter Menstrual History ",
                //   controller: menstrualHistoryController,
                //   showAsterisk: true,
                //   validator: (value) {
                //     if (value == null || value.isEmpty) return  "Enter Menstrual History ";
                //     return null;
                //   },
                // ),
                Divider(height: 4, thickness: 0, color: ArgonColors.muted),
                Utils.buildLabeledTextField(
                  label: localText.lmp,
                  hintText: localText.enterLmp,
                  controller: lmpController,
                  showAsterisk: true,
                  readOnly: isLmpPrefilled,
                  style: TextStyle(
                    color: isLmpPrefilled ? Colors.grey : Colors.black,
                  ),
                  validator: (value) {
                    if (!isLmpPrefilled && (value == null || value.isEmpty)) {
                      return localText.enterLmp;
                    }
                    return null;
                  },
                ),
                Divider(height: 4, thickness: 0, color: ArgonColors.muted),
                SizedBox(height: 10),
                IgnorePointer(
                  ignoring: isUptPrefilled, // disable tap
                  child: Opacity(
                    opacity: isUptPrefilled ? 0.6 : 1.0, // grey look
                    child: MultiSelectRadioForm(
                      label: localText.upt,
                      initialSelected: uptValue,
                      options: [
                        localText.positive,
                        localText.negative,
                        localText.na,
                        localText.notRequired,
                        localText.alreadyDonePositive,
                      ],
                      validator: (value) {
                        if (!isUptPrefilled && (value == null || value.isEmpty)) {
                          return localText.selectUpt;
                        }
                        return null;
                      },
                      onChanged: (value) {
                        if (!isUptPrefilled) {
                          setState(() {
                            uptValue = value;
                          });
                        }
                      },
                    ),
                  ),
                ),
                SizedBox(height: 10),
                Divider(height: 4, thickness: 0, color: ArgonColors.muted),

                SizedBox(height: 10),
                MultiSelectRadioForm(
                  label: localText.trimester,
                  options: ['1', '2', '3'],
                  initialSelected: trimesterValue,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return localText.selectTrimester;
                    }
                    return null;
                  },
                  onChanged: (value) {
                    setState(() {
                      trimesterValue = value;
                    });
                  },
                ),
                SizedBox(height: 10),
                Divider(height: 4, thickness: 0, color: ArgonColors.muted),

                SizedBox(height: 10),
                Text(
                  localText.obsHistory,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                SizedBox(height: 10),
                Divider(height: 4, thickness: 0, color: ArgonColors.muted),

                Utils.buildLabeledTextField(
                  label:"Obs History",
                  controller: obsHistoryController,
                  hintText: "Enter Obs History ",
                  showAsterisk: true,
                  validator: (value) {
                    if (value == null || value.isEmpty) return localText.enterObsHistory;
                    return null;
                  },
                ),
                Divider(height: 4, thickness: 0, color: ArgonColors.muted),

                Utils.buildLabeledTextField(
                  label: localText.g,
                  controller: gController,
                  showAsterisk: true,
                  validator: (value) {
                    if (value == null || value.isEmpty) return localText.enterG;
                    return null;
                  },
                ),
                Divider(height: 4, thickness: 0, color: ArgonColors.muted),

                Utils.buildLabeledTextField(
                  label: localText.p,
                  controller: pController,
                  showAsterisk: true,
                  validator: (value) {
                    if (value == null || value.isEmpty) return localText.enterP;
                    return null;
                  },
                ),
                Divider(height: 4, thickness: 0, color: ArgonColors.muted),

                Utils.buildLabeledTextField(
                  label: localText.l,
                  controller: lController,
                  showAsterisk: true,
                  validator: (value) {
                    if (value == null || value.isEmpty) return localText.enterL;
                    return null;
                  },
                ),
                Divider(height: 4, thickness: 0, color: ArgonColors.muted),

                Utils.buildLabeledTextField(
                  label: localText.a,
                  controller: aController,
                  showAsterisk: true,
                  validator: (value) {
                    if (value == null || value.isEmpty) return localText.enterA;
                    return null;
                  },
                ),
                Divider(height: 4, thickness: 0, color: ArgonColors.muted),

                SizedBox(height: 10),
                Text(
                  localText.previousObsHistory,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                SizedBox(height: 10),
                // Divider(height: 4, thickness: 0, color: ArgonColors.muted),
                // Utils.buildLabeledTextField(
                //   label:"Previous Obs History",
                //   controller: previousObsHistoryController,
                //   hintText: "Enter Previous Obs History ",
                //   showAsterisk: true,
                //   validator: (value) {
                //     if (value == null || value.isEmpty) return "Enter Previous Obs History ";
                //     return null;
                //   },
                // ),
                Divider(height: 4, thickness: 0, color: ArgonColors.muted),
                Utils.buildLabeledTextField(
                  label: localText.aph,
                  controller: aphController,
                  showAsterisk: true,
                  validator: (value) {
                    if (value == null || value.isEmpty) return localText.enterAph;
                    return null;
                  },
                ),
                Divider(height: 4, thickness: 0, color: ArgonColors.muted),

                Utils.buildLabeledTextField(
                  label: localText.eclampsia,
                  controller: eclampsiaController,
                  showAsterisk: true,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return localText.enterEclampsia;
                    }
                    return null;
                  },
                ),
                Divider(height: 4, thickness: 0, color: ArgonColors.muted),

                Utils.buildLabeledTextField(
                  label: localText.pih,
                  controller: pihController,
                  showAsterisk: true,
                  validator: (value) {
                    if (value == null || value.isEmpty) return localText.enterPih;
                    return null;
                  },
                ),
                Divider(height: 4, thickness: 0, color: ArgonColors.muted),

                Utils.buildLabeledTextField(
                  label: localText.pph,
                  controller: pphController,
                  showAsterisk: true,
                  validator: (value) {
                    if (value == null || value.isEmpty) return localText.enterPph;
                    return null;
                  },
                ),
                Divider(height: 4, thickness: 0, color: ArgonColors.muted),

                Utils.buildLabeledTextField(
                  label: localText.anemia,
                  controller: anemiaController,
                  showAsterisk: true,
                  validator: (value) {
                    if (value == null || value.isEmpty) return localText.enterAnemia;
                    return null;
                  },
                ),
                Divider(height: 4, thickness: 0, color: ArgonColors.muted),

                Utils.buildLabeledTextField(
                  label: localText.delayedLabour,
                  controller: delayedLabourController,
                  showAsterisk: true,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return localText.enterDelayedLabour;
                    }
                    return null;
                  },
                ),
                Divider(height: 4, thickness: 0, color: ArgonColors.muted),
                Utils.buildLabeledTextField(
                  label: localText.stillBirthAbortionIUD,
                  controller: stillBirthAbortionIudController,
                  showAsterisk: true,
                  hintText: localText.stillBirthAbortionIUD,
                  validator: (value) {
                    if (value == null || value.isEmpty) return localText.enterStillBirthAbortionIUD;
                    return null;
                  },
                ),
                Divider(height: 4, thickness: 0, color: ArgonColors.muted),

                Utils.buildLabeledTextField(
                  label: localText.lscs,
                  controller: lscsController,
                  showAsterisk: true,
                  validator: (value) {
                    if (value == null || value.isEmpty) return localText.enterLscs;
                    return null;
                  },
                ),
              ]),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomActionButtons(
        rightText: localText.next,
        rightIcon: Icons.arrow_forward_ios,
        rightColor: ArgonColors.primary,
        onRightPressed: () {
          if (_pastHistoryFormKey.currentState?.validate() ?? false) {
            if (_tabController.index < _tabController.length - 1) {
              _tabController.animateTo(_tabController.index + 1);
            } else {
              Utils.showToastMessage(
                localText.masterPleaseFillAllMandatoryFields,
              );
            }
          }
        },
      ),
    );
  }

  Widget _buildAncVisitForms(AppLocalizations localText) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: List.generate(5, (index) {
            return Theme(
              data: Theme.of(
                context,
              ).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                title: Text(
                  localText.ancVisitForm(index + 1),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                initiallyExpanded: index == 0,
                children: [
                  Form(
                    key: _formKeys[index],
                    child: _buildContainer([
                      Utils.buildLabeledDateField(
                        context: context,
                        label: localText.date,
                        showAsterisk: true,
                        controller: dateControllers[index],
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return localText.enterDate;
                          }
                          return null;
                        },
                      ),
                      Divider(
                        height: 4,
                        thickness: 0,
                        color: ArgonColors.muted,
                      ),
                      Utils.buildLabeledTextField(
                        label:localText.gestationalAge,
                        controller: gestationalAgeControllers[index],
                        keyboardType: TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        showAsterisk: true,
                        validator: (val) => val == null || val.isEmpty
                            ? localText.enterGestationalAge
                            : null,
                      ),
                      Divider(
                        height: 4,
                        thickness: 0,
                        color: ArgonColors.muted,
                      ),
                      Utils.buildLabeledTextField(
                        label:localText.pulse,
                        controller: pulseControllers[index],
                        keyboardType: TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        showAsterisk: true,
                        validator: (val) =>
                            val == null || val.isEmpty ? localText.enterPulse : null,
                      ),
                      Divider(
                        height: 4,
                        thickness: 0,
                        color: ArgonColors.muted,
                      ),
                      Utils.buildLabeledTextField(
                        label: localText.bp,
                        controller: bpControllers[index],
                        keyboardType: TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        showAsterisk: true,
                        validator: (val) =>
                            val == null || val.isEmpty ? localText.enterBp : null,
                      ),
                      Divider(
                        height: 4,
                        thickness: 0,
                        color: ArgonColors.muted,
                      ),
                      Utils.buildLabeledTextField(
                        label: localText.weight,
                        controller: weightControllers[index],
                        keyboardType: TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        showAsterisk: true,
                        validator: (val) =>
                            val == null || val.isEmpty ? localText.enterWeight : null,
                      ),
                      Divider(
                        height: 4,
                        thickness: 0,
                        color: ArgonColors.muted,
                      ),
                      Utils.buildLabeledTextField(
                        label: localText.pallorIcterus,
                        controller: pallorControllers[index],
                        hintText: localText.enterDetails,
                      ),
                      Divider(
                        height: 4,
                        thickness: 0,
                        color: ArgonColors.muted,
                      ),
                      Utils.buildLabeledTextField(
                        label:localText.pedalOedema,
                        controller: oedemaControllers[index],
                        hintText: localText.enterDetails,
                      ),
                      Divider(
                        height: 4,
                        thickness: 0,
                        color: ArgonColors.muted,
                      ),
                      Utils.buildLabeledTextField(
                        label: localText.injectionTt,
                        controller: injectionControllers[index],
                        hintText: localText.enterDetails,
                      ),
                    ]),
                  ),
                ],
              ),
            );
          }),
        ),
      ),
      bottomNavigationBar: BottomActionButtons(
        leftText: localText.previous,
        leftIcon: Icons.arrow_back,
        leftColor: Colors.grey,
        onLeftPressed: () {
          if (_tabController.index > 0) {
            _tabController.animateTo(_tabController.index - 1);
          }
        },
        rightText: localText.next,
        rightIcon: Icons.arrow_forward_ios,
        rightColor: ArgonColors.primary,
        onRightPressed: () {
          bool allValid = true;

          // for (var key in _formKeys) {
          //   if (!(key.currentState?.validate() ?? false)) {
          //     allValid = false;
          //     break;
          //   }
          // }

          if (allValid) {
            if (_tabController.index < _tabController.length - 1) {
              _tabController.animateTo(_tabController.index + 1);
            }
          } else {
            Utils.showToastMessage(localText.masterPleaseFillAllMandatoryFields);
          }
        },
      ),
    );
  }

  Widget _buildPaForms(AppLocalizations localText) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: List.generate(5, (index) {
            return Theme(
              data: Theme.of(
                context,
              ).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                title: Text(
                  localText.paForm(index + 1),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                initiallyExpanded: index == 0,
                children: [
                  Form(
                    key: _paFormKeys[index],
                    child: _buildContainer([
                      Utils.buildLabeledTextField(
                        label: localText.heightOfUterus,
                        controller: paHeightControllers[index],
                        showAsterisk: true,
                        validator: (val) => val == null || val.isEmpty
                            ? localText.enterHeightOfUterus
                            : null,
                      ),
                      Divider(
                        height: 4,
                        thickness: 0,
                        color: ArgonColors.muted,
                      ),
                      Utils.buildLabeledTextField(
                        label:localText.fetalLie,
                        controller: paFetalLieControllers[index],
                        showAsterisk: true,
                        validator: (val) => val == null || val.isEmpty
                            ? localText.enterFetalLie
                            : null,
                      ),
                      Divider(
                        height: 4,
                        thickness: 0,
                        color: ArgonColors.muted,
                      ),
                      Utils.buildLabeledTextField(
                        label: localText.fetalMovement,
                        controller: paFetalMovementControllers[index],
                        showAsterisk: true,
                        validator: (val) => val == null || val.isEmpty
                            ? localText.enterFetalMovement
                            : null,
                      ),
                      Divider(
                        height: 4,
                        thickness: 0,
                        color: ArgonColors.muted,
                      ),
                      Utils.buildLabeledTextField(
                        label: localText.fhs,
                        controller: paFhsControllers[index],
                        showAsterisk: true,
                        validator: (val) =>
                            val == null || val.isEmpty ? localText.enterFhs : null,
                      ),
                      Divider(
                        height: 4,
                        thickness: 0,
                        color: ArgonColors.muted,
                      ),
                      Utils.buildLabeledTextField(
                        label:localText.pv,
                        controller: paPvControllers[index],
                        hintText: localText.enterDetails,
                      ),
                    ]),
                  ),
                ],
              ),
            );
          }),
        ),
      ),
      bottomNavigationBar: BottomActionButtons(
        leftText: localText.previous,
        leftIcon: Icons.arrow_back,
        leftColor: Colors.grey,
        onLeftPressed: () {
          if (_tabController.index > 0) {
            _tabController.animateTo(_tabController.index - 1);
          }
        },
        rightText: localText.next,
        rightIcon: Icons.arrow_forward_ios,
        rightColor: ArgonColors.primary,
        onRightPressed: () {
          // for (var key in _paFormKeys) {
          //   if (!key.currentState!.validate()) {
          //     return;
          //   }
          // }
          if (_tabController.index < _tabController.length - 1) {
            _tabController.animateTo(_tabController.index + 1);
          } else {
            Utils.showToastMessage(
              localText.masterPleaseFillAllMandatoryFields,
            );
          }
        },
      ),
    );
  }

  Widget _buildInvestigationForms(AppLocalizations localText) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: List.generate(5, (index) {
            return Theme(
              data: Theme.of(
                context,
              ).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                title: Text(
                  localText.investigationForm(index + 1),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                initiallyExpanded: index == 0,
                children: [
                  Form(
                    key: _investigationFormKeys[index],
                    child: _buildContainer([
                      /// Hb
                      Utils.buildLabeledTextField(
                        label: localText.hb,
                        controller: hbControllers[index],
                        showAsterisk: true,
                        keyboardType: TextInputType.numberWithOptions(decimal: true),
                        validator: (val) {
                          if (val == null || val.isEmpty) {
                            return localText.enterHb; // empty check
                          }

                          final double? hbValue = double.tryParse(val);
                          if (hbValue == null) {
                            return localText.hb; // invalid number
                          }

                          if (hbValue < 3.0 || hbValue > 20.0) {
                            return localText.hbRange; // range check
                          }

                          return null; // valid
                        },
                      ),

                      Divider(
                        height: 4,
                        thickness: 0,
                        color: ArgonColors.muted,
                      ),
                      Utils.buildLabeledTextField(
                        label: localText.bsl,
                        controller: bslControllers[index],
                        showAsterisk: true,
                        keyboardType: TextInputType.numberWithOptions(decimal: true),
                        validator: (val) {
                          if (val == null || val.isEmpty) {
                            return localText.enterBsl;
                          }

                          final double? bslValue = double.tryParse(val);
                          if (bslValue == null) {
                            return localText.enterBsl;
                          }

                          if (bslValue < 40 || bslValue > 500) {
                            return localText.bslRange;
                          }

                          return null; // valid
                        },
                      ),
                      Divider(
                        height: 4,
                        thickness: 0,
                        color: ArgonColors.muted,
                      ),

                      /// Urine Albumin
                      Utils.buildLabeledTextField(
                        label:localText.enterUrineAlbumin,
                        controller: urineAlbuminControllers[index],
                        hintText: localText.enterDetails,
                        validator: (val) => val == null || val.isEmpty
                            ?localText.enterUrineAlbumin
                            : null,
                      ),
                      Divider(
                        height: 4,
                        thickness: 0,
                        color: ArgonColors.muted,
                      ),

                      /// Urine Sugar
                      Utils.buildLabeledTextField(
                        label: localText.urineSugar,
                        controller: urineSugarControllers[index],
                        hintText: localText.enterUrineSugar,
                        validator: (val) => val == null || val.isEmpty
                            ? localText.enterUrineSugar
                            : null,
                      ),
                      Divider(
                        height: 4,
                        thickness: 0,
                        color: ArgonColors.muted,
                      ),

                      /// HIV
                      Utils.buildLabeledTextField(
                        label: localText.hiv,
                        controller: TextEditingController(
                          text: hivValues[index] ?? "",
                        ),
                        readOnly: true,
                        onTap: () {
                          _showRadioDialog(
                            context: context,
                            title: localText.selectHivStatus,
                            options: [
                            localText.positive,
                            localText.nonReactive,
                             localText.notReactive
                            ],
                            selectedValue: hivValues[index],
                            onSelected: (value) {
                              setState(() {
                                hivValues[index] = value;
                              });
                            },
                          );
                        },
                        validator: (val) => val == null || val.isEmpty
                            ? localText.selectHbsagStatus
                            : null,
                      ),

                      Divider(
                        height: 4,
                        thickness: 0,
                        color: ArgonColors.muted,
                      ),
                      Utils.buildLabeledTextField(
                        label:localText.hbsag,
                        controller: TextEditingController(
                          text: hbsagValues[index] ?? "",
                        ),
                        readOnly: true,
                        onTap: () {
                          _showRadioDialog(
                            context: context,
                            title:localText.selectHbsagStatus,
                            options: [
                              localText.positive,
                              localText.nonReactive,
                              localText.notReactive
                            ],
                            selectedValue: hbsagValues[index],
                            onSelected: (value) {
                              setState(() {
                                hbsagValues[index] = value;
                              });
                            },
                          );
                        },
                        validator: (val) => val == null || val.isEmpty
                            ? localText.selectHbsagStatus
                            : null,
                      ),
                      Divider(
                        height: 4,
                        thickness: 0,
                        color: ArgonColors.muted,
                      ),

                      // HCV
                      Utils.buildLabeledTextField(
                        label: localText.hcv,
                        controller: TextEditingController(
                          text: hcvValues[index] ?? "",
                        ),
                        readOnly: true,
                        onTap: () {
                          _showRadioDialog(
                            context: context,
                            title: localText.selectHcvStatus,
                            options: [
                              localText.positive,
                              localText.nonReactive,
                              localText.notReactive
                            ],
                            selectedValue: hcvValues[index],
                            onSelected: (value) {
                              setState(() {
                                hcvValues[index] = value;
                              });
                            },
                          );
                        },
                        validator: (val) => val == null || val.isEmpty
                            ? localText.selectHcvStatus
                            : null,
                      ),
                      Divider(
                        height: 4,
                        thickness: 0,
                        color: ArgonColors.muted,
                      ),

                      // Syphilis
                      Utils.buildLabeledTextField(
                        label: localText.syphilis,
                        controller: TextEditingController(
                          text: syphilisValues[index] ?? "",
                        ),
                        readOnly: true,
                        onTap: () {
                          _showRadioDialog(
                            context: context,
                            title: localText.selectSyphilisStatus,
                            options: [
                              localText.positive,
                              localText.nonReactive,
                              localText.notReactive
                            ],
                            selectedValue: syphilisValues[index],
                            onSelected: (value) {
                              setState(() {
                                syphilisValues[index] = value;
                              });
                            },
                          );
                        },
                        validator: (val) => val == null || val.isEmpty
                            ? localText.selectSyphilisStatus
                            : null,
                      ),

                      Divider(
                        height: 4,
                        thickness: 0,
                        color: ArgonColors.muted,
                      ),

                      /// Blood Group
                      Utils.buildLabeledTextField(
                        label: localText.bloodGroup,
                        controller: bloodGroupControllers[index],
                        hintText: localText.enterBloodGroup,
                        validator: (val) => val == null || val.isEmpty
                            ? localText.enterBloodGroup
                            : null,
                      ),
                      Divider(
                        height: 4,
                        thickness: 0,
                        color: ArgonColors.muted,
                      ),

                      /// Others
                      Utils.buildLabeledTextField(
                        label:localText.other,
                        controller: otherInvestigationControllers[index],
                        hintText:localText.enterDetails,
                        validator: (val) =>
                            val == null || val.isEmpty ?localText.enterDetails : null,
                      ),
                    ]),
                  ),
                ],
              ),
            );
          }),
        ),
      ),
      bottomNavigationBar: BottomActionButtons(
        leftText: localText.previous,
        leftIcon: Icons.arrow_back,
        leftColor: Colors.grey,
        onLeftPressed: () {
          if (_tabController.index > 0) {
            _tabController.animateTo(_tabController.index - 1);
          }
        },
        rightText: localText.next,
        rightIcon: Icons.arrow_forward_ios,
        rightColor: ArgonColors.primary,
        onRightPressed: () {
          // for (var key in _investigationFormKeys) {
          //   if (!key.currentState!.validate()) {
          //     return;
          //   }
          // }
          if (_tabController.index < _tabController.length - 1) {
            _tabController.animateTo(_tabController.index + 1);
          } else {
            Utils.showToastMessage(
              localText.masterPleaseFillAllMandatoryFields,
            );
          }
        },
      ),
    );
  }

  Widget _buildFindingsForm(AppLocalizations localText) {
    return Scaffold(
      body: Form(
        key: _findingsFormKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              _buildContainer([
                Utils.buildLabeledTextField(
                  label: localText.findings,
                  hintText: localText.enterFindings,
                  showAsterisk: true,
                  controller: findingsController,
                  validator: (value) =>
                  value == null || value.isEmpty ? localText.enterFindings : null,
                ),
                Divider(height: 4, thickness: 0, color: ArgonColors.muted),

                Utils.buildLabeledTextField(
                  label: localText.treatments,
                  hintText: localText.enterTreatments,
                  showAsterisk: true,
                  maxLines: 5,
                  controller: teatmentsController,
                  validator: (value) =>
                  value == null || value.isEmpty ? localText.enterTreatments : null,
                ),
                Divider(height: 4, thickness: 0, color: ArgonColors.muted),

                Utils.buildLabeledTextField(
                  label: localText.provisionalDiagnosis,
                  hintText: localText.enterProvisionalDiagnosis,
                  showAsterisk: true,
                  controller: provisionalDiagnosisController,
                  validator: (value) => value == null || value.isEmpty
                      ? localText.enterProvisionalDiagnosis
                      : null,
                ),
                Divider(height: 4, thickness: 0, color: ArgonColors.muted),
                SizedBox(height: 10),

                // Refer to Higher Center
                MultiSelectRadioForm(
                  label: localText.referToHigherCenter,
                  showAsterisk: true,
                  initialSelected: referToHigherCenterValue,
                  options: ["Yes", "No"],
                  validator: (value) =>
                  value == null || value.isEmpty ? localText.pleaseSelectReferOption : null,
                  onChanged: (value) {
                    print("✅ Selected Higher Center Value: $value");
                    setState(() {
                      referToHigherCenterValue = value; // List<String>
                      referralCenterValue = null;
                      referralOtherController.clear();
                    });
                  },
                ),

                // Show Referral Center if Yes
                if (referToHigherCenterValue?.first == "Yes") ...[
                  Divider(height: 4, thickness: 0, color: ArgonColors.muted),
                  SizedBox(height: 10),
                  MultiSelectRadioForm(
                    label: "Referral Center",
                    showAsterisk: true,
                    initialSelected: referralCenterValue,
                    options: [
                      "PHC",
                      "CHC",
                      "DH",
                      "FRU",
                      "Cancer Facility",
                      "Other please specify"
                    ],
                    validator: (value) =>
                    value == null || value.isEmpty ? localText.pleaseReferalCenter : null,
                    onChanged: (value) {
                      print("✅ Selected Referral Center: $value");
                      setState(() {
                        referralCenterValue = value;
                        referralOtherController.clear();
                      });
                    },
                  ),

                  // Show text field if Other selected
                  if (referralCenterValue?.first == "Other please specify") ...[
                    SizedBox(height: 8),
                    Utils.buildLabeledTextField(
                      label: localText.otherspecify,
                      hintText: localText.referralCenter,
                      controller: referralOtherController,
                      showAsterisk: true,
                      validator: (value) {
                        if (referralCenterValue?.first == "Other please specify" &&
                            (value == null || value.isEmpty)) {
                          return localText.pleasespecifyReferalCenter;
                        }
                        return null;
                      },
                    ),
                    Divider(height: 4, thickness: 0, color: ArgonColors.muted),
                  ],
                ],
              ]),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomActionButtons(
        leftText: localText.previous,
        leftIcon: Icons.arrow_back,
        leftColor: Colors.grey,
        onLeftPressed: () {
          if (_tabController.index > 0) {
            _tabController.animateTo(_tabController.index - 1);
          }
        },
        rightText: localText.next,
        rightIcon: Icons.arrow_forward_ios,
        rightColor: ArgonColors.primary,
        onRightPressed: () {
          if (_findingsFormKey.currentState!.validate()) {
            _tabController.animateTo(_tabController.index + 1);
          }
        },
      ),
    );
  }

  Widget _buildConfirmationForm(AppLocalizations localText) {
    return Scaffold(
      body: Form(
        key: _confirmationFormKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              _buildContainer([
                Utils.buildLabeledTextField(
                  label: localText.doctorName,
                  hintText: localText.enterDoctorName,
                  showAsterisk: true,
                  controller: doctorNameController,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return localText.enterDoctorName;
                    }
                    return null;
                  },
                ),
                Divider(height: 4, thickness: 0, color: ArgonColors.muted),

                Utils.buildLabeledTextField(
                  label: localText.place,
                  hintText: localText.enterPlace,
                  showAsterisk: true,
                  controller: placeController,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return localText.enterPlace;
                    }
                    return null;
                  },
                ),
                Divider(height: 4, thickness: 0, color: ArgonColors.muted),

                Utils.buildLabeledTextField(
                  label: localText.date,
                  showAsterisk: true,
                  controller: dateController,
                  readOnly: true,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return localText.pleaseSelectDate;
                    }
                    return null;
                  },
                ),
              ]),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomActionButtons(
        leftText: localText.previous,
        leftIcon: Icons.arrow_back,
        leftColor: Colors.grey,
        onLeftPressed: () {
          if (_tabController.index > 0) {
            _tabController.animateTo(_tabController.index - 1);
          }
        },
        rightText: localText.submit,
        rightIcon: Icons.save,
        rightColor: ArgonColors.primary,
        onRightPressed: () async {
          if (validateMandatoryFields()) {
            final formJson = buildPatientJson();
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => AncFormPreviewScreen(
                  formJson: formJson,
                  recordUniqueId: widget.patient.recordId,
                ),
              ),
            );
          }
        },
      ),
    );
  }

  Widget _buildContainer(List<Widget> children) {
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}
