import 'package:flutter/material.dart';

class VaultProvider extends ChangeNotifier {
  String _savedPin =
      '1234'; // Default demo PIN (baad mein SharedPreferences/SecureStorage)
  String _enteredPin = '';
  bool _isUnlocked = false;
  bool _hasError = false;

  String get enteredPin => _enteredPin;
  bool get isUnlocked => _isUnlocked;
  bool get hasError => _hasError;

  void addDigit(String digit) {
    if (_enteredPin.length < 4) {
      _hasError = false;
      _enteredPin += digit;
      if (_enteredPin.length == 4) {
        _verifyPin();
      }
      notifyListeners();
    }
  }

  void removeDigit() {
    if (_enteredPin.isNotEmpty) {
      _hasError = false;
      _enteredPin = _enteredPin.substring(0, _enteredPin.length - 1);
      notifyListeners();
    }
  }

  void _verifyPin() {
    if (_enteredPin == _savedPin) {
      _isUnlocked = true;
      _enteredPin = '';
    } else {
      _hasError = true;
      _enteredPin = '';
    }
  }

  void lockVault() {
    _isUnlocked = false;
    _enteredPin = '';
    _hasError = false;
    notifyListeners();
  }

  void resetPin(String newPin) {
    _savedPin = newPin;
    _enteredPin = '';
    _hasError = false;
    notifyListeners();
  }
}
