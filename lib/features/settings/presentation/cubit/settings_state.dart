import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:unitrack_students/core/config/developer_profile.dart';

/// Persisted user preferences for theme, language, and MockAPI sync.
class SettingsState extends Equatable {
  final ThemeMode themeMode;
  final Locale locale;
  final bool autoSyncEnabled;
  final String apiBaseUrl;

  const SettingsState({
    this.themeMode = ThemeMode.system,
    this.locale = const Locale('fa'),
    this.autoSyncEnabled = false,
    this.apiBaseUrl = DeveloperProfile.defaultApiBaseUrl,
  });

  SettingsState copyWith({
    ThemeMode? themeMode,
    Locale? locale,
    bool? autoSyncEnabled,
    String? apiBaseUrl,
  }) {
    return SettingsState(
      themeMode: themeMode ?? this.themeMode,
      locale: locale ?? this.locale,
      autoSyncEnabled: autoSyncEnabled ?? this.autoSyncEnabled,
      apiBaseUrl: apiBaseUrl ?? this.apiBaseUrl,
    );
  }

  @override
  List<Object?> get props => [themeMode, locale, autoSyncEnabled, apiBaseUrl];
}
