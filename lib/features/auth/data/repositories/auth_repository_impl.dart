// ignore_for_file: constant_identifier_names

import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final SharedPreferences sharedPreferences;
  static const String KEY_USER_NAME = 'user_name';
  static const String KEY_USER_ID = 'user_id';

  AuthRepositoryImpl({required this.sharedPreferences});

  @override
  Future<void> saveUserName(String name) async {
    await sharedPreferences.setString(KEY_USER_NAME, name);
  }

  @override
  Future<String?> getUserName() async {
    return sharedPreferences.getString(KEY_USER_NAME);
  }

  @override
  Future<String> getUserId() async {
    String? id = sharedPreferences.getString(KEY_USER_ID);
    if (id == null) {
      id = const Uuid().v4();
      await sharedPreferences.setString(KEY_USER_ID, id);
    }
    return id;
  }
}
