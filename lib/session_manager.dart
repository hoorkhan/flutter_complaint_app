import 'package:shared_preferences/shared_preferences.dart';

import 'constants.dart';

class SessionManager {
  static final SessionManager _instance = SessionManager._internal();
  factory SessionManager() => _instance;
  SessionManager._internal();

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }
  Future<void> saveToken(String token) async {
    await _prefs?.setString(Constants.keyToken, token);
  }
  String? getToken() {
    return _prefs?.getString(Constants.keyToken);
  }
  Future<void> removeToken() async {
    await _prefs?.remove(Constants.keyToken);
  }
  Future<void> saveUserData({
    required String userId,
    required String userName,
    required String userEmail,
    required String userRole,
  }) async {
    await _prefs?.setString(Constants.keyUserId, userId);
    await _prefs?.setString(Constants.keyUserName, userName);
    await _prefs?.setString(Constants.keyUserEmail, userEmail);
    await _prefs?.setString(Constants.keyUserRole, userRole);
  }
  String? getUserId() {
    return _prefs?.getString(Constants.keyUserId);
  }
  String? getUserName() {
    return _prefs?.getString(Constants.keyUserName);
  }
  String? getUserEmail() {
    return _prefs?.getString(Constants.keyUserEmail);
  }
  String? getUserRole() {
    return _prefs?.getString(Constants.keyUserRole);
  }
  bool isLoggedIn() {
    final token = getToken();
    return token != null && token.isNotEmpty;
  }
  bool isUser() {
    return getUserRole() == Constants.roleUser;
  }
  bool isEmployee() {

    return getUserRole()?.toUpperCase() == 'MC_EMPLOYEE';
  }
  bool isAdmin() {
    return getUserRole() == Constants.roleAdmin;
  }
  Future<void> logout() async {
    await _prefs?.clear();
  }
  String getAuthHeader() {
    final token = getToken();

    if (token == null || token.isEmpty) return '';
    return 'Bearer $token';
  }


  Future<void> ensureInit() async {
    _prefs ??= await SharedPreferences.getInstance();
  }
}