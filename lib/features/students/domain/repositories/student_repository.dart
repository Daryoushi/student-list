import 'package:equatable/equatable.dart';
import 'package:unitrack_students/features/students/domain/entities/student.dart';

/// Result summary returned after a remote synchronization operation.
class SyncResult extends Equatable {
  final List<Student> students;
  final int pushedCount;
  final int pulledCount;

  const SyncResult({
    required this.students,
    required this.pushedCount,
    required this.pulledCount,
  });

  @override
  List<Object?> get props => [students, pushedCount, pulledCount];
}

/// Abstract contract for student persistence and synchronization.
abstract interface class StudentRepository {
  Future<List<Student>> getStudents();

  Future<Student> addStudent(Student student, {bool syncRemote = false});

  Future<Student> updateStudent(Student student, {bool syncRemote = false});

  Future<void> deleteStudent(String id, {bool syncRemote = false});

  Future<void> restoreStudent(Student student, int index);

  Future<SyncResult> syncWithRemote();

  Future<List<Student>> resetToSampleData();
}
