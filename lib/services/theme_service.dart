import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeService {
  final StreamController<String> _themeStreamController = StreamController<String>.broadcast(); //listens to multiple part of app
  late SharedPreferences prefs;
  String _currentThemeName = 'green';

  final Map<String, ThemeData> themeMap = {
    'green': ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: Colors.green), //generates compelete colours cheme based on 
      fontFamily: 'Poppins',
      scaffoldBackgroundColor: const Color(0xFFD9E5D4),
      useMaterial3: true,
    ),
    'blue': ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
      fontFamily: 'Poppins',
      scaffoldBackgroundColor: const Color(0xFFD9E5D4),
      useMaterial3: true,
    ),
    'deepPurple': ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      fontFamily: 'Poppins',
      scaffoldBackgroundColor: const Color(0xFFD9E5D4),
      useMaterial3: true,
    ),
    'red': ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: Colors.red),
      fontFamily: 'Poppins',
      scaffoldBackgroundColor: const Color(0xFFD9E5D4),
      useMaterial3: true,
    ),
  };

  Stream<String> getThemeStream() => _themeStreamController.stream;
  String get currentThemeName => _currentThemeName;
  ThemeData get currentTheme => themeMap[_currentThemeName] ?? themeMap['green']!;

  Future<void> loadTheme() async {
    prefs = await SharedPreferences.getInstance();
    _currentThemeName = prefs.getString('selectedTheme') ?? 'green';
    _themeStreamController.add(_currentThemeName);
  }

  void setTheme(String themeName) {
    _currentThemeName = themeName;
    prefs.setString('selectedTheme', themeName);
    _themeStreamController.add(themeName);
  }

  void dispose() {
    _themeStreamController.close();
  }
}
