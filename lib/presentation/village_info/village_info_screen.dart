import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:medixcellite/constants/utils.dart';
import 'package:medixcellite/presentation/home_screen/home.dart';
import 'package:medixcellite/presentation/village_info/village_info_preview_screen.dart';
import '../../Database/Database_helper.dart';
import '../../Database/db_tables/db_tables.dart';
import '../../constants/Theme.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/bottom_buttons.dart';
import '../../widgets/multi_select_radio_form.dart';
import 'package:image_picker/image_picker.dart';

import '../../widgets/number_textfield.dart';

class VillageInfoScreen extends StatefulWidget {
  const VillageInfoScreen({super.key});

  @override
  State<VillageInfoScreen> createState() => _VillageInfoScreenState();
}

class _VillageInfoScreenState extends State<VillageInfoScreen> {
  final TextEditingController blockController = TextEditingController();
  final TextEditingController currentlyRegisteredANCController =
      TextEditingController();
  final TextEditingController ancController = TextEditingController();
  final TextEditingController anmNameController = TextEditingController();
  final TextEditingController anmContactController = TextEditingController();
  final TextEditingController ashaNameController = TextEditingController();
  final TextEditingController ashaContactController = TextEditingController();
  final TextEditingController sarpanchNameController = TextEditingController();
  final TextEditingController plannedVillageController =
      TextEditingController();
  final TextEditingController villageNameController = TextEditingController();

  final TextEditingController sarpanchContactController =
      TextEditingController();
  final TextEditingController mukhiyaNameController = TextEditingController();
  final TextEditingController mukhiyaContactController =
      TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  List<String>? isThisPlannedVillage = [];

  String? selectedState;
  String? selectedDistrict;

  File? _capturedImage;
  final ImagePicker _picker = ImagePicker();

  Future<void> _loadFormData() async {
    try {
      final db = await DatabaseHelper.instance.database;
      final result = await db.query(
        DbTables.appFormSavedData,
        where: "form_id = ?",
        whereArgs: [290],
      );

      if (result.isNotEmpty) {
        final row = result.first;
        final decoded =
            jsonDecode(row['form_json'] as String) as Map<String, dynamic>;

        setState(() {
          try {
            _capturedImage = File(decoded["capture_photo"] ?? "");

            // final base64 = decoded["capture_photo_base64"];
            //
            // if (base64 != null && base64.toString().isNotEmpty) {
            //   setState(() {
            //     _capturedImageBase64 = base64;
            //   });
            // }
          } catch (e) {
            print(e);
          }
          selectedState = decoded["state"] ?? "Maharashtra";
          selectedDistrict = decoded["district"] ?? "Mumbai";
          blockController.text = decoded["block"] ?? "";
          isThisPlannedVillage =
              (decoded["is_this_Planned_village"] as String?)?.split(", ") ??
              [];
          currentlyRegisteredANCController.text =
              decoded["currently_registered_anc_in_village"] ?? "";
          anmNameController.text = decoded["name_of_anm"] ?? "";
          anmContactController.text = decoded["contact_of_anm"] ?? "";
          ashaNameController.text = decoded["name_of_asha_worker"] ?? "";
          ashaContactController.text = decoded["contact_of_asha_worker"] ?? "";
          sarpanchNameController.text = decoded["name_of_sarpanch"] ?? "";
          sarpanchContactController.text = decoded["contact_of_sarpanch"] ?? "";
          mukhiyaNameController.text = decoded["name_of_mukhiya"] ?? "";
          mukhiyaContactController.text = decoded["contact_of_mukhiya"] ?? "";
        });
      } else {
        //Utils.showToastMessage("No data found for record ID: ${widget.patient.recordId}");
      }
    } catch (e) {
      // Utils.showToastMessage("Error loading data: $e");
    }
  }

  Future<String> imageFileToBase64(File file) async {
    final bytes = await file.readAsBytes();
    return base64Encode(bytes);
  }

  Uint8List base64ToBytes(String base64String) {
    return base64Decode(base64String);
  }
  Future<void> _takePhoto() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.camera);
      if (image != null) {
        setState(() {
          _capturedImage = File(image.path);
        });
      }
    } catch (e) {
      debugPrint('Error capturing image: $e');
    }
  }
  // String? _capturedImageBase64;
  //
  // Future<void> _takePhoto() async {
  //   try {
  //     final XFile? image = await _picker.pickImage(
  //       source: ImageSource.camera,
  //       imageQuality: 70, // compress
  //       maxWidth: 1024,
  //     );
  //
  //     if (!mounted || image == null) return;
  //
  //     final file = File(image.path);
  //     final base64 = await imageFileToBase64(file);
  //
  //     setState(() {
  //       _capturedImageBase64 = base64;
  //       _capturedImage = file; // optional: preview only
  //     });
  //   } catch (e) {
  //     Utils.showToastMessage("Failed to capture image");
  //   }
  // }

  void _validateAndSave() async {
    final localText = AppLocalizations.of(context)!;

    if (_formKey.currentState!.validate()) {
      try {
        final formJson = {
          "capture_photo": _capturedImage?.path ?? "",
          // "capture_photo_base64": _capturedImageBase64 ?? "",
          "state": selectedState ?? "",
          "district": selectedDistrict ?? "",
          "block": blockController.text.trim(),
          "is_this_Planned_village": isThisPlannedVillage?.join(', ') ?? "",
          "planned_village_name": plannedVillageController.text.trim(),
          "village_name": villageNameController.text.trim(),
          "currently_registered_anc_in_village":
              currentlyRegisteredANCController.text.trim(),
          "name_of_anm": anmNameController.text.trim(),
          "contact_of_anm": anmContactController.text.trim(),
          "name_of_asha_worker": ashaNameController.text.trim(),
          "contact_of_asha_worker": ashaContactController.text.trim(),
          "name_of_sarpanch": sarpanchNameController.text.trim(),
          "contact_of_sarpanch": sarpanchContactController.text.trim(),
          "name_of_mukhiya": mukhiyaNameController.text.trim(),
          "contact_of_mukhiya": mukhiyaContactController.text.trim(),
        };
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => VillageInfoPreviewScreen(formData: formJson),
          ),
        );
      } catch (e) {
        Utils.showToastMessage("${localText.saveFailed} $e");
      }
    } else {
      Utils.showToastMessage(localText.masterPleaseFillAllMandatoryFields);
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _loadFormData();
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
            localText.villageInfo,
            style: const TextStyle(color: ArgonColors.white),
          ),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTakePhotoSection(localText),

                    _buildContainer(
                      Utils.buildLabeledDropdown<String>(
                        label: localText.state,
                        showAsterisk: true,
                        labelIcon: Icons.location_on,
                        validator: (value) {
                          if (value == null ||
                              value.isEmpty ||
                              selectedState!.isEmpty) {
                            Utils.showToastMessage(localText.selectState);

                            return localText.selectState;
                          }
                          return null;
                        },
                        value: selectedState,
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
                          DropdownMenuItem(
                            value: "Delhi",
                            child: Text("Delhi"),
                          ),
                        ],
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
                        showAsterisk: true,
                        validator: (value) {
                          if (value == null ||
                              value.isEmpty ||
                              selectedDistrict!.isEmpty) {
                            Utils.showToastMessage(localText.selectDistrict);

                            return localText.selectDistrict;
                          }
                          return null;
                        },
                        value: selectedDistrict,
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
                      ),
                    ),
                    // MultiSelectRadioForm for Planned Village
                    _buildContainer(
                      MultiSelectRadioForm(
                        label: localText.plannedVillage,
                        labelImage: AssetImage('asset/image/registration.png'),
                        options: [localText.yes, localText.no],
                        initialSelected: isThisPlannedVillage,
                        onChanged: (values) {
                          setState(() {
                            isThisPlannedVillage = values;
                          });
                        },
                      ),
                    ),
                    if (isThisPlannedVillage != null &&
                        isThisPlannedVillage!.contains(localText.yes))
                      _buildContainer(
                        Utils.buildLabeledTextField(
                          label: "Planned Village Name",
                          labelImage: AssetImage(
                            'asset/image/registration.png',
                          ),
                          controller: plannedVillageController,
                        ),
                      )
                    else if (isThisPlannedVillage != null &&
                        isThisPlannedVillage!.contains(localText.no))
                      _buildContainer(
                        Utils.buildLabeledTextField(
                          label: localText.village,
                          labelImage: AssetImage(
                            'asset/image/registration.png',
                          ),
                          controller: villageNameController,
                        ),
                      ),
                    _buildContainer(
                      Utils.buildLabeledTextField(
                        label: localText.currentlyRegisteredAnc,
                        labelImage: AssetImage('asset/image/registration.png'),
                        controller: currentlyRegisteredANCController,
                      ),
                    ),

                    // ANM
                    _buildContainer(
                      Utils.buildLabeledTextField(
                        label: localText.anmName,
                        labelImage: AssetImage('asset/image/registration.png'),
                        controller: anmNameController,
                      ),
                    ),
                    _buildContainer(
                      LabeledNumberField(
                        label: localText.anmContact,
                        maxLength: 10,
                        labelImage: AssetImage('asset/image/registration.png'),
                        controller: anmContactController,
                      ),
                    ),

                    // Asha Worker
                    _buildContainer(
                      Utils.buildLabeledTextField(
                        label: localText.ashaName,
                        labelImage: AssetImage('asset/image/registration.png'),
                        controller: ashaNameController,
                      ),
                    ),
                    _buildContainer(
                      LabeledNumberField(
                        label: localText.ashaContact,
                        maxLength: 10,
                        labelImage: AssetImage('asset/image/registration.png'),
                        controller: ashaContactController,
                      ),
                    ),

                    // Sarpanch
                    _buildContainer(
                      Utils.buildLabeledTextField(
                        label: localText.sarpanchName,
                        labelImage: AssetImage('asset/image/registration.png'),
                        controller: sarpanchNameController,
                      ),
                    ),
                    _buildContainer(
                      LabeledNumberField(
                        label: localText.sarpanchContact,
                        maxLength: 10,
                        labelImage: AssetImage('asset/image/registration.png'),
                        controller: sarpanchContactController,
                      ),
                    ),

                    // Mukhiya
                    _buildContainer(
                      Utils.buildLabeledTextField(
                        label: localText.mukhiyaName,
                        labelImage: AssetImage('asset/image/registration.png'),
                        controller: mukhiyaNameController,
                      ),
                    ),
                    _buildContainer(
                      LabeledNumberField(
                        label: localText.mukhiyaContact,
                        maxLength: 10,
                        labelImage: AssetImage('asset/image/registration.png'),
                        controller: mukhiyaContactController,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        bottomNavigationBar: BottomActionButtons(
          leftText: localText.submit,
          leftIcon: Icons.save,
          leftColor: ArgonColors.primary,
          onLeftPressed: () {
            if (_formKey.currentState!.validate()) {
              {
                _validateAndSave();
              }
            }
          },
        ),
      ),
    );
  }

  Widget _buildTakePhotoSection(AppLocalizations localText) {
    return _buildContainer(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.camera_alt, color: Colors.blueGrey),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: _takePhoto,
                child: Text(
                  localText.takePhoto,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          if (_capturedImage != null && _capturedImage!.path.isNotEmpty) ...[
          // // ✅ ONLY show image if base64 exists
          // if (_capturedImageBase64 != null &&
          //     _capturedImageBase64!.isNotEmpty) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              //user Image.memory(
              child: Image.file(
                _capturedImage!,

                // base64ToBytes(_capturedImageBase64!),
                height: 200,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          ],
        ],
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
