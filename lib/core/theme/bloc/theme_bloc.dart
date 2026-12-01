import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sarjan_construction/core/theme/app_color_scheme.dart';
import 'package:sarjan_construction/core/theme/bloc/theme_event.dart';
import 'package:sarjan_construction/core/theme/bloc/theme_state.dart';

class ThemeBloc extends Bloc<ThemeEvent, ThemeState> {
  static const String _keyColorTheme = 'theme_color_name';
  static const String _keyThemeMode = 'theme_mode_dark';

  final SharedPreferences? _prefs;

  ThemeBloc({
    AppColorTheme? initialTheme,
    ThemeMode? initialMode,
    SharedPreferences? prefs,
  })  : _prefs = prefs,
        super(
          ThemeState(
            colorTheme: initialTheme ?? _loadColorTheme(prefs),
            themeMode: initialMode ?? _loadThemeMode(prefs),
          ),
        ) {
    on<ChangeThemeColor>((event, emit) {
      _prefs?.setString(_keyColorTheme, event.colorTheme.name);
      emit(state.copyWith(colorTheme: event.colorTheme));
    });

    on<ChangeThemeMode>((event, emit) {
      _prefs?.setBool(_keyThemeMode, event.mode == ThemeMode.dark);
      emit(state.copyWith(themeMode: event.mode));
    });

    on<ToggleThemeMode>((event, emit) {
      final nextMode =
          state.themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
      _prefs?.setBool(_keyThemeMode, nextMode == ThemeMode.dark);
      emit(state.copyWith(themeMode: nextMode));
    });
  }

  static AppColorTheme _loadColorTheme(SharedPreferences? prefs) {
    final saved = prefs?.getString(_keyColorTheme);
    if (saved == null || saved.isEmpty) return AppColorTheme.orange;
    return AppColorTheme.fromName(saved);
  }

  static ThemeMode _loadThemeMode(SharedPreferences? prefs) {
    final isDark = prefs?.getBool(_keyThemeMode);
    if (isDark == null) return ThemeMode.light;
    return isDark ? ThemeMode.dark : ThemeMode.light;
  }
}
