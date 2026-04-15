import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final appLocaleProvider = NotifierProvider<AppLocaleController, Locale>(
  AppLocaleController.new,
);

class AppLocaleController extends Notifier<Locale> {
  static const _storageKey = 'app_locale_code';

  @override
  Locale build() {
    _restoreLocale();
    return const Locale('ja');
  }

  Future<void> setLocale(Locale locale) async {
    if (state.languageCode == locale.languageCode) {
      return;
    }
    state = locale;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, locale.languageCode);
  }

  Future<void> _restoreLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final languageCode = prefs.getString(_storageKey);
    if (languageCode == null || languageCode == state.languageCode) {
      return;
    }
    state = Locale(languageCode);
  }
}
