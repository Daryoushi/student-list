import 'package:flutter_test/flutter_test.dart';
import 'package:unitrack_students/features/students/domain/entities/student.dart';
import 'package:unitrack_students/features/students/domain/entities/student_analytics.dart';

void main() {
  group('Student model', () {
    final sample = Student(
      id: 'stu_100',
      studentCode: '40112099',
      name: 'Sara Mohammadi',
      city: 'Tehran',
      major: AcademicMajor.softwareEngineering,
      gpa: 18.75,
      semester: 6,
      email: 'sara@unitrack.ac.ir',
      phone: '09120001122',
      status: AcademicStatus.active,
      notes: 'Top student',
      createdAt: DateTime(2025, 2, 1),
    );

    test('serializes to and deserializes from JSON cleanly', () {
      final json = sample.toJson();
      final decoded = Student.fromJson(json);
      expect(decoded, equals(sample));
    });

    test('hydrates legacy MockAPI 2-field payload safely', () {
      final legacy = Student.fromMockApiJson({
        'id': '42',
        'name': 'Ali Rezaei',
        'city': 'Shiraz',
      });

      expect(legacy.id, 'remote_42');
      expect(legacy.name, 'Ali Rezaei');
      expect(legacy.city, 'Shiraz');
      expect(legacy.gpa, inInclusiveRange(0.0, 20.0));
      expect(legacy.semester, inInclusiveRange(1, 12));
      expect(legacy.studentCode, isNotEmpty);
      expect(legacy.isSynced, isTrue);
    });

    test('computes gpaStanding thresholds accurately', () {
      expect(sample.copyWith(gpa: 17.0).gpaStanding, GpaStanding.honors);
      expect(sample.copyWith(gpa: 16.99).gpaStanding, GpaStanding.good);
      expect(sample.copyWith(gpa: 14.0).gpaStanding, GpaStanding.good);
      expect(sample.copyWith(gpa: 13.99).gpaStanding, GpaStanding.regular);
      expect(sample.copyWith(gpa: 12.0).gpaStanding, GpaStanding.regular);
      expect(sample.copyWith(gpa: 11.99).gpaStanding, GpaStanding.probation);
    });

    test('derives initials safely for single, multi-word, and empty names', () {
      expect(sample.initials, 'SM');
      expect(sample.copyWith(name: 'سارا محمدی').initials, 'سم');
      expect(sample.copyWith(name: 'Ali').initials, 'AL');
      expect(sample.copyWith(name: '   ').initials, '?');
    });
  });

  group('StudentAnalytics', () {
    test('handles empty list safely', () {
      final analytics = StudentAnalytics.fromStudents(const []);
      expect(analytics.totalCount, 0);
      expect(analytics.averageGpa, 0);
      expect(analytics.activeRatePercent, 0);
      expect(analytics.topStudents, isEmpty);
    });

    test('computes averages, counts, buckets, and top students', () {
      final list = [
        Student(
          id: '1',
          studentCode: '40101',
          name: 'A',
          city: 'Tehran',
          major: AcademicMajor.computerScience,
          gpa: 18.0,
          semester: 4,
          email: '',
          phone: '',
          status: AcademicStatus.active,
          notes: '',
          createdAt: DateTime(2025),
        ),
        Student(
          id: '2',
          studentCode: '40102',
          name: 'B',
          city: 'Shiraz',
          major: AcademicMajor.softwareEngineering,
          gpa: 11.0,
          semester: 2,
          email: '',
          phone: '',
          status: AcademicStatus.probation,
          notes: '',
          createdAt: DateTime(2025),
        ),
        Student(
          id: '3',
          studentCode: '40103',
          name: 'C',
          city: 'tehran',
          major: AcademicMajor.computerScience,
          gpa: 15.0,
          semester: 8,
          email: '',
          phone: '',
          status: AcademicStatus.graduated,
          notes: '',
          createdAt: DateTime(2025),
        ),
      ];

      final analytics = StudentAnalytics.fromStudents(list);
      expect(analytics.totalCount, 3);
      expect(analytics.activeCount, 1);
      expect(analytics.probationCount, 1);
      expect(analytics.graduatedCount, 1);
      expect(analytics.honorsCount, 1);
      expect(analytics.averageGpa, closeTo(14.666, 0.01));
      expect(analytics.highestGpa, 18.0);
      expect(analytics.lowestGpa, 11.0);
      expect(analytics.gpaBuckets, [1, 0, 1, 1]);
      expect(analytics.uniqueCitiesCount, 2);
      expect(analytics.topStudents.first.id, '1');
    });
  });
}
