import 'package:flutter/material.dart';

/// Centralized motion tokens & physics following everyday-UI crispness:
/// - No bounce on everyday UI (`easeOutCubic` / `easeInOut`)
/// - Shorter exits than enters
/// - 250ms dropdowns
/// - Popovers starting at 0.95 scale (not 0)
/// - Reduced-motion awareness via `MediaQuery.maybeDisableAnimationsOf`
class AppMotion {
  AppMotion._();

  static const Duration enter = Duration(milliseconds: 260);
  static const Duration exit = Duration(milliseconds: 160);
  static const Duration dropdown = Duration(milliseconds: 250);
  static const Duration quick = Duration(milliseconds: 180);
  static const Duration pulse = Duration(milliseconds: 340);
  static const Duration dohertyLimit = Duration(milliseconds: 400);
  static const Duration staggerStep = Duration(milliseconds: 36);
  static const int maxStaggerIndex = 7;

  static const Curve easeMove = Curves.easeInOut;
  static const Curve easeEnter = Curves.easeOutCubic;
  static const Curve easeExit = Curves.easeInCubic;
  static const Curve easePop = Curves.easeOutBack;

  static const double popoverStartScale = 0.95;
  static const double minTouchTarget = 48.0;

  static bool isReducedMotion(BuildContext context) {
    return MediaQuery.maybeDisableAnimationsOf(context) ?? false;
  }

  static Duration effective(BuildContext context, Duration duration) {
    return isReducedMotion(context) ? Duration.zero : duration;
  }

  static Duration staggerDelayFor(BuildContext context, int index) {
    if (isReducedMotion(context) || index <= 0) return Duration.zero;
    final clamped = index > maxStaggerIndex ? maxStaggerIndex : index;
    return Duration(milliseconds: staggerStep.inMilliseconds * clamped);
  }
}

/// Global scroll behavior enabling "Rubber Band Past the Edge" physics.
class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    return const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics());
  }
}
