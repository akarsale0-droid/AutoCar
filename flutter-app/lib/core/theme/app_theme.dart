import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Design system: deep navy + orange, Material 3, Cairo/Tajawal type.
class AppColors {
  AppColors._();
  static const navy = Color(0xFF0B1D3A);
  static const navyLight = Color(0xFF14305C);
  static const orange = Color(0xFFFF6B1A);
  static const orangeDark = Color(0xFFE05200);
  static const success = Color(0xFF1FA855);
  static const warning = Color(0xFFF5A623);
  static const danger = Color(0xFFE5484D);
  // Body-diagram part states
  static const partOriginal = Color(0xFF1FA855);
  static const partPainted = Color(0xFFF5A623); // رشّ
  static const partPutty = Color(0xFF8E8EA3); // معجون
  static const partReplaced = Color(0xFFE5484D); // مبدّل
}

class AppTheme {
  AppTheme._();

  static ThemeData light() => _base(Brightness.light);
  static ThemeData dark() => _base(Brightness.dark);

  static ThemeData _base(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.navy,
      primary: AppColors.navy,
      secondary: AppColors.orange,
      tertiary: AppColors.orange,
      brightness: brightness,
      surface: dark ? const Color(0xFF101A2E) : Colors.white,
    );
    final textTheme = GoogleFonts.cairoTextTheme(
      dark ? ThemeData.dark().textTheme : ThemeData.light().textTheme,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor:
          dark ? const Color(0xFF0A1428) : const Color(0xFFF4F6FA),
      textTheme: textTheme.apply(
        bodyColor: dark ? Colors.white : AppColors.navy,
        displayColor: dark ? Colors.white : AppColors.navy,
      ),
      fontFamily: GoogleFonts.cairo().fontFamily,
      appBarTheme: AppBarTheme(
        elevation: 0,
        backgroundColor: dark ? const Color(0xFF0A1428) : Colors.white,
        foregroundColor: dark ? Colors.white : AppColors.navy,
        centerTitle: false,
        titleTextStyle: GoogleFonts.cairo(
          fontSize: 20, fontWeight: FontWeight.w800,
          color: dark ? Colors.white : AppColors.navy,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        color: dark ? const Color(0xFF14233F) : Colors.white,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.orange,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
          textStyle: GoogleFonts.cairo(fontWeight: FontWeight.w700, fontSize: 15),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
          textStyle: GoogleFonts.cairo(fontWeight: FontWeight.w700, fontSize: 15),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: dark ? const Color(0xFF14233F) : const Color(0xFFEEF2F8),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        labelStyle: GoogleFonts.cairo(fontWeight: FontWeight.w600),
      ),
      navigationBarTheme: NavigationBarThemeData(
        indicatorColor: AppColors.orange.withValues(alpha: 0.18),
        backgroundColor: dark ? const Color(0xFF0E1B33) : Colors.white,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        backgroundColor: dark ? const Color(0xFF101A2E) : Colors.white,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}

/// Shared spacing / radius tokens.
class AppSpacing {
  AppSpacing._();
  static const xs = 4.0, sm = 8.0, md = 16.0, lg = 24.0, xl = 32.0;
  static const radius = 18.0;
}
