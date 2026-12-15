import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthManager {
  static const String loginStatusKey = 'loginStatus';
  static const String loginTimeKey = 'loginTime';
  static const String usernameKey = 'username';
  static const String tokenKey = 'token';

  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final loggedIn = prefs.getBool(loginStatusKey) ?? false;
    final loginTimeString = prefs.getString(loginTimeKey);

    if (loggedIn && loginTimeString != null) {
      try {
        final loginTime = DateTime.parse(loginTimeString);
        const maxDuration = Duration(hours: 4);
        if (DateTime.now().difference(loginTime) > maxDuration) {
          await logout();
          return false;
        }
        return true;
      } catch (e) {
        debugPrint('Error parsing DateTime: $e');
        await logout();
      }
    }
    return false;
  }

  static Future<void> login(String username, String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(loginStatusKey, true);
    await prefs.setString(loginTimeKey, DateTime.now().toIso8601String());
    await prefs.setString(usernameKey, username);
    await prefs.setString(tokenKey, token);
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(loginStatusKey);
    await prefs.remove(loginTimeKey);
    await prefs.remove(usernameKey);
    await prefs.remove(tokenKey);
  }
}
