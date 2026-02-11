import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../constants/Theme.dart';
import '../../../constants/utils.dart';
import '../../../l10n/app_localizations.dart';
import '../../../widgets/bottom_buttons.dart';
import 'models/search_item_name.dart';

class IntendRequestScreen extends StatefulWidget {
  const IntendRequestScreen({super.key});

  @override
  State<IntendRequestScreen> createState() => _IntendRequestScreenState();
}

class _IntendRequestScreenState extends State<IntendRequestScreen> {
  final _formKey = GlobalKey<FormState>();

  String? selectedItemType;
  String? selectedItemName;
  String? selectedIndentType;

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

  DateTime? selectedDate;
  final TextEditingController totalQtyController = TextEditingController(
    text: "100",
  ); // example default
  final TextEditingController qtyController = TextEditingController();
  final TextEditingController remarkController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final localText = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: ArgonColors.primary,
        iconTheme: const IconThemeData(color: ArgonColors.white, size: 30),
        title: Text(
          localText.indentRequestForm,
          style: const TextStyle(color: ArgonColors.white),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        FormField<String>(
                          validator: (_) {
                            return selectedIndentType == null
                                ? 'Required'
                                : null;
                          },
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          builder: (field) => Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              GestureDetector(
                                onTap: () {
                                  _showSelectionDialog(
                                    title: localText.indentType,
                                    options: [
                                      localText.drug,
                                      localText.consumable,
                                      localText.equipment,
                                      localText.other,
                                    ],
                                    currentValue: selectedIndentType,
                                    onSelected: (value) {
                                      setState(
                                        () => selectedIndentType = value,
                                      );
                                      field.didChange(value);
                                    },
                                  );
                                },
                                child: Utils.buildLabeledDropdown<String>(
                                  label:localText.indentType,
                                  value: selectedIndentType,
                                  showAsterisk: true,
                                  items: [
                                    if (selectedIndentType != null)
                                      DropdownMenuItem(
                                        value: selectedIndentType,
                                        child: Text(selectedIndentType!),
                                      ),
                                  ],
                                  onChanged: (_) {},
                                ),
                              ),
                              if (field.hasError)
                                Padding(
                                  padding: const EdgeInsets.only(top: 6),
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
                        Divider(color: ArgonColors.border),
                        // Item Name
                        FormField<String>(
                          validator: (_) {
                            return selectedItemName == null ? 'Required' : null;
                          },
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          builder: (field) => Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              GestureDetector(
                                onTap: () async {
                                  final items = [
                                    "Item A",
                                    "Item B",
                                    "Item C",
                                    "Item D",
                                  ];

                                  final result = await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          SearchItemName(allItems: items),
                                    ),
                                  );

                                  if (result != null) {
                                    setState(() => selectedItemName = result);
                                    field.didChange(result);
                                  }
                                },
                                child: Utils.buildLabeledDropdown<String>(
                                  label: localText.itemName,
                                  value: selectedItemName,
                                  showAsterisk: true,
                                  items: [
                                    if (selectedItemName != null)
                                      DropdownMenuItem(
                                        value: selectedItemName,
                                        child: Text(selectedItemName!),
                                      ),
                                  ],
                                  onChanged:
                                      (
                                        _,
                                      ) {}, // disabled, GestureDetector handles tap
                                ),
                              ),
                              if (field.hasError)
                                Padding(
                                  padding: const EdgeInsets.only(top: 6),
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
                        Divider(color: ArgonColors.border),
                         SizedBox(height: 15),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            RichText(
                              text:  TextSpan(
                                text: localText.expectedDate,
                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 14,
                                ),
                                children: [
                                  TextSpan(
                                    text: "*",
                                    style: TextStyle(
                                      color: Colors.red,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            InkWell(
                              onTap: () async {
                                final DateTime? picked = await showDatePicker(
                                  context: context,
                                  initialDate:
                                      selectedDate ??
                                      DateTime.now(), // fallback if null
                                  firstDate: DateTime(2000),
                                  lastDate: DateTime(2100),
                                );
                                if (picked != null) {
                                  setState(() {
                                    selectedDate = picked;
                                  });
                                }
                              },
                              child: Text(
                                selectedDate == null
                                    ? "" // placeholder text
                                    : DateFormat(
                                        "dd-MM-yyyy",
                                      ).format(selectedDate!),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w500,
                                  color: Colors.black54,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 15),
                        Divider(color: ArgonColors.border),
                        // Quantity
                        TextFormField(
                          controller: qtyController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            label: RichText(
                              text:  TextSpan(
                                text:localText.quantity,
                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 14,
                                ),
                                children: [
                                  TextSpan(
                                    text: "*",
                                    style: TextStyle(
                                      color: Colors.red,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            border: InputBorder.none,
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return localText.pleaseEnterQuantity;
                            }
                            final int? entered = int.tryParse(value);
                            final int total =
                                int.tryParse(totalQtyController.text) ?? 0;
                            if (entered == null || entered <= 0) {
                              return localText.quantityGreaterThanZero;
                            }
                            if (entered > total) {
                              return localText.quantityExceedTotal;
                            }
                            return null;
                          },
                        ),
                        Divider(color: ArgonColors.border),

                        // Remark
                        TextFormField(
                          controller: remarkController,
                          decoration: InputDecoration(
                            label: RichText(
                              text:  TextSpan(
                                text:localText.remark,
                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 14,
                                ),
                                children: [
                                  TextSpan(
                                    text: "*",
                                    style: TextStyle(
                                      color: Colors.red,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            border: InputBorder.none,
                          ),
                          validator: (value) => value == null || value.isEmpty
                              ? localText.remarkRequired
                              : null,
                        ),
                        Divider(color: ArgonColors.border),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: BottomActionButtons(
        rightText: localText.submit,
        rightIcon: Icons.save,
        rightColor: ArgonColors.primary,
        onRightPressed: () {
          if (_formKey.currentState!.validate()) {
            ScaffoldMessenger.of(context).showSnackBar(
               SnackBar(content: Text(localText.formSubmitted)),
            );
          }
        },
      ),
    );
  }
}
