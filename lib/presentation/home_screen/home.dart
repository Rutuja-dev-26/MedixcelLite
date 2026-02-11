// home_page.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart' as dio;
import 'package:get_storage/get_storage.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medixcellite/constants/Theme.dart';
import 'package:medixcellite/presentation/ANC_form/ANC_screen.dart';
import 'package:medixcellite/presentation/CBAC_form/CBAC_form.dart';
import 'package:medixcellite/presentation/patient_registration/patient_registration_screen.dart';
import 'package:medixcellite/presentation/pharmacy_form/pharmacy_screen.dart';
import 'package:intl/intl.dart';
import '../../Database/Database_helper.dart';
import '../../Database/db_tables/db_tables.dart';
import '../../constants/Constant.dart';
import '../../constants/utils.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/drawer.dart';
import '../doctor_visit_form/doctor_visitform_screen.dart';
import '../login_screen/controller/login_controller.dart';
import 'models/FetchFormsRespocne.dart';
import '../login_screen/models/GetFormResponce.dart';
import '../patient_checkup_form/patient_checkup_screen.dart';
import '../village_info/village_info_screen.dart';
import 'bloc/home_bloc.dart';
import 'bloc/home_event.dart';
import 'bloc/home_state.dart';
import 'coming_soon_screen.dart';

class HomeScreen extends StatefulWidget {
  final bool showWelcome;
  const HomeScreen({Key? key, this.showWelcome = false}) : super(key: key);


  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  FetchFormsRespocne? fetchFormsResponse;

  Future<void> fetchFormsData() async {
    try {
      final box = GetStorage();
      final int userId = box.read(Constant.userId) ?? 0;

      final response = await LoginController().fetchForms({
        "added_by": userId,
      });

      if (response != null && response.statusCode == 200) {
        fetchFormsResponse =
            FetchFormsRespocne.fromJson(response.data);

        // ⬇️ INSERT INTO DB
        for (var item in fetchFormsResponse?.data ?? []) {
          await DatabaseHelper.instance.insertFormSavedData(item);
        }

        // ✅ PRINT TABLE AFTER INSERT
        await DatabaseHelper.instance
            .printTableInfoAndData(DbTables.appFormSavedData);
      }
    } catch (e) {
      print("❌ Error: $e");
    }
  }


  Future<List<GetForm>> fetchFormsFromApi() async {
    try {
      final response = await LoginController().getForms("20230705124400");
      if (response?.data == null) {
        print("⚠️ No response or empty data from API");
        return [];
      }

      final jsonData = jsonDecode(response!.data);
      if (jsonData is! Map<String, dynamic> || !jsonData.containsKey('forms')) {
        print("⚠️ Invalid JSON or missing 'forms' key");
        return [];
      }

      final formsList = jsonData['forms'];
      if (formsList is! List<dynamic>) {
        print("⚠️ 'forms' is not a list");
        return [];
      }

      final forms = formsList
          .whereType<Map<String, dynamic>>()
          .map((f) => GetForm.fromJson(f))
          .toList();

      print("📥 Parsed ${forms.length} forms, first ID: ${forms.isNotEmpty ? forms.first.formId : 'None'}");

      // Insert forms into appFormMaster table, skipping duplicates
      final dbHelper = DatabaseHelper.instance;
      final now = DateTime.now();
      final timestamp = DateFormat('yyyy-MM-dd HH:mm:ss').format(now);

      for (var form in forms) {
        final formId = int.tryParse(form.formId) ?? 0;
        // Check if form_id already exists
        final existingRecord = await dbHelper.getRecordByColumn(
          DbTables.appFormMaster,
          'form_id',
          formId,
        );

        if (existingRecord != null) {
          print("ℹ️ Skipped form ID: ${form.formId} (already exists)");
          continue; // Skip insertion if form_id exists
        }
        final box = GetStorage();
        final int userId = box.read(Constant.userId) ?? 0;
        final formData = {
          'form_id': formId,
          'category_id': form.json['form']?['category_id'] ?? 0,
          'form_name': form.name, // Assumes schema uses TEXT
          'form_json': jsonEncode(form.json),
          'added_by': userId, // Default or use app's user ID
          'added_on': timestamp,
          'status': 1, // Default status (active)
          'form_version': form.formVersion.toString(),
          'isactive': 1, // Default active
          'created_by': 'system', // Default or use app's user
          'created_dt': timestamp,
        };

        try {
          await dbHelper.insert(DbTables.appFormMaster, formData);
          print("✅ Inserted form ID: ${form.formId}");
        } catch (e) {
          print("❌ Error inserting form ID: ${form.formId}, Error: $e");
        }
      }

      // Print table structure and data
      await dbHelper.printTableInfoAndData(DbTables.appFormMaster);

      return forms;
    } catch (e) {
      print("❌ Error: $e");
      return [];
    }
  }void _printDeviceInfo() async {
    final info = await Utils.getDeviceAppInfo(1); // pass your entryId

    print("------ Device & App Info ------");
    print("Device ID        : ${info.deviceId}");
    print("App Version      : ${info.appVersion}");
    print("Case Temp ID     : ${info.caseTempId}");
    print("Record Unique ID : ${info.recordUniqueId}");
    print("Timestamp        : ${info.timestamp}");
    print("-------------------------------");
  }

  @override
  void initState() {
    super.initState();
    fetchFormsData();
    fetchFormsFromApi();
    _printDeviceInfo();
    if (widget.showWelcome) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final snackBar = SnackBar(
          content: const Text(
            'Welcome',
            style: TextStyle(color: Colors.white),
          ),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 4),
          action: SnackBarAction(
            label: 'Close',
            textColor: Colors.white,
            onPressed: () {
              ScaffoldMessenger.of(context).hideCurrentSnackBar();
            },
          ),
        );
        ScaffoldMessenger.of(context).showSnackBar(snackBar);
      });
    }
  }
  @override
  Widget build(BuildContext context) {
    final localText = AppLocalizations.of(context)!;
    final items = [
      {'title': localText.patientRegistrationForm, 'icon': 'asset/image/registration.png'},
      {'title': localText.patientCheckupForm, 'icon': 'asset/image/check-up.png'},
      {'title': localText.doctorVisitForm, 'icon': 'asset/image/doctor.png'},
      {'title': localText.pharmacyForm, 'icon': 'asset/image/pharmacy.png'},
      {'title': localText.cbacForm, 'icon': 'asset/image/cbac.png'},
      {'title': localText.ancForm, 'icon': 'asset/image/pregnant-woman.png'},
      {'title': localText.villageInfo, 'icon': 'asset/image/village.png'},
    ];
    return BlocProvider(
      create: (_) => HomeBloc()
        ..add(
          LoadHomeData(
            welcomeText: localText.welcomeHome,
            errorText: localText.failedToLoad,
          ),
        ),
      child: SafeArea(
        child: Scaffold(
          appBar: AppBar(
            backgroundColor: ArgonColors.primary,
            iconTheme: IconThemeData(color: ArgonColors.white,size: 30), // <-- makes drawer icon white
            title: Text(localText.homeTitle,style: TextStyle(color: ArgonColors.white),),
          ),
           drawer: ArgonDrawer(currentPage: localText.homeTitle),
          body: Container(
              padding: const EdgeInsets.all(12),
              child: GridView.builder(
                itemCount: items.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.1,
                ),
                itemBuilder: (context, index) {
                  final item = items[index];
                  return Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () {
                        if (index == 0) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => PatientRegistrationScreen(),
                            ),
                          );
                        }  else if (index == 1) {
                          // Patient Checkup Form
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => PatientCheckupScreen(),
                            ),
                          );
                        }
                        else if (index == 2) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => DoctorVisitformScreen(),
                            ),
                          );
                        } else if (index == 3) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => PharmacyScreen(),
                            ),
                          );
                        }else if (index == 4) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => CbacForm(),
                            ),
                          );
                        } else if (index == 5) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => AncFormScreen(),
                            ),
                          );
                        }
                        else if (index == 6) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => VillageInfoScreen(),
                            ),
                          );
                        } else {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ComingSoonScreen(title: item['title']!),
                            ),
                          );
                        }
                      },
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.asset(
                            item['icon']!,
                            height: 48,
                            width: 48,
                            fit: BoxFit.contain,
                            color: ArgonColors.primary,
                          ),
                          const SizedBox(height: 12),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Text(
                              item['title']!,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
               ),
      ),
    );
  }
}
