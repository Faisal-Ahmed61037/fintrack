import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum Currency { BDT, USD, EUR, GBP }

class SettingsProvider extends ChangeNotifier {
  final SharedPreferences prefs;
  ThemeMode _themeMode = ThemeMode.system;
  Currency _currency = Currency.BDT;
  bool _pinLockEnabled = false;
  String? _pinCode;

  SettingsProvider(this.prefs) {
    _loadSettings();
  }

  // ============== GETTERS ==============
  ThemeMode get themeMode => _themeMode;
  Currency get currency => _currency;
  bool get pinLockEnabled => _pinLockEnabled;
  String? get pinCode => _pinCode;

  // ============== LOAD SETTINGS ==============
  void _loadSettings() {
    final themeIndex = prefs.getInt('themeMode') ?? 0;
    _themeMode = ThemeMode.values[themeIndex];
    final currencyIndex = prefs.getInt('currency') ?? 0;
    _currency = Currency.values[currencyIndex];
    _pinLockEnabled = prefs.getBool('pinLockEnabled') ?? false;
    _pinCode = prefs.getString('pinCode');
    notifyListeners();
  }

  // ============== THEME ==============
  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    await prefs.setInt('themeMode', mode.index);
    notifyListeners();
  }

  // ============== CURRENCY ==============
  Future<void> setCurrency(Currency currency) async {
    _currency = currency;
    await prefs.setInt('currency', currency.index);
    notifyListeners();
  }

  // ============== PIN LOCK ==============
  Future<void> setPinLock(bool enabled, {String? pin}) async {
    _pinLockEnabled = enabled;
    if (enabled && pin != null) {
      _pinCode = pin;
      await prefs.setString('pinCode', pin);
    } else {
      _pinCode = null;
      await prefs.remove('pinCode');
    }
    await prefs.setBool('pinLockEnabled', enabled);
    notifyListeners();
  }

  // ============== CLEAR ALL SETTINGS ==============
  Future<void> clearAllData() async {
    // Reset to default values
    _themeMode = ThemeMode.system;
    _currency = Currency.BDT;
    _pinLockEnabled = false;
    _pinCode = null;

    // Remove all keys from SharedPreferences
    await prefs.remove('themeMode');
    await prefs.remove('currency');
    await prefs.remove('pinLockEnabled');
    await prefs.remove('pinCode');
    await prefs.remove('isLoggedIn');
    await prefs.remove('userEmail');

    notifyListeners();
  }

  // ============== GET CURRENCY SYMBOL ==============
  String getCurrencySymbol() {
    switch (_currency) {
      case Currency.BDT:
        return '৳';
      case Currency.USD:
        return '\$';
      case Currency.EUR:
        return '€';
      case Currency.GBP:
        return '£';
    }
  }
}