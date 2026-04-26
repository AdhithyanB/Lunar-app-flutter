// lib/core/theme/app_theme.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// ── Professional Deep Navy & Gold Palette ────────────────────────────────────
class AppColors {
  AppColors._();

  // ── Navy ──────────────────────────────────────────────────────────────────
  static const Color navy         = Color(0xFF1B2B4B); // deep navy
  static const Color navyLight    = Color(0xFF243660); // lighter navy
  static const Color navyDark     = Color(0xFF0F1A2E); // darkest navy
  static const Color navyMid      = Color(0xFF2D3F6B); // mid navy

  // ── Gold ──────────────────────────────────────────────────────────────────
  static const Color gold         = Color(0xFFCDA94C); // champagne gold
  static const Color goldLight    = Color(0xFFE4C97A); // light gold
  static const Color goldDark     = Color(0xFF8A6F28); // dark gold
  static const Color goldShimmer  = Color(0xFFF5E6B8); // shimmer

  // ── Backgrounds ───────────────────────────────────────────────────────────
  static const Color bgPrimary    = Color(0xFFF8F9FC); // off-white
  static const Color bgSecondary  = Color(0xFFF0F2F8); // soft navy wash
  static const Color bgCard       = Color(0xFFFFFFFF); // white
  static const Color bgElevated   = Color(0xFFF4F5FA); // elevated
  static const Color bgInput      = Color(0xFFF7F8FC); // input
  static const Color bgNavy       = Color(0xFF1B2B4B); // dark sections
  static const Color bgAccent     = Color(0xFFEEF0F8); // accent

  // Backwards compat
  static const Color bgDark       = navy;
  static const Color bgElevatedDark = navyLight;
  static const Color tiffany      = gold; // alias
  static const Color tiffanyBg    = Color(0xFFFBF6EC);
  static const Color tiffanyLight = goldLight;
  static const Color tiffanyDark  = goldDark;
  static const Color tiffanyDeep  = navyDark;
  static const Color tiffanyGlow  = Color(0x20CDA94C);
  static const Color shadow       = Color(0x141B2B4B);

  // ── Text ──────────────────────────────────────────────────────────────────
  static const Color textPrimary   = Color(0xFF0F1A2E); // near black navy
  static const Color textSecondary = Color(0xFF4A5878); // medium navy-grey
  static const Color textHint      = Color(0xFF9AA3B8); // muted
  static const Color textOnDark    = Color(0xFFF8F9FC); // on navy

  // ── UI ────────────────────────────────────────────────────────────────────
  static const Color divider      = Color(0xFFE4E7F0);
  static const Color border       = Color(0xFFD8DCE8);
  static const Color borderFocus  = navy;
  static const Color overlay      = Color(0x801B2B4B);

  // ── Semantic ──────────────────────────────────────────────────────────────
  static const Color success      = Color(0xFF1E8A5E);
  static const Color warning      = Color(0xFFD4831A);
  static const Color error        = Color(0xFFCF3636);
  static const Color info         = Color(0xFF2B5FC7);
}

class AppTheme {
  AppTheme._();

  static ThemeData get light => _build();
  static ThemeData get dark  => _build();

  static ThemeData _build() => ThemeData(
    useMaterial3:             true,
    brightness:               Brightness.light,
    scaffoldBackgroundColor:  AppColors.bgPrimary,
    colorScheme: ColorScheme.light(
      primary:              AppColors.navy,
      onPrimary:            AppColors.textOnDark,
      primaryContainer:     AppColors.bgAccent,
      onPrimaryContainer:   AppColors.navy,
      secondary:            AppColors.gold,
      onSecondary:          Colors.white,
      secondaryContainer:   AppColors.goldShimmer,
      onSecondaryContainer: AppColors.goldDark,
      surface:              AppColors.bgCard,
      onSurface:            AppColors.textPrimary,
      surfaceContainerHighest: AppColors.bgElevated,
      error:                AppColors.error,
      onError:              Colors.white,
      outline:              AppColors.border,
    ),

    appBarTheme: const AppBarTheme(
      backgroundColor:         AppColors.bgCard,
      foregroundColor:         AppColors.textPrimary,
      elevation:               0,
      scrolledUnderElevation:  0.5,
      shadowColor:             AppColors.shadow,
      surfaceTintColor:        Colors.transparent,
      centerTitle:             false,
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor:          Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness:     Brightness.light,
      ),
      iconTheme:        IconThemeData(color: AppColors.navy, size: 22),
      actionsIconTheme: IconThemeData(color: AppColors.gold, size: 22),
      titleTextStyle: TextStyle(
        color:       AppColors.textPrimary,
        fontSize:    18,
        fontWeight:  FontWeight.w700,
        fontFamily:  'Cinzel',
        letterSpacing: 1.0,
      ),
    ),

    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor:      AppColors.bgCard,
      selectedItemColor:    AppColors.navy,
      unselectedItemColor:  AppColors.textHint,
      showSelectedLabels:   true,
      showUnselectedLabels: true,
      elevation:            0,
      type:                 BottomNavigationBarType.fixed,
      selectedLabelStyle: TextStyle(
          fontSize: 11, fontWeight: FontWeight.w700),
      unselectedLabelStyle: TextStyle(fontSize: 11),
    ),

    cardTheme: CardThemeData(
      color:            AppColors.bgCard,
      elevation:        0,
      shadowColor:      AppColors.shadow,
      surfaceTintColor: Colors.transparent,
      margin:           EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(
            color: AppColors.border, width: 1),
      ),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled:     true,
      fillColor:  AppColors.bgInput,
      hintStyle: const TextStyle(
          color: AppColors.textHint, fontSize: 14),
      labelStyle: const TextStyle(
          color: AppColors.textSecondary, fontSize: 14),
      floatingLabelStyle: const TextStyle(
          color: AppColors.navy,
          fontSize: 13,
          fontWeight: FontWeight.w600),
      contentPadding: const EdgeInsets.symmetric(
          horizontal: 18, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
            color: AppColors.border, width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
            color: AppColors.border, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
            color: AppColors.navy, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
            color: AppColors.error, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
            color: AppColors.error, width: 2),
      ),
      prefixIconColor: AppColors.navy,
      suffixIconColor: AppColors.textHint,
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor:         AppColors.navy,
        foregroundColor:         AppColors.textOnDark,
        disabledBackgroundColor: AppColors.border,
        disabledForegroundColor: AppColors.textHint,
        elevation: 0,
        minimumSize: const Size(double.infinity, 54),
        padding: const EdgeInsets.symmetric(
            horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(
          fontSize:      15,
          fontWeight:    FontWeight.w700,
          letterSpacing: 1.8,
          fontFamily:    'Cinzel',
        ),
      ),
    ),

    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.navy,
        minimumSize: const Size(double.infinity, 54),
        padding: const EdgeInsets.symmetric(
            horizontal: 24, vertical: 14),
        side: const BorderSide(
            color: AppColors.navy, width: 1.5),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(
          fontSize:      15,
          fontWeight:    FontWeight.w600,
          letterSpacing: 1.2,
          fontFamily:    'Cinzel',
        ),
      ),
    ),

    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.navy,
        textStyle: const TextStyle(
          fontSize: 14, fontWeight: FontWeight.w600),
      ),
    ),

    iconTheme: const IconThemeData(
        color: AppColors.navy, size: 22),

    dividerTheme: const DividerThemeData(
      color: AppColors.divider, thickness: 1, space: 1),

    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((s) =>
          s.contains(WidgetState.selected)
              ? AppColors.navy
              : AppColors.textHint),
      trackColor: WidgetStateProperty.resolveWith((s) =>
          s.contains(WidgetState.selected)
              ? AppColors.navyMid.withValues(alpha: 0.3)
              : AppColors.divider),
      trackOutlineColor:
          WidgetStateProperty.all(Colors.transparent),
    ),

    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.navy),

    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.navyDark,
      contentTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.w500),
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12)),
      behavior: SnackBarBehavior.floating,
    ),

    dialogTheme: DialogThemeData(
      backgroundColor:  AppColors.bgCard,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20)),
      titleTextStyle: const TextStyle(
        color: AppColors.textPrimary,
        fontSize: 18,
        fontWeight: FontWeight.w700,
        fontFamily: 'Cinzel',
      ),
    ),

    fontFamily: 'Cinzel',

    textTheme: const TextTheme(
      displayLarge: TextStyle(
        color: AppColors.textPrimary, fontSize: 34,
        fontWeight: FontWeight.w700, fontFamily: 'Cinzel',
        letterSpacing: 1.5),
      displayMedium: TextStyle(
        color: AppColors.textPrimary, fontSize: 28,
        fontWeight: FontWeight.w700, fontFamily: 'Cinzel'),
      displaySmall: TextStyle(
        color: AppColors.navy, fontSize: 22,
        fontWeight: FontWeight.w600, fontFamily: 'Cinzel',
        letterSpacing: 2),
      headlineLarge: TextStyle(
        color: AppColors.textPrimary, fontSize: 24,
        fontWeight: FontWeight.w700),
      headlineMedium: TextStyle(
        color: AppColors.textPrimary, fontSize: 20,
        fontWeight: FontWeight.w600),
      headlineSmall: TextStyle(
        color: AppColors.textPrimary, fontSize: 17,
        fontWeight: FontWeight.w600),
      titleLarge: TextStyle(
        color: AppColors.textPrimary, fontSize: 16,
        fontWeight: FontWeight.w600),
      titleMedium: TextStyle(
        color: AppColors.textPrimary, fontSize: 14,
        fontWeight: FontWeight.w500),
      titleSmall: TextStyle(
        color: AppColors.textSecondary, fontSize: 13,
        fontWeight: FontWeight.w500),
      bodyLarge: TextStyle(
        color: AppColors.textPrimary, fontSize: 16,
        fontWeight: FontWeight.w400, height: 1.6),
      bodyMedium: TextStyle(
        color: AppColors.textSecondary, fontSize: 14,
        fontWeight: FontWeight.w400, height: 1.5),
      bodySmall: TextStyle(
        color: AppColors.textHint, fontSize: 12,
        fontWeight: FontWeight.w400),
      labelLarge: TextStyle(
        color: AppColors.navy, fontSize: 14,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.2, fontFamily: 'Cinzel'),
      labelMedium: TextStyle(
        color: AppColors.navy, fontSize: 12,
        fontWeight: FontWeight.w600, letterSpacing: 0.8),
      labelSmall: TextStyle(
        color: AppColors.textHint, fontSize: 10,
        fontWeight: FontWeight.w500, letterSpacing: 0.5),
    ),
  );
}
