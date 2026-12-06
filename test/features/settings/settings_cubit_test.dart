import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unitrack_students/core/config/developer_profile.dart';
import 'package:unitrack_students/features/settings/presentation/cubit/settings_cubit.dart';

void main() {
  test('SettingsCubit loads defaults and persists updates', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    final cubit = SettingsCubit(prefs);
    expect(cubit.state.themeMode, ThemeMode.system);
    expect(cubit.state.locale, const Locale('fa'));
    expect(cubit.state.autoSyncEnabled, isFalse);
    expect(cubit.state.apiBaseUrl, DeveloperProfile.defaultApiBaseUrl);

    await cubit.toggleLanguage();
    expect(cubit.state.locale, const Locale('en'));

    await cubit.setThemeMode(ThemeMode.dark);
    expect(cubit.state.themeMode, ThemeMode.dark);

    await cubit.setAutoSync(true);
    expect(cubit.state.autoSyncEnabled, isTrue);

    await cubit.setApiBaseUrl('https://example.mockapi.io/api/v1///');
    expect(cubit.state.apiBaseUrl, 'https://example.mockapi.io/api/v1');

    // Recreate cubit to verify persistence across sessions.
    final reloaded = SettingsCubit(prefs);
    expect(reloaded.state.locale, const Locale('en'));
    expect(reloaded.state.themeMode, ThemeMode.dark);
    expect(reloaded.state.autoSyncEnabled, isTrue);
    expect(reloaded.state.apiBaseUrl, 'https://example.mockapi.io/api/v1');

    await reloaded.resetApiBaseUrl();
    expect(reloaded.state.apiBaseUrl, DeveloperProfile.defaultApiBaseUrl);

    await cubit.close();
    await reloaded.close();
  });
}
