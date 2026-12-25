import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'glyph.dart';

/// Paints a [ShioriGlyph] onto a canvas using two-tone Art Nouveau styling and
/// optional botanical growth choreography.
class ShioriGlyphPainter extends CustomPainter {
  /// Creates a glyph painter.
  const ShioriGlyphPainter({
    required this.glyph,
    required this.stemColor,
    required this.petalColor,
    required this.stamenColor,
    this.strokeWidth = ShioriGlyph.defaultStrokeWidth,
    this.growthProgress = 1.0,
    this.textDirection = TextDirection.ltr,
  });

  /// The botanical glyph geometry to render.
  final ShioriGlyph glyph;

  /// Primary ink color used for [ShioriGlyphLayerRole.stem] segments.
  final Color stemColor;

  /// Accent wash and outline color used for [ShioriGlyphLayerRole.petal] layers.
  final Color petalColor;

  /// Gilded highlight color used for [ShioriGlyphLayerRole.stamen] accents.
  final Color stamenColor;

  /// Base stroke thickness expressed in `24x24` viewBox coordinates.
  final double strokeWidth;

  /// Botanical unfurling progress from `0.0` (hidden) to `1.0` (fully bloomed).
  final double growthProgress;

  /// Effective layout direction used when [ShioriGlyph.matchTextDirection] is true.
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || glyph.segments.isEmpty) {
      return;
    }

    final progress = growthProgress.clamp(0.0, 1.0);
    if (progress <= 0.0) {
      return;
    }

    final scale = math.min(size.width, size.height) / ShioriGlyph.viewBoxSize;
    final offsetX = (size.width - ShioriGlyph.viewBoxSize * scale) * 0.5;
    final offsetY = (size.height - ShioriGlyph.viewBoxSize * scale) * 0.5;

    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    final fillPaint = Paint()
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    canvas
      ..save()
      ..translate(offsetX, offsetY)
      ..scale(scale, scale);

    if (glyph.matchTextDirection && textDirection == TextDirection.rtl) {
      canvas
        ..translate(ShioriGlyph.viewBoxSize, 0.0)
        ..scale(-1.0, 1.0);
    }

    for (final segment in glyph.segments) {
      final layerProgress = _layerProgress(segment.role, progress);
      if (layerProgress <= 0.0) {
        continue;
      }

      final baseColor = switch (segment.role) {
        ShioriGlyphLayerRole.stem => stemColor,
        ShioriGlyphLayerRole.petal => petalColor,
        ShioriGlyphLayerRole.stamen => stamenColor,
      };

      final basePath = segment.path;
      final isFullyGrown = layerProgress >= 0.999;

      if (segment.role == ShioriGlyphLayerRole.stamen && !isFullyGrown) {
        final center = basePath.getBounds().center;
        final popScale = 0.25 + 0.75 * layerProgress;
        canvas
          ..save()
          ..translate(center.dx, center.dy)
          ..scale(popScale, popScale)
          ..translate(-center.dx, -center.dy);
        _drawSegment(
          canvas: canvas,
          segment: segment,
          path: basePath,
          strokePath: basePath,
          baseColor: baseColor,
          alphaScale: layerProgress,
          strokePaint: strokePaint,
          fillPaint: fillPaint,
        );
        canvas.restore();
        continue;
      }

      final strokePath = isFullyGrown
          ? basePath
          : _extractPartialPath(basePath, layerProgress);

      _drawSegment(
        canvas: canvas,
        segment: segment,
        path: basePath,
        strokePath: strokePath,
        baseColor: baseColor,
        alphaScale: layerProgress,
        strokePaint: strokePaint,
        fillPaint: fillPaint,
      );
    }

    canvas.restore();
  }

  void _drawSegment({
    required Canvas canvas,
    required ShioriGlyphSegment segment,
    required Path path,
    required Path strokePath,
    required Color baseColor,
    required double alphaScale,
    required Paint strokePaint,
    required Paint fillPaint,
  }) {
    if (segment.filled) {
      final effectiveFillAlpha =
          (baseColor.a * segment.fillAlpha * alphaScale).clamp(0.0, 1.0);
      if (effectiveFillAlpha > 0.0) {
        fillPaint.color = baseColor.withValues(alpha: effectiveFillAlpha);
        canvas.drawPath(path, fillPaint);
      }
    }

    final width = strokeWidth * segment.strokeWidthScale;
    if (width > 0.0) {
      final effectiveStrokeAlpha = segment.role == ShioriGlyphLayerRole.stamen
          ? (baseColor.a * alphaScale).clamp(0.0, 1.0)
          : baseColor.a;
      if (effectiveStrokeAlpha > 0.0) {
        strokePaint
          ..color = baseColor.withValues(alpha: effectiveStrokeAlpha)
          ..strokeWidth = width;
        canvas.drawPath(strokePath, strokePaint);
      }
    }
  }

  double _layerProgress(ShioriGlyphLayerRole role, double progress) {
    if (progress >= 1.0) {
      return 1.0;
    }
    return switch (role) {
      ShioriGlyphLayerRole.stem => _interval(progress, 0.0, 0.72),
      ShioriGlyphLayerRole.petal => _interval(progress, 0.24, 0.92),
      ShioriGlyphLayerRole.stamen => _interval(progress, 0.54, 1.0),
    };
  }

  double _interval(double t, double start, double end) {
    if (t <= start) {
      return 0.0;
    }
    if (t >= end) {
      return 1.0;
    }
    final normalized = (t - start) / (end - start);
    // Smooth cubic ease-out per botanical layer.
    final inv = 1.0 - normalized;
    return 1.0 - inv * inv * inv;
  }

  Path _extractPartialPath(Path source, double fraction) {
    final result = Path();
    for (final metric in source.computeMetrics()) {
      final end = metric.length * fraction;
      if (end > 0.0) {
        result.addPath(metric.extractPath(0.0, end), Offset.zero);
      }
    }
    return result;
  }

  @override
  bool shouldRepaint(covariant ShioriGlyphPainter oldDelegate) {
    return oldDelegate.glyph != glyph ||
        oldDelegate.stemColor != stemColor ||
        oldDelegate.petalColor != petalColor ||
        oldDelegate.stamenColor != stamenColor ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.growthProgress != growthProgress ||
        oldDelegate.textDirection != textDirection;
  }
}
