import 'package:flutter/material.dart';
import 'package:unitrack_students/core/l10n/app_localizations.dart';
import 'package:unitrack_students/features/students/domain/entities/student.dart';

/// Search input, status filter chips, major picker, and sort trigger bar.
class StudentFilterBar extends StatefulWidget {
  final String searchQuery;
  final AcademicMajor? selectedMajor;
  final AcademicStatus? selectedStatus;
  final StudentSortOption sortOption;
  final int shownCount;
  final int totalCount;
  final bool hasActiveFilters;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<AcademicMajor?> onMajorChanged;
  final ValueChanged<AcademicStatus?> onStatusChanged;
  final ValueChanged<StudentSortOption> onSortChanged;
  final VoidCallback onClearFilters;

  const StudentFilterBar({
    super.key,
    required this.searchQuery,
    required this.selectedMajor,
    required this.selectedStatus,
    required this.sortOption,
    required this.shownCount,
    required this.totalCount,
    required this.hasActiveFilters,
    required this.onSearchChanged,
    required this.onMajorChanged,
    required this.onStatusChanged,
    required this.onSortChanged,
    required this.onClearFilters,
  });

  @override
  State<StudentFilterBar> createState() => _StudentFilterBarState();
}

class _StudentFilterBarState extends State<StudentFilterBar> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.searchQuery);
  }

  @override
  void didUpdateWidget(covariant StudentFilterBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.searchQuery != _searchController.text) {
      _searchController.value = TextEditingValue(
        text: widget.searchQuery,
        selection: TextSelection.collapsed(offset: widget.searchQuery.length),
      );
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openMajorPicker(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                  child: Row(
                    children: [
                      Icon(Icons.school_outlined,
                          color: Theme.of(context).colorScheme.primary),
                      const SizedBox(width: 10),
                      Text(
                        l10n.filterByMajor,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                ),
                const Divider(),
                ListTile(
                  leading: Icon(
                    widget.selectedMajor == null
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                  ),
                  title: Text(l10n.allMajors),
                  onTap: () {
                    widget.onMajorChanged(null);
                    Navigator.pop(sheetContext);
                  },
                ),
                for (final major in AcademicMajor.values)
                  ListTile(
                    leading: Icon(
                      widget.selectedMajor == major
                          ? Icons.radio_button_checked
                          : Icons.radio_button_off,
                    ),
                    title: Text(l10n.majorLabelFor(major)),
                    onTap: () {
                      widget.onMajorChanged(major);
                      Navigator.pop(sheetContext);
                    },
                  ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _openSortPicker(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                child: Row(
                  children: [
                    Icon(Icons.sort_rounded,
                        color: Theme.of(context).colorScheme.primary),
                    const SizedBox(width: 10),
                    Text(
                      l10n.sortBy,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ],
                ),
              ),
              const Divider(),
              for (final option in StudentSortOption.values)
                ListTile(
                  leading: Icon(
                    widget.sortOption == option
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                  ),
                  title: Text(l10n.sortLabelFor(option)),
                  onTap: () {
                    widget.onSortChanged(option);
                    Navigator.pop(sheetContext);
                  },
                ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _searchController,
          onChanged: widget.onSearchChanged,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: l10n.searchHint,
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: widget.searchQuery.isNotEmpty
                ? IconButton(
                    tooltip: l10n.clearFilters,
                    onPressed: () {
                      _searchController.clear();
                      widget.onSearchChanged('');
                    },
                    icon: const Icon(Icons.close_rounded),
                  )
                : null,
          ),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              ActionChip(
                avatar: Icon(
                  Icons.sort_rounded,
                  size: 17,
                  color: theme.colorScheme.primary,
                ),
                label: Text(l10n.sortLabelFor(widget.sortOption)),
                onPressed: () => _openSortPicker(context),
              ),
              const SizedBox(width: 8),
              FilterChip(
                avatar: Icon(
                  Icons.school_outlined,
                  size: 17,
                  color: theme.colorScheme.primary,
                ),
                selected: widget.selectedMajor != null,
                label: Text(
                  widget.selectedMajor != null
                      ? l10n.majorLabelFor(widget.selectedMajor!)
                      : l10n.filterByMajor,
                ),
                onSelected: (_) => _openMajorPicker(context),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: Text(l10n.allStatuses),
                selected: widget.selectedStatus == null,
                onSelected: (_) => widget.onStatusChanged(null),
              ),
              for (final status in AcademicStatus.values) ...[
                const SizedBox(width: 8),
                ChoiceChip(
                  label: Text(l10n.statusLabelFor(status)),
                  selected: widget.selectedStatus == status,
                  onSelected: (_) => widget.onStatusChanged(
                    widget.selectedStatus == status ? null : status,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.showingCount(widget.shownCount, widget.totalCount),
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            if (widget.hasActiveFilters)
              TextButton.icon(
                onPressed: widget.onClearFilters,
                icon: const Icon(Icons.filter_alt_off_outlined, size: 16),
                label: Text(l10n.clearFilters),
              ),
          ],
        ),
      ],
    );
  }
}
