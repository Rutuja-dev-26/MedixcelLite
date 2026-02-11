import 'package:get_storage/get_storage.dart';

class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  final GetStorage _box = GetStorage();

  void saveLogin(String username, String password) {
    _box.write("username", username);
    _box.write("password", password);
    _box.write("isLoggedIn", 1);
  }

  void logout() {
    _box.write("isLoggedIn", 0);
    // Optional: also clear credentials
    // _box.remove("username");
    // _box.remove("password");
  }

  bool isLoggedIn() {
    return _box.read("isLoggedIn") == 1;
  }

  void write(String key, dynamic value) => _box.write(key, value);
  T? read<T>(String key) => _box.read<T>(key);
  void remove(String key) => _box.remove(key);
  void clear() => _box.erase();
}
