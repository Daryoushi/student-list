import 'dart:math' as math;

import 'package:equatable/equatable.dart';
import 'package:unitrack_students/features/students/domain/entities/student.dart';

/// Aggregated KPI and chart analytics computed from a student collection.
class StudentAnalytics extends Equatable {
  final int totalCount;
  final int activeCount;
  final int graduatedCount;
  final int onLeaveCount;
  final int probationCount;
  final int honorsCount;
  final double averageGpa;
  final double highestGpa;
  final double lowestGpa;
  final Map<AcademicMajor, int> countByMajor;
  final Map<AcademicStatus, int> countByStatus;

  /// Counts grouped into 4 ranges: `[<12, 12-14, 14-17, 17-20]`.
  final List<int> gpaBuckets;
  final List<Student> topStudents;
  final int uniqueCitiesCount;

  const StudentAnalytics({
    required this.totalCount,
    required this.activeCount,
    required this.graduatedCount,
    required this.onLeaveCount,
    required this.probationCount,
    required this.honorsCount,
    required this.averageGpa,
    required this.highestGpa,
    required this.lowestGpa,
    required this.countByMajor,
    required this.countByStatus,
    required this.gpaBuckets,
    required this.topStudents,
    required this.uniqueCitiesCount,
  });

  double get activeRatePercent =>
      totalCount == 0 ? 0.0 : (activeCount / totalCount) * 100.0;

  factory StudentAnalytics.fromStudents(List<Student> students) {
    if (students.isEmpty) {
      return StudentAnalytics(
        totalCount: 0,
        activeCount: 0,
        graduatedCount: 0,
        onLeaveCount: 0,
        probationCount: 0,
        honorsCount: 0,
        averageGpa: 0,
        highestGpa: 0,
        lowestGpa: 0,
        countByMajor: {for (final m in AcademicMajor.values) m: 0},
        countByStatus: {for (final s in AcademicStatus.values) s: 0},
        gpaBuckets: const [0, 0, 0, 0],
        topStudents: const [],
        uniqueCitiesCount: 0,
      );
    }

    var gpaSum = 0.0;
    var maxGpa = 0.0;
    var minGpa = 20.0;
    var honors = 0;

    final byMajor = {for (final m in AcademicMajor.values) m: 0};
    final byStatus = {for (final s in AcademicStatus.values) s: 0};
    final buckets = [0, 0, 0, 0];
    final cities = <String>{};

    for (final student in students) {
      gpaSum += student.gpa;
      maxGpa = math.max(maxGpa, student.gpa);
      minGpa = math.min(minGpa, student.gpa);
      if (student.gpa >= 17.0) honors++;

      byMajor[student.major] = (byMajor[student.major] ?? 0) + 1;
      byStatus[student.status] = (byStatus[student.status] ?? 0) + 1;

      if (student.gpa < 12.0) {
        buckets[0]++;
      } else if (student.gpa < 14.0) {
        buckets[1]++;
      } else if (student.gpa < 17.0) {
        buckets[2]++;
      } else {
        buckets[3]++;
      }

      final normalizedCity = student.city.trim().toLowerCase();
      if (normalizedCity.isNotEmpty) {
        cities.add(normalizedCity);
      }
    }

    final sortedByGpa = List<Student>.from(students)
      ..sort((a, b) => b.gpa.compareTo(a.gpa));

    return StudentAnalytics(
      totalCount: students.length,
      activeCount: byStatus[AcademicStatus.active] ?? 0,
      graduatedCount: byStatus[AcademicStatus.graduated] ?? 0,
      onLeaveCount: byStatus[AcademicStatus.onLeave] ?? 0,
      probationCount: byStatus[AcademicStatus.probation] ?? 0,
      honorsCount: honors,
      averageGpa: gpaSum / students.length,
      highestGpa: maxGpa,
      lowestGpa: minGpa,
      countByMajor: byMajor,
      countByStatus: byStatus,
      gpaBuckets: buckets,
      topStudents: sortedByGpa.take(5).toList(),
      uniqueCitiesCount: cities.length,
    );
  }

  @override
  List<Object?> get props => [
        totalCount,
        activeCount,
        graduatedCount,
        onLeaveCount,
        probationCount,
        honorsCount,
        averageGpa,
        highestGpa,
        lowestGpa,
        countByMajor,
        countByStatus,
        gpaBuckets,
        topStudents,
        uniqueCitiesCount,
      ];
}
