import 'dart:convert';

import 'package:peng_pao_app/core/settings/app_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsRepository {
  SettingsRepository(this._prefs);

  static const String storageKey = 'peng_pao.settings.v1';

  final SharedPreferences _prefs;

  AppSettings load() {
    final raw = _prefs.getString(storageKey);
    if (raw == null) return AppSettings.defaults;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, Object?>) return AppSettings.defaults;
      return AppSettings.fromJson(decoded);
    } on Object {
      return AppSettings.defaults;
    }
  }

  Future<void> save(AppSettings settings) async {
    await _prefs.setString(storageKey, jsonEncode(settings.toJson()));
  }
}
