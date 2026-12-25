import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/widgets.dart';

/// Semantic visual layer role for a [ShioriGlyphSegment].
///
/// Allows [ShioriGlyphPainter] to apply two-tone Art Nouveau ink, translucent
/// watercolor petal washes, gilded stamen highlights, and staggered botanical
/// growth timing.
enum ShioriGlyphLayerRole {
  /// Structural whiplash stems, veins, frames, and calligraphic strokes.
  stem,

  /// Soft translucent leaves, petals, domes, seals, and organic washes.
  petal,

  /// Gilded dewdrops, pollen beads, glints, and focal highlight accents.
  stamen,
}

/// Base class for compile-time constant path commands used by
/// [ShioriGlyphCurvePath].
sealed class ShioriGlyphCmd {
  const ShioriGlyphCmd();

  /// Applies this command to [path].
  void applyTo(Path path);
}

/// Moves the path cursor to `(x, y)` without drawing.
final class ShioriMoveTo extends ShioriGlyphCmd {
  /// Creates a move-to command.
  const ShioriMoveTo(this.x, this.y);

  /// Target horizontal coordinate in viewBox space.
  final double x;

  /// Target vertical coordinate in viewBox space.
  final double y;

  @override
  void applyTo(Path path) => path.moveTo(x, y);
}

/// Draws a straight line from the current cursor to `(x, y)`.
final class ShioriLineTo extends ShioriGlyphCmd {
  /// Creates a line-to command.
  const ShioriLineTo(this.x, this.y);

  /// Target horizontal coordinate in viewBox space.
  final double x;

  /// Target vertical coordinate in viewBox space.
  final double y;

  @override
  void applyTo(Path path) => path.lineTo(x, y);
}

/// Draws a quadratic Bézier curve using control point `(cx, cy)` to `(x, y)`.
final class ShioriQuadTo extends ShioriGlyphCmd {
  /// Creates a quadratic Bézier command.
  const ShioriQuadTo(this.cx, this.cy, this.x, this.y);

  /// Control point horizontal coordinate.
  final double cx;

  /// Control point vertical coordinate.
  final double cy;

  /// End point horizontal coordinate.
  final double x;

  /// End point vertical coordinate.
  final double y;

  @override
  void applyTo(Path path) => path.quadraticBezierTo(cx, cy, x, y);
}

/// Draws a cubic Bézier curve using `(x1, y1)` and `(x2, y2)` to `(x3, y3)`.
final class ShioriCubicTo extends ShioriGlyphCmd {
  /// Creates a cubic Bézier command.
  const ShioriCubicTo(
    this.x1,
    this.y1,
    this.x2,
    this.y2,
    this.x3,
    this.y3,
  );

  /// First control point horizontal coordinate.
  final double x1;

  /// First control point vertical coordinate.
  final double y1;

  /// Second control point horizontal coordinate.
  final double x2;

  /// Second control point vertical coordinate.
  final double y2;

  /// End point horizontal coordinate.
  final double x3;

  /// End point vertical coordinate.
  final double y3;

  @override
  void applyTo(Path path) => path.cubicTo(x1, y1, x2, y2, x3, y3);
}

/// Closes the active contour by connecting back to its starting point.
final class ShioriClosePath extends ShioriGlyphCmd {
  /// Creates a close-path command.
  const ShioriClosePath();

  @override
  void applyTo(Path path) => path.close();
}

/// A compile-time constant geometric primitive composing a [ShioriGlyph].
///
/// Built [Path] instances are cached lazily in a static [Expando] so repeated
/// paints reuse geometry without allocations or breaking `const` glyphs.
sealed class ShioriGlyphSegment {
  /// Creates a glyph segment with layer styling metadata.
  const ShioriGlyphSegment({
    this.role = ShioriGlyphLayerRole.stem,
    this.filled = false,
    this.fillAlpha = 1.0,
    this.strokeWidthScale = 1.0,
  });

  /// Semantic layer role determining color palette and animation timing.
  final ShioriGlyphLayerRole role;

  /// Whether this segment should paint a filled interior.
  final bool filled;

  /// Opacity multiplier applied to the segment's fill paint (`0.0..1.0`).
  final double fillAlpha;

  /// Multiplier applied to the painter's stroke width for this segment.
  final double strokeWidthScale;

  static final Expando<Path> _pathCache = Expando<Path>('shiori_glyph_path');

  /// Returns the cached [Path] for this segment in the `24x24` viewBox.
  Path get path => _pathCache[this] ??= buildPath();

  /// Constructs a fresh [Path] representing this segment in `24x24` space.
  Path buildPath();
}

/// A straight line segment between `(x1, y1)` and `(x2, y2)`.
final class ShioriGlyphLine extends ShioriGlyphSegment {
  /// Creates a line segment.
  const ShioriGlyphLine(
    this.x1,
    this.y1,
    this.x2,
    this.y2, {
    super.role,
    super.filled,
    super.fillAlpha,
    super.strokeWidthScale,
  });

  /// Start horizontal coordinate.
  final double x1;

  /// Start vertical coordinate.
  final double y1;

  /// End horizontal coordinate.
  final double x2;

  /// End vertical coordinate.
  final double y2;

  @override
  Path buildPath() => Path()
    ..moveTo(x1, y1)
    ..lineTo(x2, y2);
}

/// A circular segment centered at `(cx, cy)` with radius [r].
final class ShioriGlyphCircle extends ShioriGlyphSegment {
  /// Creates a circle segment.
  const ShioriGlyphCircle(
    this.cx,
    this.cy,
    this.r, {
    super.role,
    super.filled,
    super.fillAlpha,
    super.strokeWidthScale,
  });

  /// Center horizontal coordinate.
  final double cx;

  /// Center vertical coordinate.
  final double cy;

  /// Circle radius.
  final double r;

  @override
  Path buildPath() => Path()
    ..addOval(Rect.fromCircle(center: Offset(cx, cy), radius: r));
}

/// An optionally rotated ellipse centered at `(cx, cy)`.
final class ShioriGlyphOval extends ShioriGlyphSegment {
  /// Creates an oval segment rotated by [rotation] radians.
  const ShioriGlyphOval(
    this.cx,
    this.cy,
    this.rx,
    this.ry, {
    this.rotation = 0.0,
    super.role,
    super.filled,
    super.fillAlpha,
    super.strokeWidthScale,
  });

  /// Center horizontal coordinate.
  final double cx;

  /// Center vertical coordinate.
  final double cy;

  /// Horizontal semi-axis length before rotation.
  final double rx;

  /// Vertical semi-axis length before rotation.
  final double ry;

  /// Clockwise rotation angle in radians around `(cx, cy)`.
  final double rotation;

  @override
  Path buildPath() {
    if (rotation == 0.0) {
      return Path()
        ..addOval(
          Rect.fromCenter(
            center: Offset(cx, cy),
            width: rx * 2.0,
            height: ry * 2.0,
          ),
        );
    }
    final local = Path()
      ..addOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: rx * 2.0,
          height: ry * 2.0,
        ),
      );
    final cosA = math.cos(rotation);
    final sinA = math.sin(rotation);
    final matrix = Float64List.fromList(<double>[
      cosA, sinA, 0.0, 0.0,
      -sinA, cosA, 0.0, 0.0,
      0.0, 0.0, 1.0, 0.0,
      cx, cy, 0.0, 1.0,
    ]);
    return local.transform(matrix);
  }
}

/// A cubic Bézier curve from `(x0, y0)` to `(x3, y3)`.
final class ShioriGlyphCubic extends ShioriGlyphSegment {
  /// Creates a cubic Bézier curve segment.
  const ShioriGlyphCubic(
    this.x0,
    this.y0,
    this.x1,
    this.y1,
    this.x2,
    this.y2,
    this.x3,
    this.y3, {
    super.role,
    super.filled,
    super.fillAlpha,
    super.strokeWidthScale,
  });

  /// Start horizontal coordinate.
  final double x0;

  /// Start vertical coordinate.
  final double y0;

  /// First control point horizontal coordinate.
  final double x1;

  /// First control point vertical coordinate.
  final double y1;

  /// Second control point horizontal coordinate.
  final double x2;

  /// Second control point vertical coordinate.
  final double y2;

  /// End horizontal coordinate.
  final double x3;

  /// End vertical coordinate.
  final double y3;

  @override
  Path buildPath() => Path()
    ..moveTo(x0, y0)
    ..cubicTo(x1, y1, x2, y2, x3, y3);
}

/// A quadratic Bézier curve from `(x0, y0)` to `(x2, y2)`.
final class ShioriGlyphQuad extends ShioriGlyphSegment {
  /// Creates a quadratic Bézier curve segment.
  const ShioriGlyphQuad(
    this.x0,
    this.y0,
    this.x1,
    this.y1,
    this.x2,
    this.y2, {
    super.role,
    super.filled,
    super.fillAlpha,
    super.strokeWidthScale,
  });

  /// Start horizontal coordinate.
  final double x0;

  /// Start vertical coordinate.
  final double y0;

  /// Control point horizontal coordinate.
  final double x1;

  /// Control point vertical coordinate.
  final double y1;

  /// End horizontal coordinate.
  final double x2;

  /// End vertical coordinate.
  final double y2;

  @override
  Path buildPath() => Path()
    ..moveTo(x0, y0)
    ..quadraticBezierTo(x1, y1, x2, y2);
}

/// A compound curve built from [ShioriGlyphCmd] instructions.
final class ShioriGlyphCurvePath extends ShioriGlyphSegment {
  /// Creates a compound vector path segment.
  const ShioriGlyphCurvePath(
    this.commands, {
    super.role,
    super.filled,
    super.fillAlpha,
    super.strokeWidthScale,
  });

  /// Ordered drawing commands executed sequentially.
  final List<ShioriGlyphCmd> commands;

  @override
  Path buildPath() {
    final result = Path();
    for (final cmd in commands) {
      cmd.applyTo(result);
    }
    return result;
  }
}

/// A tapered Art Nouveau cubic-Bézier leaf blade with an optional center vein.
final class ShioriGlyphLeaf extends ShioriGlyphSegment {
  /// Creates a leaf spanning from `(baseX, baseY)` to `(tipX, tipY)`.
  const ShioriGlyphLeaf(
    this.baseX,
    this.baseY,
    this.tipX,
    this.tipY,
    this.width, {
    this.curvature = 0.0,
    this.includeVein = false,
    super.role = ShioriGlyphLayerRole.petal,
    super.filled = true,
    super.fillAlpha = 0.24,
    super.strokeWidthScale,
  });

  /// Base stem attachment horizontal coordinate.
  final double baseX;

  /// Base stem attachment vertical coordinate.
  final double baseY;

  /// Pointed apex horizontal coordinate.
  final double tipX;

  /// Pointed apex vertical coordinate.
  final double tipY;

  /// Maximum width of the leaf blade across its belly.
  final double width;

  /// Lateral spine bend expressed as a fraction of the leaf's length.
  final double curvature;

  /// Whether to append a delicate central vein inside the leaf contour.
  final bool includeVein;

  @override
  Path buildPath() {
    final dx = tipX - baseX;
    final dy = tipY - baseY;
    final length = math.sqrt(dx * dx + dy * dy);
    if (length == 0.0) {
      return Path();
    }
    final ux = dx / length;
    final uy = dy / length;
    final nx = -uy;
    final ny = ux;
    final halfW = width * 0.5;
    final bend = curvature * length;

    final c1x = baseX + ux * length * 0.26 + nx * (halfW * 1.12 + bend * 0.65);
    final c1y = baseY + uy * length * 0.26 + ny * (halfW * 1.12 + bend * 0.65);
    final c2x = baseX + ux * length * 0.68 + nx * (halfW * 0.58 + bend * 0.85);
    final c2y = baseY + uy * length * 0.68 + ny * (halfW * 0.58 + bend * 0.85);

    final c3x = baseX + ux * length * 0.68 + nx * (-halfW * 0.58 + bend * 0.85);
    final c3y = baseY + uy * length * 0.68 + ny * (-halfW * 0.58 + bend * 0.85);
    final c4x = baseX + ux * length * 0.26 + nx * (-halfW * 1.12 + bend * 0.65);
    final c4y = baseY + uy * length * 0.26 + ny * (-halfW * 1.12 + bend * 0.65);

    final leafPath = Path()
      ..moveTo(baseX, baseY)
      ..cubicTo(c1x, c1y, c2x, c2y, tipX, tipY)
      ..cubicTo(c3x, c3y, c4x, c4y, baseX, baseY)
      ..close();

    if (includeVein) {
      final veinTipX = baseX + ux * length * 0.78 + nx * (bend * 0.52);
      final veinTipY = baseY + uy * length * 0.78 + ny * (bend * 0.52);
      final veinCtrlX = baseX + ux * length * 0.42 + nx * (bend * 0.75);
      final veinCtrlY = baseY + uy * length * 0.42 + ny * (bend * 0.75);
      leafPath
        ..moveTo(baseX, baseY)
        ..quadraticBezierTo(veinCtrlX, veinCtrlY, veinTipX, veinTipY);
    }

    return leafPath;
  }
}

/// A pointed teardrop or lily petal radiating from `(cx, cy)` along [angle].
final class ShioriGlyphPetal extends ShioriGlyphSegment {
  /// Creates a petal anchored at `(cx, cy)` oriented at [angle] radians.
  const ShioriGlyphPetal(
    this.cx,
    this.cy,
    this.length,
    this.width,
    this.angle, {
    this.pointedness = 0.68,
    this.asymmetry = 0.0,
    super.role = ShioriGlyphLayerRole.petal,
    super.filled = true,
    super.fillAlpha = 0.28,
    super.strokeWidthScale,
  });

  /// Base anchor horizontal coordinate.
  final double cx;

  /// Base anchor vertical coordinate.
  final double cy;

  /// Distance from base `(cx, cy)` to the petal apex.
  final double length;

  /// Maximum breadth across the widest arc of the petal.
  final double width;

  /// Radial direction in radians (`0` points right, `-pi/2` points up).
  final double angle;

  /// Taper control from `0.0` (rounded) to `1.0` (slender lily tip).
  final double pointedness;

  /// Gentle lateral sweep applied to the petal body for organic motion.
  final double asymmetry;

  @override
  Path buildPath() {
    final ux = math.cos(angle);
    final uy = math.sin(angle);
    final nx = -uy;
    final ny = ux;
    final halfW = width * 0.5;
    final tipX = cx + ux * length + nx * (asymmetry * length * 0.3);
    final tipY = cy + uy * length + ny * (asymmetry * length * 0.3);
    final shoulder = 0.34 + (1.0 - pointedness) * 0.14;
    final neck = 0.72 + (1.0 - pointedness) * 0.08;
    final neckFactor = 0.52 - pointedness * 0.24;
    final skew = asymmetry * length;

    final l1x = cx + ux * length * shoulder + nx * (halfW * 1.18 + skew * 0.5);
    final l1y = cy + uy * length * shoulder + ny * (halfW * 1.18 + skew * 0.5);
    final l2x = cx + ux * length * neck + nx * (halfW * neckFactor + skew * 0.7);
    final l2y = cy + uy * length * neck + ny * (halfW * neckFactor + skew * 0.7);

    final r2x = cx + ux * length * neck + nx * (-halfW * neckFactor + skew * 0.7);
    final r2y = cy + uy * length * neck + ny * (-halfW * neckFactor + skew * 0.7);
    final r1x = cx + ux * length * shoulder + nx * (-halfW * 1.18 + skew * 0.5);
    final r1y = cy + uy * length * shoulder + ny * (-halfW * 1.18 + skew * 0.5);

    return Path()
      ..moveTo(cx, cy)
      ..cubicTo(l1x, l1y, l2x, l2y, tipX, tipY)
      ..cubicTo(r2x, r2y, r1x, r1y, cx, cy)
      ..close();
  }
}

/// A polyline constructed from flat coordinate pairs `[x0, y0, x1, y1, ...]`.
final class ShioriGlyphPolyline extends ShioriGlyphSegment {
  /// Creates a polyline from flat alternating `(x, y)` coordinates.
  const ShioriGlyphPolyline(
    this.coords, {
    this.closed = false,
    super.role,
    super.filled,
    super.fillAlpha,
    super.strokeWidthScale,
  });

  /// Flat coordinate buffer containing `[x0, y0, x1, y1, ...]`.
  final List<double> coords;

  /// Whether to close the final segment back to `(coords[0], coords[1])`.
  final bool closed;

  @override
  Path buildPath() {
    final result = Path();
    if (coords.length < 4) {
      return result;
    }
    result.moveTo(coords[0], coords[1]);
    for (var i = 2; i + 1 < coords.length; i += 2) {
      result.lineTo(coords[i], coords[i + 1]);
    }
    if (closed) {
      result.close();
    }
    return result;
  }
}

/// An elliptical arc bounded by `(left, top, right, bottom)`.
final class ShioriGlyphArc extends ShioriGlyphSegment {
  /// Creates an arc sweeping [sweepAngle] radians from [startAngle].
  const ShioriGlyphArc(
    this.left,
    this.top,
    this.right,
    this.bottom,
    this.startAngle,
    this.sweepAngle, {
    this.closed = false,
    super.role,
    super.filled,
    super.fillAlpha,
    super.strokeWidthScale,
  });

  /// Left edge of the bounding oval.
  final double left;

  /// Top edge of the bounding oval.
  final double top;

  /// Right edge of the bounding oval.
  final double right;

  /// Bottom edge of the bounding oval.
  final double bottom;

  /// Starting angle in radians (`0` is 3 o'clock).
  final double startAngle;

  /// Angular sweep in radians (positive is clockwise in screen space).
  final double sweepAngle;

  /// Whether to connect the arc's end back to its start.
  final bool closed;

  @override
  Path buildPath() {
    final rect = Rect.fromLTRB(left, top, right, bottom);
    final result = Path()..arcTo(rect, startAngle, sweepAngle, true);
    if (closed) {
      result.close();
    }
    return result;
  }
}

/// A sinusoidal botanical wave line spanning `[x1, x2]` centered at [y].
final class ShioriGlyphWave extends ShioriGlyphSegment {
  /// Creates a sinusoidal wave line.
  const ShioriGlyphWave(
    this.x1,
    this.x2,
    this.y,
    this.amplitude,
    this.cycles, {
    this.phase = 0.0,
    super.role,
    super.filled,
    super.fillAlpha,
    super.strokeWidthScale,
  });

  /// Starting horizontal coordinate.
  final double x1;

  /// Ending horizontal coordinate.
  final double x2;

  /// Vertical centerline coordinate.
  final double y;

  /// Peak vertical deviation from [y].
  final double amplitude;

  /// Number of full sine cycles across `[x1, x2]`.
  final double cycles;

  /// Starting phase offset in radians.
  final double phase;

  @override
  Path buildPath() {
    final result = Path();
    final steps = math.max(12, (cycles.abs() * 18.0).ceil());
    for (var i = 0; i <= steps; i++) {
      final t = i / steps;
      final px = x1 + (x2 - x1) * t;
      final py = y + math.sin(phase + t * cycles * math.pi * 2.0) * amplitude;
      if (i == 0) {
        result.moveTo(px, py);
      } else {
        result.lineTo(px, py);
      }
    }
    return result;
  }
}

/// An immutable Art Nouveau botanical glyph defined on a `24x24` viewBox.
@immutable
class ShioriGlyph {
  /// Creates a glyph definition from constant [segments].
  const ShioriGlyph({
    required this.name,
    required this.segments,
    this.matchTextDirection = false,
    this.category = 'botanical',
  });

  /// Canonical design-system coordinate span for every glyph.
  static const double viewBoxSize = 24.0;

  /// Default stroke weight in viewBox coordinates.
  static const double defaultStrokeWidth = 1.65;

  /// Unique lowerCamelCase identifier matching the catalog entry.
  final String name;

  /// Ordered geometric segments drawn back-to-front.
  final List<ShioriGlyphSegment> segments;

  /// Whether the glyph mirrors horizontally under [TextDirection.rtl].
  final bool matchTextDirection;

  /// Grouping label such as `'botanical'`, `'navigation'`, or `'atelier'`.
  final String category;

  /// Combines every segment's path into a single unified [Path].
  Path buildCombinedPath() {
    final combined = Path();
    for (final segment in segments) {
      combined.addPath(segment.path, Offset.zero);
    }
    return combined;
  }

  @override
  String toString() => 'ShioriGlyph($name)';
}
