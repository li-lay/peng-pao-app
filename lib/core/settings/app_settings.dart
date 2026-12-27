import 'package:material_ui/material_ui.dart';
import 'package:peng_pao_app/core/timer/phase_config.dart';

class AppSettings {
  const AppSettings({
    required this.config,
    required this.themeMode,
    required this.notificationsPrompted,
  });

  factory AppSettings.fromJson(Map<String, Object?> json) {
    final config = json['config'];
    return AppSettings(
      config: config is Map<String, Object?>
          ? PhaseConfig.fromJson(config)
          : PhaseConfig.defaults,
      themeMode: _themeModeFromName(json['themeMode']) ?? ThemeMode.system,
      notificationsPrompted: json['notificationsPrompted'] is bool
          ? json['notificationsPrompted'] as bool
          : false,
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

  AppSettings copyWith({
    PhaseConfig? config,
    ThemeMode? themeMode,
    bool? notificationsPrompted,
  }) {
    return AppSettings(
      config: config ?? this.config,
      themeMode: themeMode ?? this.themeMode,
      notificationsPrompted: notificationsPrompted ?? this.notificationsPrompted,
    );
  }

  Map<String, Object?> toJson() {
    return {
      'config': config.toJson(),
      'themeMode': themeMode.name,
      'notificationsPrompted': notificationsPrompted,
    };
  }

  @override
  bool operator ==(Object other) {
    return other is AppSettings &&
        other.config == config &&
        other.themeMode == themeMode &&
        other.notificationsPrompted == notificationsPrompted;
  }

  @override
  int get hashCode => Object.hash(config, themeMode, notificationsPrompted);

  static ThemeMode? _themeModeFromName(Object? value) {
    for (final mode in ThemeMode.values) {
      if (mode.name == value) return mode;
    }
    return null;
  }
}
