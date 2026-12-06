import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:unitrack_students/core/l10n/app_localizations.dart';
import 'package:unitrack_students/core/utils/responsive.dart';
import 'package:unitrack_students/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:unitrack_students/features/students/domain/entities/student.dart';
import 'package:unitrack_students/features/students/presentation/cubit/students_cubit.dart';
import 'package:unitrack_students/features/students/presentation/cubit/students_state.dart';
import 'package:unitrack_students/features/students/presentation/screens/student_detail_screen.dart';
import 'package:unitrack_students/features/students/presentation/screens/student_form_screen.dart';
import 'package:unitrack_students/features/students/presentation/widgets/student_card.dart';
import 'package:unitrack_students/features/students/presentation/widgets/student_filter_bar.dart';

/// Main student directory tab with live search, status/major filtering,
/// sorting, responsive list/grid layout, and undoable deletion.
class StudentsListScreen extends StatelessWidget {
  const StudentsListScreen({super.key});

  void _openDetails(BuildContext context, Student student) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => StudentDetailScreen(studentId: student.id),
      ),
    );
  }

  void _openEdit(BuildContext context, Student student) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => StudentFormScreen(student: student),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocBuilder<StudentsCubit, StudentsState>(
      builder: (context, state) {
        final cubit = context.read<StudentsCubit>();
        final filtered = state.filteredStudents;

        if (state.status == StudentsStatus.loading && state.students.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        return ResponsiveContainer(
          child: RefreshIndicator(
            onRefresh: cubit.loadStudents,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isWide =
                    !ResponsiveBreakpoints.isCompact(constraints.maxWidth);

                return CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                      sliver: SliverToBoxAdapter(
                        child: StudentFilterBar(
                          searchQuery: state.searchQuery,
                          selectedMajor: state.selectedMajor,
                          selectedStatus: state.selectedStatus,
                          sortOption: state.sortOption,
                          shownCount: filtered.length,
                          totalCount: state.students.length,
                          hasActiveFilters: state.hasActiveFilters,
                          onSearchChanged: cubit.setSearchQuery,
                          onMajorChanged: cubit.setMajorFilter,
                          onStatusChanged: cubit.setStatusFilter,
                          onSortChanged: cubit.setSortOption,
                          onClearFilters: cubit.clearFilters,
                        ),
                      ),
                    ),
                    if (filtered.isEmpty)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: _EmptyDirectoryState(
                          hasAnyStudents: state.students.isNotEmpty,
                          onClearFilters: cubit.clearFilters,
                          title: state.students.isEmpty
                              ? l10n.noStudentsTitle
                              : l10n.noMatchesTitle,
                          subtitle: state.students.isEmpty
                              ? l10n.noStudentsSubtitle
                              : l10n.noMatchesSubtitle,
                          clearLabel: l10n.clearFilters,
                        ),
                      )
                    else if (isWide)
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 108),
                        sliver: SliverGrid(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final student = filtered[index];
                              return StudentCard(
                                student: student,
                                onTap: () => _openDetails(context, student),
                                onEdit: () => _openEdit(context, student),
                                onDelete: () => cubit.deleteStudent(
                                  student.id,
                                  syncRemote: context
                                      .read<SettingsCubit>()
                                      .state
                                      .autoSyncEnabled,
                                ),
                              );
                            },
                            childCount: filtered.length,
                          ),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            mainAxisExtent: 174,
                          ),
                        ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 108),
                        sliver: SliverList.separated(
                          itemCount: filtered.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final student = filtered[index];
                            return StudentCard(
                              student: student,
                              onTap: () => _openDetails(context, student),
                              onEdit: () => _openEdit(context, student),
                              onDelete: () => cubit.deleteStudent(
                                student.id,
                                syncRemote: context
                                    .read<SettingsCubit>()
                                    .state
                                    .autoSyncEnabled,
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class _EmptyDirectoryState extends StatelessWidget {
  final bool hasAnyStudents;
  final VoidCallback onClearFilters;
  final String title;
  final String subtitle;
  final String clearLabel;

  const _EmptyDirectoryState({
    required this.hasAnyStudents,
    required this.onClearFilters,
    required this.title,
    required this.subtitle,
    required this.clearLabel,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(
                hasAnyStudents
                    ? Icons.search_off_rounded
                    : Icons.school_outlined,
                size: 36,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
            if (hasAnyStudents) ...[
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: onClearFilters,
                icon: const Icon(Icons.filter_alt_off_outlined, size: 18),
                label: Text(clearLabel),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
