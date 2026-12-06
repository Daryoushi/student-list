import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:unitrack_students/core/l10n/app_localizations.dart';
import 'package:unitrack_students/core/utils/responsive.dart';
import 'package:unitrack_students/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:unitrack_students/features/students/domain/entities/student.dart';
import 'package:unitrack_students/features/students/presentation/cubit/students_cubit.dart';
import 'package:unitrack_students/features/students/presentation/widgets/student_avatar.dart';
import 'package:unitrack_students/features/students/presentation/widgets/student_badges.dart';

/// Add / Edit student screen with sectioned validation and live profile preview.
class StudentFormScreen extends StatefulWidget {
  final Student? student;

  const StudentFormScreen({super.key, this.student});

  @override
  State<StudentFormScreen> createState() => _StudentFormScreenState();
}

class _StudentFormScreenState extends State<StudentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _codeController;
  late final TextEditingController _cityController;
  late final TextEditingController _gpaController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _notesController;

  late AcademicMajor _major;
  late AcademicStatus _status;
  late int _semester;
  bool _isSaving = false;

  bool get _isEditing => widget.student != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.student;
    _nameController = TextEditingController(text: existing?.name ?? '');
    _codeController = TextEditingController(
      text: existing?.studentCode ?? _generateSuggestedCode(),
    );
    _cityController = TextEditingController(text: existing?.city ?? '');
    _gpaController = TextEditingController(
      text: existing != null ? existing.gpa.toStringAsFixed(2) : '16.50',
    );
    _emailController = TextEditingController(text: existing?.email ?? '');
    _phoneController = TextEditingController(text: existing?.phone ?? '');
    _notesController = TextEditingController(text: existing?.notes ?? '');

    _major = existing?.major ?? AcademicMajor.computerScience;
    _status = existing?.status ?? AcademicStatus.active;
    _semester = existing?.semester ?? 1;

    _nameController.addListener(_onPreviewChanged);
    _gpaController.addListener(_onPreviewChanged);
  }

  void _onPreviewChanged() {
    if (mounted) setState(() {});
  }

  String _generateSuggestedCode() {
    final suffix = (DateTime.now().millisecondsSinceEpoch % 90000) + 10000;
    return '403$suffix';
  }

  String _normalizeNumberInput(String raw) {
    const faDigits = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];
    const arDigits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    var out = raw.trim().replaceAll(',', '.').replaceAll('٫', '.');
    for (var i = 0; i < 10; i++) {
      out = out.replaceAll(faDigits[i], '$i').replaceAll(arDigits[i], '$i');
    }
    return out;
  }

  double get _previewGpa {
    final parsed = double.tryParse(_normalizeNumberInput(_gpaController.text));
    if (parsed == null) return 0.0;
    return parsed.clamp(0.0, 20.0);
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false) || _isSaving) return;

    setState(() => _isSaving = true);
    try {
      final normalizedGpa = double.parse(
        _normalizeNumberInput(_gpaController.text),
      ).clamp(0.0, 20.0);
      final normalizedCode = _normalizeNumberInput(_codeController.text);
      final syncRemote = context.read<SettingsCubit>().state.autoSyncEnabled;
      final existing = widget.student;

      final candidate = Student(
        id: existing?.id ?? 'local_${DateTime.now().microsecondsSinceEpoch}',
        studentCode: normalizedCode,
        name: _nameController.text.trim(),
        city: _cityController.text.trim(),
        major: _major,
        gpa: double.parse(normalizedGpa.toStringAsFixed(2)),
        semester: _semester,
        email: _emailController.text.trim(),
        phone: _normalizeNumberInput(_phoneController.text),
        status: _status,
        notes: _notesController.text.trim(),
        createdAt: existing?.createdAt ?? DateTime.now(),
        isSynced: existing?.isSynced ?? false,
      );

      final cubit = context.read<StudentsCubit>();
      final ok = _isEditing
          ? await cubit.updateStudent(candidate, syncRemote: syncRemote)
          : await cubit.addStudent(candidate, syncRemote: syncRemote);

      if (ok && mounted) {
        Navigator.of(context).pop(true);
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  void dispose() {
    _nameController.removeListener(_onPreviewChanged);
    _gpaController.removeListener(_onPreviewChanged);
    _nameController.dispose();
    _codeController.dispose();
    _cityController.dispose();
    _gpaController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    final previewStudent = Student(
      id: widget.student?.id ?? 'preview',
      studentCode: _codeController.text,
      name: _nameController.text.trim().isEmpty
          ? l10n.fullNameLabel
          : _nameController.text.trim(),
      city: _cityController.text.trim(),
      major: _major,
      gpa: _previewGpa,
      semester: _semester,
      email: _emailController.text,
      phone: _phoneController.text,
      status: _status,
      notes: '',
      createdAt: DateTime(2025),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? l10n.editStudent : l10n.addStudent),
      ),
      body: SafeArea(
        child: ResponsiveContainer(
          maxWidth: 760,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Live Profile Preview Card
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          StudentAvatar(student: previewStudent, size: 54),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  previewStudent.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  l10n.majorLabelFor(_major),
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          GpaStandingPill(
                            gpa: _previewGpa,
                            standing: previewStudent.gpaStanding,
                            compact: true,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Basic Info Section
                  _FormSectionCard(
                    title: l10n.basicInfoSection,
                    icon: Icons.person_outline_rounded,
                    children: [
                      TextFormField(
                        controller: _nameController,
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                          labelText: l10n.fullNameLabel,
                          hintText: l10n.fullNameHint,
                          prefixIcon: const Icon(Icons.badge_outlined),
                        ),
                        validator: (value) {
                          final trimmed = value?.trim() ?? '';
                          if (trimmed.isEmpty) return l10n.errNameRequired;
                          if (trimmed.length < 2) return l10n.errNameTooShort;
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _codeController,
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.next,
                              decoration: InputDecoration(
                                labelText: l10n.studentCodeLabel,
                                hintText: l10n.studentCodeHint,
                                prefixIcon: const Icon(Icons.numbers_rounded),
                              ),
                              validator: (value) {
                                final normalized =
                                    _normalizeNumberInput(value ?? '');
                                if (normalized.isEmpty) {
                                  return l10n.errCodeRequired;
                                }
                                if (!RegExp(r'^\d{5,12}$')
                                    .hasMatch(normalized)) {
                                  return l10n.errCodeInvalid;
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _cityController,
                              textInputAction: TextInputAction.next,
                              decoration: InputDecoration(
                                labelText: l10n.cityLabel,
                                hintText: l10n.cityHint,
                                prefixIcon:
                                    const Icon(Icons.location_city_outlined),
                              ),
                              validator: (value) {
                                if ((value?.trim() ?? '').isEmpty) {
                                  return l10n.errCityRequired;
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Academic Section
                  _FormSectionCard(
                    title: l10n.academicInfoSection,
                    icon: Icons.school_outlined,
                    children: [
                      DropdownButtonFormField<AcademicMajor>(
                        value: _major,
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: l10n.majorLabel,
                          prefixIcon: const Icon(Icons.menu_book_outlined),
                        ),
                        items: [
                          for (final major in AcademicMajor.values)
                            DropdownMenuItem(
                              value: major,
                              child: Text(l10n.majorLabelFor(major)),
                            ),
                        ],
                        onChanged: (value) {
                          if (value != null) setState(() => _major = value);
                        },
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _gpaController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              textInputAction: TextInputAction.next,
                              decoration: InputDecoration(
                                labelText: l10n.gpaLabel,
                                hintText: l10n.gpaHint,
                                prefixIcon: const Icon(Icons.grade_outlined),
                              ),
                              validator: (value) {
                                final normalized =
                                    _normalizeNumberInput(value ?? '');
                                if (normalized.isEmpty) {
                                  return l10n.errGpaRequired;
                                }
                                final parsed = double.tryParse(normalized);
                                if (parsed == null ||
                                    parsed < 0.0 ||
                                    parsed > 20.0) {
                                  return l10n.errGpaRange;
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: DropdownButtonFormField<int>(
                              value: _semester,
                              isExpanded: true,
                              decoration: InputDecoration(
                                labelText: l10n.semesterLabel,
                                prefixIcon: const Icon(Icons.layers_outlined),
                              ),
                              items: [
                                for (var s = 1; s <= 12; s++)
                                  DropdownMenuItem(
                                    value: s,
                                    child: Text(l10n.semesterValue(s)),
                                  ),
                              ],
                              onChanged: (value) {
                                if (value != null) {
                                  setState(() => _semester = value);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        l10n.statusLabel,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final status in AcademicStatus.values)
                            ChoiceChip(
                              label: Text(l10n.statusLabelFor(status)),
                              selected: _status == status,
                              onSelected: (_) =>
                                  setState(() => _status = status),
                            ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Contact & Notes Section
                  _FormSectionCard(
                    title: l10n.contactNotesSection,
                    icon: Icons.contact_mail_outlined,
                    children: [
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                          labelText: l10n.emailLabel,
                          hintText: l10n.emailHint,
                          prefixIcon: const Icon(Icons.alternate_email_rounded),
                        ),
                        validator: (value) {
                          final trimmed = value?.trim() ?? '';
                          if (trimmed.isEmpty) return null;
                          final emailRegex = RegExp(
                            r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                          );
                          if (!emailRegex.hasMatch(trimmed)) {
                            return l10n.errEmailInvalid;
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                          labelText: l10n.phoneLabel,
                          hintText: l10n.phoneHint,
                          prefixIcon: const Icon(Icons.phone_outlined),
                        ),
                        validator: (value) {
                          final normalized =
                              _normalizeNumberInput(value ?? '');
                          if (normalized.isEmpty) return null;
                          if (!RegExp(r'^[+\d\s-]{7,16}$')
                              .hasMatch(normalized)) {
                            return l10n.errPhoneInvalid;
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _notesController,
                        maxLines: 3,
                        minLines: 2,
                        textInputAction: TextInputAction.done,
                        decoration: InputDecoration(
                          labelText: l10n.notesLabel,
                          hintText: l10n.notesHint,
                          prefixIcon: const Icon(Icons.notes_rounded),
                          alignLabelWithHint: true,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  FilledButton.icon(
                    onPressed: _isSaving ? null : _submit,
                    icon: _isSaving
                        ? SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: theme.colorScheme.onPrimary,
                            ),
                          )
                        : Icon(_isEditing
                            ? Icons.check_rounded
                            : Icons.person_add_alt_1_rounded),
                    label: Text(
                      _isEditing ? l10n.updateStudent : l10n.saveStudent,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FormSectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;

  const _FormSectionCard({
    required this.title,
    required this.icon,
    required this.children,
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
            const SizedBox(height: 14),
            ...children,
          ],
        ),
      ),
    );
  }
}
