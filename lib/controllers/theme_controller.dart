// lib/controllers/theme_controller.dart
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../themes/app_theme.dart';
import '../themes/app_colors.dart';

class ThemeController extends GetxController {
  static const String _themeKey = 'selected_theme';

  final _currentTheme = 'green'.obs;

  String get currentTheme => _currentTheme.value;
  ThemeData get theme => AppTheme.getThemeByName(_currentTheme.value);

  @override
  void onInit() {
    super.onInit();
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedTheme = prefs.getString(_themeKey);
      if (savedTheme != null) {
        _currentTheme.value = savedTheme;
      }
    } catch (e) {
      print('Error loading theme: $e');
    }
  }

  Future<void> setTheme(String themeName) async {
    if (_currentTheme.value == themeName) return;

    try {
      _currentTheme.value = themeName;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_themeKey, themeName);

      // Update app theme
      Get.changeTheme(AppTheme.getThemeByName(themeName));
    } catch (e) {
      print('Error saving theme: $e');
    }
  }

  // Get theme display name
  String get currentThemeDisplayName {
    switch (_currentTheme.value) {
      case 'modern_blue':
        return 'Modern Blue';
      case 'purple':
        return 'Purple';
      case 'green':
        return 'Green';
      case 'orange':
        return 'Orange';
      case 'gray':
        return 'Gray';
      case 'dark':
        return 'Dark';
      default:
        return 'Modern Blue';
    }
  }

  // Get current theme colors
  ColorTheme get currentColors {
    switch (_currentTheme.value) {
      case 'purple':
        return AppColors.purple;
      case 'green':
        return AppColors.green;
      case 'orange':
        return AppColors.orange;
      case 'gray':
        return AppColors.gray;
      case 'dark':
        return AppColors.dark;
      default:
        return AppColors.modernBlue;
    }
  }

  // Check if current theme is dark
  bool get isDarkTheme => _currentTheme.value == 'dark';

}