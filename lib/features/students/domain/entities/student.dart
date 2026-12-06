import 'package:equatable/equatable.dart';

/// Academic majors supported across the university student directory.
enum AcademicMajor {
  computerScience,
  softwareEngineering,
  dataScience,
  electricalEngineering,
  industrialEngineering,
  architecture,
}

/// Academic enrollment status of a student.
enum AcademicStatus {
  active,
  graduated,
  onLeave,
  probation,
}

/// Standing tier derived from a 0..20 GPA scale.
enum GpaStanding {
  honors,
  good,
  regular,
  probation,
}

/// Sort strategies available in the student list.
enum StudentSortOption {
  nameAsc,
  gpaDesc,
  gpaAsc,
  semesterDesc,
  newestFirst,
}

/// Core student domain entity supporting both rich academic records and
/// backwards-compatible 2-field MockAPI payloads (`name`, `city`).
class Student extends Equatable {
  final String id;
  final String studentCode;
  final String name;
  final String city;
  final AcademicMajor major;
  final double gpa;
  final int semester;
  final String email;
  final String phone;
  final AcademicStatus status;
  final String notes;
  final DateTime createdAt;
  final bool isSynced;

  const Student({
    required this.id,
    required this.studentCode,
    required this.name,
    required this.city,
    required this.major,
    required this.gpa,
    required this.semester,
    required this.email,
    required this.phone,
    required this.status,
    required this.notes,
    required this.createdAt,
    this.isSynced = true,
  });

  /// Returns up to 2 uppercase initials safely for both Persian and English names.
  String get initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) {
      return parts.first.characters.take(2).join().toUpperCase();
    }
    final firstChar = parts.first.characters.first;
    final lastChar = parts.last.characters.first;
    return '$firstChar$lastChar'.toUpperCase();
  }

  /// Derives academic standing from GPA on the 0-20 Iranian university scale.
  GpaStanding get gpaStanding {
    if (gpa >= 17.0) return GpaStanding.honors;
    if (gpa >= 14.0) return GpaStanding.good;
    if (gpa >= 12.0) return GpaStanding.regular;
    return GpaStanding.probation;
  }

  Student copyWith({
    String? id,
    String? studentCode,
    String? name,
    String? city,
    AcademicMajor? major,
    double? gpa,
    int? semester,
    String? email,
    String? phone,
    AcademicStatus? status,
    String? notes,
    DateTime? createdAt,
    bool? isSynced,
  }) {
    return Student(
      id: id ?? this.id,
      studentCode: studentCode ?? this.studentCode,
      name: name ?? this.name,
      city: city ?? this.city,
      major: major ?? this.major,
      gpa: gpa ?? this.gpa,
      semester: semester ?? this.semester,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      isSynced: isSynced ?? this.isSynced,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'studentCode': studentCode,
      'name': name,
      'city': city,
      'major': major.name,
      'gpa': gpa,
      'semester': semester,
      'email': email,
      'phone': phone,
      'status': status.name,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'isSynced': isSynced,
    };
  }

  factory Student.fromJson(Map<String, dynamic> json) {
    final rawMajor = json['major']?.toString();
    final rawStatus = json['status']?.toString();
    final rawGpa = json['gpa'];
    final rawSemester = json['semester'];

    return Student(
      id: json['id']?.toString() ?? '',
      studentCode: json['studentCode']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      major: AcademicMajor.values.firstWhere(
        (m) => m.name == rawMajor,
        orElse: () => AcademicMajor.computerScience,
      ),
      gpa: (rawGpa is num ? rawGpa.toDouble() : double.tryParse('$rawGpa') ?? 15.0)
          .clamp(0.0, 20.0),
      semester: (rawSemester is num
              ? rawSemester.toInt()
              : int.tryParse('$rawSemester') ?? 1)
          .clamp(1, 12),
      email: json['email']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      status: AcademicStatus.values.firstWhere(
        (s) => s.name == rawStatus,
        orElse: () => AcademicStatus.active,
      ),
      notes: json['notes']?.toString() ?? '',
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime(2025, 1, 1),
      isSynced: json['isSynced'] as bool? ?? true,
    );
  }

  /// Payload compatible with the legacy `dunijet-student-list` MockAPI schema.
  Map<String, dynamic> toMockApiJson() {
    return {
      'name': name,
      'city': city,
    };
  }

  /// Hydrates a student from MockAPI's `{id, name, city}` response with
  /// deterministic academic metadata so synced records integrate cleanly.
  factory Student.fromMockApiJson(Map<String, dynamic> json) {
    final id = json['id']?.toString() ??
        DateTime.now().millisecondsSinceEpoch.toString();
    final name = (json['name']?.toString() ?? '').trim();
    final city = (json['city']?.toString() ?? '').trim();
    final seed = id.codeUnits.fold<int>(0, (acc, c) => acc + c);

    final major = AcademicMajor.values[seed % AcademicMajor.values.length];
    final gpa = double.parse((12.5 + ((seed * 17) % 68) / 10.0).toStringAsFixed(2));
    final semester = (seed % 8) + 1;
    final codeNum = 40010000 + ((seed * 7919) % 89999);

    return Student(
      id: 'remote_$id',
      studentCode: codeNum.toString(),
      name: name.isEmpty ? 'Student #$id' : name,
      city: city.isEmpty ? 'Tehran' : city,
      major: major,
      gpa: gpa.clamp(0.0, 20.0),
      semester: semester,
      email: 'student.$id@unitrack.edu',
      phone: '',
      status: gpa < 12.0 ? AcademicStatus.probation : AcademicStatus.active,
      notes: 'Synced from MockAPI (#$id)',
      createdAt: DateTime.now(),
      isSynced: true,
    );
  }

  @override
  List<Object?> get props => [
        id,
        studentCode,
        name,
        city,
        major,
        gpa,
        semester,
        email,
        phone,
        status,
        notes,
        createdAt,
        isSynced,
      ];
}

// Helper import-free character extension is provided by package:characters
// via material/flutter; keeping a minimal Characters getter avoids extra imports.
extension _StringCharsExtension on String {
  Iterable<String> get characters sync* {
    for (final rune in runes) {
      yield String.fromCharCode(rune);
    }
  }
}
