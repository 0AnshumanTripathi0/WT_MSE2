import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthProvider extends ChangeNotifier {
  static const _kLoggedIn = 'auth_logged_in';
  static const _kEmail = 'auth_email';

  bool _initialized = false;
  bool _isLoggedIn = false;
  String _email = '';

  bool get initialized => _initialized;
  bool get isLoggedIn => _isLoggedIn;
  String get email => _email;

  Future<void> loadSession() async {
    final prefs = await SharedPreferences.getInstance();
    _isLoggedIn = prefs.getBool(_kLoggedIn) ?? false;
    _email = prefs.getString(_kEmail) ?? '';
    _initialized = true;
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    final prefs = await SharedPreferences.getInstance();
    _email = email.trim();
    _isLoggedIn = true;
    await prefs.setBool(_kLoggedIn, true);
    await prefs.setString(_kEmail, _email);
    notifyListeners();
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    _isLoggedIn = false;
    _email = '';
    await prefs.remove(_kLoggedIn);
    await prefs.remove(_kEmail);
    notifyListeners();
  }
}
