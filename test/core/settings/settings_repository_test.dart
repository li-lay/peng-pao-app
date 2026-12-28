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
    expect(repo.load().language, AppLanguage.en);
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
      language: AppLanguage.km,
      autoStartNextPhase: true,
    );
    await repo.save(s);
    expect(repo.load(), s);
  });

  test('language defaults to en and round-trips km', () async {
    SharedPreferences.setMockInitialValues({});
    final repo = SettingsRepository(await SharedPreferences.getInstance());
    expect(repo.load().language, AppLanguage.en);

    await repo.save(AppSettings.defaults.copyWith(language: AppLanguage.km));
    expect(repo.load().language, AppLanguage.km);
  });

  test('corrupt language value falls back to en', () async {
    SharedPreferences.setMockInitialValues({
      SettingsRepository.storageKey:
          '{"language":"fr","themeMode":"dark"}',
    });
    final repo = SettingsRepository(await SharedPreferences.getInstance());
    final loaded = repo.load();
    expect(loaded.language, AppLanguage.en);
    expect(loaded.themeMode, ThemeMode.dark);
  });

  test('legacy payload without a language key loads en and keeps other fields', () async {
    SharedPreferences.setMockInitialValues({
      SettingsRepository.storageKey:
          '{"themeMode":"light","notificationsPrompted":true,'
          '"config":{"workMinutes":30,"shortBreakMinutes":7,'
          '"longBreakMinutes":18,"sessionsBeforeLongBreak":3}}',
    });
    final repo = SettingsRepository(await SharedPreferences.getInstance());
    final loaded = repo.load();
    expect(loaded.language, AppLanguage.en);
    expect(loaded.themeMode, ThemeMode.light);
    expect(loaded.notificationsPrompted, isTrue);
    expect(loaded.config.workMinutes, 30);
    expect(loaded.config.shortBreakMinutes, 7);
    expect(loaded.config.longBreakMinutes, 18);
    expect(loaded.config.sessionsBeforeLongBreak, 3);
  });

  test('autoStartNextPhase defaults to false and round-trips true', () async {
    SharedPreferences.setMockInitialValues({});
    final repo = SettingsRepository(await SharedPreferences.getInstance());
    expect(repo.load().autoStartNextPhase, isFalse);

    await repo.save(AppSettings.defaults.copyWith(autoStartNextPhase: true));
    expect(repo.load().autoStartNextPhase, isTrue);

    await repo.save(AppSettings.defaults.copyWith(autoStartNextPhase: false));
    expect(repo.load().autoStartNextPhase, isFalse);
  });

  test('legacy payload without autoStartNextPhase loads false', () async {
    SharedPreferences.setMockInitialValues({
      SettingsRepository.storageKey:
          '{"themeMode":"dark","language":"km"}',
    });
    final repo = SettingsRepository(await SharedPreferences.getInstance());
    final loaded = repo.load();
    expect(loaded.autoStartNextPhase, isFalse);
    expect(loaded.themeMode, ThemeMode.dark);
    expect(loaded.language, AppLanguage.km);
  });

  test('corrupt autoStartNextPhase value falls back to false', () async {
    SharedPreferences.setMockInitialValues({
      SettingsRepository.storageKey:
          '{"autoStartNextPhase":"yes","themeMode":"light"}',
    });
    final repo = SettingsRepository(await SharedPreferences.getInstance());
    final loaded = repo.load();
    expect(loaded.autoStartNextPhase, isFalse);
    expect(loaded.themeMode, ThemeMode.light);
  });

  test('corrupt stored JSON falls back to defaults', () async {
    SharedPreferences.setMockInitialValues({
      SettingsRepository.storageKey: '{not json',
    });
    final repo = SettingsRepository(await SharedPreferences.getInstance());
    expect(repo.load(), AppSettings.defaults);
  });
}
