import 'package:flutter/foundation.dart';

class AppState extends ChangeNotifier {
  bool _sosActive = false;
  String _customEmergencyMessage = 'I need help! This is my current location:';
  bool _shakeEnabled = true;

  bool get sosActive => _sosActive;
  String get customEmergencyMessage => _customEmergencyMessage;
  bool get shakeEnabled => _shakeEnabled;

  void setCustomEmergencyMessage(String message) {
    _customEmergencyMessage = message;
    notifyListeners();
  }

  void setShakeEnabled(bool enabled) {
    _shakeEnabled = enabled;
    notifyListeners();
  }

  void activateSos() {
    if (_sosActive) return;
    _sosActive = true;
    notifyListeners();
  }

  void deactivateSos() {
    if (!_sosActive) return;
    _sosActive = false;
    notifyListeners();
  }
}