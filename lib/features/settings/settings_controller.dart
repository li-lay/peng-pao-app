import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:peng_pao_app/core/providers.dart';
import 'package:peng_pao_app/core/settings/app_settings.dart';
import 'package:peng_pao_app/core/timer/phase_config.dart';

final settingsProvider = NotifierProvider<SettingsController, AppSettings>(
  SettingsController.new,
);

class SettingsController extends Notifier<AppSettings> {
  @override
  AppSettings build() => ref.read(settingsRepositoryProvider).load();

  Future<void> updateThemeMode(ThemeMode mode) {
    return _update(state.copyWith(themeMode: mode));
  }

  Future<void> updateConfig(PhaseConfig config) {
    return _update(state.copyWith(config: config));
  }

  Future<void> setLanguage(AppLanguage language) {
    return _update(state.copyWith(language: language));
  }

  Future<void> setAutoStartNextPhase(bool enabled) {
    return _update(state.copyWith(autoStartNextPhase: enabled));
  }

  Future<void> markNotificationsPrompted() {
    return _update(state.copyWith(notificationsPrompted: true));
  }

  Future<void> resetToDefaults() => _update(
    AppSettings.defaults.copyWith(
      notificationsPrompted: state.notificationsPrompted,
    ),
  );

  Future<void> _update(AppSettings next) async {
    state = next;
    await ref.read(settingsRepositoryProvider).save(next);
  }
}
