import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:unitrack_students/features/students/domain/entities/student.dart';
import 'package:unitrack_students/features/students/domain/repositories/student_repository.dart';
import 'package:unitrack_students/features/students/presentation/cubit/students_cubit.dart';
import 'package:unitrack_students/features/students/presentation/cubit/students_state.dart';

class _MockStudentRepository extends Mock implements StudentRepository {}

void main() {
  late _MockStudentRepository repository;

  final s1 = Student(
    id: '1',
    studentCode: '4011001',
    name: 'Sara',
    city: 'Tehran',
    major: AcademicMajor.softwareEngineering,
    gpa: 19.0,
    semester: 6,
    email: 'sara@unitrack.ac.ir',
    phone: '',
    status: AcademicStatus.active,
    notes: '',
    createdAt: DateTime(2025, 2, 1),
  );

  final s2 = Student(
    id: '2',
    studentCode: '4011002',
    name: 'Amir',
    city: 'Shiraz',
    major: AcademicMajor.dataScience,
    gpa: 13.5,
    semester: 4,
    email: 'amir@unitrack.ac.ir',
    phone: '',
    status: AcademicStatus.onLeave,
    notes: '',
    createdAt: DateTime(2025, 1, 1),
  );

  setUpAll(() {
    registerFallbackValue(s1);
  });

  setUp(() {
    repository = _MockStudentRepository();
  });

  blocTest<StudentsCubit, StudentsState>(
    'loadStudents emits loading then loaded with repository students',
    build: () {
      when(() => repository.getStudents()).thenAnswer((_) async => [s1, s2]);
      return StudentsCubit(repository);
    },
    act: (cubit) => cubit.loadStudents(),
    expect: () => [
      const StudentsState(status: StudentsStatus.loading),
      StudentsState(status: StudentsStatus.loaded, students: [s1, s2]),
    ],
  );

  blocTest<StudentsCubit, StudentsState>(
    'searchQuery, statusFilter, majorFilter, and sortOption filter cleanly',
    build: () {
      when(() => repository.getStudents()).thenAnswer((_) async => [s1, s2]);
      return StudentsCubit(repository);
    },
    act: (cubit) async {
      await cubit.loadStudents();
      cubit.setSearchQuery('Shiraz');
      cubit.setStatusFilter(AcademicStatus.onLeave);
      cubit.setMajorFilter(AcademicMajor.dataScience);
      cubit.setSortOption(StudentSortOption.gpaAsc);
      expect(cubit.state.filteredStudents, [s2]);
      cubit.clearFilters();
    },
    verify: (cubit) {
      expect(cubit.state.filteredStudents, [s2, s1]);
    },
  );

  blocTest<StudentsCubit, StudentsState>(
    'deleteStudent and undoDelete remove and restore student',
    build: () {
      when(() => repository.getStudents()).thenAnswer((_) async => [s1, s2]);
      when(() => repository.deleteStudent('1', syncRemote: false))
          .thenAnswer((_) async {});
      when(() => repository.restoreStudent(s1, 0)).thenAnswer((_) async {});
      return StudentsCubit(repository);
    },
    act: (cubit) async {
      await cubit.loadStudents();
      await cubit.deleteStudent('1');
      expect(cubit.state.students, [s2]);
      await cubit.undoDelete();
    },
    verify: (cubit) {
      expect(cubit.state.students, [s1, s2]);
      expect(cubit.state.feedback?.type, StudentsFeedbackType.restored);
      verify(() => repository.restoreStudent(s1, 0)).called(1);
    },
  );

  blocTest<StudentsCubit, StudentsState>(
    'addStudent prepends newly saved student',
    build: () {
      when(() => repository.getStudents()).thenAnswer((_) async => [s2]);
      when(() => repository.addStudent(s1, syncRemote: false))
          .thenAnswer((_) async => s1);
      return StudentsCubit(repository);
    },
    act: (cubit) async {
      await cubit.loadStudents();
      final ok = await cubit.addStudent(s1);
      expect(ok, isTrue);
    },
    verify: (cubit) {
      expect(cubit.state.students, [s1, s2]);
      expect(cubit.state.feedback?.type, StudentsFeedbackType.added);
    },
  );
}
