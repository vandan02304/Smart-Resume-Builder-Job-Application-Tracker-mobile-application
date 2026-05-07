import 'package:flutter/foundation.dart';
import '../services/hive_service.dart';

class ThemeProvider extends ChangeNotifier {
  final HiveService _hiveService = HiveService();

  bool get isDarkMode => _hiveService.isDarkMode;

  void toggleTheme() {
    _hiveService.isDarkMode = !_hiveService.isDarkMode;
    notifyListeners();
  }

  void setDarkMode(bool value) {
    _hiveService.isDarkMode = value;
    notifyListeners();
  }
}
