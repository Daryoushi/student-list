import 'package:flutter/material.dart';
import 'package:unitrack_students/core/theme/app_colors.dart';
import 'package:unitrack_students/features/students/domain/entities/student.dart';
import 'package:unitrack_students/features/students/presentation/widgets/student_badges.dart';

/// Deterministic, theme-aware student avatar with optional Hero transition.
class StudentAvatar extends StatelessWidget {
  final Student student;
  final double size;
  final bool enableHero;
  final bool showStatusDot;

  const StudentAvatar({
    super.key,
    required this.student,
    this.size = 50,
    this.enableHero = false,
    this.showStatusDot = true,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = AppColors.avatarColorFor('${student.id}_${student.name}');
    final statusStyle = AcademicBadgeStyles.forStatus(
      student.status,
      Theme.of(context).brightness,
    );

    final avatar = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      alignment: Alignment.center,
      child: Text(
        student.initials,
        style: TextStyle(
          color: Colors.white,
          fontSize: size * 0.36,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.4,
        ),
      ),
    );

    final decorated = showStatusDot
        ? Stack(
            clipBehavior: Clip.none,
            children: [
              avatar,
              PositionedDirectional(
                bottom: -2,
                end: -2,
                child: Container(
                  width: size * 0.28,
                  height: size * 0.28,
                  decoration: BoxDecoration(
                    color: statusStyle.foreground,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Theme.of(context).colorScheme.surface,
                      width: 2,
                    ),
                  ),
                ),
              ),
            ],
          )
        : avatar;

    if (!enableHero) return decorated;

    return Hero(
      tag: 'student-avatar-${student.id}',
      child: Material(
        type: MaterialType.transparency,
        child: decorated,
      ),
    );
  }
}
