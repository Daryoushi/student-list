import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:unitrack_students/core/l10n/app_localizations.dart';
import 'package:unitrack_students/core/utils/responsive.dart';
import 'package:unitrack_students/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:unitrack_students/features/students/domain/entities/student.dart';
import 'package:unitrack_students/features/students/presentation/cubit/students_cubit.dart';
import 'package:unitrack_students/features/students/presentation/cubit/students_state.dart';
import 'package:unitrack_students/features/students/presentation/screens/student_form_screen.dart';
import 'package:unitrack_students/features/students/presentation/widgets/student_avatar.dart';
import 'package:unitrack_students/features/students/presentation/widgets/student_badges.dart';

/// Detailed academic profile view for a single student with animated GPA ring,
/// clipboard quick-actions, edit link, and delete confirmation.
class StudentDetailScreen extends StatelessWidget {
  final String studentId;

  const StudentDetailScreen({super.key, required this.studentId});

  Future<void> _copyText(
    BuildContext context,
    String text,
  ) async {
    if (text.trim().isEmpty) return;
    await Clipboard.setData(ClipboardData(text: text));
    if (!context.mounted) return;
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${l10n.copiedToClipboard}: $text'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _confirmAndDelete(
    BuildContext context,
    Student student,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.confirmDeletionTitle),
        content: Text(l10n.confirmDeletionMessage(student.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;
    final syncRemote = context.read<SettingsCubit>().state.autoSyncEnabled;
    await context.read<StudentsCubit>().deleteStudent(
          student.id,
          syncRemote: syncRemote,
        );
    if (context.mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return BlocSelector<StudentsCubit, StudentsState, Student?>(
      selector: (state) {
        for (final item in state.students) {
          if (item.id == studentId) return item;
        }
        return null;
      },
      builder: (context, student) {
        if (student == null) {
          return Scaffold(
            appBar: AppBar(title: Text(l10n.studentDetails)),
            body: Center(child: Text(l10n.noMatchesTitle)),
          );
        }

        final standingStyle = AcademicBadgeStyles.forStanding(
          student.gpaStanding,
          theme.brightness,
        );

        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.studentDetails),
            actions: [
              IconButton(
                tooltip: l10n.edit,
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => StudentFormScreen(student: student),
                    ),
                  );
                },
                icon: const Icon(Icons.edit_outlined),
              ),
              IconButton(
                tooltip: l10n.delete,
                onPressed: () => _confirmAndDelete(context, student),
                icon: Icon(
                  Icons.delete_outline_rounded,
                  color: theme.colorScheme.error,
                ),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: SafeArea(
            child: ResponsiveContainer(
              maxWidth: 840,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                children: [
                  // Hero Profile Banner
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final compact = constraints.maxWidth < 460;
                          final gauge = _GpaGauge(
                            gpa: student.gpa,
                            color: standingStyle.foreground,
                            trackColor: standingStyle.background,
                            label: l10n.outOfTwenty,
                            formattedGpa: l10n.formatGpa(student.gpa),
                          );

                          final identityBlock = Row(
                            children: [
                              StudentAvatar(
                                student: student,
                                size: 68,
                                enableHero: true,
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      student.name,
                                      style: theme.textTheme.headlineSmall
                                          ?.copyWith(fontWeight: FontWeight.w700),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${l10n.studentCodeLabel}: ${l10n.formatDigits(student.studentCode)}',
                                      style: theme.textTheme.bodySmall,
                                    ),
                                    const SizedBox(height: 10),
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 8,
                                      children: [
                                        AcademicStatusPill(
                                          status: student.status,
                                        ),
                                        GpaStandingPill(
                                          gpa: student.gpa,
                                          standing: student.gpaStanding,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          );

                          if (compact) {
                            return Column(
                              children: [
                                identityBlock,
                                const SizedBox(height: 18),
                                gauge,
                              ],
                            );
                          }

                          return Row(
                            children: [
                              Expanded(child: identityBlock),
                              const SizedBox(width: 16),
                              gauge,
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Quick Actions
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () => _copyText(context, student.studentCode),
                        icon: const Icon(Icons.copy_rounded, size: 18),
                        label: Text(l10n.copyCode),
                      ),
                      if (student.email.isNotEmpty)
                        OutlinedButton.icon(
                          onPressed: () => _copyText(context, student.email),
                          icon: const Icon(Icons.alternate_email_rounded, size: 18),
                          label: Text(l10n.copyEmail),
                        ),
                      if (student.phone.isNotEmpty)
                        OutlinedButton.icon(
                          onPressed: () => _copyText(context, student.phone),
                          icon: const Icon(Icons.phone_outlined, size: 18),
                          label: Text(l10n.copyPhone),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Academic Info Card
                  _DetailSectionCard(
                    title: l10n.academicInfoSection,
                    icon: Icons.school_outlined,
                    rows: [
                      _DetailRow(
                        icon: Icons.menu_book_outlined,
                        label: l10n.majorLabel,
                        value: l10n.majorLabelFor(student.major),
                      ),
                      _DetailRow(
                        icon: Icons.layers_outlined,
                        label: l10n.semesterLabel,
                        value: l10n.semesterValue(student.semester),
                      ),
                      _DetailRow(
                        icon: Icons.workspace_premium_outlined,
                        label: l10n.standingLabel,
                        value: l10n.standingLabelFor(student.gpaStanding),
                      ),
                      _DetailRow(
                        icon: student.isSynced
                            ? Icons.cloud_done_outlined
                            : Icons.offline_pin_outlined,
                        label: l10n.syncStatusLabel,
                        value: student.isSynced
                            ? l10n.syncedLabel
                            : l10n.localOnlyLabel,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Contact & Location Card
                  _DetailSectionCard(
                    title: l10n.contactNotesSection,
                    icon: Icons.contact_page_outlined,
                    rows: [
                      _DetailRow(
                        icon: Icons.location_on_outlined,
                        label: l10n.cityLabel,
                        value: student.city,
                      ),
                      _DetailRow(
                        icon: Icons.email_outlined,
                        label: l10n.emailLabel,
                        value: student.email.isEmpty
                            ? l10n.notProvided
                            : student.email,
                      ),
                      _DetailRow(
                        icon: Icons.phone_outlined,
                        label: l10n.phoneLabel,
                        value: student.phone.isEmpty
                            ? l10n.notProvided
                            : l10n.formatDigits(student.phone),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Notes Card
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.notes_rounded,
                                size: 19,
                                color: theme.colorScheme.primary,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                l10n.notesLabel,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            student.notes.isEmpty
                                ? l10n.noNotesPlaceholder
                                : student.notes,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: student.notes.isEmpty
                                  ? theme.textTheme.bodySmall?.color
                                  : null,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _GpaGauge extends StatelessWidget {
  final double gpa;
  final Color color;
  final Color trackColor;
  final String formattedGpa;
  final String label;

  const _GpaGauge({
    required this.gpa,
    required this.color,
    required this.trackColor,
    required this.formattedGpa,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final targetProgress = (gpa / 20.0).clamp(0.0, 1.0);
    final theme = Theme.of(context);

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: targetProgress),
      duration: const Duration(milliseconds: 550),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) {
        return SizedBox(
          width: 92,
          height: 92,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 86,
                height: 86,
                child: CircularProgressIndicator(
                  value: value,
                  strokeWidth: 8,
                  strokeCap: StrokeCap.round,
                  backgroundColor: trackColor,
                  color: color,
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    formattedGpa,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: color,
                    ),
                  ),
                  Text(
                    label,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.textTheme.bodySmall?.color,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DetailSectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<_DetailRow> rows;

  const _DetailSectionCard({
    required this.title,
    required this.icon,
    required this.rows,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 19, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            for (var i = 0; i < rows.length; i++) ...[
              if (i > 0) const Divider(height: 18),
              rows[i],
            ],
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        ExcludeSemantics(
          child: Icon(icon, size: 18, color: theme.textTheme.bodySmall?.color),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
