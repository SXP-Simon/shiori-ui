import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../shapes/shapes_barrel.dart';
import '../theme/theme_barrel.dart';

/// Full-bleed calm architectural backdrop featuring a quiet top-center stage
/// spotlight and gentle edge depth.
class ShioriParchmentBackdrop extends StatefulWidget {
  /// Creates a calm atmospheric backdrop behind [child].
  const ShioriParchmentBackdrop({
    super.key,
    required this.child,
    this.grainIntensity = 0.008,
    this.vignetteIntensity = 0.025,
    this.showSubtleVines = false,
  });

  /// Foreground content layered above the ground.
  final Widget child;

  /// Subtle texture strength (`0.0..0.25`).
  final double grainIntensity;

  /// Soft radial edge depth vignette strength (`0.0..0.65`).
  final double vignetteIntensity;

  /// Retained for API compatibility; kept quiet to avoid corner clutter.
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
      alpha: colors.isDark ? 0.09 : 0.04,
    );
    final Color bloomSecondary = colors.primary.withValues(alpha: 0.0);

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
                    bloomGold: bloomSecondary,
                    vineColor: colors.ink,
                    grainIntensity: widget.grainIntensity.clamp(0.0, 0.25),
                    vignetteIntensity: widget.vignetteIntensity.clamp(0.0, 0.65),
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
    required this.grainIntensity,
    required this.vignetteIntensity,
    required this.isDark,
  });

  final ui.FragmentShader? shader;
  final Color baseColor;
  final Color bloomPrimary;
  final Color bloomGold;
  final Color vineColor;
  final double grainIntensity;
  final double vignetteIntensity;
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
  }

  void _paintProceduralParchment(Canvas canvas, Size size, Rect rect) {
    // Serene base ground.
    canvas.drawRect(rect, Paint()..color = baseColor);

    final double maxDim = math.max(size.width, size.height);

    // Calm top-center stage spotlight (primary @ 0.09 dark / 0.04 light).
    final Offset spotCenter = Offset(size.width * 0.5, -size.height * 0.06);
    final double spotRadius = maxDim * 0.72;
    canvas.drawCircle(
      spotCenter,
      spotRadius,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            bloomPrimary,
            bloomPrimary.withValues(alpha: bloomPrimary.a * 0.35),
            bloomPrimary.withValues(alpha: 0.0),
          ],
          stops: const <double>[0.0, 0.50, 1.0],
        ).createShader(Rect.fromCircle(center: spotCenter, radius: spotRadius)),
    );

    // Whisper-soft radial edge depth.
    if (vignetteIntensity > 0.001) {
      final Color edgeColor = isDark
          ? const Color(0xFF020406)
          : Color.lerp(baseColor, vineColor, 0.06)!;
      final double outerR =
          math.sqrt(size.width * size.width + size.height * size.height) * 0.56;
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
            stops: const <double>[0.0, 0.62, 1.0],
          ).createShader(rect),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ParchmentBackdropPainter oldDelegate) {
    return oldDelegate.shader != shader ||
        oldDelegate.baseColor != baseColor ||
        oldDelegate.bloomPrimary != bloomPrimary ||
        oldDelegate.bloomGold != bloomGold ||
        oldDelegate.vineColor != vineColor ||
        oldDelegate.grainIntensity != grainIntensity ||
        oldDelegate.vignetteIntensity != vignetteIntensity ||
        oldDelegate.isDark != isDark;
  }
}
