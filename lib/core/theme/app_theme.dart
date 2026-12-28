import 'package:material_ui/material_ui.dart';

class AppTheme {
  const AppTheme._();

  static const Color _black = Color(0xFF000000);
  static const Color _white = Color(0xFFFFFFFF);

  static const List<String> fontFamilyFallback = ['NotoSansKhmer'];

  static ThemeData dark() {
    const scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: _white,
      onPrimary: _black,
      secondary: _white,
      onSecondary: _black,
      tertiary: Color(0xFFB3B3B3),
      onTertiary: _black,
      error: Color(0xFFFFB4AB),
      onError: Color(0xFF690005),
      errorContainer: Color(0xFF93000A),
      onErrorContainer: Color(0xFFFFDAD6),
      surface: _black,
      onSurface: _white,
      surfaceContainerLow: Color(0xFF1F1F1F),
      surfaceContainer: Color(0xFF0A0A0A),
      surfaceContainerHigh: Color(0xFF1F1F1F),
      surfaceContainerHighest: Color(0xFF1F1F1F),
      outline: Color(0xFF333333),
      outlineVariant: Color(0xFF2A2A2A),
    );
    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: _black,
      switchTheme: _switchTheme(scheme),
      fontFamilyFallback: fontFamilyFallback,
    );
  }

  static ThemeData light() {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: _black,
      onPrimary: _white,
      secondary: _black,
      onSecondary: _white,
      tertiary: Color(0xFF666666),
      onTertiary: _white,
      error: Color(0xFFBA1A1A),
      onError: _white,
      errorContainer: Color(0xFFFFDAD6),
      onErrorContainer: Color(0xFF93000A),
      surface: _white,
      onSurface: _black,
      surfaceContainerLow: Color(0xFFF5F5F5),
      surfaceContainer: Color(0xFFF5F5F5),
      surfaceContainerHigh: Color(0xFFE0E0E0),
      surfaceContainerHighest: Color(0xFFE0E0E0),
      outline: Color(0xFFCCCCCC),
      outlineVariant: Color(0xFFE5E5E5),
    );
    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: _white,
      switchTheme: _switchTheme(scheme),
      fontFamilyFallback: fontFamilyFallback,
    );
  }

  static SwitchThemeData _switchTheme(ColorScheme scheme) {
    return SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected) ||
            states.contains(WidgetState.disabled)) {
          return null;
        }
        return scheme.onSurfaceVariant;
      }),
    );
  }
}
