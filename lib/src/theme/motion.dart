import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';

/// A normalized physics-backed spring curve that settles cleanly at `1.0`.
class BotanicalSpringCurve extends Curve {
  BotanicalSpringCurve({
    this.mass = 1.0,
    this.stiffness = 140.0,
    this.dampingRatio = 0.78,
  }) : assert(mass > 0),
       assert(stiffness > 0),
       assert(dampingRatio > 0),
       _simulation = SpringSimulation(
         SpringDescription.withDampingRatio(
           mass: mass,
           stiffness: stiffness,
           ratio: dampingRatio,
         ),
         0.0,
         1.0,
         0.0,
       ) {
    _endValue = _simulation.x(1.0);
  }

  final double mass;
  final double stiffness;
  final double dampingRatio;
  final SpringSimulation _simulation;
  late final double _endValue;

  @override
  double transformInternal(double t) {
    if (_endValue == 0.0) return t;
    return _simulation.x(t) / _endValue;
  }
}

/// Shared durations, curves, and reduced-motion utilities for botanical motion.
abstract final class ShioriMotion {
  static const Duration unfurlDuration = Duration(milliseconds: 550);
  static const Duration bloomDuration = Duration(milliseconds: 700);
  static const Duration gentleDuration = Duration(milliseconds: 480);
  static const Duration themeTransitionDuration = Duration(milliseconds: 650);

  static const Curve unfurlCurve = Cubic(0.32, 0.08, 0.16, 1.0);
  static const Curve bloomCurve = Cubic(0.42, 0.0, 0.20, 1.0);
  static const Curve gentleCurve = Curves.easeInOutCubic;
  static final Curve petalSpringCurve = BotanicalSpringCurve(
    mass: 1.0,
    stiffness: 140.0,
    dampingRatio: 0.78,
  );

  static const double pressScale = 0.98;
  static const double vineHoverAngle = 3 * math.pi / 180;

  /// Returns [Duration.zero] when the platform requests reduced animations.
  static Duration resolveDuration(BuildContext context, Duration base) {
    return (MediaQuery.maybeDisableAnimationsOf(context) ?? false)
        ? Duration.zero
        : base;
  }

  /// Returns `false` when [animate] is `false` or animations are disabled.
  static bool shouldAnimate(BuildContext context, bool animate) {
    return animate && !(MediaQuery.maybeDisableAnimationsOf(context) ?? false);
  }
}
