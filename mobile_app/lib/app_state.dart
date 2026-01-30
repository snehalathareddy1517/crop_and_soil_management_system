import 'package:flutter/material.dart';

class AppState {
  static String currentLocale = 'en';
  static ValueNotifier<String> localeNotifier = ValueNotifier('en');

  static void changeLocale(String newLocale) {
    currentLocale = newLocale;
    localeNotifier.value = newLocale;
  }
}
