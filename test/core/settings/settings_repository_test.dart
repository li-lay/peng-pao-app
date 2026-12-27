import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:peng_pao_app/core/settings/app_settings.dart';
import 'package:peng_pao_app/core/settings/settings_repository.dart';
import 'package:peng_pao_app/core/timer/phase_config.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('load returns defaults when nothing is stored', () async {
    SharedPreferences.setMockInitialValues({});
    final repo = SettingsRepository(await SharedPreferences.getInstance());
    expect(repo.load(), AppSettings.defaults);
  });

  test('save then load round-trips every field', () async {
    SharedPreferences.setMockInitialValues({});
    final repo = SettingsRepository(await SharedPreferences.getInstance());
    final s = AppSettings(
      config: PhaseConfig(
        workMinutes: 50,
        shortBreakMinutes: 10,
        longBreakMinutes: 20,
        sessionsBeforeLongBreak: 3,
      ),
      themeMode: ThemeMode.dark,
      notificationsPrompted: true,
    );
    await repo.save(s);
    expect(repo.load(), s);
  });

  test('corrupt stored JSON falls back to defaults', () async {
    SharedPreferences.setMockInitialValues({
      SettingsRepository.storageKey: '{not json',
    });
    final repo = SettingsRepository(await SharedPreferences.getInstance());
    expect(repo.load(), AppSettings.defaults);
  });
}
