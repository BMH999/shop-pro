import 'package:material_ui/material_ui.dart';

/// Brand palette for ShopPro Inventory:
/// - [warmCream] (`#FFF3E0`) — Primary canvas & warm background
/// - [frost] (`#E4F0F6`) — Secondary surface (cards, inputs, chips, neutral badges)
/// - [deepRed] (`#D62828`) — Alerts, warnings, errors, destructive & primary accent
abstract final class AppColors {
  static const Color warmCream = Color(0xFFFFF3E0);
  static const Color frost = Color(0xFFE4F0F6);
  static const Color deepRed = Color(0xFFD62828);

  // Neutral high-contrast ink for clean legibility on Warm Cream & Frost.
  static const Color ink = Color(0xFF1F242B);
  static const Color inkMuted = Color(0xFF525B66);
  static const Color darkCanvas = Color(0xFF161A20);
  static const Color darkSurface = Color(0xFF202630);
}

/// Material 3 light & dark themes built around Warm Cream (`#FFF3E0`),
/// Frost (`#E4F0F6`), and Deep Red (`#D62828`) for warnings, alerts, and accents.
class AppTheme {
  static ThemeData get light {
    final colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.deepRed,
      onPrimary: AppColors.warmCream,
      primaryContainer: AppColors.deepRed.withValues(alpha: 0.12),
      onPrimaryContainer: AppColors.deepRed,
      secondary: AppColors.frost,
      onSecondary: AppColors.ink,
      secondaryContainer: AppColors.frost,
      onSecondaryContainer: AppColors.ink,
      tertiary: AppColors.warmCream,
      onTertiary: AppColors.ink,
      error: AppColors.deepRed,
      onError: AppColors.warmCream,
      errorContainer: AppColors.deepRed,
      onErrorContainer: AppColors.warmCream,
      surface: AppColors.warmCream,
      onSurface: AppColors.ink,
      onSurfaceVariant: AppColors.inkMuted,
      outline: AppColors.ink.withValues(alpha: 0.22),
      outlineVariant: AppColors.ink.withValues(alpha: 0.12),
      surfaceContainerLowest: AppColors.warmCream,
      surfaceContainerLow: AppColors.frost,
      surfaceContainer: AppColors.frost,
      surfaceContainerHigh: AppColors.frost,
      surfaceContainerHighest: AppColors.frost,
      inverseSurface: AppColors.ink,
      onInverseSurface: AppColors.warmCream,
      inversePrimary: AppColors.warmCream,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.warmCream,
      canvasColor: AppColors.warmCream,
      dividerColor: AppColors.ink.withValues(alpha: 0.10),
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 1,
        backgroundColor: AppColors.warmCream,
        foregroundColor: AppColors.ink,
        surfaceTintColor: AppColors.warmCream,
        titleTextStyle: TextStyle(
          color: AppColors.ink,
          fontSize: 20,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: AppColors.frost,
        surfaceTintColor: AppColors.frost,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: AppColors.ink.withValues(alpha: 0.08),
            width: 1,
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.warmCream,
        surfaceTintColor: AppColors.warmCream,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: AppColors.ink.withValues(alpha: 0.10)),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.warmCream,
        surfaceTintColor: AppColors.warmCream,
        dragHandleColor: AppColors.deepRed,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: AppColors.warmCream,
        surfaceTintColor: AppColors.warmCream,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: AppColors.ink.withValues(alpha: 0.10)),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: AppColors.ink,
        contentTextStyle: TextStyle(
          color: AppColors.warmCream,
          fontWeight: FontWeight.w600,
        ),
        actionTextColor: AppColors.frost,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.frost,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: const TextStyle(color: AppColors.inkMuted),
        labelStyle: const TextStyle(color: AppColors.inkMuted),
        prefixIconColor: AppColors.inkMuted,
        suffixIconColor: AppColors.inkMuted,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.ink.withValues(alpha: 0.12)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.ink.withValues(alpha: 0.12)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.deepRed, width: 1.6),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.frost,
        selectedColor: AppColors.deepRed,
        checkmarkColor: AppColors.warmCream,
        labelStyle: const TextStyle(
          color: AppColors.ink,
          fontWeight: FontWeight.w600,
        ),
        secondaryLabelStyle: const TextStyle(
          color: AppColors.warmCream,
          fontWeight: FontWeight.w700,
        ),
        side: BorderSide(color: AppColors.ink.withValues(alpha: 0.10)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.deepRed,
          foregroundColor: AppColors.warmCream,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.ink,
          backgroundColor: AppColors.frost,
          side: BorderSide(color: AppColors.ink.withValues(alpha: 0.18)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: AppColors.deepRed),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.deepRed,
        foregroundColor: AppColors.warmCream,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: AppColors.deepRed,
        linearTrackColor: AppColors.frost,
      ),
    );
  }

  static ThemeData get dark {
    final colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: AppColors.deepRed,
      onPrimary: AppColors.warmCream,
      primaryContainer: AppColors.deepRed.withValues(alpha: 0.22),
      onPrimaryContainer: AppColors.warmCream,
      secondary: AppColors.frost,
      onSecondary: AppColors.ink,
      secondaryContainer: AppColors.frost.withValues(alpha: 0.14),
      onSecondaryContainer: AppColors.frost,
      tertiary: AppColors.warmCream,
      onTertiary: AppColors.ink,
      error: AppColors.deepRed,
      onError: AppColors.warmCream,
      errorContainer: AppColors.deepRed,
      onErrorContainer: AppColors.warmCream,
      surface: AppColors.darkCanvas,
      onSurface: AppColors.warmCream,
      onSurfaceVariant: AppColors.frost.withValues(alpha: 0.78),
      outline: AppColors.frost.withValues(alpha: 0.26),
      outlineVariant: AppColors.frost.withValues(alpha: 0.14),
      surfaceContainerLowest: AppColors.darkCanvas,
      surfaceContainerLow: AppColors.darkSurface,
      surfaceContainer: AppColors.darkSurface,
      surfaceContainerHigh: AppColors.darkSurface,
      surfaceContainerHighest: AppColors.frost.withValues(alpha: 0.10),
      inverseSurface: AppColors.warmCream,
      onInverseSurface: AppColors.ink,
      inversePrimary: AppColors.deepRed,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.darkCanvas,
      canvasColor: AppColors.darkCanvas,
      dividerColor: AppColors.frost.withValues(alpha: 0.12),
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 1,
        backgroundColor: AppColors.darkCanvas,
        foregroundColor: AppColors.warmCream,
        surfaceTintColor: AppColors.darkCanvas,
        titleTextStyle: TextStyle(
          color: AppColors.warmCream,
          fontSize: 20,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: AppColors.darkSurface,
        surfaceTintColor: AppColors.darkSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: AppColors.frost.withValues(alpha: 0.14)),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: AppColors.frost,
        contentTextStyle: TextStyle(
          color: AppColors.ink,
          fontWeight: FontWeight.w600,
        ),
        actionTextColor: AppColors.deepRed,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.darkSurface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.frost.withValues(alpha: 0.18)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.frost.withValues(alpha: 0.18)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.deepRed, width: 1.6),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.darkSurface,
        selectedColor: AppColors.deepRed,
        checkmarkColor: AppColors.warmCream,
        labelStyle: const TextStyle(
          color: AppColors.frost,
          fontWeight: FontWeight.w600,
        ),
        secondaryLabelStyle: const TextStyle(
          color: AppColors.warmCream,
          fontWeight: FontWeight.w700,
        ),
        side: BorderSide(color: AppColors.frost.withValues(alpha: 0.18)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.deepRed,
          foregroundColor: AppColors.warmCream,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.deepRed,
        foregroundColor: AppColors.warmCream,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}
