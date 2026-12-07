import 'package:flutter/material.dart';

/// Quiet-desk visual system for Voice Avatar Hub.
///
/// Dark is the designed default. Light is the same system on warm paper.
/// No glass, glow, or elevation shadows. Screens should read Theme.of(context).
class AppTheme {
  static const String fontFamily = 'IBMPlexSans';
  static const String monoFontFamily = 'IBMPlexMono';

  static const Duration motionDuration = Duration(milliseconds: 180);
  static const Curve motionCurve = Curves.easeOutCubic;

  static const double padRadius = 12;
  static const double controlRadius = 10;
  static const double padMinHeightDesktop = 72;
  static const double padMinHeightMobile = 64;

  // Dark quiet desk
  static const Color darkPage = Color(0xFF141311);
  static const Color darkPad = Color(0xFF1F1D1A);
  static const Color darkInk = Color(0xFFF3F0E8);
  static const Color darkMuted = Color(0xFFA39E94);
  static const Color darkHairline = Color(0x1FFFFFFF); // white ~12%

  // Light quiet desk
  static const Color lightPage = Color(0xFFF6F4EF);
  static const Color lightPad = Color(0xFFFFFDF8);
  static const Color lightInk = Color(0xFF1C1A16);
  static const Color lightMuted = Color(0xFF6F6A62);
  static const Color lightHairline = Color(0x1A000000); // black ~10%

  static const Color darkPrimary = Color(0xFF0A84FF);
  static const Color lightPrimary = Color(0xFF007AFF);

  /// Persona colors that need dark ink when used as a playing fill.
  static const Set<String> lightPersonaColors = {
    'amber',
    'sand',
    'yellow',
    'warm_orange',
  };

  static Color inkOnPersonaFill(String colorName) {
    if (lightPersonaColors.contains(colorName)) {
      return lightInk;
    }
    return Colors.white;
  }

  static Color padSurface(Brightness brightness) {
    return brightness == Brightness.dark ? darkPad : lightPad;
  }

  static Color pageSurface(Brightness brightness) {
    return brightness == Brightness.dark ? darkPage : lightPage;
  }

  static Color hairline(Brightness brightness) {
    return brightness == Brightness.dark ? darkHairline : lightHairline;
  }

  static final ColorScheme _lightColorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: lightPrimary,
    onPrimary: Colors.white,
    secondary: lightMuted,
    onSecondary: Colors.white,
    error: const Color(0xFFFF3B30),
    onError: Colors.white,
    surface: lightPad,
    onSurface: lightInk,
    surfaceContainerHighest: lightPage,
    onSurfaceVariant: lightMuted,
    outline: lightHairline,
    shadow: Colors.transparent,
    inverseSurface: darkPad,
    onInverseSurface: darkInk,
    inversePrimary: darkPrimary,
  );

  static final ColorScheme _darkColorScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: darkPrimary,
    onPrimary: Colors.white,
    secondary: darkMuted,
    onSecondary: Colors.white,
    error: const Color(0xFFFF453A),
    onError: Colors.white,
    surface: darkPad,
    onSurface: darkInk,
    surfaceContainerHighest: darkPage,
    onSurfaceVariant: darkMuted,
    outline: darkHairline,
    shadow: Colors.transparent,
    inverseSurface: lightPad,
    onInverseSurface: lightInk,
    inversePrimary: lightPrimary,
  );

  static TextTheme _textTheme(ColorScheme scheme) {
    final ink = scheme.onSurface;
    final muted = scheme.onSurfaceVariant;
    return TextTheme(
      displayLarge: TextStyle(
        fontFamily: fontFamily,
        fontWeight: FontWeight.w400,
        fontSize: 34,
        letterSpacing: 0,
        color: ink,
      ),
      displayMedium: TextStyle(
        fontFamily: fontFamily,
        fontWeight: FontWeight.w400,
        fontSize: 28,
        letterSpacing: 0,
        color: ink,
      ),
      displaySmall: TextStyle(
        fontFamily: fontFamily,
        fontWeight: FontWeight.w500,
        fontSize: 22,
        letterSpacing: 0,
        color: ink,
      ),
      headlineMedium: TextStyle(
        fontFamily: fontFamily,
        fontWeight: FontWeight.w600,
        fontSize: 17,
        letterSpacing: 0,
        color: ink,
      ),
      headlineSmall: TextStyle(
        fontFamily: fontFamily,
        fontWeight: FontWeight.w600,
        fontSize: 15,
        letterSpacing: 0,
        color: ink,
      ),
      titleLarge: TextStyle(
        fontFamily: fontFamily,
        fontWeight: FontWeight.w600,
        fontSize: 20,
        letterSpacing: 0,
        color: ink,
      ),
      titleMedium: TextStyle(
        fontFamily: fontFamily,
        fontWeight: FontWeight.w500,
        fontSize: 17,
        letterSpacing: 0,
        color: ink,
      ),
      titleSmall: TextStyle(
        fontFamily: fontFamily,
        fontWeight: FontWeight.w500,
        fontSize: 15,
        letterSpacing: 0,
        color: muted,
      ),
      bodyLarge: TextStyle(
        fontFamily: fontFamily,
        fontSize: 17,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
        color: ink,
      ),
      bodyMedium: TextStyle(
        fontFamily: fontFamily,
        fontSize: 15,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
        color: ink,
      ),
      bodySmall: TextStyle(
        fontFamily: fontFamily,
        fontSize: 13,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
        color: muted,
      ),
      labelLarge: TextStyle(
        fontFamily: fontFamily,
        fontSize: 16,
        fontWeight: FontWeight.w500,
        letterSpacing: 0,
        color: scheme.primary,
      ),
      labelMedium: TextStyle(
        fontFamily: monoFontFamily,
        fontSize: 12,
        fontWeight: FontWeight.w500,
        letterSpacing: 0,
        color: muted,
      ),
      labelSmall: TextStyle(
        fontFamily: monoFontFamily,
        fontSize: 11,
        fontWeight: FontWeight.w500,
        letterSpacing: 0,
        color: muted,
      ),
    );
  }

  static ThemeData _buildTheme(ColorScheme scheme, Color scaffold) {
    final textTheme = _textTheme(scheme);
    return ThemeData(
      useMaterial3: true,
      fontFamily: fontFamily,
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffold,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.headlineMedium,
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 0,
        shadowColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(padRadius),
          side: BorderSide(color: scheme.outline, width: 1),
        ),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          elevation: 0,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(controlRadius),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          textStyle: textTheme.labelLarge?.copyWith(color: scheme.onPrimary),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(controlRadius),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          elevation: 0,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(controlRadius),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          textStyle: textTheme.labelLarge?.copyWith(color: scheme.onPrimary),
        ),
      ),
      iconTheme: IconThemeData(color: scheme.onSurfaceVariant),
      dividerTheme: DividerThemeData(
        color: scheme.outline,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        fillColor: scheme.surface,
        filled: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(controlRadius),
          borderSide: BorderSide(color: scheme.outline, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(controlRadius),
          borderSide: BorderSide(color: scheme.outline, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(controlRadius),
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
      listTileTheme: ListTileThemeData(
        tileColor: Colors.transparent,
        selectedTileColor: scheme.primary.withAlpha(20),
        iconColor: scheme.onSurfaceVariant,
        textColor: scheme.onSurface,
        selectedColor: scheme.primary,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: scheme.surface,
        elevation: 0,
        shadowColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(controlRadius),
          side: BorderSide(color: scheme.outline, width: 1),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        elevation: 0,
        shadowColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: scheme.outline, width: 1),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        modalBackgroundColor: scheme.surface,
        elevation: 0,
        shadowColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return scheme.onPrimary;
          }
          return scheme.onSurface.withAlpha(153);
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return scheme.primary;
          }
          return scheme.outline;
        }),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return scheme.primary;
          }
          return Colors.transparent;
        }),
        checkColor: WidgetStateProperty.all(scheme.onPrimary),
        side: BorderSide(color: scheme.outline, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return scheme.primary;
          }
          return scheme.onSurfaceVariant;
        }),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: TextStyle(
          fontFamily: fontFamily,
          color: scheme.onInverseSurface,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(controlRadius),
        ),
        behavior: SnackBarBehavior.floating,
        elevation: 0,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(controlRadius),
        ),
      ),
    );
  }

  static ThemeData lightTheme = _buildTheme(_lightColorScheme, lightPage);
  static ThemeData darkTheme = _buildTheme(_darkColorScheme, darkPage);
}
