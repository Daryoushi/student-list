import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:unitrack_students/core/l10n/app_localizations.dart';
import 'package:unitrack_students/core/utils/responsive.dart';
import 'package:unitrack_students/features/about/presentation/screens/about_settings_screen.dart';
import 'package:unitrack_students/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:unitrack_students/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:unitrack_students/features/students/presentation/cubit/students_cubit.dart';
import 'package:unitrack_students/features/students/presentation/cubit/students_state.dart';
import 'package:unitrack_students/features/students/presentation/screens/student_form_screen.dart';
import 'package:unitrack_students/features/students/presentation/screens/students_list_screen.dart';

/// Responsive application shell providing NavigationBar on mobile and
/// NavigationRail on tablet/desktop, plus quick language & theme toggles.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;

  void _handleFeedback(BuildContext context, StudentsState state) {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final cubit = context.read<StudentsCubit>();

    if (state.errorMessage != null) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(state.errorMessage!),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      cubit.clearFeedback();
      return;
    }

    final feedback = state.feedback;
    if (feedback == null) return;

    final message = switch (feedback.type) {
      StudentsFeedbackType.added => l10n.studentAddedMessage,
      StudentsFeedbackType.updated => l10n.studentUpdatedMessage,
      StudentsFeedbackType.deleted =>
        l10n.studentDeletedMessage(feedback.subjectName ?? ''),
      StudentsFeedbackType.restored => l10n.studentRestoredMessage,
      StudentsFeedbackType.synced => l10n.syncSuccessMessage(
          feedback.pushedCount ?? 0,
          feedback.pulledCount ?? 0,
        ),
      StudentsFeedbackType.resetSample => l10n.resetSampleSuccess,
    };

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          action: feedback.type == StudentsFeedbackType.deleted
              ? SnackBarAction(
                  label: l10n.undo,
                  onPressed: cubit.undoDelete,
                )
              : null,
        ),
      );
    cubit.clearFeedback();
  }

  void _openAddStudent(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const StudentFormScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final settingsCubit = context.read<SettingsCubit>();
    final isDark = theme.brightness == Brightness.dark;

    final titles = [
      l10n.appName,
      l10n.navDashboard,
      l10n.navSettings,
    ];

    const pages = [
      StudentsListScreen(),
      DashboardScreen(),
      AboutSettingsScreen(),
    ];

    return BlocListener<StudentsCubit, StudentsState>(
      listenWhen: (prev, curr) =>
          prev.feedback != curr.feedback ||
          prev.errorMessage != curr.errorMessage,
      listener: _handleFeedback,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isCompact =
              ResponsiveBreakpoints.isCompact(constraints.maxWidth);
          final isExpanded =
              ResponsiveBreakpoints.isExpanded(constraints.maxWidth);

          return Scaffold(
            appBar: AppBar(
              title: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.school_rounded,
                      size: 20,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          titles[_selectedIndex],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (_selectedIndex == 0)
                          Text(
                            l10n.appSubtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.textTheme.bodySmall?.color,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: settingsCubit.toggleLanguage,
                  style: TextButton.styleFrom(
                    minimumSize: const Size(48, 44),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                  child: Tooltip(
                    message: l10n.switchLanguageTooltip,
                    child: Text(
                      l10n.isPersian ? 'EN' : 'فا',
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: l10n.toggleThemeTooltip,
                  onPressed: () => settingsCubit.toggleLightDark(
                    MediaQuery.platformBrightnessOf(context),
                  ),
                  icon: Icon(
                    isDark
                        ? Icons.light_mode_outlined
                        : Icons.dark_mode_outlined,
                  ),
                ),
                const SizedBox(width: 6),
              ],
            ),
            floatingActionButton: _selectedIndex < 2
                ? FloatingActionButton.extended(
                    onPressed: () => _openAddStudent(context),
                    icon: const Icon(Icons.person_add_alt_1_rounded),
                    label: Text(l10n.addStudent),
                  )
                : null,
            bottomNavigationBar: isCompact
                ? NavigationBar(
                    selectedIndex: _selectedIndex,
                    onDestinationSelected: (idx) =>
                        setState(() => _selectedIndex = idx),
                    destinations: [
                      NavigationDestination(
                        icon: const Icon(Icons.people_outline_rounded),
                        selectedIcon: const Icon(Icons.people_rounded),
                        label: l10n.navStudents,
                      ),
                      NavigationDestination(
                        icon: const Icon(Icons.analytics_outlined),
                        selectedIcon: const Icon(Icons.analytics_rounded),
                        label: l10n.navDashboard,
                      ),
                      NavigationDestination(
                        icon: const Icon(Icons.tune_outlined),
                        selectedIcon: const Icon(Icons.tune_rounded),
                        label: l10n.navSettings,
                      ),
                    ],
                  )
                : null,
            body: isCompact
                ? IndexedStack(index: _selectedIndex, children: pages)
                : Row(
                    children: [
                      NavigationRail(
                        extended: isExpanded,
                        selectedIndex: _selectedIndex,
                        onDestinationSelected: (idx) =>
                            setState(() => _selectedIndex = idx),
                        destinations: [
                          NavigationRailDestination(
                            icon: const Icon(Icons.people_outline_rounded),
                            selectedIcon: const Icon(Icons.people_rounded),
                            label: Text(l10n.navStudents),
                          ),
                          NavigationRailDestination(
                            icon: const Icon(Icons.analytics_outlined),
                            selectedIcon: const Icon(Icons.analytics_rounded),
                            label: Text(l10n.navDashboard),
                          ),
                          NavigationRailDestination(
                            icon: const Icon(Icons.tune_outlined),
                            selectedIcon: const Icon(Icons.tune_rounded),
                            label: Text(l10n.navSettings),
                          ),
                        ],
                      ),
                      const VerticalDivider(width: 1),
                      Expanded(
                        child: IndexedStack(
                          index: _selectedIndex,
                          children: pages,
                        ),
                      ),
                    ],
                  ),
          );
        },
      ),
    );
  }
}
