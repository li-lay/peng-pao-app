import 'package:material_ui/material_ui.dart';
import 'package:peng_pao_app/core/timer/phase_config.dart';

enum AppLanguage { en, km }

class AppSettings {
  const AppSettings({
    required this.config,
    required this.themeMode,
    required this.notificationsPrompted,
    this.language = AppLanguage.en,
  });

  factory AppSettings.fromJson(Map<String, Object?> json) {
    final config = json['config'];
    return AppSettings(
      config: config is Map<String, Object?> ? PhaseConfig.fromJson(config) : PhaseConfig.defaults,
      themeMode: _themeModeFromName(json['themeMode']) ?? ThemeMode.system,
      notificationsPrompted: json['notificationsPrompted'] is bool
          ? json['notificationsPrompted'] as bool
          : false,
      language: _languageFromName(json['language']) ?? AppLanguage.en,
    );
  }

  static const AppSettings defaults = AppSettings(
    config: PhaseConfig.defaults,
    themeMode: ThemeMode.system,
    notificationsPrompted: false,
  );

  final PhaseConfig config;
  final ThemeMode themeMode;
  final bool notificationsPrompted;
  final AppLanguage language;

  AppSettings copyWith({
    PhaseConfig? config,
    ThemeMode? themeMode,
    bool? notificationsPrompted,
    AppLanguage? language,
  }) {
    return AppSettings(
      config: config ?? this.config,
      themeMode: themeMode ?? this.themeMode,
      notificationsPrompted: notificationsPrompted ?? this.notificationsPrompted,
      language: language ?? this.language,
    );
  }

  Map<String, Object?> toJson() {
    return {
      'config': config.toJson(),
      'themeMode': themeMode.name,
      'notificationsPrompted': notificationsPrompted,
      'language': language.name,
    };
  }

  @override
  bool operator ==(Object other) {
    return other is AppSettings &&
        other.config == config &&
        other.themeMode == themeMode &&
        other.notificationsPrompted == notificationsPrompted &&
        other.language == language;
  }

  @override
  int get hashCode =>
      Object.hash(config, themeMode, notificationsPrompted, language);

  static ThemeMode? _themeModeFromName(Object? value) {
    for (final mode in ThemeMode.values) {
      if (mode.name == value) return mode;
    }
    return null;
  }

  static AppLanguage? _languageFromName(Object? value) {
    for (final language in AppLanguage.values) {
      if (language.name == value) return language;
    }
    return null;
  }
}
