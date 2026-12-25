import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme/theme_barrel.dart';

/// Linear minimalist progress indicator featuring a sleek `6px` rounded
/// capsule trough, a smooth luminous progress fill, and a subtle `8px`
/// glowing leading light-pearl at the active tip.
class ShioriVineProgress extends StatefulWidget {
  /// Creates a minimalist capsule progress bar.
  const ShioriVineProgress({
    super.key,
    this.value,
    this.height = 20.0,
    this.animating = true,
    this.showPercent = false,
    this.label,
    this.stemColor,
    this.trackColor,
    this.blossomColor,
  });

  /// Determinate completion ratio in `0.0..1.0`, or `null` for indeterminate.
  final double? value;

  /// Vertical height allocated to the progress track and leading pearl glow.
  final double height;

  /// Whether motion (indeterminate flow / determinate glide) is active.
  ///
  /// When `false` or when platform reduced motion is enabled, renders a crisp
  /// static paused frame without running a repeating ticker.
  final bool animating;

  /// Whether to display a percentage caption next to [label].
  final bool showPercent;

  /// Optional serif label shown above the progress track.
  final String? label;

  /// Optional override for the active progress fill color.
  final Color? stemColor;

  /// Optional override for the dormant trough track color.
  final Color? trackColor;

  /// Optional override for the glowing leading light-pearl color.
  final Color? blossomColor;

  @override
  State<ShioriVineProgress> createState() => _ShioriVineProgressState();
}

class _ShioriVineProgressState extends State<ShioriVineProgress>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _hasInit = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1900),
      value: 0.35,
    );
  }

  void _syncAnimation() {
    final bool isIndeterminate = widget.value == null;
    final bool shouldRun =
        isIndeterminate &&
        ShioriMotion.shouldAnimate(context, widget.animating);

    if (shouldRun) {
      if (!_controller.isAnimating) {
        _controller.repeat();
      }
    } else {
      if (_controller.isAnimating) {
        _controller.stop();
      }
      if (isIndeterminate) {
        _controller.value = 0.35;
      }
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _hasInit = true;
    _syncAnimation();
  }

  @override
  void didUpdateWidget(covariant ShioriVineProgress oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_hasInit) {
      _syncAnimation();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ShioriThemeData theme = ShioriTheme.of(context);
    final ShioriColorScheme colors = theme.colorScheme;
    final ShioriTypography typography = theme.typography;
    final bool reduceMotion = !ShioriMotion.shouldAnimate(
      context,
      widget.animating,
    );

    final Color effectiveFill = widget.stemColor ?? colors.primary;
    final Color effectiveTrack = widget.trackColor ?? colors.surfaceAlcove;
    final Color effectivePearl = widget.blossomColor ?? effectiveFill;
    final double? rawValue = widget.value?.clamp(0.0, 1.0);

    final Widget header =
        (widget.label != null || (widget.showPercent && rawValue != null))
        ? Padding(
            padding: const EdgeInsets.only(bottom: 4.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                if (widget.label != null)
                  Flexible(
                    child: Text(
                      widget.label!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: typography.label.copyWith(
                        fontSize: 12.5,
                        letterSpacing: 0.8,
                        color: colors.inkMuted,
                      ),
                    ),
                  )
                else
                  const SizedBox.shrink(),
                if (widget.showPercent && rawValue != null)
                  Text(
                    '${(rawValue * 100).round()}%',
                    style: typography.label.copyWith(
                      fontSize: 12.5,
                      letterSpacing: 0.4,
                      color: colors.ink,
                    ),
                  ),
              ],
            ),
          )
        : const SizedBox.shrink();

    Widget paintTrack(double progress, double phase) {
      return SizedBox(
        height: widget.height,
        width: double.infinity,
        child: CustomPaint(
          painter: _CapsuleProgressPainter(
            progress: progress,
            indeterminatePhase: widget.value == null ? phase : null,
            fillColor: effectiveFill,
            trackColor: effectiveTrack,
            pearlColor: effectivePearl,
            isDark: colors.isDark,
          ),
        ),
      );
    }

    final Widget progressBar = rawValue != null
        ? TweenAnimationBuilder<double>(
            tween: Tween<double>(end: rawValue),
            duration: reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 360),
            curve: ShioriMotion.gentleCurve,
            builder: (BuildContext context, double animatedValue, _) {
              return paintTrack(animatedValue, 0.0);
            },
          )
        : AnimatedBuilder(
            animation: _controller,
            builder: (BuildContext context, _) {
              return paintTrack(0.36, _controller.value);
            },
          );

    return Semantics(
      label: widget.label,
      value: rawValue != null ? '${(rawValue * 100).round()}%' : null,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[header, progressBar],
      ),
    );
  }
}

class _CapsuleProgressPainter extends CustomPainter {
  const _CapsuleProgressPainter({
    required this.progress,
    required this.indeterminatePhase,
    required this.fillColor,
    required this.trackColor,
    required this.pearlColor,
    required this.isDark,
  });

  final double progress;
  final double? indeterminatePhase;
  final Color fillColor;
  final Color trackColor;
  final Color pearlColor;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 8.0 || size.height <= 2.0) {
      return;
    }

    final double trackH = math.min(6.0, size.height);
    final double trackR = trackH * 0.5;
    final double midY = size.height * 0.5;
    final double pearlR = math.min(4.0, size.height * 0.5);
    final double padX = pearlR;
    final double trackWidth = math.max(0.0, size.width - padX * 2.0);
    if (trackWidth <= 0.0) {
      return;
    }

    final RRect trough = RRect.fromRectAndRadius(
      Rect.fromLTWH(padX, midY - trackR, trackWidth, trackH),
      Radius.circular(trackR),
    );
    canvas.drawRRect(trough, Paint()..color = trackColor);

    final double segStartX;
    final double segEndX;
    if (indeterminatePhase != null) {
      final double t = indeterminatePhase!;
      final double head = (t * 1.40) - 0.16;
      const double span = 0.34;
      segStartX = padX + trackWidth * (head - span).clamp(0.0, 1.0);
      segEndX = padX + trackWidth * head.clamp(0.0, 1.0);
    } else {
      segStartX = padX;
      segEndX = padX + trackWidth * progress.clamp(0.0, 1.0);
    }

    final double segWidth = segEndX - segStartX;
    if (segWidth <= 0.5) {
      return;
    }

    final RRect fillRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(segStartX, midY - trackR, segWidth, trackH),
      Radius.circular(trackR),
    );

    if (isDark) {
      canvas.drawRRect(
        fillRect,
        Paint()
          ..color = fillColor.withValues(alpha: 0.28)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5.0),
      );
    }

    final Paint fillPaint = Paint()
      ..shader = LinearGradient(
        colors: indeterminatePhase != null
            ? <Color>[fillColor.withValues(alpha: 0.18), fillColor]
            : <Color>[fillColor.withValues(alpha: 0.72), fillColor],
      ).createShader(fillRect.outerRect);
    canvas.drawRRect(fillRect, fillPaint);

    // Subtle 8px glowing leading light-pearl at the active tip.
    final Offset tipCenter = Offset(segEndX, midY);
    canvas
      ..drawCircle(
        tipCenter,
        pearlR * 1.75,
        Paint()
          ..color = pearlColor.withValues(alpha: isDark ? 0.42 : 0.28)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0),
      )
      ..drawCircle(tipCenter, pearlR, Paint()..color = pearlColor)
      ..drawCircle(
        tipCenter,
        pearlR * 0.45,
        Paint()
          ..color = Color.lerp(pearlColor, const Color(0xFFFFFFFF), 0.65)!,
      );
  }

  @override
  bool shouldRepaint(covariant _CapsuleProgressPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.indeterminatePhase != indeterminatePhase ||
        oldDelegate.fillColor != fillColor ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.pearlColor != pearlColor ||
        oldDelegate.isDark != isDark;
  }
}

/// Minimalist concentric dual-arc calligraphic ring loading spinner.
///
/// Renders a static paused frame (`0.35` turn) with zero active tickers when
/// [animating] is `false` or when platform reduced motion is enabled.
class ShioriRosetteSpinner extends StatefulWidget {
  /// Creates a minimalist dual-arc loading indicator.
  const ShioriRosetteSpinner({
    super.key,
    this.size = 36.0,
    this.color,
    this.accentColor,
    this.animating = true,
    this.label,
  });

  /// Square dimension of the spinner in logical pixels.
  final double size;

  /// Primary outer tapered arc color.
  final Color? color;

  /// Optional override for the subtle inner counter-arc tint.
  final Color? accentColor;

  /// Whether rotation is active.
  final bool animating;

  /// Optional screen-reader announcement (defaults to localized loading text).
  final String? label;

  @override
  State<ShioriRosetteSpinner> createState() => _ShioriRosetteSpinnerState();
}

class _ShioriRosetteSpinnerState extends State<ShioriRosetteSpinner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _hasInit = false;

  static const double _pausedTurn = 0.35;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
      value: _pausedTurn,
    );
  }

  void _syncAnimation() {
    final bool shouldRun = ShioriMotion.shouldAnimate(
      context,
      widget.animating,
    );
    if (shouldRun) {
      if (!_controller.isAnimating) {
        _controller.repeat();
      }
    } else {
      if (_controller.isAnimating) {
        _controller.stop();
      }
      _controller.value = _pausedTurn;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _hasInit = true;
    _syncAnimation();
  }

  @override
  void didUpdateWidget(covariant ShioriRosetteSpinner oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_hasInit) {
      _syncAnimation();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ShioriThemeData theme = ShioriTheme.of(context);
    final ShioriColorScheme colors = theme.colorScheme;
    final ShioriLocalizations l10n = ShioriLocalizations.of(context);

    final Color primaryColor = widget.color ?? colors.primary;
    final Color innerColor = widget.accentColor ?? primaryColor;

    return Semantics(
      label: widget.label ?? l10n.loading,
      child: SizedBox.square(
        dimension: widget.size,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (BuildContext context, _) {
            return CustomPaint(
              painter: _DualArcSpinnerPainter(
                turn: _controller.value,
                primaryColor: primaryColor,
                innerColor: innerColor,
              ),
            );
          },
        ),
      ),
    );
  }
}

class _DualArcSpinnerPainter extends CustomPainter {
  const _DualArcSpinnerPainter({
    required this.turn,
    required this.primaryColor,
    required this.innerColor,
  });

  final double turn;
  final Color primaryColor;
  final Color innerColor;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width * 0.5, size.height * 0.5);
    final double radius = math.min(size.width, size.height) * 0.5;
    if (radius <= 2.0) {
      return;
    }

    final double outerAngle = turn * math.pi * 2.0;
    final double outerR = radius - 1.5;
    final double innerR = outerR * 0.68;

    // Faint 0.9px counter-rotating inner calligraphic arc.
    final double innerAngle = -outerAngle;
    const double innerSweep = math.pi * 1.25;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: innerR),
      innerAngle,
      innerSweep,
      false,
      Paint()
        ..color = innerColor.withValues(alpha: 0.24)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9
        ..strokeCap = StrokeCap.round,
    );

    // Tapered 1.6px primary outer arc rotating forward.
    const double outerSweep = math.pi * 1.55;
    final Rect outerBounds = Rect.fromCircle(center: center, radius: outerR);
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..rotate(outerAngle)
      ..translate(-center.dx, -center.dy)
      ..drawArc(
        outerBounds,
        0.0,
        outerSweep,
        false,
        Paint()
          ..shader = SweepGradient(
            startAngle: 0.0,
            endAngle: outerSweep,
            colors: <Color>[primaryColor.withValues(alpha: 0.0), primaryColor],
          ).createShader(outerBounds)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(covariant _DualArcSpinnerPainter oldDelegate) {
    return oldDelegate.turn != turn ||
        oldDelegate.primaryColor != primaryColor ||
        oldDelegate.innerColor != innerColor;
  }
}

/// Clean rounded placeholder with a silky neutral-mist diagonal shimmer.
///
/// Renders a calm static mist frame at the shimmer midpoint with zero
/// active tickers when [animating] is `false` or when reduced motion is enabled.
class ShioriSkeleton extends StatefulWidget {
  /// Creates a neutral-mist loading skeleton.
  const ShioriSkeleton({
    super.key,
    this.width,
    this.height,
    this.borderRadius = 16.0,
    this.animating = true,
    this.child,
  });

  /// Explicit width when not wrapping a [child].
  final double? width;

  /// Explicit height when not wrapping a [child].
  final double? height;

  /// Corner radius applied to the placeholder capsule silhouette.
  final double borderRadius;

  /// Whether the neutral-mist diagonal shimmer sweep animates.
  final bool animating;

  /// Optional invisible sizing child whose bounds determine the placeholder.
  final Widget? child;

  @override
  State<ShioriSkeleton> createState() => _ShioriSkeletonState();
}

class _ShioriSkeletonState extends State<ShioriSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _hasInit = false;

  static const double _pausedMidpoint = 0.5;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
      value: _pausedMidpoint,
    );
  }

  void _syncAnimation() {
    final bool shouldRun = ShioriMotion.shouldAnimate(
      context,
      widget.animating,
    );
    if (shouldRun) {
      if (!_controller.isAnimating) {
        _controller.repeat();
      }
    } else {
      if (_controller.isAnimating) {
        _controller.stop();
      }
      _controller.value = _pausedMidpoint;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _hasInit = true;
    _syncAnimation();
  }

  @override
  void didUpdateWidget(covariant ShioriSkeleton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_hasInit) {
      _syncAnimation();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ShioriColorScheme colors = ShioriTheme.of(context).colorScheme;
    final BorderRadius radius = BorderRadius.all(
      Radius.circular(widget.borderRadius),
    );
    final Color baseColor = colors.surfaceAlcove;
    final Color mistHighlight = colors.isDark
        ? Color.lerp(colors.surfaceElevated, colors.ink, 0.08)!
        : colors.surfaceElevated;
    final Color midMist = Color.lerp(baseColor, mistHighlight, 0.52)!;

    final Widget sizingChild = widget.child != null
        ? ExcludeSemantics(
            child: IgnorePointer(
              child: Opacity(opacity: 0.0, child: widget.child),
            ),
          )
        : SizedBox(width: widget.width, height: widget.height);

    return ClipRRect(
      borderRadius: radius,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (BuildContext context, Widget? child) {
          final double progress = _controller.value;
          final double center = -0.6 + progress * 2.2;
          return DecoratedBox(
            decoration: BoxDecoration(
              color: baseColor,
              borderRadius: radius,
              gradient: LinearGradient(
                begin: Alignment(center - 0.9, -0.35),
                end: Alignment(center + 0.9, 0.35),
                colors: <Color>[
                  baseColor,
                  midMist,
                  mistHighlight,
                  midMist,
                  baseColor,
                ],
                stops: const <double>[0.0, 0.28, 0.5, 0.72, 1.0],
              ),
            ),
            child: child,
          );
        },
        child: sizingChild,
      ),
    );
  }
}
