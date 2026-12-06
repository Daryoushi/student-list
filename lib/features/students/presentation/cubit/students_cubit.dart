import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:unitrack_students/features/students/domain/entities/student.dart';
import 'package:unitrack_students/features/students/domain/repositories/student_repository.dart';
import 'package:unitrack_students/features/students/presentation/cubit/students_state.dart';

/// Coordinates student CRUD, filtering, sorting, undo-delete, and remote sync.
class StudentsCubit extends Cubit<StudentsState> {
  final StudentRepository _repository;

  StudentsCubit(this._repository) : super(const StudentsState());

  Future<void> loadStudents() async {
    emit(state.copyWith(status: StudentsStatus.loading, clearError: true));
    try {
      final list = await _repository.getStudents();
      emit(state.copyWith(
        status: StudentsStatus.loaded,
        students: list,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: StudentsStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<bool> addStudent(
    Student student, {
    bool syncRemote = false,
  }) async {
    try {
      final saved = await _repository.addStudent(
        student,
        syncRemote: syncRemote,
      );
      emit(state.copyWith(
        status: StudentsStatus.loaded,
        students: [saved, ...state.students],
        clearError: true,
        feedback: StudentsFeedback(
          type: StudentsFeedbackType.added,
          subjectName: saved.name,
        ),
      ));
      return true;
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString()));
      return false;
    }
  }

  Future<bool> updateStudent(
    Student student, {
    bool syncRemote = false,
  }) async {
    try {
      final saved = await _repository.updateStudent(
        student,
        syncRemote: syncRemote,
      );
      final updatedList = [
        for (final item in state.students)
          if (item.id == student.id) saved else item,
      ];
      emit(state.copyWith(
        status: StudentsStatus.loaded,
        students: updatedList,
        clearError: true,
        feedback: StudentsFeedback(
          type: StudentsFeedbackType.updated,
          subjectName: saved.name,
        ),
      ));
      return true;
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString()));
      return false;
    }
  }

  Future<void> deleteStudent(
    String id, {
    bool syncRemote = false,
  }) async {
    final index = state.students.indexWhere((s) => s.id == id);
    if (index == -1) return;

    final removed = state.students[index];
    final nextList = List<Student>.from(state.students)..removeAt(index);

    emit(state.copyWith(
      students: nextList,
      lastDeletedStudent: removed,
      lastDeletedIndex: index,
      clearError: true,
      feedback: StudentsFeedback(
        type: StudentsFeedbackType.deleted,
        subjectName: removed.name,
      ),
    ));

    try {
      await _repository.deleteStudent(id, syncRemote: syncRemote);
    } catch (e) {
      // Restore item if local deletion itself failed.
      final restored = List<Student>.from(state.students);
      if (!restored.any((s) => s.id == removed.id)) {
        restored.insert(index.clamp(0, restored.length), removed);
      }
      emit(state.copyWith(
        students: restored,
        clearLastDeleted: true,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> undoDelete() async {
    final student = state.lastDeletedStudent;
    final index = state.lastDeletedIndex;
    if (student == null || index == null) return;

    await _repository.restoreStudent(student, index);
    final restored = List<Student>.from(state.students);
    if (!restored.any((s) => s.id == student.id)) {
      restored.insert(index.clamp(0, restored.length), student);
    }

    emit(state.copyWith(
      students: restored,
      clearLastDeleted: true,
      feedback: StudentsFeedback(
        type: StudentsFeedbackType.restored,
        subjectName: student.name,
      ),
    ));
  }

  void setSearchQuery(String query) {
    emit(state.copyWith(searchQuery: query));
  }

  void setMajorFilter(AcademicMajor? major) {
    emit(state.copyWith(
      selectedMajor: major,
      clearSelectedMajor: major == null,
    ));
  }

  void setStatusFilter(AcademicStatus? status) {
    emit(state.copyWith(
      selectedStatus: status,
      clearSelectedStatus: status == null,
    ));
  }

  void setSortOption(StudentSortOption sortOption) {
    emit(state.copyWith(sortOption: sortOption));
  }

  void clearFilters() {
    emit(state.copyWith(
      searchQuery: '',
      clearSelectedMajor: true,
      clearSelectedStatus: true,
    ));
  }

  Future<void> syncWithRemote() async {
    if (state.isSyncing) return;
    emit(state.copyWith(isSyncing: true, clearError: true));
    try {
      final result = await _repository.syncWithRemote();
      emit(state.copyWith(
        status: StudentsStatus.loaded,
        students: result.students,
        isSyncing: false,
        lastSyncedAt: DateTime.now(),
        feedback: StudentsFeedback(
          type: StudentsFeedbackType.synced,
          pushedCount: result.pushedCount,
          pulledCount: result.pulledCount,
        ),
      ));
    } catch (e) {
      emit(state.copyWith(
        isSyncing: false,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> resetSampleData() async {
    emit(state.copyWith(status: StudentsStatus.loading, clearError: true));
    try {
      final list = await _repository.resetToSampleData();
      emit(state.copyWith(
        status: StudentsStatus.loaded,
        students: list,
        clearLastDeleted: true,
        feedback: const StudentsFeedback(
          type: StudentsFeedbackType.resetSample,
        ),
      ));
    } catch (e) {
      emit(state.copyWith(
        status: StudentsStatus.loaded,
        errorMessage: e.toString(),
      ));
    }
  }

  void clearFeedback() {
    emit(state.copyWith(clearFeedback: true, clearError: true));
  }
}
