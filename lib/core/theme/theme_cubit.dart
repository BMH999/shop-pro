import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists and toggles the application's [ThemeMode] (System / Light / Dark).
class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit(this._prefs) : super(_loadInitial(_prefs));

  static const String _storageKey = 'shoppro_theme_mode';
  final SharedPreferences _prefs;

  static ThemeMode _loadInitial(SharedPreferences prefs) {
    final stored = prefs.getString(_storageKey);
    return switch (stored) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> toggleTheme(Brightness currentPlatformBrightness) async {
    final isCurrentlyDark = state == ThemeMode.dark ||
        (state == ThemeMode.system &&
            currentPlatformBrightness == Brightness.dark);
    final next = isCurrentlyDark ? ThemeMode.light : ThemeMode.dark;
    await _prefs.setString(_storageKey, next.name);
    emit(next);
  }
}
