import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_storage/get_storage.dart';
import 'package:provider/provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geolocator/geolocator.dart';

import '../../constants/Theme.dart';
import '../../constants/Constant.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/drawer.dart';
import '../../provider/LocaleProvider.dart';

import 'bloc/settings_bloc.dart';
import 'bloc/settings_event.dart';
import 'bloc/settings_state.dart';

class SettingScreen extends StatefulWidget {
  const SettingScreen({super.key});

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 15,
            color: ArgonColors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 15,
            color: ArgonColors.muted,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  bool isOnlineMode = false;
  Future<bool?> _showConfirmDialog(BuildContext context) async {
    final localText = AppLocalizations.of(context)!;
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content:  Text(localText.dialog_sync_title),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child:  Text(localText.no),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child:  Text(localText.yes),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localText = AppLocalizations.of(context)!;
    final localeProvider = Provider.of<LocaleProvider>(context, listen: false);

    return BlocProvider(
      create: (_) => SettingsBloc()..add(LoadSettingsEvent()),
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: ArgonColors.primary,
          iconTheme: const IconThemeData(color: Colors.white, size: 30),
          title: Text(
            localText.settings,
            style: const TextStyle(color: Colors.white),
          ),
        ),
        drawer: ArgonDrawer(currentPage: localText.settings),

        body: BlocConsumer<SettingsBloc, SettingsState>(
          listener: (context, state) {
            if (state is SettingsError) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.message)));
            } else if (state is LocationUpdated) {
              _showLocationDialog(context, state.location, localText);
            }
          },
          builder: (context, state) {
            if (state is SettingsLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is SettingsLoaded) {
              return
                Stack(
                  children: [
                    Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 15,
                            horizontal: 16,
                          ),
                          child: ListTile(
                            leading: const Icon(
                              Icons.edit_location_alt_outlined,
                              color: ArgonColors.blueApp,
                            ),
                            title: Text(localText.update_location),
                            trailing: const Icon(Icons.arrow_forward_ios),
                            onTap: () => context.read<SettingsBloc>().add(
                              FetchLocationEvent(),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 10,
                            horizontal: 16,
                          ),
                          child: ListTile(
                            leading: const Icon(
                              Icons.install_mobile,
                              color: ArgonColors.blueApp,
                            ),
                            title: Text(localText.update_app),
                            trailing: const Icon(Icons.arrow_forward_ios),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 10,
                            horizontal: 16,
                          ),
                          child: ListTile(
                            leading: const Icon(
                              Icons.language_outlined,
                              color: ArgonColors.blueApp,
                            ),
                            title: Text(localText.change_language),
                            trailing: const Icon(Icons.arrow_forward_ios),
                            onTap: () {
                              final box = GetStorage();
                              String selectedOption='';
                              try {
                                selectedOption = box.read('selectedLanguageOption');
                              } catch(e){

                              }
                              _showLanguageDialog(
                                context,
                                selectedOption,
                                localeProvider,
                              );
                            }
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 10.0,
                            horizontal: 16.0,
                          ),
                          child: Card(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 3,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 25,
                                vertical: 10,
                              ),
                              child: Column(
                                children: [
                                  const SizedBox(height: 10),
                                  _buildInfoRow(localText.totalPatientRecords, '962'),
                                  const SizedBox(height: 5),
                                  _buildInfoRow(localText.totalPatientRecordsSynced, '962'),
                                  const SizedBox(height: 5),
                                  _buildInfoRow(localText.totalPatientRecordsUnsynced, '0'),
                                  const SizedBox(height: 5),
                                  _buildInfoRow(localText.totalFollowUpRecords, '1594'),
                                  const SizedBox(height: 5),
                                  _buildInfoRow(localText.totalFollowUpRecordsSynced, '1594'),
                                  const SizedBox(height: 10),
                                  _buildInfoRow(localText.totalFollowUpRecordsUnsynced, "0"),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Image.asset(
                        'asset/image/vector-2.png',
                        width: 250,
                        height: 250,
                        fit: BoxFit.contain,
                        opacity: const AlwaysStoppedAnimation(0.1),
                        alignment: Alignment.bottomRight,
                      ),
                    ),
                  ],
                )
/*SingleChildScrollView(
                padding: const EdgeInsets.only(
                  bottom: 70,
                ), // leave space for bottom section
                child:
                Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 15,
                        horizontal: 16,
                      ),
                      child: ListTile(
                        leading: const Icon(
                          Icons.edit_location_alt_outlined,
                          color: ArgonColors.blueApp,
                        ),
                        title: Text(localText.update_location),
                        trailing: const Icon(Icons.arrow_forward_ios),
                        onTap: () => context.read<SettingsBloc>().add(
                          FetchLocationEvent(),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 10,
                        horizontal: 16,
                      ),
                      child: ListTile(
                        leading: const Icon(
                          Icons.install_mobile,
                          color: ArgonColors.blueApp,
                        ),
                        title: Text(localText.update_app),
                        trailing: const Icon(Icons.arrow_forward_ios),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 10,
                        horizontal: 16,
                      ),
                      child: ListTile(
                        leading: const Icon(
                          Icons.language_outlined,
                          color: ArgonColors.blueApp,
                        ),
                        title: Text(localText.change_language),
                        trailing: const Icon(Icons.arrow_forward_ios),
                        onTap: () => _showLanguageDialog(
                          context,
                          state.selectedLanguage,
                          localeProvider,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 10.0,
                        horizontal: 16.0,
                      ),
                      child: Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 3,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 25,
                            vertical: 10,
                          ),
                          child: Column(
                            children: [
                              const SizedBox(height: 10),
                              _buildInfoRow(
                                localText.totalPatientRecords,
                                '962',
                              ),
                              const SizedBox(height: 5),
                              _buildInfoRow(
                                localText.totalPatientRecordsSynced,
                                '962',
                              ),
                              const SizedBox(height: 5),
                              _buildInfoRow(
                                localText.totalPatientRecordsUnsynced,
                                '0',
                              ),
                              const SizedBox(height: 5),
                              _buildInfoRow(
                                localText.totalFollowUpRecords,
                                '1594',
                              ),
                              const SizedBox(height: 5),
                              _buildInfoRow(
                                localText.totalFollowUpRecordsSynced,
                                '1594',
                              ),
                              const SizedBox(height: 10),
                              _buildInfoRow(
                                localText.totalFollowUpRecordsUnsynced,
                                "0",
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Image.asset(
                        'asset/image/vector-2.png',
                        width: 250,
                        height: 250,
                        fit: BoxFit.contain,
                        opacity: const AlwaysStoppedAnimation(0.1),
                        alignment: Alignment.bottomRight,
                      ),
                    ),
                  ],
                ),
              )*/;
            }
            return Container();
          },
        ),
        bottomNavigationBar: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border(
              top: BorderSide(color: ArgonColors.muted.withOpacity(0.3)),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              /// Left side text
              Text(
               localText.online_mode,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: isOnlineMode ? Colors.black : ArgonColors.muted,
                ),
              ),

              Row(
                children: [
                  Text(
                    isOnlineMode ? localText.real_time :localText.hotspot,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: isOnlineMode ? Colors.black : ArgonColors.muted,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Switch(
                    value: isOnlineMode,
                    activeColor: ArgonColors.primary,
                    inactiveThumbColor: ArgonColors.muted,
                    inactiveTrackColor: ArgonColors.muted.withOpacity(0.4),
                    onChanged: (value) async {
                      bool? confirm = await _showConfirmDialog(context);
                      if (confirm == true) {
                        setState(() {
                          isOnlineMode = value;
                        });
                      } else {
                        setState(() {
                          isOnlineMode = false;
                        });
                      }
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showLocationDialog(
    BuildContext parentContext,
    Position position,
    AppLocalizations localText,
  ) {
    showDialog(
      context: parentContext,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.location_on,
                  size: 40,
                  color: ArgonColors.primary,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Text(
                        localText.latitude,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    const Expanded(
                      flex: 1,
                      child: Text(
                        ":",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    Expanded(
                      flex: 5,
                      child: Text(
                        "${position.latitude}",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Text(
                        localText.longitude,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    const Expanded(
                      flex: 1,
                      child: Text(
                        ":",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    Expanded(
                      flex: 5,
                      child: Text(
                        "${position.longitude}",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Center(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      // 🔥 Tell bloc to reload settings with updated data
                      parentContext.read<SettingsBloc>().add(
                        LoadSettingsEvent(),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ArgonColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      localText.ok,
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showLanguageDialog(
    BuildContext context,
    String currentLanguage,
    LocaleProvider localeProvider,
  ) {
    final bloc = context.read<SettingsBloc>();

    String selectedOption = currentLanguage;

    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (BuildContext context) {
        final localText = AppLocalizations.of(context)!;

        return StatefulBuilder(
          builder: (context, setState) {
            return Dialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Container(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: Text(
                        localText.change_language,
                        style: TextStyle(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    Column(
                      children: [
                        ListTile(
                          leading: const Icon(
                            Icons.language_outlined,
                            color: ArgonColors.blueApp,
                          ),
                          title: Text(localText.languageEnglish),
                          trailing: selectedOption == 'english'
                              ? const Icon(
                                  Icons.check,
                                  color: ArgonColors.green,
                                )
                              : null,
                          onTap: () /*{
                            setState(() => selectedOption = 'english');
                            context.read<SettingsBloc>().add(
                              ChangeLanguageEvent('en'), // ✅ Dispatch proper event

                            );
                          }*/=>
                              setState(() => selectedOption = 'english'),
                        ),
                        ListTile(
                          leading: const Icon(
                            Icons.language_outlined,
                            color: ArgonColors.green,
                          ),
                          title: Text(localText.languageHindi),
                          trailing: selectedOption == 'hindi'
                              ? const Icon(
                                  Icons.check,
                                  color: ArgonColors.green,
                                )
                              : null,
                          onTap: () /*{
                            setState(() => selectedOption = 'hindi');
                            context.read<SettingsBloc>().add(
                              ChangeLanguageEvent('hi'), // ✅ Dispatch proper event

                            );
                          }*/=> setState(() => selectedOption = 'hindi'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: ElevatedButton(
                            onPressed: () => Navigator.pop(context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: ArgonColors.cancelRed,
                            ),
                            child: Text(
                              localText.cancel,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Flexible(
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.pop(context);
                              bloc.add(ChangeLanguageEvent(selectedOption));
                              if (selectedOption == 'hindi') {
                                localeProvider.setLocale(const Locale('hi'));
                                /*context.read<SettingsBloc>().add(
                                  ChangeLanguageEvent('hindi'), // ✅ Dispatch proper event
                                );*/
                              } else {
                                localeProvider.setLocale(const Locale('en'));
                               /* context.read<SettingsBloc>().add(
                                  ChangeLanguageEvent('english'), // ✅ Dispatch proper event
                                );*/
                              }


                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: ArgonColors.primary,
                            ),
                            child: Text(
                              localText.save,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

/*
// settings_screen.dart
import 'package:geolocator/geolocator.dart';

import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:provider/provider.dart';
import '../../constants/Theme.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/drawer.dart';
import '../../constants/Constant.dart';
import '../../provider/LocaleProvider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart'; // for .sp

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final box = GetStorage();
  String selectedLanguage = "english";

  @override
  void initState() {
    super.initState();
    selectedLanguage = box.read("selectedLanguageOption") ?? "english";
  }

  @override
  Widget build(BuildContext context) {
    final localText = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: ArgonColors.primary,
        iconTheme: const IconThemeData(color: Colors.white, size: 30),
        title: Text(
          localText.settings,
          style: const TextStyle(color: Colors.white),
        ),
      ),
      drawer: ArgonDrawer(currentPage: Constant.settings),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Change Language option
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 16),
              child: ListTile(
                leading: const Icon(Icons.edit_location_alt_outlined,
                    color: ArgonColors.blueApp),
                title: Text(localText.update_location),
                trailing:Icon( Icons.arrow_forward_ios),

                onTap: () => _showUpdateLocationOptions(context),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
              child: ListTile(
                leading: const Icon(Icons.install_mobile,
                    color: ArgonColors.blueApp),
                title: Text(localText.update_app),
                trailing:Icon( Icons.arrow_forward_ios),


              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
              child: ListTile(
                leading: const Icon(Icons.language_outlined,
                    color: ArgonColors.blueApp),
                title: Text(localText.change_language),
                trailing:Icon( Icons.arrow_forward_ios),
                */ /*Text(
                  selectedLanguage.toUpperCase()=="ENGLISH"?localText.languageEnglish:localText.languageHindi,
                  style: const TextStyle(color: ArgonColors.primary),
                ),*/ /*
                onTap: () => _showLanguageOptions(context),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10.0,horizontal: 16.0),
              child: Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 3,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
                  child: Column(
                    children: [
                      SizedBox(height: 10),
                      _buildInfoRow(localText.totalPatientRecords, '962'),
                      const SizedBox(height: 5),
                      _buildInfoRow(localText.totalPatientRecordsSynced, '962'),
                      const SizedBox(height: 5),
                      _buildInfoRow(localText.totalPatientRecordsUnsynced, '0'),
                      const SizedBox(height: 5),
                      _buildInfoRow(localText.totalFollowUpRecords, '1594'),
                      const SizedBox(height: 5),
                      _buildInfoRow(localText.totalFollowUpRecordsSynced, '1594'),
                      SizedBox(height: 10),
                      _buildInfoRow(localText.totalFollowUpRecordsUnsynced, "0")

                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 15, color: ArgonColors.black,fontWeight: FontWeight.bold)),
        Text(value, style: const TextStyle(fontSize: 15, color: ArgonColors.muted,fontWeight: FontWeight.bold)),
      ],
    );
  }
  void _showUpdateLocationOptions(BuildContext context) async {
    final localText = AppLocalizations.of(context)!;

    // Get current location dynamically
    Position position;
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Please enable location services')),
        );
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Location permission denied')),
          );
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Location permission permanently denied')),
        );
        return;
      }

      position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error getting location: $e')),
      );
      return;
    }

    final double latitude = position.latitude;
    final double longitude = position.longitude;

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Icon(Icons.location_on, size: 40, color: ArgonColors.primary),
                ),
                const SizedBox(height: 12),

                // Latitude Row
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Text(
                        localText.latitude,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                    Expanded(
                      flex: 1,
                      child: Text(
                        ":",
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    Expanded(
                      flex: 5,
                      child: Text(
                        "$latitude",
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                // Longitude Row
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Text(
                        localText.longitude,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                    Expanded(
                      flex: 1,
                      child: Text(
                        ":",
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    Expanded(
                      flex: 5,
                      child: Text(
                        "$longitude",
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),
                Center(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ArgonColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    ),
                    child: Text(
                      localText.ok,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showLanguageOptions(BuildContext context) {
    final box = GetStorage();
    String? selectedOption = box.read('selectedLanguageOption') ?? "english";

    ValueNotifier<String?> selectedOptionNotifier =
    ValueNotifier<String?>(selectedOption);

    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (BuildContext context) {
        final localText = AppLocalizations.of(context)!;
        final localeProvider =
        Provider.of<LocaleProvider>(context, listen: false);

        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Title
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Text(
                      localText.change_language,
                      style: TextStyle(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),

                  // Options
                  ValueListenableBuilder<String?>(
                    valueListenable: selectedOptionNotifier,
                    builder: (context, selected, _) {
                      return Column(
                        children: [
                          for (var option in [
                            {
                              'icon': Icons.language_outlined,
                              'color': ArgonColors.blueApp,
                              'text': localText.languageEnglish,
                              'storageKey': 'english',
                            },
                            {
                              'icon': Icons.language_outlined,
                              'color': ArgonColors.green,
                              'text': localText.languageHindi,
                              'storageKey': 'hindi',
                            },
                          ])
                            Container(
                              margin: const EdgeInsets.symmetric(vertical: 4),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: ListTile(
                                leading: Icon(
                                  option['icon'] as IconData,
                                  color: option['color'] as Color,
                                ),
                                title: Text(
                                  option['text'] as String,
                                  style: const TextStyle(fontSize: 16),
                                ),
                                trailing: (selected == option['storageKey']
                                    ? const Icon(Icons.check,
                                    color: ArgonColors.green)
                                    : null),
                                onTap: () {
                                  selectedOptionNotifier.value =
                                  option['storageKey'] as String?;
                                },
                              ),
                            ),
                        ],
                      );
                    },
                  ),

                  const SizedBox(height: 16),

                  // Buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        fit: FlexFit.loose,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: ArgonColors.primary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: Text(
                            localText.cancel,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Flexible(
                        fit: FlexFit.loose,
                        child: ElevatedButton(
                          onPressed: () {
                            if (selectedOptionNotifier.value != null) {
                              box.write('selectedLanguageOption',
                                  selectedOptionNotifier.value);

                              // Update app locale dynamically
                              if (selectedOptionNotifier.value == 'hindi') {
                                localeProvider.setLocale(const Locale('hi'));
                              } else {
                                localeProvider.setLocale(const Locale('en'));
                              }

                              setState(() {
                                selectedLanguage =
                                    selectedOptionNotifier.value ?? "english";
                              });
                            }
                            Navigator.pop(context);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: ArgonColors.primary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: Text(
                            localText.save,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );

      },
    );
  }
}
*/
