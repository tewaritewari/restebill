import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsService with ChangeNotifier {
  static const String _cafeNameKey = 'cafeName';
  static const String _cafeAddressKey = 'cafeAddress';
  static const String _upiIdKey = 'upiId';

  Map<String, String> _settings = {
    'cafeName': 'Tewari Say Cheese',
    'cafeAddress': '',
    'upiId': '',
  };

  Map<String, String> get settings => _settings;

  Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _settings = {
      'cafeName': prefs.getString(_cafeNameKey) ?? 'Tewari Say Cheese',
      'cafeAddress': prefs.getString(_cafeAddressKey) ?? '',
      'upiId': prefs.getString(_upiIdKey) ?? '',
    };
    notifyListeners();
  }

  Future<void> saveCafeDetails({
    required String name,
    required String address,
    required String upiId,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_cafeNameKey, name);
    await prefs.setString(_cafeAddressKey, address);
    await prefs.setString(_upiIdKey, upiId);
    _settings = {
      'cafeName': name,
      'cafeAddress': address,
      'upiId': upiId,
    };
    notifyListeners();
  }
}
