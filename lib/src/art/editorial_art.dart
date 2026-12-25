import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme/motion.dart';
import '../theme/theme.dart';

/// Carved vermilion/accent Hanko editorial seal with a weathered double border
/// frame and subtle ink wash.
class ShioriStampBadge extends StatelessWidget {
  const ShioriStampBadge({
    super.key,
    required this.label,
    this.color,
    this.angle = -0.07,
    this.compact = false,
  });

  final String label;
  final Color? color;
  final double angle;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.shioriText;
    final stampColor = color ?? colors.secondary;
    final labelStyle = (compact ? text.labelSmall : text.labelMedium).copyWith(
      fontFamily: text.displayLarge.fontFamily,
      fontFamilyFallback: text.displayLarge.fontFamilyFallback,
      fontSize: compact ? 10.0 : 11.5,
      fontWeight: FontWeight.w700,
      letterSpacing: compact ? 0.6 : 1.0,
      height: 1.1,
      color: stampColor,
    );

    return Transform.rotate(
      angle: angle,
      child: CustomPaint(
        painter: _HankoSealPainter(
          color: stampColor,
          isDark: colors.isDark,
          compact: compact,
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 8 : 12,
            vertical: compact ? 4 : 5.5,
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: labelStyle,
          ),
        ),
      ),
    );
  }
}

class _HankoSealPainter extends CustomPainter {
  const _HankoSealPainter({
    required this.color,
    required this.isDark,
    required this.compact,
  });

  final Color color;
  final bool isDark;
  final bool compact;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final outerRect = Offset.zero & size;
    final outerRRect = RRect.fromRectAndRadius(
      outerRect.deflate(0.8),
      Radius.circular(compact ? 3.5 : 4.5),
    );
    final innerRRect = RRect.fromRectAndRadius(
      outerRect.deflate(compact ? 2.8 : 3.2),
      Radius.circular(compact ? 2.0 : 2.6),
    );

    // Gentle vermilion ink bed.
    canvas.drawRRect(
      outerRRect,
      Paint()
        ..color = color.withValues(alpha: isDark ? 0.14 : 0.065)
        ..style = PaintingStyle.fill,
    );

    // Weathered outer frame drawn as slightly broken cornered segments.
    final outerPaint = Paint()
      ..color = color.withValues(alpha: 0.90)
      ..style = PaintingStyle.stroke
      ..strokeWidth = compact ? 1.35 : 1.55
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    final outerPath = Path()..addRRect(outerRRect);
    for (final metric in outerPath.computeMetrics()) {
      final len = metric.length;
      if (len <= 0) continue;
      final segments = <List<double>>[
        <double>[0.0, 0.23],
        <double>[0.255, 0.56],
        <double>[0.58, 0.84],
        <double>[0.87, 0.985],
      ];
      for (final seg in segments) {
        canvas.drawPath(metric.extractPath(len * seg[0], len * seg[1]), outerPaint);
      }
    }

    // Crisp inner hairline rule.
    canvas.drawRRect(
      innerRRect,
      Paint()
        ..color = color.withValues(alpha: 0.52)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.75
        ..isAntiAlias = true,
    );

    // Deterministic dry-stamp grain flecks for carved woodblock character.
    final rng = math.Random(198407);
    final fleckPaint = Paint()
      ..color = color.withValues(alpha: isDark ? 0.18 : 0.12)
      ..style = PaintingStyle.fill;
    for (var i = 0; i < 14; i++) {
      final x = 2.0 + rng.nextDouble() * math.max(1.0, size.width - 4.0);
      final y = 2.0 + rng.nextDouble() * math.max(1.0, size.height - 4.0);
      canvas.drawCircle(Offset(x, y), 0.45 + rng.nextDouble() * 0.5, fleckPaint);
    }
  }

  @override
  bool shouldRepaint(_HankoSealPainter oldDelegate) =>
      color != oldDelegate.color ||
      isDark != oldDelegate.isDark ||
      compact != oldDelegate.compact;
}

/// Organic dual-Bezier calligraphic ink brush stroke that draws itself across
/// its available width.
class ShioriBrushUnderline extends StatefulWidget {
  const ShioriBrushUnderline({
    super.key,
    this.color,
    this.height = 10,
    this.animate = true,
  });

  final Color? color;
  final double height;
  final bool animate;

  @override
  State<ShioriBrushUnderline> createState() => _ShioriBrushUnderlineState();
}

class _ShioriBrushUnderlineState extends State<ShioriBrushUnderline>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 620),
    value: widget.animate ? 0.0 : 1.0,
  );
  bool _hasStarted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disabled = context.animationsDisabled;
    if (!widget.animate || disabled) {
      _controller
        ..stop()
        ..value = 1.0;
      _hasStarted = true;
      return;
    }
    if (!_hasStarted) {
      _hasStarted = true;
      _controller.duration = context.motionDuration(
        const Duration(milliseconds: 620),
      );
      _controller.forward(from: 0.0);
    }
  }

  @override
  void didUpdateWidget(ShioriBrushUnderline oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.animate || context.animationsDisabled) {
      _controller
        ..stop()
        ..value = 1.0;
    } else if (!oldWidget.animate && widget.animate) {
      _controller.duration = context.motionDuration(
        const Duration(milliseconds: 620),
      );
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final brushColor =
        widget.color ??
        colors.secondary.withValues(alpha: colors.isDark ? 0.62 : 0.42);

    return SizedBox(
      width: double.infinity,
      height: widget.height,
      child: CustomPaint(
        painter: _BrushUnderlinePainter(
          color: brushColor,
          animation: _controller,
        ),
      ),
    );
  }
}

class _BrushUnderlinePainter extends CustomPainter {
  _BrushUnderlinePainter({
    required this.color,
    required this.animation,
  }) : super(repaint: animation);

  final Color color;
  final Animation<double> animation;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 1 || size.height <= 0) return;

    final progress = ShioriEasing.emphasizedDecelerate.transform(
      animation.value.clamp(0.0, 1.0),
    );
    if (progress <= 0.001) return;

    final w = size.width;
    final h = size.height;

    final mainStroke = Path()
      ..moveTo(w * 0.005, h * 0.68)
      ..cubicTo(
        w * 0.24,
        h * 0.34,
        w * 0.62,
        h * 0.22,
        w * 0.995,
        h * 0.48,
      );

    final echoStroke = Path()
      ..moveTo(w * 0.14, h * 0.84)
      ..cubicTo(
        w * 0.42,
        h * 0.64,
        w * 0.72,
        h * 0.62,
        w * 0.94,
        h * 0.72,
      );

    final mainPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = h * 0.56
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    final echoPaint = Paint()
      ..color = color.withValues(alpha: (color.a * 0.48).clamp(0.0, 1.0))
      ..style = PaintingStyle.stroke
      ..strokeWidth = h * 0.22
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    for (final metric in mainStroke.computeMetrics()) {
      canvas.drawPath(metric.extractPath(0, metric.length * progress), mainPaint);
    }

    final echoProgress = ((progress - 0.18) / 0.82).clamp(0.0, 1.0);
    if (echoProgress > 0.001) {
      for (final metric in echoStroke.computeMetrics()) {
        canvas.drawPath(
          metric.extractPath(0, metric.length * echoProgress),
          echoPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_BrushUnderlinePainter oldDelegate) =>
      color != oldDelegate.color || animation != oldDelegate.animation;
}

/// Editorial headline fragment with an organic calligraphic ink brush stroke
/// nestled underneath.
class ShioriBrushText extends StatelessWidget {
  const ShioriBrushText(
    this.text, {
    super.key,
    this.style,
    this.underlineColor,
    this.underlineHeight = 12,
    this.animate = true,
  });

  final String text;
  final TextStyle? style;
  final Color? underlineColor;
  final double underlineHeight;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final effectiveStyle = style ?? context.shioriText.displayMedium;
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        Positioned(
          left: -3,
          right: -3,
          bottom: -underlineHeight * 0.10,
          child: ShioriBrushUnderline(
            color: underlineColor,
            height: underlineHeight,
            animate: animate,
          ),
        ),
        Text(text, style: effectiveStyle),
      ],
    );
  }
}

/// Tilted ringed planet illustration with orbital latitude arcs, a drifting
/// moon bead, and four-point sparkles.
class ShioriPlanetIllustration extends StatefulWidget {
  const ShioriPlanetIllustration({
    super.key,
    this.size = 156,
    this.color,
    this.accentColor,
    this.animate = true,
  });

  final double size;
  final Color? color;
  final Color? accentColor;
  final bool animate;

  @override
  State<ShioriPlanetIllustration> createState() =>
      _ShioriPlanetIllustrationState();
}

class _ShioriPlanetIllustrationState extends State<ShioriPlanetIllustration>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 6400),
  );

  void _syncTicker() {
    if (widget.animate && !context.animationsDisabled) {
      if (!_controller.isAnimating) {
        _controller.repeat();
      }
    } else {
      _controller
        ..stop()
        ..value = 0.25;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncTicker();
  }

  @override
  void didUpdateWidget(ShioriPlanetIllustration oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animate != widget.animate) {
      _syncTicker();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final ink = widget.color ?? colors.primary;
    final accent = widget.accentColor ?? colors.secondary;

    return SizedBox.square(
      dimension: widget.size,
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _PlanetIllustrationPainter(
            ink: ink,
            accent: accent,
            surface: colors.background,
            isDark: colors.isDark,
            animation: _controller,
          ),
        ),
      ),
    );
  }
}

class _PlanetIllustrationPainter extends CustomPainter {
  _PlanetIllustrationPainter({
    required this.ink,
    required this.accent,
    required this.surface,
    required this.isDark,
    required this.animation,
  }) : super(repaint: animation);

  final Color ink;
  final Color accent;
  final Color surface;
  final bool isDark;
  final Animation<double> animation;

  @override
  void paint(Canvas canvas, Size size) {
    final s = math.min(size.width, size.height);
    if (s <= 0) return;

    final phase = animation.value * math.pi * 2;
    final floatY = math.sin(phase) * s * 0.018;
    final center = Offset(size.width * 0.5, size.height * 0.5 + floatY);
    final radius = s * 0.245;

    // Soft ambient radial halo.
    canvas.drawCircle(
      center,
      s * 0.44,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            accent.withValues(alpha: isDark ? 0.16 : 0.12),
            ink.withValues(alpha: isDark ? 0.06 : 0.04),
            ink.withValues(alpha: 0.0),
          ],
          stops: const <double>[0.0, 0.52, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: s * 0.44)),
    );

    // Outer orbital hairline track.
    final orbitRect = Rect.fromCenter(
      center: center,
      width: s * 0.84,
      height: s * 0.48,
    );
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..rotate(-0.34)
      ..translate(-center.dx, -center.dy);
    canvas.drawOval(
      orbitRect,
      Paint()
        ..color = ink.withValues(alpha: 0.16)
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.008,
    );
    canvas.restore();

    final ringRect = Rect.fromCenter(
      center: Offset.zero,
      width: s * 0.72,
      height: s * 0.22,
    );
    final ringEchoRect = Rect.fromCenter(
      center: Offset.zero,
      width: s * 0.81,
      height: s * 0.255,
    );

    // Back halves of planetary rings.
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..rotate(-0.38);
    canvas.drawArc(
      ringEchoRect,
      math.pi,
      math.pi,
      false,
      Paint()
        ..color = accent.withValues(alpha: 0.34)
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.009
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawArc(
      ringRect,
      math.pi,
      math.pi,
      false,
      Paint()
        ..color = ink.withValues(alpha: 0.72)
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.017
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();

    // Shaded planet body.
    final sphereRect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.35, -0.38),
          radius: 1.15,
          colors: <Color>[
            Color.lerp(surface, accent, isDark ? 0.22 : 0.16) ?? surface,
            Color.lerp(surface, ink, isDark ? 0.24 : 0.12) ?? surface,
            Color.lerp(surface, ink, isDark ? 0.42 : 0.22) ?? ink,
          ],
          stops: const <double>[0.0, 0.58, 1.0],
        ).createShader(sphereRect),
    );

    // Clipped editorial latitude and meridian arcs on the sphere.
    canvas
      ..save()
      ..clipPath(Path()..addOval(sphereRect));
    final arcPaint = Paint()
      ..color = ink.withValues(alpha: isDark ? 0.28 : 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.008;
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..rotate(-0.38);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(0, -radius * 0.28), width: radius * 2.1, height: radius * 0.46),
      arcPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(0, radius * 0.28), width: radius * 2.0, height: radius * 0.44),
      arcPaint,
    );
    canvas.restore();
    canvas.drawOval(
      Rect.fromCenter(center: center, width: radius * 0.88, height: radius * 2.15),
      Paint()
        ..color = ink.withValues(alpha: isDark ? 0.16 : 0.13)
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.007,
    );
    canvas.restore();

    // Planet outer ink contour.
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = ink.withValues(alpha: 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.014,
    );

    // Front halves of planetary rings wrapping cleanly across equator.
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..rotate(-0.38);
    canvas.drawArc(
      ringRect,
      0,
      math.pi,
      false,
      Paint()
        ..color = ink.withValues(alpha: 0.90)
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.019
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawArc(
      ringEchoRect,
      0.08,
      math.pi - 0.16,
      false,
      Paint()
        ..color = accent.withValues(alpha: 0.56)
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.010
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();

    // Drifting moon bead on the tilted outer orbit.
    final moonAngle = -0.65 + phase;
    final mxLocal = math.cos(moonAngle) * s * 0.42;
    final myLocal = math.sin(moonAngle) * s * 0.24;
    final cosR = math.cos(-0.34);
    final sinR = math.sin(-0.34);
    final moonPos = Offset(
      center.dx + mxLocal * cosR - myLocal * sinR,
      center.dy + mxLocal * sinR + myLocal * cosR,
    );
    canvas.drawCircle(
      moonPos,
      s * 0.044,
      Paint()
        ..color = surface
        ..style = PaintingStyle.fill,
    );
    canvas.drawCircle(
      moonPos,
      s * 0.044,
      Paint()
        ..color = accent
        ..style = PaintingStyle.fill,
    );
    canvas.drawCircle(
      moonPos,
      s * 0.044,
      Paint()
        ..color = ink.withValues(alpha: 0.72)
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.010,
    );

    // Subtle four-point sparkles.
    final pulse1 = 0.72 + 0.28 * math.sin(phase * 2.0 + 0.4);
    final pulse2 = 0.68 + 0.32 * math.sin(phase * 2.0 + 2.2);
    _drawDiamondStar(
      canvas,
      Offset(center.dx - s * 0.31, center.dy - s * 0.26),
      s * 0.056 * pulse1,
      accent.withValues(alpha: 0.90),
    );
    _drawDiamondStar(
      canvas,
      Offset(center.dx + s * 0.30, center.dy - s * 0.30),
      s * 0.036 * pulse2,
      ink.withValues(alpha: 0.65),
    );
    _drawDiamondStar(
      canvas,
      Offset(center.dx + s * 0.24, center.dy + s * 0.31),
      s * 0.032 * pulse1,
      accent.withValues(alpha: 0.72),
    );
    canvas.drawCircle(
      Offset(center.dx - s * 0.26, center.dy + s * 0.28),
      s * 0.011,
      Paint()..color = ink.withValues(alpha: 0.42),
    );
    canvas.drawCircle(
      Offset(center.dx + s * 0.06, center.dy - s * 0.36),
      s * 0.010,
      Paint()..color = accent.withValues(alpha: 0.55),
    );
  }

  @override
  bool shouldRepaint(_PlanetIllustrationPainter oldDelegate) =>
      ink != oldDelegate.ink ||
      accent != oldDelegate.accent ||
      surface != oldDelegate.surface ||
      isDark != oldDelegate.isDark ||
      animation != oldDelegate.animation;
}

/// Decorative cluster of four-point diamond stars and delicate diagonal accent
/// strokes with staggered gentle twinkle.
class ShioriSparkles extends StatefulWidget {
  const ShioriSparkles({
    super.key,
    this.color,
    this.size = const Size(240, 180),
    this.animate = true,
  });

  final Color? color;
  final Size size;
  final bool animate;

  @override
  State<ShioriSparkles> createState() => _ShioriSparklesState();
}

class _ShioriSparklesState extends State<ShioriSparkles>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 4800),
  );

  void _syncTicker() {
    if (widget.animate && !context.animationsDisabled) {
      if (!_controller.isAnimating) {
        _controller.repeat();
      }
    } else {
      _controller
        ..stop()
        ..value = 0.2;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncTicker();
  }

  @override
  void didUpdateWidget(ShioriSparkles oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animate != widget.animate) {
      _syncTicker();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final starColor = widget.color ?? colors.secondary;

    return SizedBox(
      width: widget.size.width,
      height: widget.size.height,
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _SparklesPainter(
            color: starColor,
            secondaryColor: colors.primary,
            animation: _controller,
          ),
        ),
      ),
    );
  }
}

class _SparklesPainter extends CustomPainter {
  _SparklesPainter({
    required this.color,
    required this.secondaryColor,
    required this.animation,
  }) : super(repaint: animation);

  final Color color;
  final Color secondaryColor;
  final Animation<double> animation;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final phase = animation.value * math.pi * 2;
    final unit = math.min(size.width, size.height);

    double twinkle(double offset, {double floor = 0.55}) =>
        floor + (1.0 - floor) * (0.5 + 0.5 * math.sin(phase + offset));

    // Hero and mid 4-point diamond stars.
    _drawDiamondStar(
      canvas,
      Offset(size.width * 0.22, size.height * 0.26),
      unit * 0.088 * twinkle(0.0, floor: 0.78),
      color.withValues(alpha: 0.85 * twinkle(0.0)),
    );
    _drawDiamondStar(
      canvas,
      Offset(size.width * 0.76, size.height * 0.34),
      unit * 0.072 * twinkle(1.8, floor: 0.74),
      secondaryColor.withValues(alpha: 0.58 * twinkle(1.8)),
    );
    _drawDiamondStar(
      canvas,
      Offset(size.width * 0.58, size.height * 0.78),
      unit * 0.056 * twinkle(3.1, floor: 0.72),
      color.withValues(alpha: 0.74 * twinkle(3.1)),
    );
    _drawDiamondStar(
      canvas,
      Offset(size.width * 0.86, size.height * 0.68),
      unit * 0.036 * twinkle(4.2),
      color.withValues(alpha: 0.62 * twinkle(4.2)),
    );
    _drawDiamondStar(
      canvas,
      Offset(size.width * 0.14, size.height * 0.74),
      unit * 0.038 * twinkle(5.1),
      secondaryColor.withValues(alpha: 0.48 * twinkle(5.1)),
    );

    // Subtle editorial diagonal accent strokes.
    final slashPaint = Paint()
      ..color = color.withValues(alpha: 0.32 * twinkle(0.9, floor: 0.7))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(size.width * 0.36, size.height * 0.16),
      Offset(size.width * 0.41, size.height * 0.10),
      slashPaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.69, size.height * 0.62),
      Offset(size.width * 0.73, size.height * 0.56),
      slashPaint,
    );

    // Quiet starlight dots.
    final dots = <List<double>>[
      <double>[0.45, 0.24, 2.0, 0.7],
      <double>[0.31, 0.60, 1.6, 2.3],
      <double>[0.66, 0.18, 1.8, 3.8],
      <double>[0.88, 0.18, 1.4, 1.1],
      <double>[0.28, 0.86, 1.5, 4.9],
    ];
    for (final dot in dots) {
      canvas.drawCircle(
        Offset(size.width * dot[0], size.height * dot[1]),
        dot[2],
        Paint()
          ..color = secondaryColor.withValues(alpha: 0.34 * twinkle(dot[3])),
      );
    }
  }

  @override
  bool shouldRepaint(_SparklesPainter oldDelegate) =>
      color != oldDelegate.color ||
      secondaryColor != oldDelegate.secondaryColor ||
      animation != oldDelegate.animation;
}

/// Literary constellation homage to "夜晚的向日葵": a crescent halo ring,
/// delicate geometric sunflower petals, Fibonacci seed disc, and fine
/// star-chart lines.
class ShioriSunflowerConstellation extends StatefulWidget {
  const ShioriSunflowerConstellation({
    super.key,
    this.size = 180,
    this.color,
    this.starColor,
    this.animate = true,
  });

  final double size;
  final Color? color;
  final Color? starColor;
  final bool animate;

  @override
  State<ShioriSunflowerConstellation> createState() =>
      _ShioriSunflowerConstellationState();
}

class _ShioriSunflowerConstellationState
    extends State<ShioriSunflowerConstellation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 8000),
  );

  void _syncTicker() {
    if (widget.animate && !context.animationsDisabled) {
      if (!_controller.isAnimating) {
        _controller.repeat();
      }
    } else {
      _controller
        ..stop()
        ..value = 0.0;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncTicker();
  }

  @override
  void didUpdateWidget(ShioriSunflowerConstellation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animate != widget.animate) {
      _syncTicker();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final flowerColor = widget.color ?? colors.primary;
    final starColor = widget.starColor ?? colors.secondary;

    return SizedBox.square(
      dimension: widget.size,
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _SunflowerConstellationPainter(
            petalColor: flowerColor,
            starColor: starColor,
            isDark: colors.isDark,
            animation: _controller,
          ),
        ),
      ),
    );
  }
}

class _SunflowerConstellationPainter extends CustomPainter {
  _SunflowerConstellationPainter({
    required this.petalColor,
    required this.starColor,
    required this.isDark,
    required this.animation,
  }) : super(repaint: animation);

  final Color petalColor;
  final Color starColor;
  final bool isDark;
  final Animation<double> animation;

  @override
  void paint(Canvas canvas, Size size) {
    final s = math.min(size.width, size.height);
    if (s <= 0) return;

    final phase = animation.value * math.pi * 2;
    final center = Offset(size.width * 0.5, size.height * 0.52);

    // Warm nocturnal glow behind the blossom.
    final haloRadius = s * 0.44;
    canvas.drawCircle(
      center,
      haloRadius,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            petalColor.withValues(alpha: isDark ? 0.22 : 0.14),
            starColor.withValues(alpha: isDark ? 0.08 : 0.05),
            petalColor.withValues(alpha: 0.0),
          ],
          stops: const <double>[0.0, 0.52, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: haloRadius)),
    );

    // Celestial segmented halo ring.
    final ringPaint = Paint()
      ..color = starColor.withValues(alpha: 0.36)
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.0065
      ..strokeCap = StrokeCap.round;
    final ringRect = Rect.fromCircle(center: center, radius: s * 0.39);
    const arcs = <double>[0.18, 1.55, 3.05, 4.55];
    for (final start in arcs) {
      canvas.drawArc(ringRect, start, 1.0, false, ringPaint);
    }

    // Surrounding constellation stars & delicate connector lines.
    final starPoints = <Offset>[
      Offset(center.dx - s * 0.34, center.dy - s * 0.22),
      Offset(center.dx - s * 0.16, center.dy - s * 0.38),
      Offset(center.dx + s * 0.24, center.dy - s * 0.34),
      Offset(center.dx + s * 0.39, center.dy - s * 0.08),
      Offset(center.dx + s * 0.28, center.dy + s * 0.30),
      Offset(center.dx - s * 0.28, center.dy + s * 0.28),
    ];
    final linkPaint = Paint()
      ..color = starColor.withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.0055;
    canvas.drawLine(starPoints[0], starPoints[1], linkPaint);
    canvas.drawLine(starPoints[1], starPoints[2], linkPaint);
    canvas.drawLine(starPoints[2], starPoints[3], linkPaint);
    canvas.drawLine(starPoints[3], starPoints[4], linkPaint);
    canvas.drawLine(starPoints[5], starPoints[0], linkPaint);

    // Crescent moon tucked near upper-left halo.
    final moonCenter = Offset(center.dx - s * 0.31, center.dy - s * 0.26);
    final moonPath = Path()
      ..moveTo(moonCenter.dx + s * 0.005, moonCenter.dy - s * 0.048)
      ..arcToPoint(
        Offset(moonCenter.dx + s * 0.042, moonCenter.dy + s * 0.022),
        radius: Radius.circular(s * 0.039),
        clockwise: false,
      )
      ..arcToPoint(
        Offset(moonCenter.dx + s * 0.005, moonCenter.dy - s * 0.048),
        radius: Radius.circular(s * 0.052),
      )
      ..close();
    canvas.drawPath(
      moonPath,
      Paint()
        ..color = starColor.withValues(alpha: 0.72)
        ..style = PaintingStyle.fill,
    );

    // Star nodes with gentle twinkle.
    for (var i = 1; i < starPoints.length; i++) {
      final pulse = 0.62 + 0.38 * (0.5 + 0.5 * math.sin(phase + i * 1.4));
      if (i == 2 || i == 4) {
        _drawDiamondStar(
          canvas,
          starPoints[i],
          s * 0.028 * pulse,
          starColor.withValues(alpha: 0.85 * pulse),
        );
      } else {
        canvas.drawCircle(
          starPoints[i],
          s * 0.011,
          Paint()..color = starColor.withValues(alpha: 0.72 * pulse),
        );
      }
    }

    // Geometric rotating sunflower bloom.
    final breathe = 1.0 + 0.02 * math.sin(phase);
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..scale(breathe, breathe)
      ..rotate(phase * 0.16);

    final innerR = s * 0.105;
    final outerR = s * 0.255;

    final petalFill = Paint()
      ..color = petalColor.withValues(alpha: isDark ? 0.18 : 0.13)
      ..style = PaintingStyle.fill;
    final petalStroke = Paint()
      ..color = petalColor.withValues(alpha: 0.82)
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.0085
      ..strokeJoin = StrokeJoin.round;

    // Outer layer of 12 elongated petals.
    for (var i = 0; i < 12; i++) {
      final a = i * (math.pi * 2 / 12);
      canvas
        ..save()
        ..rotate(a);
      final petal = Path()
        ..moveTo(0, -innerR * 0.9)
        ..cubicTo(
          s * 0.044,
          -innerR - (outerR - innerR) * 0.35,
          s * 0.036,
          -outerR + s * 0.03,
          0,
          -outerR,
        )
        ..cubicTo(
          -s * 0.036,
          -outerR + s * 0.03,
          -s * 0.044,
          -innerR - (outerR - innerR) * 0.35,
          0,
          -innerR * 0.9,
        )
        ..close();
      canvas.drawPath(petal, petalFill);
      canvas.drawPath(petal, petalStroke);
      canvas.restore();
    }

    // Inner offset ring of 12 delicate petals.
    final innerPetalStroke = Paint()
      ..color = petalColor.withValues(alpha: 0.56)
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.0068;
    for (var i = 0; i < 12; i++) {
      final a = (i + 0.5) * (math.pi * 2 / 12);
      canvas
        ..save()
        ..rotate(a);
      final petal = Path()
        ..moveTo(0, -innerR * 0.92)
        ..quadraticBezierTo(s * 0.028, -s * 0.17, 0, -s * 0.215)
        ..quadraticBezierTo(-s * 0.028, -s * 0.17, 0, -innerR * 0.92)
        ..close();
      canvas.drawPath(petal, innerPetalStroke);
      canvas.restore();
    }

    // Central seed disc with Fibonacci golden-angle dots.
    canvas.drawCircle(
      Offset.zero,
      innerR,
      Paint()
        ..color = petalColor.withValues(alpha: isDark ? 0.24 : 0.18)
        ..style = PaintingStyle.fill,
    );
    canvas.drawCircle(
      Offset.zero,
      innerR,
      Paint()
        ..color = petalColor.withValues(alpha: 0.9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.009,
    );

    const goldenAngle = 2.399963229728653; // ~137.508 deg in radians.
    final seedPaint = Paint()
      ..color = petalColor.withValues(alpha: 0.72)
      ..style = PaintingStyle.fill;
    for (var i = 1; i <= 26; i++) {
      final r = innerR * 0.80 * math.sqrt(i / 26.0);
      final theta = i * goldenAngle;
      canvas.drawCircle(
        Offset(math.cos(theta) * r, math.sin(theta) * r),
        s * 0.0056,
        seedPaint,
      );
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(_SunflowerConstellationPainter oldDelegate) =>
      petalColor != oldDelegate.petalColor ||
      starColor != oldDelegate.starColor ||
      isDark != oldDelegate.isDark ||
      animation != oldDelegate.animation;
}

void _drawDiamondStar(Canvas canvas, Offset center, double radius, Color color) {
  if (radius <= 0.1) return;
  final inner = radius * 0.26;
  final path = Path()
    ..moveTo(center.dx, center.dy - radius)
    ..quadraticBezierTo(
      center.dx + inner * 0.45,
      center.dy - inner * 0.45,
      center.dx + radius,
      center.dy,
    )
    ..quadraticBezierTo(
      center.dx + inner * 0.45,
      center.dy + inner * 0.45,
      center.dx,
      center.dy + radius,
    )
    ..quadraticBezierTo(
      center.dx - inner * 0.45,
      center.dy + inner * 0.45,
      center.dx - radius,
      center.dy,
    )
    ..quadraticBezierTo(
      center.dx - inner * 0.45,
      center.dy - inner * 0.45,
      center.dx,
      center.dy - radius,
    )
    ..close();
  canvas.drawPath(
    path,
    Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true,
  );
}
