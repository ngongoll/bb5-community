import 'package:flutter/material.dart';

/// Diamond Theme (Brand Guidelines Version 2025)
///
/// Voraussetzung: Fonts "Klavika" und "Champion" sind in der pubspec.yaml
/// registriert (siehe vorherige Anleitung).
class DiamondColors {
  DiamondColors._();

  /// Pantone 108C – RGB 255/218/0
  static const Color yellow = Color(0xFFFFDA00);

  /// Pantone Black 7C – RGB 61/57/53
  static const Color dark = Color(0xFF3D3935);

  static const Color white = Color(0xFFFFFFFF);

  /// Heller Grauton wie in den Kopfzeilen des Guides (Schätzwert)
  static const Color lightGrey = Color(0xFFEAEAEA);

  /// Mittelgrau für Sekundärtext (Schätzwert)
  static const Color midGrey = Color(0xFF8A8580);

  // Akzentfarben aus den grafischen Elementen des Guides.
  // ACHTUNG: Das sind geschätzte Werte, keine offiziellen Brand-Farben.
  static const Color accentTeal = Color(0xFF1FBDB5);
  static const Color accentPink = Color(0xFFE8386D);
  static const Color accentBlue = Color(0xFF5AA9E6);
  static const Color accentGreen = Color(0xFFB5D93C);
}

class DiamondFonts {
  DiamondFonts._();
  static const String klavika = 'Klavika';
  static const String champion = 'Champion';
}

class DiamondTheme {
  DiamondTheme._();

  // ---------- Typografie ----------
  // Champion = Titel (im Guide meist GROSSBUCHSTABEN, nur eine Stärke vorhanden)
  // Klavika  = Fließtext / UI (Regular 400, Medium 500, Bold 700)
  static TextTheme _textTheme(Color color) {
    return TextTheme(
      // Große Titel -> Champion
      displayLarge: TextStyle(
        fontFamily: DiamondFonts.champion,
        fontWeight: FontWeight.normal,
        fontSize: 56,
        height: 1.0,
        color: color,
      ),
      displayMedium: TextStyle(
        fontFamily: DiamondFonts.champion,
        fontWeight: FontWeight.normal,
        fontSize: 44,
        height: 1.0,
        color: color,
      ),
      displaySmall: TextStyle(
        fontFamily: DiamondFonts.champion,
        fontWeight: FontWeight.normal,
        fontSize: 36,
        height: 1.05,
        color: color,
      ),
      headlineLarge: TextStyle(
        fontFamily: DiamondFonts.champion,
        fontWeight: FontWeight.normal,
        fontSize: 32,
        height: 1.1,
        color: color,
      ),
      headlineMedium: TextStyle(
        fontFamily: DiamondFonts.champion,
        fontWeight: FontWeight.normal,
        fontSize: 28,
        height: 1.1,
        color: color,
      ),
      headlineSmall: TextStyle(
        fontFamily: DiamondFonts.champion,
        fontWeight: FontWeight.normal,
        fontSize: 24,
        height: 1.1,
        color: color,
      ),

      // Zwischenüberschriften -> Klavika Bold
      titleLarge: TextStyle(
        fontFamily: DiamondFonts.klavika,
        fontWeight: FontWeight.w700,
        fontSize: 22,
        color: color,
      ),
      titleMedium: TextStyle(
        fontFamily: DiamondFonts.klavika,
        fontWeight: FontWeight.w700,
        fontSize: 18,
        color: color,
      ),
      titleSmall: TextStyle(
        fontFamily: DiamondFonts.klavika,
        fontWeight: FontWeight.w500,
        fontSize: 16,
        color: color,
      ),

      // Fließtext -> Klavika Regular
      bodyLarge: TextStyle(
        fontFamily: DiamondFonts.klavika,
        fontWeight: FontWeight.w400,
        fontSize: 16,
        height: 1.4,
        color: color,
      ),
      bodyMedium: TextStyle(
        fontFamily: DiamondFonts.klavika,
        fontWeight: FontWeight.w400,
        fontSize: 14,
        height: 1.4,
        color: color,
      ),
      bodySmall: TextStyle(
        fontFamily: DiamondFonts.klavika,
        fontWeight: FontWeight.w400,
        fontSize: 12,
        height: 1.4,
        color: color,
      ),

      // Buttons, Tabs, Chips -> Klavika Bold
      labelLarge: TextStyle(
        fontFamily: DiamondFonts.klavika,
        fontWeight: FontWeight.w700,
        fontSize: 16,
        letterSpacing: 0.5,
        color: color,
      ),
      labelMedium: TextStyle(
        fontFamily: DiamondFonts.klavika,
        fontWeight: FontWeight.w500,
        fontSize: 13,
        letterSpacing: 0.4,
        color: color,
      ),
      labelSmall: TextStyle(
        fontFamily: DiamondFonts.klavika,
        fontWeight: FontWeight.w500,
        fontSize: 11,
        letterSpacing: 0.4,
        color: color,
      ),
    );
  }

  // ---------- Heller Modus ----------
  // Weißer Hintergrund, dunkle Schrift, gelb als Akzent,
  // dunkle AppBar wie im Brand Guide (Header: dunkel + gelb).
  static ThemeData light() {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: DiamondColors.yellow,
      onPrimary: DiamondColors.dark,
      secondary: DiamondColors.dark,
      onSecondary: DiamondColors.yellow,
      tertiary: DiamondColors.accentTeal,
      onTertiary: DiamondColors.dark,
      error: Color(0xFFD32F2F),
      onError: DiamondColors.white,
      surface: DiamondColors.white,
      onSurface: DiamondColors.dark,
      surfaceContainerHighest: DiamondColors.lightGrey,
      outline: DiamondColors.midGrey,
    );
    return _build(scheme);
  }

  // ---------- Dunkler Modus ----------
  // Dunkelbraun (#3D3935) als Hintergrund, gelbe Akzente.
  static ThemeData dark() {
    const scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: DiamondColors.yellow,
      onPrimary: DiamondColors.dark,
      secondary: DiamondColors.yellow,
      onSecondary: DiamondColors.dark,
      tertiary: DiamondColors.accentTeal,
      onTertiary: DiamondColors.dark,
      error: Color(0xFFEF5350),
      onError: DiamondColors.dark,
      surface: DiamondColors.dark,
      onSurface: DiamondColors.white,
      surfaceContainerHighest: Color(0xFF4A4540),
      outline: DiamondColors.midGrey,
    );
    return _build(scheme);
  }

  static ThemeData _build(ColorScheme scheme) {
    final isLight = scheme.brightness == Brightness.light;
    final textTheme = _textTheme(scheme.onSurface);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      fontFamily: DiamondFonts.klavika,
      textTheme: textTheme,

      // AppBar: immer dunkel mit gelbem Titel (Brand-Look)
      appBarTheme: AppBarTheme(
        backgroundColor: DiamondColors.dark,
        foregroundColor: DiamondColors.yellow,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: const TextStyle(
          fontFamily: DiamondFonts.champion,
          fontWeight: FontWeight.normal,
          fontSize: 28,
          color: DiamondColors.yellow,
        ),
        iconTheme: const IconThemeData(color: DiamondColors.yellow),
      ),

      // Gelbe Hauptbuttons mit dunkler Schrift (hell) / weißer Schrift (dunkel)
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: DiamondColors.yellow,
          foregroundColor: isLight ? DiamondColors.dark : DiamondColors.white,
          textStyle: textTheme.labelLarge,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          elevation: 0,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: DiamondColors.yellow,
          foregroundColor: isLight ? DiamondColors.dark : DiamondColors.white,
          textStyle: textTheme.labelLarge,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: isLight ? DiamondColors.dark : DiamondColors.yellow,
          side: BorderSide(
            color: isLight ? DiamondColors.dark : DiamondColors.yellow,
            width: 2,
          ),
          textStyle: textTheme.labelLarge,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: isLight ? DiamondColors.dark : DiamondColors.yellow,
          textStyle: textTheme.labelLarge,
        ),
      ),

      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: DiamondColors.yellow,
        foregroundColor: DiamondColors.dark,
      ),

      // Eingabefelder
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest,
        labelStyle: textTheme.bodyMedium,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: const BorderSide(color: DiamondColors.yellow, width: 2),
        ),
      ),

      // Bottom Navigation: dunkel mit gelber Auswahl
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: DiamondColors.dark,
        selectedItemColor: DiamondColors.yellow,
        unselectedItemColor: DiamondColors.midGrey,
        type: BottomNavigationBarType.fixed,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: DiamondColors.dark,
        indicatorColor: DiamondColors.yellow,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          return IconThemeData(
            color: states.contains(WidgetState.selected)
                ? DiamondColors.dark
                : DiamondColors.white,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          return textTheme.labelMedium?.copyWith(
            color: states.contains(WidgetState.selected)
                ? DiamondColors.yellow
                : DiamondColors.white,
          );
        }),
      ),

      chipTheme: ChipThemeData(
        backgroundColor: scheme.surfaceContainerHighest,
        selectedColor: DiamondColors.yellow,
        labelStyle: textTheme.labelMedium,
        side: BorderSide.none,
      ),

      tabBarTheme: TabBarThemeData(
        labelColor: DiamondColors.yellow,
        unselectedLabelColor: DiamondColors.white,
        indicatorColor: DiamondColors.yellow,
        labelStyle: textTheme.labelLarge,
      ),

      dividerTheme: DividerThemeData(
        color: scheme.outline.withOpacity(0.3),
        thickness: 1,
      ),

      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: DiamondColors.yellow,
      ),

      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? DiamondColors.dark
              : DiamondColors.midGrey,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? DiamondColors.yellow
              : DiamondColors.lightGrey,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Verwendung in main.dart:
//
// import 'diamond_theme.dart';
//
// MaterialApp(
//   title: 'Diamond',
//   theme: DiamondTheme.light(),
//   darkTheme: DiamondTheme.dark(),
//   themeMode: ThemeMode.system,
//   home: const HomePage(),
// );
//
// Beispiel Titel (im Guide in GROSSBUCHSTABEN):
//
// Text(
//   'WATCH THE BEST OF THE BASEBALL5',
//   style: Theme.of(context).textTheme.headlineLarge,
// );
// ---------------------------------------------------------------------------
