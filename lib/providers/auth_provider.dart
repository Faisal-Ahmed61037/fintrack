import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../database/database_helper.dart';

class AuthProvider extends ChangeNotifier {
  final SharedPreferences prefs;
  User? _currentUser;
  bool _isLoggedIn = false;

  AuthProvider(this.prefs) {
    loadAuthState();
  }

  User? get currentUser => _currentUser;
  bool get isLoggedIn => _isLoggedIn;

  // ============== LOAD AUTH STATE (PUBLIC) ==============
  Future<void> loadAuthState() async {
    _isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
    if (_isLoggedIn) {
      final String? email = prefs.getString('userEmail');
      if (email != null) {
        _currentUser = await DatabaseHelper().getUserByEmail(email);
        if (_currentUser == null) {
          _isLoggedIn = false;
          await prefs.setBool('isLoggedIn', false);
          await prefs.remove('userEmail');
        }
      } else {
        _isLoggedIn = false;
        await prefs.setBool('isLoggedIn', false);
      }
    }
    notifyListeners();
  }

  // ============== LOGIN ==============
  Future<bool> login(String email, String password) async {
    final user = await DatabaseHelper().getUserByEmail(email);
    if (user != null && user.password == password) {
      _currentUser = user;
      _isLoggedIn = true;
      await prefs.setBool('isLoggedIn', true);
      await prefs.setString('userEmail', email);
      notifyListeners();
      return true;
    }
    return false;
  }

  // ============== REGISTER ==============
  Future<void> register(User user) async {
    await DatabaseHelper().insertUser(user);
    await login(user.email, user.password);
  }

  // ============== LOGOUT ==============
  Future<void> logout() async {
    _currentUser = null;
    _isLoggedIn = false;
    await prefs.setBool('isLoggedIn', false);
    await prefs.remove('userEmail');
    notifyListeners();
  }

  // ============== UPDATE PROFILE ==============
  Future<void> updateProfile(String name, String email) async {
    if (_currentUser != null) {
      _currentUser!.name = name;
      _currentUser!.email = email;
      await DatabaseHelper().updateUser(_currentUser!);
      await prefs.setString('userEmail', email);
      notifyListeners();
    }
  }
}