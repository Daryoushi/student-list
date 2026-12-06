import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:unitrack_students/core/errors/app_exception.dart';
import 'package:unitrack_students/features/students/data/datasources/sample_students.dart';
import 'package:unitrack_students/features/students/domain/entities/student.dart';

/// Persistent local store backed by [SharedPreferences].
class StudentLocalDataSource {
  static const String _storageKey = 'unitrack_students_v2';

  final SharedPreferences _prefs;

  const StudentLocalDataSource(this._prefs);

  Future<List<Student>> readStudents() async {
    try {
      final raw = _prefs.getString(_storageKey);
      if (raw == null || raw.isEmpty) {
        final seeded = buildSampleStudents();
        await writeStudents(seeded);
        return seeded;
      }

      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(Student.fromJson)
          .toList();
    } catch (e) {
      throw StorageException('Failed to read local students', cause: e);
    }
  }

  Future<void> writeStudents(List<Student> students) async {
    try {
      final encoded = jsonEncode(students.map((s) => s.toJson()).toList());
      await _prefs.setString(_storageKey, encoded);
    } catch (e) {
      throw StorageException('Failed to persist students locally', cause: e);
    }
  }

  Future<List<Student>> resetToSampleData() async {
    final seeded = buildSampleStudents();
    await writeStudents(seeded);
    return seeded;
  }
}
