import 'package:material_ui/material_ui.dart';

class AppTheme {
  AppTheme._();

  static const background = Color(0xFF10141C);
  static const surface = Color(0xFF1C2533);
  static const primary = Color(0xFF22C55E);
  static const container = Color(0xFF293445);
  static const foreground = Color(0xFFE2E8F0);
  static const muted = Color(0xFF94A3B8);

  static ThemeData get darkTheme {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: primary,
          brightness: Brightness.dark,
        ).copyWith(
          primary: primary,
          onPrimary: background,
          surface: surface,
          onSurface: foreground,
          onSurfaceVariant: muted,
          outline: container,
        );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      appBarTheme: const AppBarTheme(
        backgroundColor: background,
        foregroundColor: foreground,
        centerTitle: true,
        elevation: 0,
      ),
      dividerColor: container,
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: background,
          minimumSize: const Size(0, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}
