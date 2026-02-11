import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:medixcellite/presentation/splash_screen/bloc/splash_bloc.dart';
import 'package:medixcellite/presentation/splash_screen/splash_screen.dart';
import 'package:medixcellite/provider/LocaleProvider.dart';
import 'Database/Database_helper.dart';
import 'Database/db_tables/db_tables.dart';
import 'constants/Theme.dart';
import 'l10n/app_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:get_storage/get_storage.dart';

void main() async{
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();
  final dbHelper = DatabaseHelper.instance;
  final db = await dbHelper.database;
  await DatabaseHelper.instance.database;
  await DatabaseHelper.instance.printTableInfoAndData(DbTables.appFormSavedData);
  print("Database ready: ${db.path}");

  runApp(
    ChangeNotifierProvider(
      create: (_) => LocaleProvider(),
      child:  MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<LocaleProvider>(context);
    return ScreenUtilInit(
      designSize: Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      child: MaterialApp(
        title: 'Medixcel Lite',
        theme: ThemeData(
          fontFamily: 'OpenSans',
          scaffoldBackgroundColor: ArgonColors.white,
          primaryColor: ArgonColors.blueApp,
          indicatorColor: ArgonColors.blueApp,
          radioTheme: RadioThemeData(
            fillColor: MaterialStateProperty.resolveWith((states) {
              if (states.contains(MaterialState.selected)) {
                return ArgonColors.blueApp; // Color when selected
              }
              return Colors.grey; // Color when unselected
            }),
          ),
          progressIndicatorTheme: ProgressIndicatorThemeData(
            color: ArgonColors.blueApp, // Set your desired color here
          ),
          inputDecorationTheme: InputDecorationTheme(
            focusColor: ArgonColors.blueApp,
          ),
          colorScheme: ColorScheme.light(primary: ArgonColors.blueApp),
        ),
        debugShowCheckedModeBanner: false,
        locale: provider.locale,
        supportedLocales: const [
          Locale('en'),
          Locale('hi'),
        ],
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: BlocProvider(
          create: (_) => SplashBloc(),
          child: const SplashScreen(),
        ),
      ),
    );
  }


}

