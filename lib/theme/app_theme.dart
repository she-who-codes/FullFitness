import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Material 3 theme built from the FullFitness design tokens
/// (Design canvas: "Design language · tokens & components").
class AppTheme {
  AppTheme._();

  static const Color seed = Color(0xFF006A64);

  static ColorScheme get lightScheme => ColorScheme.fromSeed(
        seedColor: seed,
      ).copyWith(
        primary: const Color(0xFF006A64),
        onPrimary: const Color(0xFFFFFFFF),
        primaryContainer: const Color(0xFF9EF2E9),
        onPrimaryContainer: const Color(0xFF00201E),
        secondaryContainer: const Color(0xFFCCE8E4),
        onSecondaryContainer: const Color(0xFF051F1D),
        tertiaryContainer: const Color(0xFFFFDDB3),
        onTertiaryContainer: const Color(0xFF291800),
        surface: const Color(0xFFF8FAF9),
        onSurface: const Color(0xFF171D1C),
        onSurfaceVariant: const Color(0xFF3F4947),
        surfaceContainer: const Color(0xFFEEF2F1),
        surfaceContainerHigh: const Color(0xFFE4EAE8),
        outline: const Color(0xFF6F7977),
        outlineVariant: const Color(0xFFBEC9C6),
      );

  static ColorScheme get darkScheme => ColorScheme.fromSeed(
        seedColor: seed,
        brightness: Brightness.dark,
      ).copyWith(
        primary: const Color(0xFF82D5CD),
        onPrimary: const Color(0xFF003734),
        primaryContainer: const Color(0xFF00504B),
        onPrimaryContainer: const Color(0xFF9EF2E9),
        secondaryContainer: const Color(0xFF324B48),
        onSecondaryContainer: const Color(0xFFCCE8E4),
        tertiaryContainer: const Color(0xFF5F4100),
        onTertiaryContainer: const Color(0xFFFFDDB3),
        surface: const Color(0xFF0E1514),
        onSurface: const Color(0xFFDDE4E2),
        onSurfaceVariant: const Color(0xFFBEC9C6),
        surfaceContainer: const Color(0xFF1A2120),
        surfaceContainerHigh: const Color(0xFF252B2A),
        outline: const Color(0xFF899390),
        outlineVariant: const Color(0xFF3F4947),
      );

  static ThemeData light() => _build(lightScheme);
  static ThemeData dark() => _build(darkScheme);

  static ThemeData _build(ColorScheme scheme) {
    final base = ThemeData(useMaterial3: true, colorScheme: scheme);
    const pill = StadiumBorder();
    return base.copyWith(
      scaffoldBackgroundColor: scheme.surface,
      textTheme: GoogleFonts.robotoTextTheme(base.textTheme),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 52),
          shape: pill,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 52),
          shape: pill,
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: scheme.surfaceContainerHigh,
      ),
    );
  }
}
