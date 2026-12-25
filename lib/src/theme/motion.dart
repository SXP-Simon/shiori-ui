import 'package:flutter/widgets.dart';

/// Editorial easing curves tuned for calm, decisive motion.
abstract final class ShioriEasing {
  static const Curve standard = Cubic(0.2, 0.0, 0.0, 1.0);
  static const Curve emphasizedDecelerate = Cubic(0.05, 0.7, 0.1, 1.0);
  static const Curve legacyDecelerate = Cubic(0.0, 0.0, 0.2, 1.0);
  static const Curve standardAccelerate = Cubic(0.3, 0.0, 1.0, 1.0);
  static const Curve springOut = Curves.easeOutBack;
}

/// Curated spring physics presets for tactile controls and floating indicators.
abstract final class ShioriSprings {
  static final SpringDescription droplet = SpringDescription.withDampingRatio(
    mass: 1.0,
    stiffness: 165.0,
    ratio: 0.80,
  );

  static final SpringDescription snappy = SpringDescription.withDampingRatio(
    mass: 1.0,
    stiffness: 340.0,
    ratio: 0.84,
  );

  static final SpringDescription gentle = SpringDescription.withDampingRatio(
    mass: 1.0,
    stiffness: 140.0,
    ratio: 0.90,
  );

  static final SpringDescription bouncy = SpringDescription.withDampingRatio(
    mass: 1.0,
    stiffness: 260.0,
    ratio: 0.66,
  );
}

/// Wraps a [Simulation] so it finishes cleanly as soon as it reaches [end].
class ArrivingSimulation extends Simulation {
  ArrivingSimulation(this.simulation, {required this.end})
    : _start = simulation.x(0),
      super(tolerance: simulation.tolerance);

  final Simulation simulation;
  final double end;
  final double _start;

  @override
  double x(double time) => simulation.x(time);

  @override
  double dx(double time) => simulation.dx(time);

  @override
  bool isDone(double time) =>
      simulation.isDone(time) ||
      (_start != end && (x(time) - end) * (_start - end) <= 0);
}

/// Allows a subtree to scale or disable motion globally (e.g. reduced motion).
class ShioriMotionScope extends InheritedWidget {
  const ShioriMotionScope({
    super.key,
    this.durationScale = 1.0,
    this.disableAnimations = false,
    required super.child,
  });

  final double durationScale;
  final bool disableAnimations;

  static ShioriMotionScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ShioriMotionScope>();

  @override
  bool updateShouldNotify(ShioriMotionScope oldWidget) =>
      durationScale != oldWidget.durationScale ||
      disableAnimations != oldWidget.disableAnimations;
}

/// Motion helpers resolved against both [ShioriMotionScope] and [MediaQuery].
extension ShioriMotionContext on BuildContext {
  bool get animationsDisabled {
    final scope = ShioriMotionScope.maybeOf(this);
    if (scope?.disableAnimations ?? false) return true;
    return MediaQuery.maybeDisableAnimationsOf(this) ?? false;
  }

  Duration motionDuration(Duration base) {
    if (animationsDisabled) return Duration.zero;
    final scale = ShioriMotionScope.maybeOf(this)?.durationScale ?? 1.0;
    if (scale == 1.0) return base;
    return Duration(microseconds: (base.inMicroseconds * scale).round());
  }
}
