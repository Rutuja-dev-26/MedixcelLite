import 'package:flutter/material.dart';
import '../../../constants/Theme.dart';
import '../../../l10n/app_localizations.dart';
import '../presentation/doctor_visit_form/model/Prescription.dart';

class MedicinePrescriptionWidget extends StatefulWidget {
  const MedicinePrescriptionWidget({super.key});

  @override
  State<MedicinePrescriptionWidget> createState() =>
      MedicinePrescriptionWidgetState();
}

class PrescriptionRow {
  String? drug;
  String? frequency;
  String? instruction;
  TextEditingController daysController;

  PrescriptionRow({
    required this.drug,
    required this.frequency,
    required this.daysController,
    required this.instruction,
  });

  /// Factory constructor to build from Map
  factory PrescriptionRow.fromMap(Map<String, dynamic> map) {
    return PrescriptionRow(
      drug: map['drug_name'] ?? '',
      frequency: map['frequency'] ?? '',
      // ✅ Create a controller and set its initial text
      daysController: TextEditingController(
        text: map['number_of_days']?.toString() ?? '',
      ),
      instruction: map['drug_instruction'] ?? '',
    );
  }

  /// Convert back to Map
  Map<String, dynamic> toMap() {
    return {
      'drug_name': drug ?? '',
      'frequency': frequency ?? '',
      // ✅ Return the text from controller
      'number_of_days': daysController.text,
      'drug_instruction': instruction ?? '',
    };
  }
}

class MedicinePrescriptionWidgetState
    extends State<MedicinePrescriptionWidget> {
  late List<PrescriptionRow> prescriptions = [
    PrescriptionRow(
      drug: '',
      frequency: '',
      daysController: TextEditingController(), // ✅ Create controller instance
      instruction: '',
    ),
  ];
  final List<String> frequencyOptions = [
    "0-0-1",
    "0-1-0",
    "1-0-0",
    "1-1-0",
    "1-0-1",
    "0-1-1",
    "1-1-1",
    "Every 6 Hours",
    "SOS",
  ];

  void setPrescriptionList(List<Map<String, dynamic>> newList) {
    setState(() {
      prescriptions = newList
          .map((map) => PrescriptionRow.fromMap(map))
          .toList();
    });
  }

  List<Prescription> getCollectedPrescriptions() {
    return prescriptions.map((row) {
      return Prescription(
        drug: row.drug ?? '',
        frequency: row.frequency ?? '',
        days: row.daysController.text.trim(),
        instruction: row.instruction ?? '',
      );
    }).toList();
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

  Widget _dropdownLikeField({
    required String hint,
    required String? value,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              value ?? hint,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                color: value == null ? Colors.grey : Colors.black,
              ),
            ),
          ),
          const Icon(Icons.arrow_drop_down, size: 16, color: Colors.grey),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localText = AppLocalizations.of(context)!;

    return Column(
      children: [
        // Table Header
        Table(
          border: const TableBorder(
            bottom: BorderSide(color: Colors.grey, width: 0.6),
          ),
          columnWidths: const {
            0: FlexColumnWidth(2),
            1: FlexColumnWidth(2),
            2: FlexColumnWidth(2),
            3: FlexColumnWidth(2),
          },
          children: [
            TableRow(
              children: [
                Padding(
                  padding: const EdgeInsets.all(4),
                  child: Text(
                    localText.drug,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(4),
                  child: Text(
                    localText.frequency,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(4),
                  child: Text(
                    localText.days,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(4),
                  child: Text(
                    localText.instruction,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),

        // Dynamic Rows
        Table(
          columnWidths: const {
            0: FlexColumnWidth(2),
            1: FlexColumnWidth(2),
            2: FlexColumnWidth(2),
            3: FlexColumnWidth(2),
          },
          children: prescriptions.map((row) {
            return TableRow(
              children: [
                // Drug Name
                Padding(
                  padding: const EdgeInsets.all(4),
                  child: _dropdownLikeField(
                    hint: localText.drugName,
                    value: row.drug,
                    onTap: () async {
                      final controller = TextEditingController(text: row.drug);
                      await showDialog(
                        context: context,
                        builder: (_) {
                          return AlertDialog(
                            title: Text(
                              localText.enterDrug,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            content: TextField(
                              controller: controller,
                              decoration: InputDecoration(
                                hintText: localText.enterDrug,
                                isDense: true,
                                border: InputBorder.none,
                              ),
                              style: const TextStyle(fontSize: 13),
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
                                  setState(() {
                                    row.drug = controller.text.trim();
                                  });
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
                    },
                  ),
                ),

                // Frequency
                Padding(
                  padding: const EdgeInsets.all(4),
                  child: _dropdownLikeField(
                    hint: localText.frequency,
                    value: row.frequency,
                    onTap: () {
                      _showSelectionDialog(
                        title: localText.selectFrequency,
                        options: frequencyOptions,
                        currentValue: row.frequency,
                        onSelected: (val) =>
                            setState(() => row.frequency = val),
                      );
                    },
                  ),
                ),

                // Days
                Padding(
                  padding: const EdgeInsets.all(4),
                  child: TextFormField(
                    controller: row.daysController,
                    decoration: InputDecoration(
                      hintText: localText.days,
                      hintStyle: const TextStyle(fontSize: 11),
                      isDense: true,
                      border: InputBorder.none,
                    ),
                    style: const TextStyle(fontSize: 11),
                    keyboardType: TextInputType.number,
                  ),
                ),

                // Instruction
                Padding(
                  padding: const EdgeInsets.all(4),
                  child: _dropdownLikeField(
                    hint: localText.instruction,
                    value: row.instruction,
                    onTap: () async {
                      final controller = TextEditingController(
                        text: row.instruction,
                      );
                      await showDialog(
                        context: context,
                        builder: (_) {
                          return AlertDialog(
                            title: Text(
                              localText.enterInstruction,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            content: TextField(
                              controller: controller,
                              decoration: InputDecoration(
                                hintText: localText.hintInstruction,
                                isDense: true,
                                border: InputBorder.none,
                              ),
                              style: const TextStyle(fontSize: 13),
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
                                  setState(() {
                                    row.instruction = controller.text.trim();
                                  });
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
                    },
                  ),
                ),
              ],
            );
          }).toList(),
        ),

        const SizedBox(height: 12),

        Row(
          children: [
            Image.asset(
              "asset/image/dispense.png",
              height: 24,
              width: 24,
              color: ArgonColors.primary,
            ),
            const Spacer(),
            OutlinedButton.icon(
              onPressed: () {
                setState(() {
                  prescriptions.add(
                    PrescriptionRow(
                      drug: localText.drug,
                      frequency: localText.frequency,
                      daysController:
                          TextEditingController(), // ✅ Create controller instance
                      instruction: localText.instruction,
                    ),
                  );
                });
              },
              icon: const Icon(Icons.add, color: ArgonColors.primary, size: 16),
              label: Text(
                localText.addNew,
                style: const TextStyle(
                  color: ArgonColors.primary,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                side: const BorderSide(color: ArgonColors.primary),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
