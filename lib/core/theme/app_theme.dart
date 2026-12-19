import 'package:material_ui/material_ui.dart';

/// Strict two-color brand palette for the entire ShopPro Inventory system:
/// - [warmCream] (`#FFF3E0`) — Primary canvas & light surface / on-red foreground
/// - [deepRed] (`#D62828`) — Signature fill, interactive accents & typography
abstract final class AppColors {
  static const Color deepRed = Color(0xFFD62828);
  static const Color warmCream = Color(0xFFFFF3E0);
}

/// Material 3 light & inverted-red dark themes built exclusively from
/// [AppColors.deepRed] (`#D62828`) and [AppColors.warmCream] (`#FFF3E0`).
class AppTheme {
  static ThemeData get light {
    final colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.deepRed,
      onPrimary: AppColors.warmCream,
      primaryContainer: AppColors.deepRed.withValues(alpha: 0.12),
      onPrimaryContainer: AppColors.deepRed,
      secondary: AppColors.warmCream,
      onSecondary: AppColors.deepRed,
      secondaryContainer: AppColors.deepRed.withValues(alpha: 0.10),
      onSecondaryContainer: AppColors.deepRed,
      tertiary: AppColors.deepRed,
      onTertiary: AppColors.warmCream,
      error: AppColors.deepRed,
      onError: AppColors.warmCream,
      errorContainer: AppColors.deepRed,
      onErrorContainer: AppColors.warmCream,
      surface: AppColors.warmCream,
      onSurface: AppColors.deepRed,
      onSurfaceVariant: AppColors.deepRed.withValues(alpha: 0.72),
      outline: AppColors.deepRed.withValues(alpha: 0.45),
      outlineVariant: AppColors.deepRed.withValues(alpha: 0.22),
      surfaceContainerLowest: AppColors.warmCream,
      surfaceContainerLow: AppColors.warmCream,
      surfaceContainer: AppColors.warmCream,
      surfaceContainerHigh: AppColors.deepRed.withValues(alpha: 0.06),
      surfaceContainerHighest: AppColors.deepRed.withValues(alpha: 0.10),
      inverseSurface: AppColors.deepRed,
      onInverseSurface: AppColors.warmCream,
      inversePrimary: AppColors.warmCream,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.warmCream,
      canvasColor: AppColors.warmCream,
      dividerColor: AppColors.deepRed.withValues(alpha: 0.18),
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 1,
        backgroundColor: AppColors.warmCream,
        foregroundColor: AppColors.deepRed,
        surfaceTintColor: AppColors.warmCream,
        titleTextStyle: TextStyle(
          color: AppColors.deepRed,
          fontSize: 20,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: AppColors.warmCream,
        surfaceTintColor: AppColors.warmCream,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: AppColors.deepRed.withValues(alpha: 0.22),
            width: 1.2,
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.warmCream,
        surfaceTintColor: AppColors.warmCream,
        titleTextStyle: const TextStyle(
          color: AppColors.deepRed,
          fontSize: 20,
          fontWeight: FontWeight.w800,
        ),
        contentTextStyle: TextStyle(
          color: AppColors.deepRed.withValues(alpha: 0.85),
          fontSize: 14,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: AppColors.deepRed.withValues(alpha: 0.25)),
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
          side: BorderSide(color: AppColors.deepRed.withValues(alpha: 0.25)),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: AppColors.deepRed,
        contentTextStyle: TextStyle(
          color: AppColors.warmCream,
          fontWeight: FontWeight.w600,
        ),
        actionTextColor: AppColors.warmCream,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.deepRed.withValues(alpha: 0.04),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: TextStyle(color: AppColors.deepRed.withValues(alpha: 0.5)),
        labelStyle: TextStyle(color: AppColors.deepRed.withValues(alpha: 0.8)),
        prefixIconColor: AppColors.deepRed,
        suffixIconColor: AppColors.deepRed,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              BorderSide(color: AppColors.deepRed.withValues(alpha: 0.3)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              BorderSide(color: AppColors.deepRed.withValues(alpha: 0.28)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.deepRed, width: 1.8),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.warmCream,
        selectedColor: AppColors.deepRed,
        checkmarkColor: AppColors.warmCream,
        labelStyle: const TextStyle(
          color: AppColors.deepRed,
          fontWeight: FontWeight.w600,
        ),
        secondaryLabelStyle: const TextStyle(
          color: AppColors.warmCream,
          fontWeight: FontWeight.w700,
        ),
        side: BorderSide(color: AppColors.deepRed.withValues(alpha: 0.32)),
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
          foregroundColor: AppColors.deepRed,
          side: BorderSide(color: AppColors.deepRed.withValues(alpha: 0.5)),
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
        linearTrackColor: AppColors.deepRed.withValues(alpha: 0.16),
      ),
    );
  }

  /// Inverted two-tone dark mode: Deep Red canvas (`#D62828`) with Warm Cream (`#FFF3E0`) surfaces & ink.
  static ThemeData get dark {
    final colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: AppColors.warmCream,
      onPrimary: AppColors.deepRed,
      primaryContainer: AppColors.warmCream.withValues(alpha: 0.16),
      onPrimaryContainer: AppColors.warmCream,
      secondary: AppColors.deepRed,
      onSecondary: AppColors.warmCream,
      secondaryContainer: AppColors.warmCream.withValues(alpha: 0.14),
      onSecondaryContainer: AppColors.warmCream,
      tertiary: AppColors.warmCream,
      onTertiary: AppColors.deepRed,
      error: AppColors.warmCream,
      onError: AppColors.deepRed,
      errorContainer: AppColors.warmCream,
      onErrorContainer: AppColors.deepRed,
      surface: AppColors.deepRed,
      onSurface: AppColors.warmCream,
      onSurfaceVariant: AppColors.warmCream.withValues(alpha: 0.78),
      outline: AppColors.warmCream.withValues(alpha: 0.45),
      outlineVariant: AppColors.warmCream.withValues(alpha: 0.25),
      surfaceContainerLowest: AppColors.deepRed,
      surfaceContainerLow: AppColors.deepRed,
      surfaceContainer: AppColors.deepRed,
      surfaceContainerHigh: AppColors.warmCream.withValues(alpha: 0.08),
      surfaceContainerHighest: AppColors.warmCream.withValues(alpha: 0.14),
      inverseSurface: AppColors.warmCream,
      onInverseSurface: AppColors.deepRed,
      inversePrimary: AppColors.deepRed,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.deepRed,
      canvasColor: AppColors.deepRed,
      dividerColor: AppColors.warmCream.withValues(alpha: 0.2),
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 1,
        backgroundColor: AppColors.deepRed,
        foregroundColor: AppColors.warmCream,
        surfaceTintColor: AppColors.deepRed,
        titleTextStyle: TextStyle(
          color: AppColors.warmCream,
          fontSize: 20,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: AppColors.deepRed,
        surfaceTintColor: AppColors.deepRed,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: AppColors.warmCream.withValues(alpha: 0.30),
            width: 1.2,
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.deepRed,
        surfaceTintColor: AppColors.deepRed,
        titleTextStyle: const TextStyle(
          color: AppColors.warmCream,
          fontSize: 20,
          fontWeight: FontWeight.w800,
        ),
        contentTextStyle: TextStyle(
          color: AppColors.warmCream.withValues(alpha: 0.88),
          fontSize: 14,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: AppColors.warmCream.withValues(alpha: 0.35)),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.deepRed,
        surfaceTintColor: AppColors.deepRed,
        dragHandleColor: AppColors.warmCream,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: AppColors.deepRed,
        surfaceTintColor: AppColors.deepRed,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: AppColors.warmCream.withValues(alpha: 0.35)),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: AppColors.warmCream,
        contentTextStyle: TextStyle(
          color: AppColors.deepRed,
          fontWeight: FontWeight.w700,
        ),
        actionTextColor: AppColors.deepRed,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.warmCream.withValues(alpha: 0.08),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle:
            TextStyle(color: AppColors.warmCream.withValues(alpha: 0.6)),
        labelStyle:
            TextStyle(color: AppColors.warmCream.withValues(alpha: 0.85)),
        prefixIconColor: AppColors.warmCream,
        suffixIconColor: AppColors.warmCream,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              BorderSide(color: AppColors.warmCream.withValues(alpha: 0.35)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              BorderSide(color: AppColors.warmCream.withValues(alpha: 0.32)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.warmCream, width: 1.8),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.deepRed,
        selectedColor: AppColors.warmCream,
        checkmarkColor: AppColors.deepRed,
        labelStyle: const TextStyle(
          color: AppColors.warmCream,
          fontWeight: FontWeight.w600,
        ),
        secondaryLabelStyle: const TextStyle(
          color: AppColors.deepRed,
          fontWeight: FontWeight.w700,
        ),
        side: BorderSide(color: AppColors.warmCream.withValues(alpha: 0.4)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.warmCream,
          foregroundColor: AppColors.deepRed,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.warmCream,
          side: BorderSide(color: AppColors.warmCream.withValues(alpha: 0.55)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: AppColors.warmCream),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.warmCream,
        foregroundColor: AppColors.deepRed,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: AppColors.warmCream,
        linearTrackColor: AppColors.warmCream.withValues(alpha: 0.2),
      ),
    );
  }
}
