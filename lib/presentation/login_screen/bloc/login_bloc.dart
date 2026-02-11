import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medixcellite/presentation/login_screen/models/login_response.dart';
import '../../../Database/Database_helper.dart';
import '../../../Database/db_tables/db_tables.dart';
import '../../../constants/Constant.dart';
import '../../../constants/utils.dart';
import '../controller/login_controller.dart';
import '../storage/get_storage_helper.dart';
import 'login_event.dart';
import 'login_state.dart';
import 'package:get_storage/get_storage.dart';

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  final _storage = StorageService();
  final _loginController = LoginController();

  LoginBloc() : super(LoginState()) {
    on<UsernameChanged>((event, emit) {
      emit(state.copyWith(username: event.username, errorMessage: ""));
    });

    on<PasswordChanged>((event, emit) {
      emit(state.copyWith(password: event.password, errorMessage: ""));
    });

    on<LoginSubmitted>((event, emit) async {
      if (state.username.isEmpty || state.password.isEmpty) {
        emit(
          state.copyWith(errorMessage: "Username and password are required"),
        );
        return;
      }

      final db = DatabaseHelper.instance;
      emit(state.copyWith(isLoading: true, errorMessage: ""));

      if (await Utils.isConnected()) {
        try {
          final loginData = {
            "username": state.username,
            "password": state.password,
            "client_id": "35",
            "appkey": "20230705124400",
          };

          print("Sending Login Request: $loginData");

          final response = await _loginController.loginApp(loginData);

          if (response != null) {
            print("Raw Response: ${response.data}");

            final loginResponse = LoginResponse.fromJson(response.data);

            if(loginResponse.code =="000") {
              // Save to storage
              _storage.saveLogin(state.username, state.password);

              final userId = int.tryParse(loginResponse.userId ?? "0") ?? 0;

              /// 1️⃣ Insert/Update into old table (app_user_login_info)
              final existingLogin = await db.getRecordByColumn(
                DbTables.appUserLoginInfo,
                "app_user_id",
                userId,
              );

              final box = GetStorage();

              box.write(Constant.userId, userId);
              box.write(Constant.loginRes, loginResponse);

              if (existingLogin == null) {
                await db.insert(DbTables.appUserLoginInfo, {
                  "local_user_id": 0,
                  "app_user_id": userId,
                  "center_id": 0,
                  "user_type_id": 0,
                  "username": state.username,
                  "password": state.password,
                  "status": 1,
                  "isactive": 1,
                  "created_by": "system",
                  "created_dt": DateTime.now().toIso8601String(),
                });
              } else {
                print(
                  "✅ Skipped duplicate in app_user_login_info for user_id $userId",
                );
              }

              /// 2️⃣ Insert/Update into new table (app_user_info)
              final existingUser = await db.getRecordByColumn(
                DbTables.appUserInfo,
                "app_user_id",
                userId,
              );

              if (existingUser == null) {
                await db.insert(DbTables.appUserInfo, {
                  "app_user_id": userId,
                  "center_id": 0,
                  "user_type_id":
                  int.tryParse(loginResponse.data?[1] ?? "0") ?? 0,
                  "first_name": loginResponse.data?[3] ?? "",
                  "last_name": "",
                  "added_on": DateTime.now().toIso8601String(),
                  "status": 1,
                  "country": "",
                  "state": "",
                  "emp_code": loginResponse.data?[5] ?? "",
                  "zipcode": "",
                  "mmu_role_id": int.tryParse(loginResponse.data?[6] ?? "0") ??
                      0,
                  "mmu_unit_id": int.tryParse(loginResponse.data?[7] ?? "0") ??
                      0,
                  "mmu_staff_id":
                  int.tryParse(loginResponse.data?[9] ?? "0") ?? 0,
                  "user_role_id":
                  int.tryParse(loginResponse.data?[8] ?? "0") ?? 0,
                  "isactive": 1,
                  "created_by": "system",
                  "created_dt": DateTime.now().toIso8601String(),
                });
              } else {
                print(
                    " Skipped duplicate in app_user_info for user_id $userId");
              }

              /// Debugging - print both tables
              await db.printTableInfoAndData(DbTables.appUserLoginInfo);
              await db.printTableInfoAndData(DbTables.appUserInfo);

              emit(state.copyWith(isLoading: false, isSuccess: true));
            }
            else{
              emit(
                state.copyWith(isLoading: false, errorMessage: loginResponse.message),
              );
            }
          } else {
            emit(
              state.copyWith(isLoading: false, errorMessage: "Login failed"),
            );
          }
        } catch (e, stack) {
          print("❌ Exception: $e");
          print(stack);
          emit(state.copyWith(isLoading: false, errorMessage: "Login error"));
        }
      } else {
        try {
          final existingLogin = await db.queryWhere(
            DbTables.appUserLoginInfo,
            "isactive = ? AND username = ? AND password = ?",
            [1, state.username, state.password],
          );


          if (existingLogin.isNotEmpty) {
            emit(state.copyWith(isLoading: false, isSuccess: true));
          } else {
            emit(
              state.copyWith(
                isLoading: false,
                errorMessage: "Invalid Username and Password",
              ),
            );
          }
        } catch (e, stack) {
          print("❌ Exception: $e");
          print(stack);
          emit(state.copyWith(isLoading: false, errorMessage: "Login error"));
        }
      }
    });
  }
}
