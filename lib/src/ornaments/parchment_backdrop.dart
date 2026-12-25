import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../shapes/shapes_barrel.dart';
import '../theme/theme_barrel.dart';

/// Full-bleed gilded cotton-rag parchment (Daylight) or nocturnal conservatory
/// (Moonlight) backdrop powered by `gilded_parchment.frag` with a faithful
/// procedural fallback.
class ShioriParchmentBackdrop extends StatefulWidget {
  /// Creates an organic parchment backdrop behind [child].
  const ShioriParchmentBackdrop({
    super.key,
    required this.child,
    this.grainIntensity = 0.010,
    this.vignetteIntensity = 0.03,
    this.showSubtleVines = true,
  });

  /// Foreground content layered above the parchment ground.
  final Widget child;

  /// Subtle cotton-fiber texture strength (`0.0..0.25`).
  final double grainIntensity;

  /// Soft radial edge warmth vignette strength (`0.0..0.65`).
  final double vignetteIntensity;

  /// Whether to etch delicate low-opacity corner botanical vine arcs.
  final bool showSubtleVines;

  @override
  State<ShioriParchmentBackdrop> createState() =>
      _ShioriParchmentBackdropState();
}

class _ShioriParchmentBackdropState extends State<ShioriParchmentBackdrop> {
  ui.FragmentProgram? _program;
  ui.FragmentShader? _shader;
  bool _loadingShader = false;

  @override
  void initState() {
    super.initState();
    _program = ShioriShaders.cachedGildedParchment;
    if (_program != null) {
      _shader = _program!.fragmentShader();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _maybeLoadShader();
  }

  @override
  void didUpdateWidget(covariant ShioriParchmentBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    _maybeLoadShader();
  }

  void _maybeLoadShader() {
    if (!ShioriTheme.of(context).enableShaders) return;
    if (_shader != null || _loadingShader) return;

    final ui.FragmentProgram? cached = ShioriShaders.cachedGildedParchment;
    if (cached != null) {
      _program = cached;
      _shader = cached.fragmentShader();
      return;
    }

    _loadingShader = true;
    ShioriShaders.loadGildedParchment().then((ui.FragmentProgram? program) {
      _loadingShader = false;
      if (!mounted || program == null) return;
      setState(() {
        _program = program;
        _shader = program.fragmentShader();
      });
    });
  }

  @override
  void dispose() {
    _shader?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ShioriThemeData theme = ShioriTheme.of(context);
    final ShioriColorScheme colors = theme.colorScheme;
    final bool useShader = theme.enableShaders && _shader != null;
    final Color bloomPrimary = colors.primary.withValues(
      alpha: colors.isDark ? 0.11 : 0.08,
    );
    final Color bloomWisteria = colors.wisteria.withValues(
      alpha: colors.isDark ? 0.10 : 0.07,
    );

    return Stack(
      fit: StackFit.passthrough,
      children: <Widget>[
        Positioned.fill(
          child: IgnorePointer(
            child: ExcludeSemantics(
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: _ParchmentBackdropPainter(
                    shader: useShader ? _shader : null,
                    baseColor: colors.background,
                    bloomPrimary: bloomPrimary,
                    bloomGold: bloomWisteria,
                    vineColor: colors.primary,
                    goldColor: colors.primary,
                    grainIntensity: widget.grainIntensity.clamp(0.0, 0.25),
                    vignetteIntensity: widget.vignetteIntensity.clamp(0.0, 0.65),
                    showSubtleVines: widget.showSubtleVines &&
                        theme.ornamentDensity != ShioriOrnamentDensity.subtle,
                    isDark: colors.isDark,
                  ),
                ),
              ),
            ),
          ),
        ),
        widget.child,
      ],
    );
  }
}

class _ParchmentBackdropPainter extends CustomPainter {
  const _ParchmentBackdropPainter({
    required this.shader,
    required this.baseColor,
    required this.bloomPrimary,
    required this.bloomGold,
    required this.vineColor,
    required this.goldColor,
    required this.grainIntensity,
    required this.vignetteIntensity,
    required this.showSubtleVines,
    required this.isDark,
  });

  final ui.FragmentShader? shader;
  final Color baseColor;
  final Color bloomPrimary;
  final Color bloomGold;
  final Color vineColor;
  final Color goldColor;
  final double grainIntensity;
  final double vignetteIntensity;
  final bool showSubtleVines;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final Rect rect = Offset.zero & size;
    final ui.FragmentShader? activeShader = shader;

    if (activeShader != null) {
      // Exact uniform slots matching shaders/gilded_parchment.frag (0..15).
      activeShader
        ..setFloat(0, size.width)
        ..setFloat(1, size.height)
        ..setFloat(2, baseColor.r)
        ..setFloat(3, baseColor.g)
        ..setFloat(4, baseColor.b)
        ..setFloat(5, baseColor.a)
        ..setFloat(6, bloomPrimary.r)
        ..setFloat(7, bloomPrimary.g)
        ..setFloat(8, bloomPrimary.b)
        ..setFloat(9, bloomPrimary.a)
        ..setFloat(10, bloomGold.r)
        ..setFloat(11, bloomGold.g)
        ..setFloat(12, bloomGold.b)
        ..setFloat(13, bloomGold.a)
        ..setFloat(14, grainIntensity)
        ..setFloat(15, vignetteIntensity);

      canvas.drawRect(rect, Paint()..shader = activeShader);
    } else {
      _paintProceduralParchment(canvas, size, rect);
    }

    if (showSubtleVines) {
      _paintSubtleCornerVines(canvas, size);
    }
  }

  void _paintProceduralParchment(Canvas canvas, Size size, Rect rect) {
    // Crisp snow-alabaster or cool midnight slate base ground.
    canvas.drawRect(rect, Paint()..color = baseColor);

    final double maxDim = math.max(size.width, size.height);

    // Soft modern aurora pastel radial washes (primary bottom-left & top-right).
    final Offset blCenter = Offset(size.width * 0.08, size.height * 0.92);
    final double blRadius = maxDim * 0.68;
    canvas.drawCircle(
      blCenter,
      blRadius,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            bloomPrimary,
            bloomPrimary.withValues(alpha: bloomPrimary.a * 0.35),
            bloomPrimary.withValues(alpha: 0.0),
          ],
          stops: const <double>[0.0, 0.48, 1.0],
        ).createShader(Rect.fromCircle(center: blCenter, radius: blRadius)),
    );

    final Offset trCenter = Offset(size.width * 0.92, size.height * 0.08);
    final double trRadius = maxDim * 0.66;
    canvas.drawCircle(
      trCenter,
      trRadius,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            bloomPrimary.withValues(alpha: bloomPrimary.a * 0.82),
            bloomPrimary.withValues(alpha: bloomPrimary.a * 0.28),
            bloomPrimary.withValues(alpha: 0.0),
          ],
          stops: const <double>[0.0, 0.50, 1.0],
        ).createShader(Rect.fromCircle(center: trCenter, radius: trRadius)),
    );

    // Gentle diagonal wisteria aurora wash uniting the corners.
    final Offset midCenter = Offset(size.width * 0.46, size.height * 0.38);
    final double midRadius = maxDim * 0.62;
    canvas.drawCircle(
      midCenter,
      midRadius,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            bloomGold.withValues(alpha: isDark ? 0.08 : 0.06),
            bloomGold.withValues(alpha: (isDark ? 0.08 : 0.06) * 0.32),
            bloomGold.withValues(alpha: 0.0),
          ],
          stops: const <double>[0.0, 0.52, 1.0],
        ).createShader(Rect.fromCircle(center: midCenter, radius: midRadius)),
    );

    // Ultra-subtle airy radial edge depth (keeps light corners snow-bright).
    if (vignetteIntensity > 0.001) {
      final Color edgeColor = isDark
          ? const Color(0xFF020408)
          : Color.lerp(baseColor, vineColor, 0.08)!;
      final double outerR = math.sqrt(
        size.width * size.width + size.height * size.height,
      ) * 0.56;
      final double shortSide = math.max(1.0, math.min(size.width, size.height));
      canvas.drawRect(
        rect,
        Paint()
          ..shader = RadialGradient(
            radius: outerR / shortSide,
            colors: <Color>[
              edgeColor.withValues(alpha: 0.0),
              edgeColor.withValues(alpha: 0.0),
              edgeColor.withValues(alpha: vignetteIntensity),
            ],
            stops: const <double>[0.0, 0.58, 1.0],
          ).createShader(rect),
      );
    }
  }

  void _paintSubtleCornerVines(Canvas canvas, Size size) {
    final double minDim = math.min(size.width, size.height);
    if (minDim < 96.0) return;

    final double arcSize = (minDim * 0.34).clamp(72.0, 220.0);
    final Path primary = buildCornerVinePath(size: arcSize, margin: 12.0);
    final Path secondary = buildSecondaryCornerStemPath(size: arcSize, margin: 12.0);

    final Paint arcPaint = Paint()
      ..color = goldColor.withValues(alpha: isDark ? 0.075 : 0.065)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9
      ..strokeCap = StrokeCap.round;
    final Paint stemPaint = Paint()
      ..color = vineColor.withValues(alpha: isDark ? 0.065 : 0.06)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.75
      ..strokeCap = StrokeCap.round;
    final Paint leafPaint = Paint()
      ..color = vineColor.withValues(alpha: isDark ? 0.055 : 0.045)
      ..style = PaintingStyle.fill;
    final Path leafA = buildNouveauLeafPath(
      base: Offset(arcSize * 0.36, arcSize * 0.19),
      tip: Offset(arcSize * 0.50, arcSize * 0.30),
      widthFactor: 0.42,
      curveOffset: -0.12,
    );
    final Path leafB = buildNouveauLeafPath(
      base: Offset(arcSize * 0.18, arcSize * 0.40),
      tip: Offset(arcSize * 0.30, arcSize * 0.54),
      widthFactor: 0.42,
      curveOffset: 0.14,
    );

    void drawCorner(double tx, double ty, double sx, double sy) {
      canvas
        ..save()
        ..translate(tx, ty)
        ..scale(sx, sy)
        ..drawPath(primary, arcPaint)
        ..drawPath(secondary, stemPaint)
        ..drawPath(leafA, leafPaint)
        ..drawPath(leafB, leafPaint)
        ..drawCircle(
          Offset(arcSize * 0.12, arcSize * 0.12),
          arcSize * 0.09,
          arcPaint..strokeWidth = 0.6,
        )
        ..restore();
      arcPaint.strokeWidth = 0.9;
    }

    drawCorner(0.0, 0.0, 1.0, 1.0);
    drawCorner(size.width, 0.0, -1.0, 1.0);
    drawCorner(0.0, size.height, 1.0, -1.0);
    drawCorner(size.width, size.height, -1.0, -1.0);
  }

  @override
  bool shouldRepaint(covariant _ParchmentBackdropPainter oldDelegate) {
    return oldDelegate.shader != shader ||
        oldDelegate.baseColor != baseColor ||
        oldDelegate.bloomPrimary != bloomPrimary ||
        oldDelegate.bloomGold != bloomGold ||
        oldDelegate.vineColor != vineColor ||
        oldDelegate.goldColor != goldColor ||
        oldDelegate.grainIntensity != grainIntensity ||
        oldDelegate.vignetteIntensity != vignetteIntensity ||
        oldDelegate.showSubtleVines != showSubtleVines ||
        oldDelegate.isDark != isDark;
  }
}
