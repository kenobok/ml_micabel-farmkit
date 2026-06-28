import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  // ── Brand colours ──────────────────────────────────────────────
  static const Color forest = Color(0xFF1B3A2B);
  static const Color leaf   = Color(0xFF2D6A4F);
  static const Color sage   = Color(0xFF52A07A);
  static const Color mint   = Color(0xFFA8D5B5);
  static const Color cream  = Color(0xFFF6F0E4);
  static const Color ivory  = Color(0xFFFDFAF3);
  static const Color gold   = Color(0xFFC9933A);
  static const Color goldLight = Color(0xFFE8C47A);
  static const Color earth  = Color(0xFF8B5E3C);
  static const Color charcoal = Color(0xFF222B1F);
  static const Color mid    = Color(0xFF4A5C45);
  static const Color lightText = Color(0xFF7A8F72);
  static const Color border = Color(0x26347A4F); // leaf @ 15 %

  // ── Theme ──────────────────────────────────────────────────────
  static ThemeData get theme => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: forest,
          primary: forest,
          secondary: gold,
          surface: ivory,
          background: ivory,
          onPrimary: cream,
          onSecondary: forest,
          onSurface: charcoal,
        ),
        scaffoldBackgroundColor: ivory,
        appBarTheme: const AppBarTheme(
          backgroundColor: forest,
          foregroundColor: cream,
          elevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
            fontFamily: 'serif',
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: cream,
          ),
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: Colors.white,
          selectedItemColor: forest,
          unselectedItemColor: lightText,
          selectedLabelStyle: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
          unselectedLabelStyle: TextStyle(fontSize: 11),
          elevation: 8,
          type: BottomNavigationBarType.fixed,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: forest,
            foregroundColor: cream,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(50),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            textStyle: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: forest,
            side: const BorderSide(color: forest),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(50),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: leaf, width: 1.5),
          ),
          labelStyle: const TextStyle(color: mid, fontSize: 14),
          hintStyle: const TextStyle(color: lightText, fontSize: 14),
        ),
        chipTheme: ChipThemeData(
          backgroundColor: cream,
          selectedColor: forest,
          labelStyle: const TextStyle(fontSize: 13, color: mid),
          secondaryLabelStyle:
              const TextStyle(fontSize: 13, color: cream),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(50),
            side: const BorderSide(color: border),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: border),
          ),
          margin: EdgeInsets.zero,
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: forest,
          foregroundColor: cream,
          shape: CircleBorder(),
        ),
        dividerTheme: const DividerThemeData(
          color: border,
          space: 0,
          thickness: 1,
        ),
        snackBarTheme: SnackBarThemeData(
          backgroundColor: charcoal,
          contentTextStyle: const TextStyle(color: cream, fontSize: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          behavior: SnackBarBehavior.floating,
        ),
      );

  // ── Reusable text styles ───────────────────────────────────────
  static const TextStyle headingLarge = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    color: forest,
    height: 1.25,
  );

  static const TextStyle headingMedium = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w600,
    color: forest,
    height: 1.3,
  );

  static const TextStyle headingSmall = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: forest,
  );

  static const TextStyle bodyLarge = TextStyle(
    fontSize: 15,
    color: charcoal,
    height: 1.6,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontSize: 14,
    color: mid,
    height: 1.6,
  );

  static const TextStyle bodySmall = TextStyle(
    fontSize: 12,
    color: lightText,
    height: 1.5,
  );

  static const TextStyle label = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.8,
    color: sage,
  );

  // ── Helpers ────────────────────────────────────────────────────
  static BoxDecoration get cardDecoration => BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      );

  static BoxDecoration get surfaceDecoration => BoxDecoration(
        color: cream,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border),
      );
}
