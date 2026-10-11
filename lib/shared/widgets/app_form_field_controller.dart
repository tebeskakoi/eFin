import 'package:flutter/material.dart';

class AppFormFieldController extends TextEditingController {
  String? _errorText;

  String? get errorText => _errorText;

  set errorText(String? value) {
    if (_errorText != value) {
      _errorText = value;
      notifyListeners();
    }
  }

  void clearError() {
    if (errorText != null) {
      errorText = null;
      notifyListeners();
    }
  }
}
