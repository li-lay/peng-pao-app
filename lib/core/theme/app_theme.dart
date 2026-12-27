import 'package:material_ui/material_ui.dart';

class AppTheme {
  const AppTheme._();

  static const Color seedColor = Color(0xFFE2452F);
  static const Color darkSurface = Color(0xFF121214);
  static const List<String> fontFamilyFallback = ['NotoSansKhmer'];

  static ThemeData dark() {
    final base = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: Brightness.dark,
    );
    return ThemeData(
      colorScheme: base.copyWith(surface: darkSurface),
      scaffoldBackgroundColor: darkSurface,
      fontFamilyFallback: fontFamilyFallback,
    );
  }

  static ThemeData light() {
    final base = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: Brightness.light,
    );
    return ThemeData(
      colorScheme: base,
      fontFamilyFallback: fontFamilyFallback,
    );
  }
}
