import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../shapes/shapes_barrel.dart';
import '../theme/theme_barrel.dart';

/// Linear botanical progress indicator drawing an undulating sinusoidal vine
/// stem with alternating leaves and a blooming 5-petal bud at the progress tip.
class ShioriVineProgress extends StatefulWidget {
  /// Creates a growing botanical vine progress bar.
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

  /// Vertical height allocated to the sinusoidal vine drawing.
  final double height;

  /// Whether motion (indeterminate flow / determinate glide) is active.
  ///
  /// When `false` or when platform reduced motion is enabled, renders a crisp
  /// static paused frame without running a repeating ticker.
  final bool animating;

  /// Whether to display a percentage caption next to [label].
  final bool showPercent;

  /// Optional serif label shown above the vine progress track.
  final String? label;

  /// Optional override for the active vine stem and leaf color.
  final Color? stemColor;

  /// Optional override for the dormant track vine color.
  final Color? trackColor;

  /// Optional override for the blooming 5-petal bud tip color.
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
      duration: const Duration(milliseconds: 2200),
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

    final Color effectiveStem = widget.stemColor ?? colors.primary;
    final Color effectiveTrack =
        widget.trackColor ??
        Color.lerp(
          colors.surfaceAlcove,
          colors.inkMuted,
          colors.isDark ? 0.24 : 0.20,
        )!;
    final Color effectiveBlossom = widget.blossomColor ?? colors.primary;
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
          painter: _VineProgressPainter(
            progress: progress,
            indeterminatePhase: widget.value == null ? phase : null,
            stemColor: effectiveStem,
            trackColor: effectiveTrack,
            blossomColor: effectiveBlossom,
            stamenColor: colors.gold,
            petalFill: colors.primaryContainer,
          ),
        ),
      );
    }

    final Widget vineBar = rawValue != null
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
              final double t = _controller.value;
              return paintTrack(0.42, t);
            },
          );

    return Semantics(
      label: widget.label,
      value: rawValue != null ? '${(rawValue * 100).round()}%' : null,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[header, vineBar],
      ),
    );
  }
}

class _VineProgressPainter extends CustomPainter {
  const _VineProgressPainter({
    required this.progress,
    required this.indeterminatePhase,
    required this.stemColor,
    required this.trackColor,
    required this.blossomColor,
    required this.stamenColor,
    required this.petalFill,
  });

  final double progress;
  final double? indeterminatePhase;
  final Color stemColor;
  final Color trackColor;
  final Color blossomColor;
  final Color stamenColor;
  final Color petalFill;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 12.0 || size.height <= 4.0) {
      return;
    }

    const double padX = 8.0;
    final double trackWidth = math.max(0.0, size.width - padX * 2.0);
    final double midY = size.height * 0.5;
    final double amplitude = math.min(3.4, size.height * 0.17);
    const double wavelength = 56.0;
    const double omega = (2.0 * math.pi) / wavelength;

    double sampleY(double x) {
      return midY + amplitude * math.sin((x - padX) * omega);
    }

    // Dormant full-width sinusoidal vine track.
    final Path fullTrack = buildSinusoidalVinePath(
      width: trackWidth,
      centerY: midY,
      amplitude: amplitude,
      wavelength: wavelength,
      startX: padX,
    );
    canvas.drawPath(
      fullTrack,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..strokeCap = StrokeCap.round,
    );

    final double segStartX;
    final double segEndX;
    if (indeterminatePhase != null) {
      final double t = indeterminatePhase!;
      final double head = (t * 1.42) - 0.18;
      const double span = 0.36;
      segStartX = padX + trackWidth * (head - span).clamp(0.0, 1.0);
      segEndX = padX + trackWidth * head.clamp(0.0, 1.0);
    } else {
      segStartX = padX;
      segEndX = padX + trackWidth * progress.clamp(0.0, 1.0);
    }

    final double segWidth = segEndX - segStartX;
    if (segWidth <= 0.5) {
      // Render small closed bud waiting at the starting node.
      final Offset tip = Offset(padX, sampleY(padX));
      _paintBud(canvas, tip, size.height, 0.25);
      return;
    }

    final double startPhase = (segStartX - padX) * omega;
    final Path activePath = buildSinusoidalVinePath(
      width: segWidth,
      centerY: midY,
      amplitude: amplitude,
      wavelength: wavelength,
      phase: startPhase,
      startX: segStartX,
    );
    canvas.drawPath(
      activePath,
      Paint()
        ..color = stemColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round,
    );

    // Alternating small botanical leaves along the grown vine.
    final Paint leafFill = Paint()
      ..color = stemColor.withValues(alpha: 0.42)
      ..style = PaintingStyle.fill;
    final Paint leafStroke = Paint()
      ..color = stemColor.withValues(alpha: 0.88)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.85
      ..strokeJoin = StrokeJoin.round;

    const double leafSpacing = 26.0;
    final double leafLen = math.min(9.5, size.height * 0.46);
    int nodeIndex = 0;
    for (
      double x = padX + 16.0;
      x < padX + trackWidth - 10.0;
      x += leafSpacing
    ) {
      if (x >= segStartX + 4.0 && x <= segEndX - 5.0) {
        final double distFromTip = (segEndX - x).clamp(0.0, 14.0);
        final double scale = (distFromTip / 14.0).clamp(0.25, 1.0);
        final double dirY = nodeIndex.isEven ? -1.0 : 1.0;
        final Offset base = Offset(x, sampleY(x));
        final Offset tip = Offset(
          x + leafLen * 0.72 * scale,
          base.dy + dirY * leafLen * 0.82 * scale,
        );
        final Path leaf = buildNouveauLeafPath(
          base: base,
          tip: tip,
          widthFactor: 0.48,
          curveOffset: dirY * 0.14,
        );
        canvas
          ..drawPath(leaf, leafFill)
          ..drawPath(leaf, leafStroke);
      }
      nodeIndex++;
    }

    // Blooming 5-petal bud tip at the exact active progress point.
    final Offset tipCenter = Offset(segEndX, sampleY(segEndX));
    final double bloomOpenness = indeterminatePhase != null
        ? 0.72 + 0.24 * math.sin(indeterminatePhase! * math.pi * 2.0)
        : 0.45 + 0.55 * progress.clamp(0.0, 1.0);
    _paintBud(canvas, tipCenter, size.height, bloomOpenness);
  }

  void _paintBud(Canvas canvas, Offset center, double height, double openness) {
    final double baseR = math.min(7.8, height * 0.36);
    final double outerR = baseR * (0.72 + 0.28 * openness);
    final double rotation = -math.pi * 0.5 + openness * 0.32;

    canvas.drawCircle(
      center,
      outerR * 1.35,
      Paint()..color = blossomColor.withValues(alpha: 0.18),
    );

    final Path blossom = buildBlossomPath(
      center: center,
      outerRadius: outerR,
      petals: 5,
      innerRadiusRatio: 0.28,
      petalWidthRatio: 0.58,
      rotation: rotation,
    );
    canvas
      ..drawPath(blossom, Paint()..color = petalFill)
      ..drawPath(
        blossom,
        Paint()
          ..color = blossomColor.withValues(alpha: 0.32)
          ..style = PaintingStyle.fill,
      )
      ..drawPath(
        blossom,
        Paint()
          ..color = blossomColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.05
          ..strokeJoin = StrokeJoin.round,
      )
      ..drawCircle(
        center,
        math.max(1.5, outerR * 0.28),
        Paint()..color = stamenColor,
      );
  }

  @override
  bool shouldRepaint(covariant _VineProgressPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.indeterminatePhase != indeterminatePhase ||
        oldDelegate.stemColor != stemColor ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.blossomColor != blossomColor ||
        oldDelegate.stamenColor != stamenColor ||
        oldDelegate.petalFill != petalFill;
  }
}

/// Custom-painted 6-petal stained-glass rosette loading spinner with gentle
/// rotation (`2400ms` per turn) and petal breathing.
///
/// Renders a static paused frame (`0.35` turn) with zero active tickers when
/// [animating] is `false` or when platform reduced motion is enabled.
class ShioriRosetteSpinner extends StatefulWidget {
  /// Creates a stained-glass rosette loading indicator.
  const ShioriRosetteSpinner({
    super.key,
    this.size = 36.0,
    this.color,
    this.accentColor,
    this.animating = true,
    this.label,
  });

  /// Square dimension of the rosette in logical pixels.
  final double size;

  /// Primary stained-glass petal color.
  final Color? color;

  /// Alternating secondary stained-glass petal color.
  final Color? accentColor;

  /// Whether rotation and breathing are active.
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
      duration: const Duration(milliseconds: 2400),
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

    final Color primaryPetal = widget.color ?? colors.primary;
    final Color secondaryPetal = widget.accentColor ?? colors.wisteria;

    return Semantics(
      label: widget.label ?? l10n.loading,
      child: SizedBox.square(
        dimension: widget.size,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (BuildContext context, _) {
            return CustomPaint(
              painter: _RosetteSpinnerPainter(
                turn: _controller.value,
                primaryColor: primaryPetal,
                accentColor: secondaryPetal,
                rimColor: colors.borderGold,
                goldColor: colors.gold,
                centerColor: colors.surfaceElevated,
              ),
            );
          },
        ),
      ),
    );
  }
}

class _RosetteSpinnerPainter extends CustomPainter {
  const _RosetteSpinnerPainter({
    required this.turn,
    required this.primaryColor,
    required this.accentColor,
    required this.rimColor,
    required this.goldColor,
    required this.centerColor,
  });

  final double turn;
  final Color primaryColor;
  final Color accentColor;
  final Color rimColor;
  final Color goldColor;
  final Color centerColor;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width * 0.5, size.height * 0.5);
    final double radius = math.min(size.width, size.height) * 0.5;
    if (radius <= 2.0) {
      return;
    }

    final double baseAngle = turn * math.pi * 2.0;
    final double breath = 1.0 + 0.055 * math.sin(baseAngle * 2.0);
    final double outerRimR = radius * 0.94;

    // Subtle crystal outer filigree ring.
    canvas.drawCircle(
      center,
      outerRimR,
      Paint()
        ..color = rimColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(0.85, radius * 0.048),
    );

    const int petalCount = 6;
    const double sector = (math.pi * 2.0) / petalCount;

    for (int i = 0; i < petalCount; i++) {
      final double angle = baseAngle + i * sector - math.pi * 0.5;
      // Subtle luminosity cascade traveling around the rosette.
      final double wave = 0.5 + 0.5 * math.cos(i * sector);
      final double petalLen = radius * (0.76 + 0.08 * wave) * breath;
      final double petalW = radius * 0.38;

      final double ux = math.cos(angle);
      final double uy = math.sin(angle);
      final double nx = -uy;
      final double ny = ux;

      final Offset base =
          center + Offset(ux * radius * 0.16, uy * radius * 0.16);
      final Offset tip = center + Offset(ux * petalLen, uy * petalLen);
      final Offset leftCtrl =
          center +
          Offset(
            ux * petalLen * 0.58 + nx * petalW,
            uy * petalLen * 0.58 + ny * petalW,
          );
      final Offset rightCtrl =
          center +
          Offset(
            ux * petalLen * 0.58 - nx * petalW,
            uy * petalLen * 0.58 - ny * petalW,
          );

      final Path petal = Path()
        ..moveTo(base.dx, base.dy)
        ..quadraticBezierTo(leftCtrl.dx, leftCtrl.dy, tip.dx, tip.dy)
        ..quadraticBezierTo(rightCtrl.dx, rightCtrl.dy, base.dx, base.dy)
        ..close();

      final Color glassColor = i.isEven ? primaryColor : accentColor;
      final double fillAlpha = 0.28 + 0.56 * wave;
      canvas
        ..drawPath(
          petal,
          Paint()
            ..color = glassColor.withValues(alpha: fillAlpha)
            ..style = PaintingStyle.fill,
        )
        ..drawPath(
          petal,
          Paint()
            ..color = glassColor.withValues(alpha: 0.45 + 0.30 * wave)
            ..style = PaintingStyle.stroke
            ..strokeWidth = math.max(0.75, radius * 0.044)
            ..strokeJoin = StrokeJoin.round,
        );

      // Luminous inner petal spine.
      canvas.drawLine(
        center + Offset(ux * radius * 0.24, uy * radius * 0.24),
        center + Offset(ux * petalLen * 0.72, uy * petalLen * 0.72),
        Paint()
          ..color = centerColor.withValues(alpha: 0.65)
          ..strokeWidth = math.max(0.55, radius * 0.032)
          ..strokeCap = StrokeCap.round,
      );

      // Tiny outer dewdrop bead aligned to each petal axis.
      final Offset bead = center + Offset(ux * outerRimR, uy * outerRimR);
      canvas.drawCircle(
        bead,
        math.max(1.0, radius * 0.048),
        Paint()..color = glassColor.withValues(alpha: 0.42 + 0.45 * wave),
      );
    }

    // Center cameo medallion with crisp ring & tiny sunlit gold pearl.
    canvas
      ..drawCircle(center, radius * 0.21, Paint()..color = centerColor)
      ..drawCircle(
        center,
        radius * 0.21,
        Paint()
          ..color = rimColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(0.85, radius * 0.048),
      )
      ..drawCircle(center, radius * 0.09, Paint()..color = goldColor);
  }

  @override
  bool shouldRepaint(covariant _RosetteSpinnerPainter oldDelegate) {
    return oldDelegate.turn != turn ||
        oldDelegate.primaryColor != primaryColor ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.rimColor != rimColor ||
        oldDelegate.goldColor != goldColor ||
        oldDelegate.centerColor != centerColor;
  }
}

/// Organic rounded placeholder with a silky neutral-mist diagonal shimmer.
///
/// Renders a calm static mist frame at the shimmer midpoint with zero
/// active tickers when [animating] is `false` or when reduced motion is enabled.
class ShioriSkeleton extends StatefulWidget {
  /// Creates a silky neutral-mist loading skeleton.
  const ShioriSkeleton({
    super.key,
    this.width,
    this.height,
    this.borderRadius = 20.0,
    this.animating = true,
    this.child,
  });

  /// Explicit width when not wrapping a [child].
  final double? width;

  /// Explicit height when not wrapping a [child].
  final double? height;

  /// Corner radius applied to the organic placeholder silhouette.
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
              border: Border.all(color: colors.borderGold, width: 0.85),
              gradient: LinearGradient(
                begin: Alignment(center - 0.9, -0.45),
                end: Alignment(center + 0.9, 0.45),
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
