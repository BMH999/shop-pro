import 'package:material_ui/material_ui.dart';

/// Strict two-color brand palette for the entire ShopPro Inventory system:
/// - [deepRed] (`#D62828`) — Primary canvas & signature brand tone
/// - [warmCream] (`#FFF3E0`) — Crisp fill, interactive buttons, banners & foreground
abstract final class AppColors {
  static const Color deepRed = Color(0xFFD62828);
  static const Color warmCream = Color(0xFFFFF3E0);
}

/// Material 3 themes built exclusively from [AppColors.deepRed] (`#D62828`)
/// and [AppColors.warmCream] (`#FFF3E0`).
///
/// - [light] (default): Deep Red (`#D62828`) canvas with Warm Cream (`#FFF3E0`) fills.
/// - [dark] (alternate): Warm Cream (`#FFF3E0`) canvas with Deep Red (`#D62828`) fills.
class AppTheme {
  /// Default theme: Deep Red (`#D62828`) primary canvas + Warm Cream (`#FFF3E0`) fills.
  static ThemeData get light => _buildTheme(
        canvas: AppColors.deepRed,
        fill: AppColors.warmCream,
        brightness: Brightness.dark,
      );

  /// Swapped alternate theme: Warm Cream (`#FFF3E0`) canvas + Deep Red (`#D62828`) fills.
  static ThemeData get dark => _buildTheme(
        canvas: AppColors.warmCream,
        fill: AppColors.deepRed,
        brightness: Brightness.light,
      );

  static ThemeData _buildTheme({
    required Color canvas,
    required Color fill,
    required Brightness brightness,
  }) {
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: fill,
      onPrimary: canvas,
      primaryContainer: fill.withValues(alpha: 0.16),
      onPrimaryContainer: fill,
      secondary: canvas,
      onSecondary: fill,
      secondaryContainer: fill.withValues(alpha: 0.14),
      onSecondaryContainer: fill,
      tertiary: fill,
      onTertiary: canvas,
      error: fill,
      onError: canvas,
      errorContainer: fill,
      onErrorContainer: canvas,
      surface: canvas,
      onSurface: fill,
      onSurfaceVariant: fill.withValues(alpha: 0.78),
      outline: fill.withValues(alpha: 0.45),
      outlineVariant: fill.withValues(alpha: 0.25),
      surfaceContainerLowest: canvas,
      surfaceContainerLow: canvas,
      surfaceContainer: canvas,
      surfaceContainerHigh: fill.withValues(alpha: 0.08),
      surfaceContainerHighest: fill.withValues(alpha: 0.14),
      inverseSurface: fill,
      onInverseSurface: canvas,
      inversePrimary: canvas,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: canvas,
      canvasColor: canvas,
      dividerColor: fill.withValues(alpha: 0.2),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 1,
        backgroundColor: canvas,
        foregroundColor: fill,
        surfaceTintColor: canvas,
        titleTextStyle: TextStyle(
          color: fill,
          fontSize: 20,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: canvas,
        surfaceTintColor: canvas,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: fill.withValues(alpha: 0.30),
            width: 1.2,
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: canvas,
        surfaceTintColor: canvas,
        titleTextStyle: TextStyle(
          color: fill,
          fontSize: 20,
          fontWeight: FontWeight.w800,
        ),
        contentTextStyle: TextStyle(
          color: fill.withValues(alpha: 0.88),
          fontSize: 14,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: fill.withValues(alpha: 0.35)),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: canvas,
        surfaceTintColor: canvas,
        dragHandleColor: fill,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: canvas,
        surfaceTintColor: canvas,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: fill.withValues(alpha: 0.35)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: fill,
        contentTextStyle: TextStyle(
          color: canvas,
          fontWeight: FontWeight.w700,
        ),
        actionTextColor: canvas,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: fill.withValues(alpha: 0.08),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: TextStyle(color: fill.withValues(alpha: 0.6)),
        labelStyle: TextStyle(color: fill.withValues(alpha: 0.85)),
        prefixIconColor: fill,
        suffixIconColor: fill,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: fill.withValues(alpha: 0.35)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: fill.withValues(alpha: 0.32)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: fill, width: 1.8),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: canvas,
        selectedColor: fill,
        checkmarkColor: canvas,
        labelStyle: TextStyle(
          color: fill,
          fontWeight: FontWeight.w600,
        ),
        secondaryLabelStyle: TextStyle(
          color: canvas,
          fontWeight: FontWeight.w700,
        ),
        side: BorderSide(color: fill.withValues(alpha: 0.4)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: fill,
          foregroundColor: canvas,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: fill,
          side: BorderSide(color: fill.withValues(alpha: 0.55)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: fill),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: fill,
        foregroundColor: canvas,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: fill,
        linearTrackColor: fill.withValues(alpha: 0.2),
      ),
    );
  }
}
