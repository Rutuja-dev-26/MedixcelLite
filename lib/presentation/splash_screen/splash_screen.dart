import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Database/Database_helper.dart';
import '../../Database/db_tables/db_tables.dart';
import '../../constants/Theme.dart';
import '../../widgets/permission_screen.dart';
import '../home_screen/home.dart';
import '../login_screen/login_screen.dart';
import '../login_screen/storage/get_storage_helper.dart';
import 'bloc/splash_bloc.dart';
import 'bloc/splash_event.dart';
import 'bloc/splash_state.dart';
import 'package:get_storage/get_storage.dart';


class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late SplashBloc _splashBloc;

  @override
  void initState() {
    super.initState();
    _splashBloc = BlocProvider.of<SplashBloc>(context);
    _splashBloc.add(StartSplash());
    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   _initDb();
    // });
  }

  // Future<void> _initDb() async {
  //   final dbHelper = DatabaseHelper.instance;
  //   final db = await dbHelper.database;
  //   await DatabaseHelper.instance.database;
  //   await DatabaseHelper.instance.printTableInfoAndData(DbTables.appFormSavedData);
  //   print("Database ready: ${db.path}");
  // }


  @override
  Widget build(BuildContext context) {
    return BlocListener<SplashBloc, SplashState>(
      listener: (context, state) async {
        if (state is SplashFinished) {
          final box = GetStorage();
          final bool permissionsGranted = box.read('permissions_granted') ?? false;

          if (permissionsGranted) {
            final storage = StorageService();

            /*if (storage.isLoggedIn()) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => HomeScreen()),
              );
            } else {*/
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => LoginScreen()),
            );
            //}
          }
          else {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const PermissionsScreen()),
            );
          }
        }
      },
      child: Scaffold(
        backgroundColor: ArgonColors.white,
        body: Center(
          child: Image.asset(
            'asset/logo/logo.png',
            width: 350,
            height: 450,
          ),
        ),
      ),
    );
  }
}
