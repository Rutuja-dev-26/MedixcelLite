import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medixcellite/presentation/login_screen/bloc/login_bloc.dart';
import 'package:medixcellite/presentation/login_screen/bloc/login_event.dart';
import 'package:medixcellite/presentation/login_screen/bloc/login_state.dart';
import 'package:medixcellite/constants/Theme.dart';
import 'package:medixcellite/presentation/login_screen/setup_pin.dart';
import '../../Database/Database_helper.dart';
import '../../Database/db_tables/db_tables.dart';
import '../../constants/Constant.dart';
import '../../constants/utils.dart';
import 'package:local_auth/local_auth.dart';
import '../../l10n/app_localizations.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get_storage/get_storage.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _obscurePassword = true;
  String? pin = "";
  double containerWidth = 0.0;
  bool isPinSet = false, _isVisibleBiometric = false;
  final LocalAuthentication auth = LocalAuthentication();
  List<BiometricType>? _availableBiometrics;
  bool _isAuthenticating = false;
  String _authorized = 'Not Authorized';
  final List<TextEditingController> pinControllers = List.generate(
    4,
    (_) => TextEditingController(),
  );
  String errorMessage = '', _enterPin = '';
  final db = DatabaseHelper.instance;

  final box = GetStorage();
  int userId = 0;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    userId = (box.read(Constant.userId))??0;
    if (userId!=0) {
      _fetchDetails();
    } else {
      pin = (box.read(Constant.PIN) ?? '');
      containerWidth =
          (40 * pin!.length) + (20 * (pin!.length - 1)); // Dynamic width

      isPinSet = (box.read(Constant.isPinSet) ?? false);
      _isVisibleBiometric = (box.read(Constant.isBiometric) ?? false);
    }

    _checkBiometrics();
  }

  Future<void> _fetchDetails() async {
    try {

      final existingUser = await db.queryWhere(
        DbTables.appUserLoginInfo,
        "app_user_id=? AND isactive=?",
        [userId, 1],
      );

      if (existingUser.isNotEmpty) {
        final firstRow = existingUser.first;

        setState(() {
          pin = firstRow['pin'];
          containerWidth =
              (40 * pin!.length) + (20 * (pin!.length - 1)); // Dynamic width

          isPinSet = firstRow['isPinSet'] == 1 ? true : false;
          _isVisibleBiometric = firstRow['isVisibleBiometric'] == 1
              ? true
              : false; // Nullable String
        });

      }
    } catch (e) {
      print(e);
    }
  }

  void _handleError(PlatformException e) {
    print('Error: $e');
    setState(() {
      _isAuthenticating = false;
      _authorized = 'Error: ${e.message}';
    });
  }

  Future<void> _checkBiometrics() async {
    List<BiometricType> availableBiometrics = [];
    try {
      availableBiometrics = await auth.getAvailableBiometrics();
      print('availableBiometrics $availableBiometrics');
    } on PlatformException catch (e) {
      _handleError(e);
    }
    if (mounted) {
      setState(() {
        _availableBiometrics = availableBiometrics;
      });
    }
  }

  void _checkPin() {
    /*String enteredPin =
    pinControllers.map((controller) => controller.text).join();*/

    setState(() {
      if (_enterPin == '') {
        errorMessage = 'Please enter PIN';
      } else if (_enterPin == pin) {
        errorMessage = '';
        Utils.navigateToHome(context);
      } else {
        errorMessage = 'Invalid PIN';
      }
    });
  }

  Future<void> _authenticateWithBiometrics() async {
    bool authenticated = false;
    String localizedReason;

    final auth = LocalAuthentication();

    try {
      /*final List<BiometricType> availableBiometrics = await auth.getAvailableBiometrics();

      print("Available biometrics: $availableBiometrics");

      if ((availableBiometrics.contains(BiometricType.strong) && availableBiometrics.contains(BiometricType.weak)) || availableBiometrics.contains(BiometricType.fingerprint)){
        localizedReason = 'Please authenticate using your fingerprint.';
      } else if (availableBiometrics.contains(BiometricType.strong)) {
        localizedReason = 'Please authenticate using your fingerprint.';
      } else if((availableBiometrics.contains(BiometricType.weak)) || availableBiometrics.contains(BiometricType.face)) {
        localizedReason = 'Please authenticate using your face.';
      } else {
        localizedReason = 'Please authenticate using your biometric credentials.';
      }*/

      setState(() {
        _isAuthenticating = true;
        _authorized = 'Authenticating...';
      });

      authenticated = await auth.authenticate(
        localizedReason: 'Please authenticate using your fingerprint or face.',
        //localizedReason: localizedReason,//'Please authenticate using your fingerprint or face.',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true,
        ),
      );
    } on PlatformException catch (e) {
      _handleError(e);
      return;
    }
    if (mounted) {
      setState(() {
        _isAuthenticating = false;
        _authorized = authenticated ? 'Authorized' : 'Not Authorized';
      });

      if (authenticated) {
        // box.write(Constant.isPinSet, rememberme);
        Utils.navigateToHome(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final localText = AppLocalizations.of(context)!;
    return BlocProvider(
      create: (_) => LoginBloc(),
      child: Scaffold(
        backgroundColor: ArgonColors.white,
        body: SafeArea(
          child: Stack(
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(height: 180),

                    // Top banner
                    Image.asset(
                      'asset/logo/logo.png',
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                    if (isPinSet)
                      SizedBox(height: 50),

                    if (isPinSet)
                      Container(
                        width: 360,
                        decoration: BoxDecoration(
                          color: Colors.grey[50],
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              offset: Offset(0, 4),
                              blurRadius: 8,
                            ),
                          ],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(height: 10),
                            Text(
                              localText
                                  .enter4DigitPin /*'Enter your ${pin!.length} digit PIN'*/,
                              style: TextStyle(fontSize: 16),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: 20),
                            Container(
                              width: containerWidth,
                              child: PinCodeTextField(
                                appContext: context,
                                length: pin!.length,
                                onChanged: (value) {
                                  _enterPin = value;
                                },
                                pinTheme: PinTheme(
                                  shape: PinCodeFieldShape.box,
                                  borderRadius: BorderRadius.circular(8),
                                  fieldHeight: 40,
                                  fieldWidth: 40,
                                  activeFillColor: Colors.white,
                                  inactiveFillColor: Colors.white,
                                  selectedFillColor: Colors.white,
                                  activeColor: ArgonColors.blueApp,
                                  selectedColor: ArgonColors.blueApp,
                                  inactiveColor: Colors.grey,
                                ),
                                keyboardType: TextInputType.number,
                                cursorColor: ArgonColors.blueApp,
                                obscureText: true,
                                obscuringCharacter: '*',
                              ),
                            ),

                            /*Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          4,
                              (index) => Padding(
                            padding: EdgeInsets.only(right: 8.0),
                            child: _buildPinBox(pinControllers[index]),
                          ),
                        ),
                      ),*/
                            if (errorMessage.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 10),
                                child: Text(
                                  errorMessage,
                                  style: TextStyle(
                                    color: Colors.red,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                            SizedBox(height: 20),
                            TextButton(
                              onPressed: _checkPin,
                              child: Text(
                                localText.verifyPin,
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 50.0,
                                  vertical: 10.0,
                                ),
                                backgroundColor: ArgonColors.primary,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8.0),
                                ),
                              ),
                            ),
                            SizedBox(height: 20),
                            //
                            // Text(
                            //   'Forgot PIN?',
                            //   style: TextStyle(
                            //       fontSize: 16,
                            //       color: Colors.grey[600],
                            //       fontWeight: FontWeight.bold
                            //   ),
                            // ),
                            SizedBox(height: 10),
                            if (_isVisibleBiometric /*_availableBiometrics != null && _availableBiometrics!.isNotEmpty && isPinSet*/ )
                              Padding(
                                padding: const EdgeInsets.all(15.0),
                                child: Column(
                                  children: [
                                    SizedBox(
                                      width: double.infinity,
                                      child: Container(
                                        decoration: const BoxDecoration(
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black12,
                                              blurRadius: 8.0,
                                              offset: Offset(0, 4),
                                            ),
                                          ],
                                        ),
                                        child: ElevatedButton(
                                          onPressed:
                                              _authenticateWithBiometrics,
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Icon(
                                                color: Colors.white,
                                                FontAwesomeIcons.fingerprint,
                                                size: 17,
                                              ),
                                              SizedBox(width: 10),
                                              Text(
                                                localText.loginWithBiometric,
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize:
                                                      19 /*fontFamily: 'main'*/,
                                                ),
                                              ),
                                            ],
                                          ),
                                          style: ButtonStyle(
                                            backgroundColor:
                                                MaterialStateProperty.all<
                                                  Color
                                                >(ArgonColors.orangeApp),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    if (!isPinSet)

                      SizedBox(height: 100),

                    if (!isPinSet)
                      BlocConsumer<LoginBloc, LoginState>(
                        listener: (context, state) async {
                          if (state.isSuccess) {
                            /* Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (_) =>HomeScreen(showWelcome: true),
                        ),
                          );*/

                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => SetupPinPage(),
                              ),
                            );

                          } else if (state.errorMessage.isNotEmpty) {
                            Utils.showToastMessage(state.errorMessage);
                          }
                        },
                        builder: (context, state) {
                          final bloc = context.read<LoginBloc>();

                          return Column(
                            children: [
                              // Username field
                              Container(
                                decoration: BoxDecoration(
                                  color: ArgonColors.white,
                                  borderRadius: BorderRadius.circular(50),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.grey.withOpacity(
                                        0.3,
                                      ), // light grey shadow
                                      spreadRadius: 1,
                                      blurRadius: 6,
                                      offset: Offset(
                                        0,
                                        3,
                                      ), // changes position of shadow
                                    ),
                                  ],
                                ),
                                child: TextField(
                                  onChanged: (value) =>
                                      bloc.add(UsernameChanged(value.trim())),
                                  decoration: InputDecoration(
                                    hintText: localText.login_username_hint,
                                    prefixIcon: Icon(Icons.person),
                                    border: InputBorder.none,
                                    contentPadding: EdgeInsets.symmetric(
                                      vertical: 16,
                                    ),
                                  ),
                                ),
                              ),

                              SizedBox(height: 20),

                              Container(
                                decoration: BoxDecoration(
                                  color: ArgonColors.white,
                                  borderRadius: BorderRadius.circular(50),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.grey.withOpacity(0.3),
                                      spreadRadius: 1,
                                      blurRadius: 6,
                                      offset: Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: TextField(
                                  onChanged: (value) =>
                                      bloc.add(PasswordChanged(value.trim())),
                                  obscureText: _obscurePassword,
                                  decoration: InputDecoration(
                                    hintText: localText.login_password_hint,
                                    prefixIcon: Icon(Icons.vpn_key),
                                    suffixIcon: IconButton(
                                      icon: Icon(
                                        _obscurePassword
                                            ? Icons.visibility_off
                                            : Icons.visibility,
                                      ),
                                      onPressed: () {
                                        setState(() {
                                          _obscurePassword = !_obscurePassword;
                                        });
                                      },
                                    ),
                                    border: InputBorder.none,
                                    contentPadding: EdgeInsets.symmetric(
                                      vertical: 16,
                                    ),
                                  ),
                                ),
                              ),

                              SizedBox(height: 30),

                              // Login button
                              state.isLoading
                                  ? CircularProgressIndicator()
                                  : SizedBox(
                                      width: double.infinity,
                                      height: 48,
                                      child: ElevatedButton(
                                        onPressed:
                                            (state.username.isNotEmpty &&
                                                state.password.isNotEmpty)
                                            ? () => bloc.add(LoginSubmitted())
                                            : null,
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: ArgonColors.primary,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              50,
                                            ),
                                          ),
                                        ),
                                        child: Text(
                                          localText.login_button,
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ),
                                    ),
                            ],
                          );
                        },
                      ),
                    SizedBox(height: 200),

                    Text(
                      '${localText.login_powered_by} ${DateTime.now().year}',
                      style: TextStyle(fontSize: 12, color: ArgonColors.black),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
