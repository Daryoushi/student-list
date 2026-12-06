import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:unitrack_students/core/config/developer_profile.dart';
import 'package:unitrack_students/core/l10n/app_localizations.dart';
import 'package:unitrack_students/core/utils/responsive.dart';
import 'package:unitrack_students/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:unitrack_students/features/settings/presentation/cubit/settings_state.dart';
import 'package:unitrack_students/features/students/presentation/cubit/students_cubit.dart';
import 'package:unitrack_students/features/students/presentation/cubit/students_state.dart';

/// Settings, MockAPI sync controls, and personalized portfolio showcase tab.
class AboutSettingsScreen extends StatelessWidget {
  const AboutSettingsScreen({super.key});

  Future<void> _showApiUrlDialog(BuildContext context, String currentUrl) async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController(text: currentUrl);
    final cubit = context.read<SettingsCubit>();

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(l10n.editEndpointTitle),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.url,
            decoration: InputDecoration(
              labelText: l10n.apiEndpointLabel,
              prefixIcon: const Icon(Icons.link_rounded),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                cubit.resetApiBaseUrl();
                Navigator.pop(dialogContext);
              },
              child: Text(l10n.resetDefault),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () {
                cubit.setApiBaseUrl(controller.text);
                Navigator.pop(dialogContext);
              },
              child: Text(l10n.save),
            ),
          ],
        );
      },
    );
    controller.dispose();
  }

  Future<void> _confirmResetSampleData(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.resetSampleDataConfirmTitle),
        content: Text(l10n.resetSampleDataConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.resetSampleDataButton),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await context.read<StudentsCubit>().resetSampleData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return ResponsiveContainer(
      maxWidth: 900,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
        children: [
          // Appearance & Language Card
          BlocBuilder<SettingsCubit, SettingsState>(
            builder: (context, settings) {
              final settingsCubit = context.read<SettingsCubit>();
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _SectionTitle(
                        icon: Icons.palette_outlined,
                        title: l10n.appearanceSection,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        l10n.themeModeLabel,
                        style: theme.textTheme.bodySmall
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<ThemeMode>(
                          segments: [
                            ButtonSegment(
                              value: ThemeMode.system,
                              icon: const Icon(Icons.brightness_auto_outlined),
                              label: Text(l10n.themeSystem),
                            ),
                            ButtonSegment(
                              value: ThemeMode.light,
                              icon: const Icon(Icons.light_mode_outlined),
                              label: Text(l10n.themeLight),
                            ),
                            ButtonSegment(
                              value: ThemeMode.dark,
                              icon: const Icon(Icons.dark_mode_outlined),
                              label: Text(l10n.themeDark),
                            ),
                          ],
                          selected: {settings.themeMode},
                          onSelectionChanged: (set) {
                            settingsCubit.setThemeMode(set.first);
                          },
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        l10n.languageLabel,
                        style: theme.textTheme.bodySmall
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<String>(
                          segments: const [
                            ButtonSegment(
                              value: 'fa',
                              icon: Icon(Icons.translate_rounded),
                              label: Text('فارسی (RTL)'),
                            ),
                            ButtonSegment(
                              value: 'en',
                              icon: Icon(Icons.language_rounded),
                              label: Text('English (LTR)'),
                            ),
                          ],
                          selected: {settings.locale.languageCode},
                          onSelectionChanged: (set) {
                            settingsCubit.setLocale(Locale(set.first));
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 14),

          // Data & MockAPI Sync Card
          BlocBuilder<SettingsCubit, SettingsState>(
            builder: (context, settings) {
              final settingsCubit = context.read<SettingsCubit>();
              return BlocBuilder<StudentsCubit, StudentsState>(
                builder: (context, studentsState) {
                  final studentsCubit = context.read<StudentsCubit>();
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _SectionTitle(
                            icon: Icons.cloud_sync_outlined,
                            title: l10n.dataSyncSection,
                          ),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary
                                  .withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.offline_pin_outlined,
                                  color: theme.colorScheme.primary,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    l10n.offlineFirstBadge,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurface,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            value: settings.autoSyncEnabled,
                            onChanged: settingsCubit.setAutoSync,
                            title: Text(l10n.autoSyncTitle),
                            subtitle: Text(l10n.autoSyncSubtitle),
                          ),
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.link_rounded),
                            title: Text(l10n.apiEndpointLabel),
                            subtitle: Text(
                              settings.apiBaseUrl,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            trailing: const Icon(Icons.edit_outlined, size: 18),
                            onTap: () =>
                                _showApiUrlDialog(context, settings.apiBaseUrl),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            studentsState.lastSyncedAt != null
                                ? l10n.lastSyncedAtLabel(
                                    studentsState.lastSyncedAt!,
                                  )
                                : l10n.neverSynced,
                            style: theme.textTheme.bodySmall,
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              FilledButton.icon(
                                onPressed: studentsState.isSyncing
                                    ? null
                                    : studentsCubit.syncWithRemote,
                                icon: studentsState.isSyncing
                                    ? SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: theme.colorScheme.onPrimary,
                                        ),
                                      )
                                    : const Icon(Icons.sync_rounded),
                                label: Text(
                                  studentsState.isSyncing
                                      ? l10n.syncingButton
                                      : l10n.syncNowButton,
                                ),
                              ),
                              OutlinedButton.icon(
                                onPressed: () =>
                                    _confirmResetSampleData(context),
                                icon: const Icon(Icons.restart_alt_rounded),
                                label: Text(l10n.resetSampleDataButton),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
          const SizedBox(height: 14),

          // Developer & Portfolio Showcase Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SectionTitle(
                    icon: Icons.verified_outlined,
                    title: l10n.developerSection,
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            DeveloperProfile.developerInitials,
                            style: TextStyle(
                              color: theme.colorScheme.onPrimary,
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.developerName,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                l10n.developerRole,
                                style: theme.textTheme.bodySmall,
                              ),
                              const SizedBox(height: 6),
                              InkWell(
                                borderRadius: BorderRadius.circular(8),
                                onTap: () async {
                                  await Clipboard.setData(
                                    const ClipboardData(
                                      text: DeveloperProfile.developerEmail,
                                    ),
                                  );
                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        '${l10n.copiedToClipboard}: ${DeveloperProfile.developerEmail}',
                                      ),
                                    ),
                                  );
                                },
                                child: Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 2),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.email_outlined,
                                        size: 15,
                                        color: theme.colorScheme.primary,
                                      ),
                                      const SizedBox(width: 6),
                                      Flexible(
                                        child: Text(
                                          DeveloperProfile.developerEmail,
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                            color: theme.colorScheme.primary,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final IconData icon;
  final String title;

  const _SectionTitle({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, size: 20, color: theme.colorScheme.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
