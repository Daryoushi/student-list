import 'package:unitrack_students/features/students/data/datasources/student_local_datasource.dart';
import 'package:unitrack_students/features/students/data/datasources/student_remote_datasource.dart';
import 'package:unitrack_students/features/students/domain/entities/student.dart';
import 'package:unitrack_students/features/students/domain/repositories/student_repository.dart';

/// Offline-First hybrid implementation of [StudentRepository].
///
/// All reads and writes resolve against [StudentLocalDataSource] immediately so
/// the UI stays responsive and dependable offline. Optional remote sync pushes
/// and merges records with [StudentRemoteDataSource].
class StudentRepositoryImpl implements StudentRepository {
  final StudentLocalDataSource _local;
  final StudentRemoteDataSource _remote;

  const StudentRepositoryImpl({
    required StudentLocalDataSource local,
    required StudentRemoteDataSource remote,
  })  : _local = local,
        _remote = remote;

  @override
  Future<List<Student>> getStudents() => _local.readStudents();

  @override
  Future<Student> addStudent(Student student, {bool syncRemote = false}) async {
    final current = await _local.readStudents();
    var saved = student.copyWith(isSynced: false);

    if (syncRemote) {
      try {
        saved = await _remote.createUser(saved);
      } catch (_) {
        saved = saved.copyWith(isSynced: false);
      }
    }

    final updated = [saved, ...current];
    await _local.writeStudents(updated);
    return saved;
  }

  @override
  Future<Student> updateStudent(
    Student student, {
    bool syncRemote = false,
  }) async {
    final current = await _local.readStudents();
    var saved = student.copyWith(isSynced: false);

    if (syncRemote) {
      try {
        if (saved.id.startsWith('remote_')) {
          await _remote.updateUser(saved);
          saved = saved.copyWith(isSynced: true);
        } else {
          saved = await _remote.createUser(saved);
        }
      } catch (_) {
        saved = saved.copyWith(isSynced: false);
      }
    }

    final updated = [
      for (final item in current)
        if (item.id == student.id) saved else item,
    ];
    await _local.writeStudents(updated);
    return saved;
  }

  @override
  Future<void> deleteStudent(String id, {bool syncRemote = false}) async {
    final current = await _local.readStudents();
    final updated = current.where((s) => s.id != id).toList();
    await _local.writeStudents(updated);

    if (syncRemote) {
      try {
        await _remote.deleteUser(id);
      } catch (_) {
        // Local deletion already succeeded; ignore transient offline errors.
      }
    }
  }

  @override
  Future<void> restoreStudent(Student student, int index) async {
    final current = List<Student>.from(await _local.readStudents());
    if (current.any((s) => s.id == student.id)) return;
    final safeIndex = index.clamp(0, current.length);
    current.insert(safeIndex, student);
    await _local.writeStudents(current);
  }

  @override
  Future<SyncResult> syncWithRemote() async {
    final localList = List<Student>.from(await _local.readStudents());
    var pushedCount = 0;

    // 1. Push any unsynced local-only records created while offline.
    for (var i = 0; i < localList.length; i++) {
      final student = localList[i];
      if (!student.isSynced) {
        if (student.id.startsWith('remote_')) {
          await _remote.updateUser(student);
          localList[i] = student.copyWith(isSynced: true);
        } else {
          localList[i] = await _remote.createUser(student);
        }
        pushedCount++;
      }
    }

    // 2. Pull remote MockAPI records and merge by ID.
    final remoteStudents = await _remote.fetchUsers();
    final byId = {for (final item in localList) item.id: item};
    var pulledCount = 0;

    for (final remote in remoteStudents) {
      final existing = byId[remote.id];
      if (existing != null) {
        byId[remote.id] = existing.copyWith(
          name: remote.name,
          city: remote.city,
          isSynced: true,
        );
      } else {
        byId[remote.id] = remote;
        pulledCount++;
      }
    }

    final merged = byId.values.toList();
    await _local.writeStudents(merged);

    return SyncResult(
      students: merged,
      pushedCount: pushedCount,
      pulledCount: pulledCount,
    );
  }

  @override
  Future<List<Student>> resetToSampleData() => _local.resetToSampleData();
}
