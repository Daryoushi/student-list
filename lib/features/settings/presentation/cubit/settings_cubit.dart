import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unitrack_students/core/config/developer_profile.dart';
import 'package:unitrack_students/features/settings/presentation/cubit/settings_state.dart';

/// Manages app-wide theme, locale (FA/EN), and MockAPI sync preferences.
class SettingsCubit extends Cubit<SettingsState> {
  static const String _themeKey = 'unitrack_theme_mode';
  static const String _localeKey = 'unitrack_locale_code';
  static const String _autoSyncKey = 'unitrack_auto_sync';
  static const String _apiUrlKey = 'unitrack_api_base_url';

  final SharedPreferences _prefs;

  SettingsCubit(this._prefs) : super(_loadInitialState(_prefs));

  static SettingsState _loadInitialState(SharedPreferences prefs) {
    final themeIndex = prefs.getInt(_themeKey);
    final themeMode = (themeIndex != null &&
            themeIndex >= 0 &&
            themeIndex < ThemeMode.values.length)
        ? ThemeMode.values[themeIndex]
        : ThemeMode.system;

    final langCode = prefs.getString(_localeKey);
    final locale = (langCode == 'en' || langCode == 'fa')
        ? Locale(langCode!)
        : const Locale('fa');

    final autoSync = prefs.getBool(_autoSyncKey) ?? false;
    final storedUrl = prefs.getString(_apiUrlKey);
    final apiBaseUrl = (storedUrl != null && storedUrl.trim().isNotEmpty)
        ? storedUrl.trim()
        : DeveloperProfile.defaultApiBaseUrl;

    return SettingsState(
      themeMode: themeMode,
      locale: locale,
      autoSyncEnabled: autoSync,
      apiBaseUrl: apiBaseUrl,
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    emit(state.copyWith(themeMode: mode));
    await _prefs.setInt(_themeKey, mode.index);
  }

  Future<void> toggleLightDark(Brightness platformBrightness) async {
    final currentlyDark = switch (state.themeMode) {
      ThemeMode.dark => true,
      ThemeMode.light => false,
      ThemeMode.system => platformBrightness == Brightness.dark,
    };
    await setThemeMode(currentlyDark ? ThemeMode.light : ThemeMode.dark);
  }

  Future<void> setLocale(Locale locale) async {
    emit(state.copyWith(locale: locale));
    await _prefs.setString(_localeKey, locale.languageCode);
  }

  Future<void> toggleLanguage() async {
    final next = state.locale.languageCode == 'fa'
        ? const Locale('en')
        : const Locale('fa');
    await setLocale(next);
  }

  Future<void> setAutoSync(bool enabled) async {
    emit(state.copyWith(autoSyncEnabled: enabled));
    await _prefs.setBool(_autoSyncKey, enabled);
  }

  Future<void> setApiBaseUrl(String url) async {
    final cleaned = url.trim().replaceAll(RegExp(r'/+$'), '');
    if (cleaned.isEmpty) return;
    emit(state.copyWith(apiBaseUrl: cleaned));
    await _prefs.setString(_apiUrlKey, cleaned);
  }

  Future<void> resetApiBaseUrl() async {
    emit(state.copyWith(apiBaseUrl: DeveloperProfile.defaultApiBaseUrl));
    await _prefs.setString(_apiUrlKey, DeveloperProfile.defaultApiBaseUrl);
  }
}
