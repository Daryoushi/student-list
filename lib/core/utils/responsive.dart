import 'package:flutter/material.dart';

/// Lightweight responsive breakpoints and content width constraint.
abstract final class ResponsiveBreakpoints {
  static const double compactMax = 720;
  static const double expandedMin = 1100;
  static const double maxContentWidth = 1160;

  static bool isCompact(double width) => width < compactMax;
  static bool isMedium(double width) =>
      width >= compactMax && width < expandedMin;
  static bool isExpanded(double width) => width >= expandedMin;
}

/// Centers content on wide screens while keeping full-bleed mobile padding.
class ResponsiveContainer extends StatelessWidget {
  final Widget child;
  final double maxWidth;

  const ResponsiveContainer({
    super.key,
    required this.child,
    this.maxWidth = ResponsiveBreakpoints.maxContentWidth,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
