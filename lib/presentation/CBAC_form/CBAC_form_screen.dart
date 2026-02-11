import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:medixcellite/presentation/CBAC_form/nurse_note_screen.dart';
import 'package:medixcellite/presentation/patient_registration/model/patientDetails.dart';
import '../../Database/Database_helper.dart';
import '../../Database/db_tables/db_tables.dart';
import '../../constants/Theme.dart';
import '../../constants/utils.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/bottom_buttons.dart';
import '../../widgets/multi_select_radio_form.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'CBAC_form_preview_screen.dart';

class CbacFormScreen extends StatefulWidget {
  final Patient patient;
  const CbacFormScreen({super.key, required this.patient});

  @override
  State<CbacFormScreen> createState() => _CbacFormScreenState();
}

class _CbacFormScreenState extends State<CbacFormScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String? selectedGender;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController sizeController = TextEditingController();
  List<Map<String, dynamic>> lesionEntries = [
    {
      "disease": null,
      "location": null,
      "side": null,
      "sizeController": TextEditingController(),
    },
  ];

  List<String>? age = [];
  List<String>? smokelessProduct = [];
  List<String>? consumeAlcohol = [];
  List<String>? measurementOfWaist = [];
  List<String>? physicalActivityMinimumInWeek = [];
  List<String>? familyHistory = [];

  List<String>? shortnessOfBreath = [];
  List<String>? coughMoreThanTwoWeeks = [];
  List<String>? feverMoreThanTwoWeeks = [];
  List<String>? difficultyInMouthOpening = [];
  List<String>? ulcerInTwoWeeks = [];
  List<String>? changeInVoice = [];
  List<String>? difficultyInSwallowing = [];
  List<String>? burningSensationInMouth = [];
  List<String>? unexprectedWeightLoss = [];
  List<String>? changeInBowelHabbit = [];
  List<String>? bleedingFromAnySiteOfBody = [];
  List<String>? typhoid = [];
  List<String>? maleria = [];
  List<String>? tbTestIfRequired = [];
  List<String>? tb = [];
  List<String>? covid = [];
  bool isAbnormal = true;

  Future<void> _loadFormData() async {
    try {
      final db = await DatabaseHelper.instance.database;
      final result = await db.query(
        DbTables.appFormSavedData,
        where: "record_unique_id = ? AND form_id = ?",
        whereArgs: [widget.patient.recordId, 288],
      );

      if (result.isNotEmpty) {
        final row = result.first;
        final decoded =
            jsonDecode(row['form_json'] as String) as Map<String, dynamic>;

        setState(() {
          age = (decoded["what_is_your_age_"] as String?)?.split(", ") ?? [];
          smokelessProduct =
              (decoded["do_you_smoke_"] as String?)?.split(", ") ?? [];
          consumeAlcohol =
              (decoded["do_you_consume_alcohol_daily_"] as String?)?.split(
                ", ",
              ) ??
              [];
          measurementOfWaist =
              (decoded["measurement_of_waist_"] as String?)?.split(", ") ?? [];
          physicalActivityMinimumInWeek =
              (decoded["physical_activity_for_minimum_150_min_in_a_week_"]
                      as String?)
                  ?.split(", ") ??
              [];
          familyHistory =
              (decoded["do_you_have_a_family_history_"] as String?)?.split(
                ", ",
              ) ??
              [];

          shortnessOfBreath =
              (decoded["shortness_of_breath_"] as String?)?.split(", ") ?? [];
          coughMoreThanTwoWeeks =
              (decoded["coughing_more_than_2_weeks_blood_in_sputum_"]
                      as String?)
                  ?.split(", ") ??
              [];
          feverMoreThanTwoWeeks =
              (decoded["fever_more_than_two_weeks_"] as String?)?.split(", ") ??
              [];
          difficultyInMouthOpening =
              (decoded["difficulty_while_opening_mouth_"] as String?)?.split(
                ", ",
              ) ??
              [];
          ulcerInTwoWeeks =
              (decoded["ulcer_in_mouth_that_has_not_healed_in_two_weeks_"]
                      as String?)
                  ?.split(", ") ??
              [];
          changeInVoice =
              (decoded["any_change_in_voice_"] as String?)?.split(", ") ?? [];
          difficultyInSwallowing =
              (decoded["difficulty_in_swallowing_"] as String?)?.split(", ") ??
              [];
          burningSensationInMouth =
              (decoded["burning_sensation_in_mouth_"] as String?)?.split(
                ", ",
              ) ??
              [];
          unexprectedWeightLoss =
              (decoded["unexpected_weightloss_and_appetite_"] as String?)
                  ?.split(", ") ??
              [];
          changeInBowelHabbit =
              (decoded["change_in_bowel_habbit_"] as String?)?.split(", ") ??
              [];
          bleedingFromAnySiteOfBody =
              (decoded["bleeding_from_any_site_of_body_"] as String?)?.split(
                ", ",
              ) ??
              [];
          typhoid = (decoded["typhoid_"] as String?)?.split(", ") ?? [];
          maleria = (decoded["maleria_"] as String?)?.split(", ") ?? [];
          tbTestIfRequired =
              (decoded["tb_test_if_required_"] as String?)?.split(", ") ?? [];
          tb = (decoded["tb_"] as String?)?.split(", ") ?? [];
          covid = (decoded["covid_"] as String?)?.split(", ") ?? [];
          isAbnormal = decoded["oral_examination_"] == "Normal" ? false : true;
          List<Map<String, dynamic>> finalData =
              jsonDecode(decoded["oral_examination_details_"]) ?? [];

          lesionEntries = finalData.reversed.map((item) {
            return {
              "disease": item["disease"],
              "location": item["location"],
              "side": item["side"],
              "sizeController": TextEditingController(
                text: item["size"],
              ), // ✅ pre-fill size
            };
          }).toList();
        });
      } else {
        //Utils.showToastMessage("No data found for record ID: ${widget.patient.recordId}");
      }
    } catch (e) {
      // Utils.showToastMessage("Error loading data: $e");
    }
  }

  void _validateAndSave() async {
    final localText = AppLocalizations.of(context)!;

    if (_formKey.currentState!.validate()) {
      try {
        List<Map<String, dynamic>> finalData = lesionEntries
            .where(
              (entry) =>
                  entry["disease"] != null ||
                  entry["location"] != null ||
                  entry["side"] != null ||
                  entry["sizeController"].text.trim().isNotEmpty,
            )
            .map((entry) {
              return {
                "disease": entry["disease"],
                "location": entry["location"],
                "side": entry["side"],
                "size": entry["sizeController"].text.trim(),
              };
            }).toList();

        print(finalData);

        final hasInternet = await Utils.isConnected();

        final formJson = {
          "patient_id":widget.patient.recordId ?? "",
          "what_is_your_age_": age?.join(', ') ?? "",
          "do_you_smoke_": smokelessProduct?.join(', ') ?? "",
          "do_you_consume_alcohol_daily_": consumeAlcohol?.join(', ') ?? "",
          "measurement_of_waist_": measurementOfWaist?.join(', ') ?? "",
          "physical_activity_for_minimum_150_min_in_a_week_":
              physicalActivityMinimumInWeek?.join(', ') ?? "",
          "do_you_have_a_family_history_": familyHistory?.join(', ') ?? "",
          "shortness_of_breath_": shortnessOfBreath?.join(', ') ?? "",
          "coughing_more_than_2_weeks_blood_in_sputum_":
              coughMoreThanTwoWeeks?.join(', ') ?? "",
          "fever_more_than_two_weeks_": feverMoreThanTwoWeeks?.join(', ') ?? "",
          "difficulty_while_opening_mouth_":
              difficultyInMouthOpening?.join(', ') ?? "",
          "ulcer_in_mouth_that_has_not_healed_in_two_weeks_":
              ulcerInTwoWeeks?.join(', ') ?? "",
          "any_change_in_voice_": changeInVoice?.join(', ') ?? "",
          "difficulty_in_swallowing_": difficultyInSwallowing?.join(', ') ?? "",
          "burning_sensation_in_mouth_":
              burningSensationInMouth?.join(', ') ?? "",
          "unexpected_weightloss_and_appetite_":
              unexprectedWeightLoss?.join(', ') ?? "",
          "change_in_bowel_habbit_": changeInBowelHabbit?.join(', ') ?? "",
          "bleeding_from_any_site_of_body_":
              bleedingFromAnySiteOfBody?.join(', ') ?? "",
          "typhoid_": typhoid?.join(', ') ?? "",
          "maleria_": maleria?.join(', ') ?? "",
          "tb_test_if_required_": tbTestIfRequired?.join(', ') ?? "",
          "tb_": tb?.join(', ') ?? "",
          "covid_": covid?.join(', ') ?? "",
          "oral_examination_": isAbnormal ? "Abnormal" : "Normal",
          "oral_examination_details_": isAbnormal ? jsonEncode(finalData) : "",
        };

        debugPrint("📄 Form JSON: ${jsonEncode(formJson)}");

        final recordUniqueId = widget.patient.recordId;

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CbacFormPreviewScreen(
              recordId: recordUniqueId,
              formData: formJson,
            ),
          ),
        );

        /* Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) =>  HomeScreen()),
        );*/
      } catch (e) {
        print("Save failed: $e");
      }
    } else {
      Utils.showToastMessage(localText.masterPleaseFillAllMandatoryFields);
    }
  }

  Future<void> _showSelectionDialog({
    required String title,
    required List<String> options,
    required Function(String) onSelected,
    String? currentValue,
  }) async {
    String? tempValue = currentValue;

    await showDialog(
      context: context,
      builder: (context) {
        final localText = AppLocalizations.of(context)!;
        return AlertDialog(
          title: Text(title),
          content: StatefulBuilder(
            builder: (context, setState) {
              return SizedBox(
                width: double.maxFinite,
                child: ListView(
                  shrinkWrap: true,
                  children: options.map((opt) {
                    return RadioListTile<String>(
                      title: Text(opt),
                      value: opt,
                      groupValue: tempValue,
                      onChanged: (val) {
                        setState(() => tempValue = val);
                      },
                    );
                  }).toList(),
                ),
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

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
   // _loadFormData();
  }

  @override
  void dispose() {
    _tabController.dispose();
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
            localText.cbacForm,
            style: const TextStyle(color: ArgonColors.white),
          ),
          bottom: TabBar(
            isScrollable: true,
            controller: _tabController,
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: [
              Tab(text: localText.riskAssessment),
              Tab(text: localText.partBForm),
              Tab(text: localText.oralExamination),
            ],
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
            _buildRiskAssessmentForm(localText),
            _buildPartBForm(localText),
            _buildOralExaminationForm(localText),
          ],
        ),
      ),
    );
  }

  Widget _buildRiskAssessmentForm(AppLocalizations localText) {
    return Scaffold(
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              _buildContainer([
                MultiSelectRadioForm(
                  label: localText.age,
                  showAsterisk: true,
                  initialSelected: age,
                  labelImage: AssetImage('asset/image/age.png'),
                  options: [
                    localText.below30,
                    localText.age30to39,
                    localText.age40to49,
                    localText.above50,
                  ],
                  validator: (value) {
                    if ((value == null || value.isEmpty) &&
                        (age == null || age!.isEmpty)) {
                      return localText.ageValidation;
                    }
                    return null;
                  },
                  onChanged: (value) {
                    setState(() {
                      age = value;
                    });
                  },
                ),
              ]),
              _buildContainer([
                MultiSelectRadioForm(
                  label: localText.smoke,
                  showAsterisk: true,
                  initialSelected: smokelessProduct,
                  labelImage: AssetImage('asset/image/lungs.png'),
                  options: [
                    localText.never,
                    localText.intermittent,
                    localText.daily,
                  ],
                  validator: (value) {
                    if ((value == null || value.isEmpty) &&
                        (smokelessProduct == null ||
                            smokelessProduct!.isEmpty)) {
                      return localText.smokeValidation;
                    }
                    return null;
                  },
                  onChanged: (value) {
                    setState(() {
                      smokelessProduct = value;
                    });
                  },
                ),
              ]),
              _buildContainer([
                MultiSelectRadioForm(
                  label: localText.alcohol,
                  showAsterisk: true,
                  initialSelected: consumeAlcohol,
                  labelImage: AssetImage('asset/image/hb.png'),
                  options: [localText.yes, localText.no, localText.daily],
                  validator: (value) {
                    if ((value == null || value.isEmpty) &&
                        (consumeAlcohol == null || consumeAlcohol!.isEmpty)) {
                      return localText.alcoholValidation;
                    }
                    return null;
                  },
                  onChanged: (value) {
                    setState(() {
                      consumeAlcohol = value;
                    });
                  },
                ),
              ]),
              _buildContainer([
                MultiSelectRadioForm(
                  label: localText.waist,
                  showAsterisk: true,
                  initialSelected: measurementOfWaist,
                  labelImage: AssetImage('asset/image/weight.png'),
                  options: [
                    localText.lessThan90,
                    localText.between90And100,
                    localText.greaterThan100,
                  ],
                  validator: (value) {
                    if ((value == null || value.isEmpty) &&
                        (measurementOfWaist == null ||
                            measurementOfWaist!.isEmpty)) {
                      return localText.waistValidation;
                    }
                    return null;
                  },
                  onChanged: (value) {
                    setState(() {
                      measurementOfWaist = value;
                    });
                  },
                ),
              ]),
              _buildContainer([
                MultiSelectRadioForm(
                  label: localText.physicalActivity,
                  showAsterisk: true,
                  initialSelected: physicalActivityMinimumInWeek,
                  labelIcon: Icons.person,
                  validator: (value) {
                    if ((value == null || value.isEmpty) &&
                        (physicalActivityMinimumInWeek == null ||
                            physicalActivityMinimumInWeek!.isEmpty)) {
                      return localText.physicalActivityValidation;
                    }
                    return null;
                  },
                  options: [
                    localText.noActivity,
                    localText.atLeast150,
                    localText.lessThan150,
                  ],
                  onChanged: (value) {
                    setState(() {
                      physicalActivityMinimumInWeek = value;
                    });
                  },
                ),
              ]),
              _buildContainer([
                MultiSelectRadioForm(
                  label: localText.familyHistory,
                  showAsterisk: true,
                  labelIcon: Icons.coronavirus,
                  initialSelected: familyHistory,
                  options: [localText.yes, localText.no],
                  validator: (value) {
                    if ((value == null || value.isEmpty) &&
                        (familyHistory == null || familyHistory!.isEmpty)) {
                      return localText.familyHistoryValidation;
                    }
                    return null;
                  },
                  onChanged: (value) {
                    setState(() {
                      familyHistory = value;
                    });
                  },
                ),
              ]),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomActionButtons(
        leftText: localText.nurseNotes,
        leftIcon: Icons.save,
        leftColor: ArgonColors.green,
        onLeftPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => NurseNoteScreen(patient: widget.patient),
            ),
          );
        },
        rightText: localText.next,
        rightIcon: Icons.arrow_forward_ios,
        rightColor: ArgonColors.primary,
        onRightPressed: () {
          if (_formKey.currentState!.validate()) {
            // All fields are valid → go to next tab
            _tabController.animateTo(1);
          } else {
            Utils.showToastMessage(
              localText.masterPleaseFillAllMandatoryFields,
            );
          }
        },
      ),
    );
  }

  Widget _buildPartBForm(AppLocalizations localText) {
    return Scaffold(
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              _buildContainer([
                Text(
                  localText.askSymptoms,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                SizedBox(height: 20),
                MultiSelectRadioForm(
                  label: localText.shortnessOfBreath,
                  showAsterisk: true,
                  initialSelected: shortnessOfBreath,
                  options: [localText.yes, localText.no],
                  validator: (value) {
                    if ((value == null || value.isEmpty) &&
                        (shortnessOfBreath == null ||
                            shortnessOfBreath!.isEmpty)) {
                      return localText.shortnessOfBreathValidation;
                    }
                    return null;
                  },
                  onChanged: (value) {
                    setState(() {
                      shortnessOfBreath = value;
                    });
                  },
                ),
                SizedBox(height: 10),
                MultiSelectRadioForm(
                  label: localText.coughing,
                  showAsterisk: true,
                  options: [localText.yes, localText.no],
                  initialSelected: coughMoreThanTwoWeeks,
                  validator: (value) {
                    if ((value == null || value.isEmpty) &&
                        (coughMoreThanTwoWeeks == null ||
                            coughMoreThanTwoWeeks!.isEmpty)) {
                      return localText.coughingValidation;
                    }
                    return null;
                  },
                  onChanged: (value) {
                    setState(() {
                      coughMoreThanTwoWeeks = value;
                    });
                  },
                ),
                SizedBox(height: 10),
                MultiSelectRadioForm(
                  label: localText.fever,
                  showAsterisk: true,
                  initialSelected: feverMoreThanTwoWeeks,
                  options: [localText.yes, localText.no],
                  validator: (value) {
                    if ((value == null || value.isEmpty) &&
                        (feverMoreThanTwoWeeks == null ||
                            feverMoreThanTwoWeeks!.isEmpty)) {
                      return localText.feverValidation;
                    }
                    return null;
                  },
                  onChanged: (value) {
                    setState(() {
                      feverMoreThanTwoWeeks = value;
                    });
                  },
                ),
                SizedBox(height: 10),

                MultiSelectRadioForm(
                  label: localText.difficultyOpeningMouthValidation,
                  showAsterisk: true,
                  initialSelected: difficultyInMouthOpening,
                  options: [localText.yes, localText.no],
                  validator: (value) {
                    if ((value == null || value.isEmpty) &&
                        (difficultyInMouthOpening == null ||
                            difficultyInMouthOpening!.isEmpty)) {
                      return localText.ulcerPatchValidation;
                    }
                    return null;
                  },
                  onChanged: (value) {
                    setState(() {
                      difficultyInMouthOpening = value;
                    });
                  },
                ),
                SizedBox(height: 10),
                MultiSelectRadioForm(
                  label: localText.ulcerPatch,
                  showAsterisk: true,
                  initialSelected: ulcerInTwoWeeks,
                  validator: (value) {
                    if ((value == null || value.isEmpty) &&
                        (ulcerInTwoWeeks == null || ulcerInTwoWeeks!.isEmpty)) {
                      return localText.ulcerPatchValidation;
                    }
                    return null;
                  },
                  options: [localText.yes, localText.no],
                  onChanged: (value) {
                    setState(() {
                      ulcerInTwoWeeks = value;
                    });
                  },
                ),
                SizedBox(height: 10),
                MultiSelectRadioForm(
                  label: localText.changeInVoice,
                  showAsterisk: true,
                  initialSelected: changeInVoice,
                  options: [localText.yes, localText.no],
                  validator: (value) {
                    if ((value == null || value.isEmpty) &&
                        (changeInVoice == null || changeInVoice!.isEmpty)) {
                      return localText.changeInVoiceValidation;
                    }
                    return null;
                  },
                  onChanged: (value) {
                    setState(() {
                      changeInVoice = value;
                    });
                  },
                ),
                SizedBox(height: 10),
                MultiSelectRadioForm(
                  label: localText.difficultySwallowing,
                  showAsterisk: true,
                  initialSelected: difficultyInSwallowing,
                  options: [localText.yes, localText.no],
                  validator: (value) {
                    if ((value == null || value.isEmpty) &&
                        (difficultyInSwallowing == null ||
                            difficultyInSwallowing!.isEmpty)) {
                      return localText.difficultySwallowingValidation;
                    }
                    return null;
                  },
                  onChanged: (value) {
                    setState(() {
                      difficultyInSwallowing = value;
                    });
                  },
                ),
                SizedBox(height: 10),
                MultiSelectRadioForm(
                  label: localText.burningSensation,
                  showAsterisk: true,
                  initialSelected: burningSensationInMouth,
                  options: [localText.yes, localText.no],
                  validator: (value) {
                    if ((value == null || value.isEmpty) &&
                        (burningSensationInMouth == null ||
                            burningSensationInMouth!.isEmpty)) {
                      return localText.burningSensationValidation;
                    }
                    return null;
                  },
                  onChanged: (value) {
                    setState(() {
                      burningSensationInMouth = value;
                    });
                  },
                ),
                SizedBox(height: 10),
                MultiSelectRadioForm(
                  label: localText.weightLoss,
                  showAsterisk: true,
                  initialSelected: unexprectedWeightLoss,
                  options: [localText.yes, localText.no],
                  validator: (value) {
                    if ((value == null || value.isEmpty) &&
                        (unexprectedWeightLoss == null ||
                            unexprectedWeightLoss!.isEmpty)) {
                      return localText.weightLossValidation;
                    }
                    return null;
                  },
                  onChanged: (value) {
                    setState(() {
                      unexprectedWeightLoss = value;
                    });
                  },
                ),
                SizedBox(height: 10),
                MultiSelectRadioForm(
                  label: localText.bowelChange,
                  showAsterisk: true,
                  initialSelected: changeInBowelHabbit,
                  validator: (value) {
                    if ((value == null || value.isEmpty) &&
                        (changeInBowelHabbit == null ||
                            changeInBowelHabbit!.isEmpty)) {
                      return localText.bowelChangeValidation;
                    }
                    return null;
                  },
                  options: [localText.yes, localText.no],
                  onChanged: (value) {
                    setState(() {
                      changeInBowelHabbit = value;
                    });
                  },
                ),
                SizedBox(height: 10),
                MultiSelectRadioForm(
                  label: localText.bleeding,
                  showAsterisk: true,
                  initialSelected: bleedingFromAnySiteOfBody,
                  options: [localText.yes, localText.no],
                  validator: (value) {
                    if ((value == null || value.isEmpty) &&
                        (bleedingFromAnySiteOfBody == null ||
                            bleedingFromAnySiteOfBody!.isEmpty)) {
                      return localText.bleedingValidation;
                    }
                    return null;
                  },
                  onChanged: (value) {
                    setState(() {
                      bleedingFromAnySiteOfBody = value;
                    });
                  },
                ),
                SizedBox(height: 10),
                Text(
                  localText.ifFeverRequiredTest,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                SizedBox(height: 20),
                MultiSelectRadioForm(
                  label: localText.typhoid,
                  showAsterisk: true,
                  initialSelected: typhoid,
                  options: [
                    localText.positive,
                    localText.negative,
                    localText.na,
                  ],
                  validator: (value) {
                    if ((value == null || value.isEmpty) &&
                        (typhoid == null || typhoid!.isEmpty)) {
                      return localText.typhoidValidation;
                    }
                    return null;
                  },
                  onChanged: (value) {
                    setState(() {
                      typhoid = value;
                    });
                  },
                ),
                SizedBox(height: 10),
                MultiSelectRadioForm(
                  label: localText.malaria,
                  showAsterisk: true,
                  initialSelected: maleria,
                  options: [
                    localText.positive,
                    localText.negative,
                    localText.na,
                  ],
                  validator: (value) {
                    if ((value == null || value.isEmpty) &&
                        (maleria == null || maleria!.isEmpty)) {
                      return localText.malariaValidation;
                    }
                    return null;
                  },
                  onChanged: (value) {
                    setState(() {
                      maleria = value;
                    });
                  },
                ),
                SizedBox(height: 10),
                MultiSelectRadioForm(
                  label: localText.tbTest,
                  showAsterisk: true,
                  initialSelected: tbTestIfRequired,
                  options: [localText.yes, localText.no],
                  validator: (value) {
                    if ((value == null || value.isEmpty) &&
                        (tbTestIfRequired == null ||
                            tbTestIfRequired!.isEmpty)) {
                      return localText.tbTestValidation;
                    }
                    return null;
                  },
                  onChanged: (value) {
                    setState(() {
                      tbTestIfRequired = value;
                    });
                  },
                ),
                SizedBox(height: 10),
                MultiSelectRadioForm(
                  label: localText.tb,
                  showAsterisk: true,
                  initialSelected: tb,
                  options: [
                    localText.positive,
                    localText.negative,
                    localText.na,
                    localText.done,
                  ],
                  validator: (value) {
                    if ((value == null || value.isEmpty) &&
                        (tb == null || tb!.isEmpty)) {
                      return localText.tbValidation;
                    }
                    return null;
                  },
                  onChanged: (value) {
                    setState(() {
                      tb = value;
                    });
                  },
                ),
                SizedBox(height: 10),
                MultiSelectRadioForm(
                  label: localText.covid,
                  showAsterisk: true,
                  initialSelected: covid,
                  options: [
                    localText.positive,
                    localText.negative,
                    localText.na,
                  ],
                  validator: (value) {
                    if ((value == null || value.isEmpty) &&
                        (covid == null || covid!.isEmpty)) {
                      return localText.covidValidation;
                    }
                    return null;
                  },
                  onChanged: (value) {
                    setState(() {
                      covid = value;
                    });
                  },
                ),
                SizedBox(height: 10),
              ]),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomActionButtons(
        leftText: localText.previous,
        leftIcon: Icons.arrow_back_ios,
        leftColor: ArgonColors.green,
        onLeftPressed: () {
          _tabController.animateTo(0);
        },
        rightText: 'Next',
        rightIcon: Icons.arrow_forward_ios,
        rightColor: ArgonColors.primary,
        onRightPressed: () {
          if (_formKey.currentState!.validate()) {
            _tabController.animateTo(2);
          } else {
            Utils.showToastMessage(
              localText.masterPleaseFillAllMandatoryFields,
            );
          }
        },
      ),
    );
  }

  Widget _buildOralExaminationForm(AppLocalizations localText) {
    return StatefulBuilder(
      builder: (context, setStateB) {
        return Scaffold(
          body: Form(
            key: _formKey,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: RadioListTile<bool>(
                          value: false,
                          groupValue: isAbnormal, // ✅ Correct binding
                          activeColor: ArgonColors.primary,
                          title: Text(localText.oralExamNormal),
                          onChanged: (val) {
                            setState(() {
                              isAbnormal = false;
                              lesionEntries.clear(); // remove abnormal forms
                            });
                          },
                        ),
                      ),
                      Expanded(
                        child: RadioListTile<bool>(
                          value: true,
                          groupValue: isAbnormal, // ✅ Correct binding
                          activeColor: ArgonColors.primary,
                          title: Text(localText.oralExamAbnormal),
                          onChanged: (val) {
                            setState(() {
                              isAbnormal = true;
                              if (lesionEntries.isEmpty) {
                                lesionEntries.add({
                                  "disease": null,
                                  "location": null,
                                  "side": null,
                                  "sizeController": TextEditingController(),
                                });
                              }
                            });
                          },
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Abnormal lesions UI
                  if (lesionEntries.isNotEmpty)
                    Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 3,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Column(
                              children: List.generate(lesionEntries.length, (
                                index,
                              ) {
                                final entry = lesionEntries[index];
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (lesionEntries.length > 1)
                                      Align(
                                        alignment: Alignment.topRight,
                                        child: IconButton(
                                          icon: const Icon(
                                            Icons.delete,
                                            color: Colors.redAccent,
                                            size: 18,
                                          ),
                                          onPressed: () {
                                            setState(() {
                                              lesionEntries.removeAt(index);
                                            });
                                          },
                                        ),
                                      ),

                                    // Disease Dropdown with validation
                                    FormField<String>(
                                      validator: (_) {
                                        return entry["disease"] == null
                                            ? localText.required
                                            : null;
                                      },
                                      autovalidateMode:
                                          AutovalidateMode.onUserInteraction,
                                      builder: (field) => Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          GestureDetector(
                                            onTap: () {
                                              _showSelectionDialog(
                                                title: localText
                                                    .oralExamSelectDisease,
                                                options: [
                                                  localText
                                                      .oralExamDiseaseLeukoplakia,
                                                  localText
                                                      .oralExamDiseaseOralCancer,
                                                  localText
                                                      .oralExamDiseaseLichenPlanus,
                                                  localText
                                                      .oralExamDiseaseCandidiasis,
                                                  localText
                                                      .oralExamDiseaseGingivitis,
                                                  localText
                                                      .oralExamDiseaseOthers,
                                                ],
                                                currentValue: entry["disease"],
                                                onSelected: (value) {
                                                  setState(
                                                    () => entry["disease"] =
                                                        value,
                                                  );
                                                  field.didChange(value);
                                                },
                                              );
                                            },
                                            child:
                                                Utils.buildLabeledDropdown<
                                                  String
                                                >(
                                                  label: localText
                                                      .oralExamSelectDisease,
                                                  labelIcon: Icons
                                                      .coronavirus_outlined,
                                                  value: entry["disease"],
                                                  showAsterisk: true,
                                                  items: [
                                                    if (entry["disease"] !=
                                                        null)
                                                      DropdownMenuItem(
                                                        value: entry["disease"],
                                                        child: Text(
                                                          entry["disease"],
                                                        ),
                                                      ),
                                                  ],
                                                  onChanged: (_) {},
                                                ),
                                          ),
                                          if (field.hasError)
                                            Padding(
                                              padding: const EdgeInsets.only(
                                                top: 6,
                                              ),
                                              child: Text(
                                                field.errorText ?? '',
                                                style: const TextStyle(
                                                  color: Colors.red,
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),

                                    const SizedBox(height: 16),

                                    // Location + Side + Size
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          localText.oralExamLesionLocation,
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Row(
                                          children: [
                                            Expanded(
                                              child: FormField<String>(
                                                validator: (_) {
                                                  return entry["location"] ==
                                                          null
                                                      ? localText.required
                                                      : null;
                                                },
                                                autovalidateMode:
                                                    AutovalidateMode
                                                        .onUserInteraction,
                                                builder: (field) => Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    GestureDetector(
                                                      onTap: () {
                                                        _showSelectionDialog(
                                                          title: localText
                                                              .oralExamSelectLesionLocation,
                                                          options: [
                                                            localText
                                                                .oralExamLocationTongue,
                                                            localText
                                                                .oralExamLocationBuccalMucosa,
                                                            localText
                                                                .oralExamLocationPalate,
                                                            localText
                                                                .oralExamLocationLip,
                                                            localText
                                                                .oralExamLocationGum,
                                                          ],
                                                          currentValue:
                                                              entry["location"],
                                                          onSelected: (value) {
                                                            setState(
                                                              () =>
                                                                  entry["location"] =
                                                                      value,
                                                            );
                                                            field.didChange(
                                                              value,
                                                            );
                                                          },
                                                        );
                                                      },
                                                      child: Container(
                                                        padding:
                                                            const EdgeInsets.symmetric(
                                                              vertical: 12,
                                                              horizontal: 8,
                                                            ),
                                                        decoration:
                                                            const BoxDecoration(
                                                              border: Border(
                                                                bottom: BorderSide(
                                                                  color: Colors
                                                                      .grey,
                                                                  width: 1,
                                                                ),
                                                              ),
                                                            ),
                                                        child: Text(
                                                          entry["location"] ??
                                                              "- None -",
                                                          style: TextStyle(
                                                            color:
                                                                entry["location"] ==
                                                                    null
                                                                ? Colors.grey
                                                                : Colors.black,
                                                            fontSize: 16,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                    if (field.hasError)
                                                      Padding(
                                                        padding:
                                                            const EdgeInsets.only(
                                                              top: 6,
                                                            ),
                                                        child: Text(
                                                          field.errorText ?? '',
                                                          style:
                                                              const TextStyle(
                                                                color:
                                                                    Colors.red,
                                                                fontSize: 12,
                                                              ),
                                                        ),
                                                      ),
                                                  ],
                                                ),
                                              ),
                                            ),

                                            const SizedBox(width: 8),

                                            Expanded(
                                              child: GestureDetector(
                                                onTap: () {
                                                  _showSelectionDialog(
                                                    title: localText
                                                        .oralExamSelectSide,
                                                    options: [
                                                      localText
                                                          .oralExamSideLeft,
                                                      localText
                                                          .oralExamSideRight,
                                                      localText
                                                          .oralExamSideNone,
                                                    ],
                                                    currentValue: entry["side"],
                                                    onSelected: (value) {
                                                      setState(
                                                        () => entry["side"] =
                                                            value,
                                                      );
                                                    },
                                                  );
                                                },
                                                child: Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        vertical: 12,
                                                        horizontal: 8,
                                                      ),
                                                  decoration:
                                                      const BoxDecoration(
                                                        border: Border(
                                                          bottom: BorderSide(
                                                            color: Colors.grey,
                                                            width: 1,
                                                          ),
                                                        ),
                                                      ),
                                                  child: Text(
                                                    entry["side"] ?? "- None -",
                                                    style: TextStyle(
                                                      color:
                                                          entry["side"] == null
                                                          ? Colors.grey
                                                          : Colors.black,
                                                      fontSize: 16,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),

                                            const SizedBox(width: 8),

                                            Expanded(
                                              child:
                                                  Utils.buildLabeledTextField(
                                                    label: localText
                                                        .oralExamSizeCm,
                                                    hintText: localText
                                                        .oralExamSizeHint,
                                                    showAsterisk: true,
                                                    controller:
                                                        entry["sizeController"],
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),

                                    const SizedBox(height: 16),

                                    if (index < lesionEntries.length - 1)
                                      Divider(
                                        color: Colors.grey.shade400,
                                        thickness: 1,
                                      ),

                                    if (index == lesionEntries.length - 1)
                                      Align(
                                        alignment: Alignment.centerRight,
                                        child: ElevatedButton.icon(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor:
                                                ArgonColors.primary,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(30),
                                            ),
                                          ),
                                          icon: Icon(
                                            Icons.add,
                                            color: Colors.white,
                                          ),
                                          label: Text(
                                            localText.addNew,
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 15,
                                            ),
                                          ),
                                          onPressed: () {
                                            if (entry["disease"] == null ||
                                                entry["location"] == null ||
                                                entry["side"] == null ||
                                                entry["sizeController"].text
                                                    .trim()
                                                    .isEmpty) {
                                              Utils.showToastMessage(
                                                localText
                                                    .oralExamFillAllBeforeAdd,
                                              );
                                              return;
                                            }

                                            setState(() {
                                              lesionEntries.add({
                                                "disease": null,
                                                "location": null,
                                                "side": null,
                                                "sizeController":
                                                    TextEditingController(),
                                              });
                                            });
                                          },
                                        ),
                                      ),
                                  ],
                                );
                              }),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          bottomNavigationBar: BottomActionButtons(
            leftText: localText.previous,
            leftIcon: Icons.arrow_back_ios,
            leftColor: ArgonColors.green,
            onLeftPressed: () {
              _tabController.animateTo(1);
            },
            rightText: localText.submit,
            rightIcon: Icons.save,
            rightColor: ArgonColors.primary,
            onRightPressed: () {
              if (_formKey.currentState!.validate()) {
                // Validate abnormal lesion entries if abnormal
                if (isAbnormal) {
                  // 🔹 First check lesionEntries
                  for (var entry in lesionEntries) {
                    if (entry["disease"] == null ||
                        entry["location"] == null ||
                        entry["side"] == null ||
                        entry["sizeController"].text.trim().isEmpty) {
                      Utils.showToastMessage(
                        localText.oralExamFillAllBeforeSubmit,
                      );
                      return;
                    }
                  }

                  // ✅ If everything is valid
                  _validateAndSave();
                } else {
                  // If isAbnormal is false → Directly call _validateAndSave
                  _validateAndSave();
                }
                _tabController.animateTo(2);
              } else {
                Utils.showToastMessage(
                  localText.masterPleaseFillAllMandatoryFields,
                );
              }
            },
          ),
        );
      },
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
