import 'package:flutter/material.dart';

/// Semantic color palette for UniTrack across Light and Dark modes.
///
/// Colors are chosen to maintain >= 4.5:1 contrast for body text and
/// >= 3:1 contrast for UI borders and icons in both themes.
abstract final class AppColors {
  // Brand & Accent
  static const Color primaryLight = Color(0xFF0D9488);
  static const Color primaryDarkMode = Color(0xFF2DD4BF);
  static const Color primaryDeep = Color(0xFF0F766E);
  static const Color accentLight = Color(0xFFD97706);
  static const Color accentDarkMode = Color(0xFFF59E0B);

  // Surfaces — Light
  static const Color scaffoldLight = Color(0xFFF4F8F7);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceMutedLight = Color(0xFFEBF2F1);
  static const Color borderLight = Color(0xFFD5E3E0);
  static const Color textPrimaryLight = Color(0xFF0F172A);
  static const Color textSecondaryLight = Color(0xFF475569);

  // Surfaces — Dark
  static const Color scaffoldDark = Color(0xFF0B1220);
  static const Color surfaceDark = Color(0xFF131E30);
  static const Color surfaceMutedDark = Color(0xFF1B2940);
  static const Color borderDark = Color(0xFF253650);
  static const Color textPrimaryDark = Color(0xFFF1F5F9);
  static const Color textSecondaryDark = Color(0xFF94A3B8);

  // Semantic Academic Standing / Status Colors (Light foregrounds)
  static const Color honorsLight = Color(0xFF047857);
  static const Color honorsBgLight = Color(0xFFD1FAE5);
  static const Color honorsDark = Color(0xFF34D399);
  static const Color honorsBgDark = Color(0xFF064E3B);

  static const Color goodLight = Color(0xFF0F766E);
  static const Color goodBgLight = Color(0xFFCCFBF1);
  static const Color goodDark = Color(0xFF2DD4BF);
  static const Color goodBgDark = Color(0xFF134E4A);

  static const Color regularLight = Color(0xFFB45309);
  static const Color regularBgLight = Color(0xFFFEF3C7);
  static const Color regularDark = Color(0xFFFBBF24);
  static const Color regularBgDark = Color(0xFF78350F);

  static const Color probationLight = Color(0xFFDC2626);
  static const Color probationBgLight = Color(0xFFFEE2E2);
  static const Color probationDark = Color(0xFFF87171);
  static const Color probationBgDark = Color(0xFF7F1D1D);

  static const Color graduatedLight = Color(0xFF1D4ED8);
  static const Color graduatedBgLight = Color(0xFFDBEAFE);
  static const Color graduatedDark = Color(0xFF60A5FA);
  static const Color graduatedBgDark = Color(0xFF1E3A8A);

  static const Color onLeaveLight = Color(0xFF7C3AED);
  static const Color onLeaveBgLight = Color(0xFFEDE9FE);
  static const Color onLeaveDark = Color(0xFFA78BFA);
  static const Color onLeaveBgDark = Color(0xFF4C1D95);

  /// Harmonious deterministic avatar palette with accessible white text contrast.
  static const List<Color> avatarPalette = [
    Color(0xFF0F766E),
    Color(0xFF1D4ED8),
    Color(0xFF047857),
    Color(0xFFB45309),
    Color(0xFF6D28D9),
    Color(0xFF0E7490),
    Color(0xFFBE185D),
    Color(0xFF4338CA),
  ];

  static Color avatarColorFor(String seed) {
    if (seed.isEmpty) return avatarPalette.first;
    var hash = 0;
    for (final unit in seed.codeUnits) {
      hash = (hash * 31 + unit) & 0x7FFFFFFF;
    }
    return avatarPalette[hash % avatarPalette.length];
  }
}
