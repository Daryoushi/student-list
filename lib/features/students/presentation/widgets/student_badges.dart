import 'package:flutter/material.dart';
import 'package:unitrack_students/core/l10n/app_localizations.dart';
import 'package:unitrack_students/core/theme/app_colors.dart';
import 'package:unitrack_students/features/students/domain/entities/student.dart';

/// Semantic color and icon palette pair for badges across Light/Dark themes.
typedef BadgeStyle = ({Color foreground, Color background, IconData icon});

abstract final class AcademicBadgeStyles {
  static BadgeStyle forStanding(GpaStanding standing, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return switch (standing) {
      GpaStanding.honors => (
          foreground: isDark ? AppColors.honorsDark : AppColors.honorsLight,
          background: isDark ? AppColors.honorsBgDark : AppColors.honorsBgLight,
          icon: Icons.workspace_premium_rounded,
        ),
      GpaStanding.good => (
          foreground: isDark ? AppColors.goodDark : AppColors.goodLight,
          background: isDark ? AppColors.goodBgDark : AppColors.goodBgLight,
          icon: Icons.trending_up_rounded,
        ),
      GpaStanding.regular => (
          foreground: isDark ? AppColors.regularDark : AppColors.regularLight,
          background:
              isDark ? AppColors.regularBgDark : AppColors.regularBgLight,
          icon: Icons.school_outlined,
        ),
      GpaStanding.probation => (
          foreground:
              isDark ? AppColors.probationDark : AppColors.probationLight,
          background:
              isDark ? AppColors.probationBgDark : AppColors.probationBgLight,
          icon: Icons.warning_amber_rounded,
        ),
    };
  }

  static BadgeStyle forStatus(AcademicStatus status, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return switch (status) {
      AcademicStatus.active => (
          foreground: isDark ? AppColors.goodDark : AppColors.goodLight,
          background: isDark ? AppColors.goodBgDark : AppColors.goodBgLight,
          icon: Icons.check_circle_outline_rounded,
        ),
      AcademicStatus.graduated => (
          foreground:
              isDark ? AppColors.graduatedDark : AppColors.graduatedLight,
          background:
              isDark ? AppColors.graduatedBgDark : AppColors.graduatedBgLight,
          icon: Icons.military_tech_outlined,
        ),
      AcademicStatus.onLeave => (
          foreground: isDark ? AppColors.onLeaveDark : AppColors.onLeaveLight,
          background:
              isDark ? AppColors.onLeaveBgDark : AppColors.onLeaveBgLight,
          icon: Icons.pause_circle_outline_rounded,
        ),
      AcademicStatus.probation => (
          foreground:
              isDark ? AppColors.probationDark : AppColors.probationLight,
          background:
              isDark ? AppColors.probationBgDark : AppColors.probationBgLight,
          icon: Icons.report_problem_outlined,
        ),
    };
  }
}

/// Pill displaying formatted GPA alongside semantic standing icon and label.
class GpaStandingPill extends StatelessWidget {
  final double gpa;
  final GpaStanding standing;
  final bool compact;

  const GpaStandingPill({
    super.key,
    required this.gpa,
    required this.standing,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final style = AcademicBadgeStyles.forStanding(
      standing,
      Theme.of(context).brightness,
    );

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: style.background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(
            child: Icon(style.icon, size: compact ? 14 : 16, color: style.foreground),
          ),
          const SizedBox(width: 4),
          Text(
            compact
                ? l10n.formatGpa(gpa)
                : '${l10n.formatGpa(gpa)} · ${l10n.standingLabelFor(standing)}',
            style: TextStyle(
              fontSize: compact ? 12 : 12.5,
              fontWeight: FontWeight.w700,
              color: style.foreground,
            ),
          ),
        ],
      ),
    );
  }
}

/// Pill displaying enrollment status with both icon and text label.
class AcademicStatusPill extends StatelessWidget {
  final AcademicStatus status;

  const AcademicStatusPill({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final style = AcademicBadgeStyles.forStatus(
      status,
      Theme.of(context).brightness,
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: style.background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(
            child: Icon(style.icon, size: 14, color: style.foreground),
          ),
          const SizedBox(width: 5),
          Text(
            l10n.statusLabelFor(status),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: style.foreground,
            ),
          ),
        ],
      ),
    );
  }
}
