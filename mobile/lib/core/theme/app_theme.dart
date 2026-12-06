import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  static const double radiusSm = 2.0;
  static const double radiusMd = 4.0;

  static ThemeData light({bool useGoogleFonts = true}) =>
      _build(Brightness.light, EditorialPalette.light, useGoogleFonts);

  static ThemeData dark({bool useGoogleFonts = true}) =>
      _build(Brightness.dark, EditorialPalette.dark, useGoogleFonts);

  static ThemeData _build(
    Brightness brightness,
    EditorialPalette p,
    bool useGoogleFonts,
  ) {
    final baseScheme = ColorScheme(
      brightness: brightness,
      primary: p.primary,
      onPrimary: const Color(0xFFF6F4EE),
      primaryContainer: p.primarySubtle,
      onPrimaryContainer: p.primary,
      secondary: p.gold,
      onSecondary: const Color(0xFFFFFFFF),
      secondaryContainer: p.goldTint,
      onSecondaryContainer: p.gold,
      error: p.ruby,
      onError: const Color(0xFFFFFFFF),
      surface: p.bgCard,
      onSurface: p.textPrimary,
      outline: p.borderSubtle,
    );

    TextStyle headingStyle(double size, {FontWeight weight = FontWeight.w600, double height = 1.15}) {
      if (useGoogleFonts) {
        return GoogleFonts.fraunces(
          fontSize: size,
          fontWeight: weight,
          height: height,
          letterSpacing: -0.4,
          color: p.textPrimary,
        );
      }
      return TextStyle(
        fontFamily: 'Georgia',
        fontSize: size,
        fontWeight: weight,
        height: height,
        letterSpacing: -0.4,
        color: p.textPrimary,
      );
    }

    TextStyle bodyStyle(double size, {FontWeight weight = FontWeight.w400, Color? color, double height = 1.5}) {
      if (useGoogleFonts) {
        return GoogleFonts.plusJakartaSans(
          fontSize: size,
          fontWeight: weight,
          height: height,
          color: color ?? p.textPrimary,
        );
      }
      return TextStyle(
        fontSize: size,
        fontWeight: weight,
        height: height,
        color: color ?? p.textPrimary,
      );
    }

    final textTheme = TextTheme(
      displayLarge: headingStyle(34, weight: FontWeight.w600, height: 1.08),
      displayMedium: headingStyle(28, weight: FontWeight.w600, height: 1.12),
      headlineLarge: headingStyle(24, weight: FontWeight.w600),
      headlineMedium: headingStyle(20, weight: FontWeight.w600),
      titleLarge: headingStyle(18, weight: FontWeight.w600, height: 1.22),
      titleMedium: bodyStyle(15, weight: FontWeight.w600),
      titleSmall: bodyStyle(13, weight: FontWeight.w600, color: p.textSecondary),
      bodyLarge: bodyStyle(15),
      bodyMedium: bodyStyle(13.5, color: p.textSecondary),
      bodySmall: bodyStyle(12, color: p.textMuted),
      labelLarge: bodyStyle(13.5, weight: FontWeight.w600),
      labelSmall: bodyStyle(11, weight: FontWeight.w700, color: p.textMuted),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: baseScheme,
      scaffoldBackgroundColor: p.bgPage,
      textTheme: textTheme,
      extensions: [p],
      dividerTheme: DividerThemeData(
        color: p.borderSubtle,
        thickness: 1,
        space: 1,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: p.bgPage,
        foregroundColor: p.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        shape: Border(bottom: BorderSide(color: p.borderSubtle, width: 1)),
        titleTextStyle: headingStyle(19, weight: FontWeight.w700),
      ),
      cardTheme: CardThemeData(
        color: p.bgCard,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          side: BorderSide(color: p.borderSubtle, width: 1),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: p.bgCard,
        elevation: 0,
        height: 64,
        indicatorColor: p.primarySubtle,
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          side: BorderSide(color: p.primary.withValues(alpha: 0.35)),
        ),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(color: p.primary, size: 22);
          }
          return IconThemeData(color: p.textMuted, size: 21);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return bodyStyle(11.5, weight: FontWeight.w700, color: p.primary);
          }
          return bodyStyle(11.5, weight: FontWeight.w500, color: p.textMuted);
        }),
      ),
      drawerTheme: DrawerThemeData(
        backgroundColor: p.bgCard,
        elevation: 0,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.bgCard,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        hintStyle: bodyStyle(13.5, color: p.textMuted),
        labelStyle: bodyStyle(13.5, color: p.textSecondary),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: BorderSide(color: p.borderSubtle, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: BorderSide(color: p.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: BorderSide(color: p.ruby, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: BorderSide(color: p.ruby, width: 1.5),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: p.bgElevated,
        contentTextStyle: bodyStyle(13.5, weight: FontWeight.w500, color: p.textPrimary),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          side: BorderSide(color: p.borderSubtle),
        ),
        behavior: SnackBarBehavior.floating,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: p.bgElevated,
        selectedColor: p.primary,
        side: BorderSide(color: p.borderSubtle),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusSm),
        ),
        labelStyle: bodyStyle(12.5, weight: FontWeight.w600, color: p.textPrimary),
        secondaryLabelStyle: bodyStyle(12.5, weight: FontWeight.w600, color: const Color(0xFFF6F4EE)),
      ),
    );
  }
}
