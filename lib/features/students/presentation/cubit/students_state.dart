import 'package:equatable/equatable.dart';
import 'package:unitrack_students/features/students/domain/entities/student.dart';
import 'package:unitrack_students/features/students/domain/entities/student_analytics.dart';

enum StudentsStatus {
  initial,
  loading,
  loaded,
  failure,
}

enum StudentsFeedbackType {
  added,
  updated,
  deleted,
  restored,
  synced,
  resetSample,
}

/// Immutable feedback event emitted for SnackBars without duplicating messages.
class StudentsFeedback extends Equatable {
  final StudentsFeedbackType type;
  final String? subjectName;
  final int? pushedCount;
  final int? pulledCount;

  const StudentsFeedback({
    required this.type,
    this.subjectName,
    this.pushedCount,
    this.pulledCount,
  });

  @override
  List<Object?> get props => [type, subjectName, pushedCount, pulledCount];
}

class StudentsState extends Equatable {
  final StudentsStatus status;
  final List<Student> students;
  final String searchQuery;
  final AcademicMajor? selectedMajor;
  final AcademicStatus? selectedStatus;
  final StudentSortOption sortOption;
  final bool isSyncing;
  final DateTime? lastSyncedAt;
  final String? errorMessage;
  final StudentsFeedback? feedback;
  final Student? lastDeletedStudent;
  final int? lastDeletedIndex;

  const StudentsState({
    this.status = StudentsStatus.initial,
    this.students = const [],
    this.searchQuery = '',
    this.selectedMajor,
    this.selectedStatus,
    this.sortOption = StudentSortOption.gpaDesc,
    this.isSyncing = false,
    this.lastSyncedAt,
    this.errorMessage,
    this.feedback,
    this.lastDeletedStudent,
    this.lastDeletedIndex,
  });

  bool get hasActiveFilters =>
      searchQuery.trim().isNotEmpty ||
      selectedMajor != null ||
      selectedStatus != null;

  StudentAnalytics get analytics => StudentAnalytics.fromStudents(students);

  /// Applies search, major/status filters, and selected sort order.
  List<Student> get filteredStudents {
    final query = searchQuery.trim().toLowerCase();

    final filtered = students.where((student) {
      if (selectedMajor != null && student.major != selectedMajor) {
        return false;
      }
      if (selectedStatus != null && student.status != selectedStatus) {
        return false;
      }
      if (query.isEmpty) return true;

      return student.name.toLowerCase().contains(query) ||
          student.city.toLowerCase().contains(query) ||
          student.studentCode.toLowerCase().contains(query) ||
          student.email.toLowerCase().contains(query) ||
          student.major.name.toLowerCase().contains(query);
    }).toList();

    filtered.sort((a, b) {
      return switch (sortOption) {
        StudentSortOption.nameAsc =>
          a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        StudentSortOption.gpaDesc => b.gpa.compareTo(a.gpa),
        StudentSortOption.gpaAsc => a.gpa.compareTo(b.gpa),
        StudentSortOption.semesterDesc => b.semester.compareTo(a.semester),
        StudentSortOption.newestFirst => b.createdAt.compareTo(a.createdAt),
      };
    });

    return filtered;
  }

  StudentsState copyWith({
    StudentsStatus? status,
    List<Student>? students,
    String? searchQuery,
    AcademicMajor? selectedMajor,
    bool clearSelectedMajor = false,
    AcademicStatus? selectedStatus,
    bool clearSelectedStatus = false,
    StudentSortOption? sortOption,
    bool? isSyncing,
    DateTime? lastSyncedAt,
    String? errorMessage,
    bool clearError = false,
    StudentsFeedback? feedback,
    bool clearFeedback = false,
    Student? lastDeletedStudent,
    int? lastDeletedIndex,
    bool clearLastDeleted = false,
  }) {
    return StudentsState(
      status: status ?? this.status,
      students: students ?? this.students,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedMajor:
          clearSelectedMajor ? null : (selectedMajor ?? this.selectedMajor),
      selectedStatus:
          clearSelectedStatus ? null : (selectedStatus ?? this.selectedStatus),
      sortOption: sortOption ?? this.sortOption,
      isSyncing: isSyncing ?? this.isSyncing,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      feedback: clearFeedback ? null : (feedback ?? this.feedback),
      lastDeletedStudent: clearLastDeleted
          ? null
          : (lastDeletedStudent ?? this.lastDeletedStudent),
      lastDeletedIndex: clearLastDeleted
          ? null
          : (lastDeletedIndex ?? this.lastDeletedIndex),
    );
  }

  @override
  List<Object?> get props => [
        status,
        students,
        searchQuery,
        selectedMajor,
        selectedStatus,
        sortOption,
        isSyncing,
        lastSyncedAt,
        errorMessage,
        feedback,
        lastDeletedStudent,
        lastDeletedIndex,
      ];
}
