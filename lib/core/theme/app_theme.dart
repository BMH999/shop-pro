import 'package:material_ui/material_ui.dart';

/// Official brand color palette extracted from Ophir IT Solutions
/// (`https://ophir-itsolutions.com/`):
/// - Signature Green: `#5BB450` (primary brand), `#146C43` (deep green), `#11300B` (forest dark)
/// - Mint Surfaces: `#F4FFF1` (canvas), `#EBF7ED` / `#E8F5EE` / `#E2F5DC` (soft tints)
/// - Ophir Gold: `#F5B81A` (highlights & warnings)
/// - Alert Crimson: `#DC3545` (destructive & out-of-stock alerts)
abstract final class AppColors {
  // Ophir Brand Greens
  static const Color ophirGreen = Color(0xFF5BB450);
  static const Color ophirDeepGreen = Color(0xFF146C43);
  static const Color ophirForest = Color(0xFF11300B);

  // Ophir Mint & Neutral Surfaces
  static const Color mintCanvas = Color(0xFFF4FFF1);
  static const Color mintSoft = Color(0xFFEBF7ED);
  static const Color mintTint = Color(0xFFE8F5EE);
  static const Color mintBorder = Color(0xFFCDE7C7);
  static const Color inkMuted = Color(0xFF4A6347);

  // Dark Mode Forest Surfaces
  static const Color darkBg = Color(0xFF0B1A09);
  static const Color darkSurface = Color(0xFF132910);
  static const Color darkBorder = Color(0xFF23451E);

  // Accents & Semantic Statuses
  static const Color ophirGold = Color(0xFFF5B81A);
  static const Color warningText = Color(0xFF9A6B00);
  static const Color warningSoft = Color(0xFFFFF8E1);
  static const Color danger = Color(0xFFDC3545);
  static const Color dangerSoft = Color(0xFFFDECEC);
}

/// Material 3 light & dark themes styled directly after Ophir IT Solutions.
class AppTheme {
  static ThemeData get light {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.ophirGreen,
      primary: AppColors.ophirDeepGreen,
      secondary: AppColors.ophirGreen,
      tertiary: AppColors.ophirGold,
      error: AppColors.danger,
      brightness: Brightness.light,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.mintCanvas,
      dividerColor: AppColors.mintBorder,
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 1,
        backgroundColor: AppColors.mintCanvas,
        foregroundColor: AppColors.ophirForest,
        surfaceTintColor: Colors.white,
        titleTextStyle: TextStyle(
          color: AppColors.ophirForest,
          fontSize: 20,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: Colors.white,
        surfaceTintColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.mintBorder),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: AppColors.ophirForest,
        contentTextStyle: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
        actionTextColor: AppColors.ophirGold,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: const TextStyle(color: AppColors.inkMuted),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.mintBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.mintBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              const BorderSide(color: AppColors.ophirGreen, width: 1.8),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: Colors.white,
        selectedColor: AppColors.ophirGreen.withValues(alpha: 0.18),
        side: const BorderSide(color: AppColors.mintBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.ophirDeepGreen,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.ophirForest,
          side: const BorderSide(color: AppColors.mintBorder),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.ophirGreen,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  static ThemeData get dark {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.ophirGreen,
      primary: AppColors.ophirGreen,
      secondary: AppColors.ophirGold,
      error: const Color(0xFFFF6B7A),
      brightness: Brightness.dark,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.darkBg,
      dividerColor: AppColors.darkBorder,
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 1,
        backgroundColor: AppColors.darkBg,
        foregroundColor: AppColors.mintCanvas,
        surfaceTintColor: AppColors.darkSurface,
        titleTextStyle: TextStyle(
          color: AppColors.mintCanvas,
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
          side: const BorderSide(color: AppColors.darkBorder),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.darkSurface,
        surfaceTintColor: AppColors.darkSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.darkSurface,
        surfaceTintColor: AppColors.darkSurface,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.darkSurface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.darkBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.darkBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              const BorderSide(color: AppColors.ophirGreen, width: 1.6),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.darkSurface,
        side: const BorderSide(color: AppColors.darkBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.ophirGreen,
        foregroundColor: AppColors.ophirForest,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}
