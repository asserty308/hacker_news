import 'package:material_ui/material_ui.dart';

abstract final class AppTheme() {
  static final light = _baseTheme(Brightness.light);

  static final dark = _baseTheme(Brightness.dark);

  static ThemeData _baseTheme(Brightness brightness) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: Colors.blueGrey,
      brightness: brightness,
    );

    final isDark = brightness == Brightness.dark;
    return ThemeData(
      brightness: brightness,
      colorScheme: colorScheme.copyWith(
        primary: isDark ? const Color(0xFFA8C5CF) : const Color(0xFF426873),
        onPrimary: isDark ? const Color(0xFF122F38) : Colors.white,
        primaryContainer: isDark
            ? const Color(0xFF304E5A)
            : const Color(0xFFC3D9E1),
        onPrimaryContainer: isDark
            ? const Color(0xFFDCEBF0)
            : const Color(0xFF25424B),
      ),
      useMaterial3: true,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size.square(48),
          fixedSize: const Size.square(48),
          tapTargetSize: MaterialTapTargetSize.padded,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 48),
          tapTargetSize: MaterialTapTargetSize.padded,
        ),
      ),
    );
  }
}
