import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Builds a smooth cubic-Bezier sinusoidal vine wave path.
///
/// Defaults match the classic Art Nouveau divider rhythm: `120px` wavelength
/// and `8px` amplitude. Uses quarter-wave Hermite-to-Bezier spans with exact
/// analytic derivatives so arbitrary [phase] offsets and trailing widths stay
/// silk-smooth without polygonal kinks.
Path buildSinusoidalVinePath({
  required double width,
  required double centerY,
  double amplitude = 8.0,
  double wavelength = 120.0,
  double phase = 0.0,
  double startX = 0.0,
}) {
  final path = Path();
  if (width <= 0.0) {
    return path;
  }

  final safeWavelength = wavelength > 1e-3 ? wavelength : 120.0;
  final omega = (2.0 * math.pi) / safeWavelength;

  double sampleY(double x) {
    return centerY + amplitude * math.sin((x - startX) * omega + phase);
  }

  double sampleSlope(double x) {
    return amplitude * omega * math.cos((x - startX) * omega + phase);
  }

  final endX = startX + width;
  final step = math.min(safeWavelength / 4.0, width);

  var x0 = startX;
  path.moveTo(x0, sampleY(x0));

  while (x0 < endX - 1e-6) {
    final x1 = math.min(x0 + step, endX);
    final dx = x1 - x0;
    final y0 = sampleY(x0);
    final y1 = sampleY(x1);
    final d0 = sampleSlope(x0);
    final d1 = sampleSlope(x1);

    final handle = dx / 3.0;
    path.cubicTo(
      x0 + handle,
      y0 + d0 * handle,
      x1 - handle,
      y1 - d1 * handle,
      x1,
      y1,
    );
    x0 = x1;
  }

  return path;
}

/// Builds a tapering asymmetric Art Nouveau leaf blade with an S-curve contour.
///
/// The leaf spans from [base] to [tip]. [widthFactor] scales maximum blade
/// fullness relative to leaf length, and [curveOffset] bends the central axis
/// laterally so leaves feel wind-swept and organic rather than rigid.
Path buildNouveauLeafPath({
  required Offset base,
  required Offset tip,
  double widthFactor = 0.42,
  double curveOffset = 0.12,
}) {
  final path = Path();
  final delta = tip - base;
  final length = delta.distance;
  if (length <= 1e-4) {
    return path;
  }

  final tangent = delta / length;
  final normal = Offset(-tangent.dy, tangent.dx);
  final halfWidth = length * widthFactor * 0.5;
  final bend = length * curveOffset;

  // Two opposing asymmetric cubic edges forming a whiplash blade silhouette.
  final c1Upper = base + tangent * (length * 0.24) + normal * (halfWidth * 1.18 + bend * 0.45);
  final c2Upper = base + tangent * (length * 0.70) + normal * (halfWidth * 0.62 - bend * 0.55);

  final c1Lower = base + tangent * (length * 0.72) + normal * (-halfWidth * 0.52 - bend * 0.55);
  final c2Lower = base + tangent * (length * 0.28) + normal * (-halfWidth * 1.04 + bend * 0.40);

  path
    ..moveTo(base.dx, base.dy)
    ..cubicTo(
      c1Upper.dx,
      c1Upper.dy,
      c2Upper.dx,
      c2Upper.dy,
      tip.dx,
      tip.dy,
    )
    ..cubicTo(
      c1Lower.dx,
      c1Lower.dy,
      c2Lower.dx,
      c2Lower.dy,
      base.dx,
      base.dy,
    )
    ..close();

  return path;
}

/// Builds a classic 5- or 6-petal lily/wisteria rosette blossom path.
///
/// Every petal flares gracefully from [innerRadiusRatio] of [outerRadius] to a
/// softly rounded apex without sharp polygon corners.
Path buildBlossomPath({
  required Offset center,
  required double outerRadius,
  int petals = 5,
  double innerRadiusRatio = 0.28,
  double petalWidthRatio = 0.56,
  double rotation = 0.0,
}) {
  final path = Path();
  if (outerRadius <= 0.0 || petals < 3) {
    return path;
  }

  final innerRadius = outerRadius * innerRadiusRatio.clamp(0.05, 0.75);
  final sectorAngle = (2.0 * math.pi) / petals;
  final halfSpread = sectorAngle * 0.5 * petalWidthRatio.clamp(0.2, 1.1);

  Offset polar(double radius, double angle) {
    return Offset(
      center.dx + radius * math.cos(angle),
      center.dy + radius * math.sin(angle),
    );
  }

  final startAngle = rotation - sectorAngle * 0.5;
  final start = polar(innerRadius, startAngle);
  path.moveTo(start.dx, start.dy);

  for (var i = 0; i < petals; i++) {
    final midAngle = rotation + i * sectorAngle;
    final nextValleyAngle = midAngle + sectorAngle * 0.5;

    final leftFlankAngle = midAngle - halfSpread;
    final rightFlankAngle = midAngle + halfSpread;

    final tip = polar(outerRadius, midAngle);
    final leftShoulder = polar(outerRadius * 0.76, leftFlankAngle);
    final leftApexCtrl = polar(outerRadius * 1.06, midAngle - halfSpread * 0.34);
    final rightApexCtrl = polar(outerRadius * 1.06, midAngle + halfSpread * 0.34);
    final rightShoulder = polar(outerRadius * 0.76, rightFlankAngle);
    final nextValley = polar(innerRadius, nextValleyAngle);

    path
      ..cubicTo(
        leftShoulder.dx,
        leftShoulder.dy,
        leftApexCtrl.dx,
        leftApexCtrl.dy,
        tip.dx,
        tip.dy,
      )
      ..cubicTo(
        rightApexCtrl.dx,
        rightApexCtrl.dy,
        rightShoulder.dx,
        rightShoulder.dy,
        nextValley.dx,
        nextValley.dy,
      );
  }

  path.close();
  return path;
}

/// Builds the primary golden sweeping Art Nouveau corner whiplash curve.
///
/// Anchored near `(margin, margin)` inside a `size x size` square corner box,
/// it arcs briskly from the top rail into the left rail and terminates in a
/// gentle inward botanical curl. Mirror or rotate via canvas transforms for the
/// remaining three corners.
Path buildCornerVinePath({
  required double size,
  double margin = 4.0,
}) {
  final path = Path();
  final span = size - margin * 2.0;
  if (span <= 2.0) {
    return path;
  }

  Offset pt(double u, double v) {
    return Offset(margin + u * span, margin + v * span);
  }

  final p0 = pt(0.96, 0.04);
  final c1 = pt(0.54, -0.02);
  final c2 = pt(0.24, 0.08);
  final p1 = pt(0.12, 0.24);
  final c3 = pt(0.02, 0.38);
  final c4 = pt(0.00, 0.68);
  final p2 = pt(0.04, 0.96);

  // Delicate inward whiplash curl springing from the shoulder elbow.
  final s0 = pt(0.38, 0.09);
  final sc1 = pt(0.26, 0.22);
  final sc2 = pt(0.28, 0.42);
  final s1 = pt(0.16, 0.44);
  final sc3 = pt(0.09, 0.45);
  final sc4 = pt(0.08, 0.34);
  final s2 = pt(0.15, 0.32);

  path
    ..moveTo(p0.dx, p0.dy)
    ..cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, p1.dx, p1.dy)
    ..cubicTo(c3.dx, c3.dy, c4.dx, c4.dy, p2.dx, p2.dy)
    ..moveTo(s0.dx, s0.dy)
    ..cubicTo(sc1.dx, sc1.dy, sc2.dx, sc2.dy, s1.dx, s1.dy)
    ..cubicTo(sc3.dx, sc3.dy, sc4.dx, sc4.dy, s2.dx, s2.dy);

  return path;
}

/// Builds a secondary inner sage tendril harmonizing with [buildCornerVinePath].
Path buildSecondaryCornerStemPath({
  required double size,
  double margin = 4.0,
}) {
  final path = Path();
  final span = size - margin * 2.0;
  if (span <= 2.0) {
    return path;
  }

  Offset pt(double u, double v) {
    return Offset(margin + u * span, margin + v * span);
  }

  final p0 = pt(0.76, 0.14);
  final c1 = pt(0.46, 0.10);
  final c2 = pt(0.24, 0.20);
  final p1 = pt(0.18, 0.38);
  final c3 = pt(0.13, 0.54);
  final c4 = pt(0.12, 0.68);
  final p2 = pt(0.15, 0.78);

  // Inner returning bud loop.
  final t0 = pt(0.30, 0.20);
  final tc1 = pt(0.38, 0.32);
  final tc2 = pt(0.34, 0.46);
  final t1 = pt(0.26, 0.48);

  path
    ..moveTo(p0.dx, p0.dy)
    ..cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, p1.dx, p1.dy)
    ..cubicTo(c3.dx, c3.dy, c4.dx, c4.dy, p2.dx, p2.dy)
    ..moveTo(t0.dx, t0.dy)
    ..cubicTo(tc1.dx, tc1.dy, tc2.dx, tc2.dy, t1.dx, t1.dy);

  return path;
}

/// Builds a cathedral / Alphonse Mucha rounded arch outline inside [size].
///
/// The vault crown meets its springing shoulders smoothly with continuous
/// cubic-Bezier curves, optionally inset inward by [shoulderInset], while the
/// base corners round softly by [bottomRadius] so there are zero sharp 90°
/// angles anywhere on the silhouette.
Path buildArchClipPath(
  Size size, {
  double archHeightRatio = 0.38,
  double bottomRadius = 16.0,
  double shoulderInset = 0.0,
}) {
  final path = Path();
  if (size.isEmpty) {
    return path;
  }

  final w = size.width;
  final h = size.height;
  final midX = w * 0.5;
  final clampedRatio = archHeightRatio.clamp(0.12, 0.72);
  final archHeight = math.min(h * clampedRatio, h * 0.75);
  final inset = shoulderInset.clamp(0.0, math.min(w * 0.22, archHeight * 0.6)).toDouble();
  final rBottom = bottomRadius.clamp(0.0, math.min(w * 0.5, (h - archHeight) * 0.85)).toDouble();

  // Classic cubic-Bezier circular-dome tension constant.
  const k = 0.5522847498;
  final spanHalf = midX - inset;

  // Slightly graceful shoulders curving upward into the cathedral arch vault.
  final shoulderY = archHeight;

  path.moveTo(0.0, h - rBottom);

  // Left vertical rail (softly eases inward if shoulderInset > 0).
  if (inset > 0.01) {
    final easeTop = math.max(shoulderY, h - rBottom - (h - shoulderY - rBottom) * 0.65);
    path
      ..lineTo(0.0, easeTop)
      ..cubicTo(
        0.0,
        shoulderY + (easeTop - shoulderY) * 0.32,
        inset * 0.30,
        shoulderY + (easeTop - shoulderY) * 0.12,
        inset,
        shoulderY,
      );
  } else {
    path.lineTo(0.0, shoulderY);
  }

  // Left vault sweep from springing shoulder to apex.
  path.cubicTo(
    inset,
    shoulderY * (1.0 - k),
    midX - spanHalf * k,
    0.0,
    midX,
    0.0,
  );

  // Right vault sweep from apex to springing shoulder.
  path.cubicTo(
    midX + spanHalf * k,
    0.0,
    w - inset,
    shoulderY * (1.0 - k),
    w - inset,
    shoulderY,
  );

  // Right vertical rail (softly flares back outward if shoulderInset > 0).
  if (inset > 0.01) {
    final easeTop = math.max(shoulderY, h - rBottom - (h - shoulderY - rBottom) * 0.65);
    path
      ..cubicTo(
        w - inset * 0.30,
        shoulderY + (easeTop - shoulderY) * 0.12,
        w,
        shoulderY + (easeTop - shoulderY) * 0.32,
        w,
        easeTop,
      )
      ..lineTo(w, h - rBottom);
  } else {
    path.lineTo(w, h - rBottom);
  }

  // Softly rounded bottom-right corner.
  if (rBottom > 0.01) {
    path.cubicTo(
      w,
      h - rBottom * (1.0 - k),
      w - rBottom * (1.0 - k),
      h,
      w - rBottom,
      h,
    );
  } else {
    path.lineTo(w, h);
  }

  // Bottom horizontal rail.
  path.lineTo(rBottom, h);

  // Softly rounded bottom-left corner.
  if (rBottom > 0.01) {
    path.cubicTo(
      rBottom * (1.0 - k),
      h,
      0.0,
      h - rBottom * (1.0 - k),
      0.0,
      h - rBottom,
    );
  }

  path.close();
  return path;
}

/// Builds a silky-smooth Catmull-Rom botanical spline through [points].
///
/// [tension] controls handle elasticity (`0.5` yields a classic uniform
/// Catmull-Rom curve; `0.0` collapses tangents to straight segments).
Path buildCatmullRomPath(
  List<Offset> points, {
  double tension = 0.5,
}) {
  final path = Path();
  if (points.isEmpty) {
    return path;
  }

  path.moveTo(points.first.dx, points.first.dy);
  if (points.length == 1) {
    return path;
  }
  if (points.length == 2 || tension <= 1e-4) {
    for (var i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }
    return path;
  }

  final count = points.length;
  final factor = tension / 3.0;

  for (var i = 0; i < count - 1; i++) {
    final p0 = i > 0 ? points[i - 1] : points[i];
    final p1 = points[i];
    final p2 = points[i + 1];
    final p3 = i + 2 < count ? points[i + 2] : points[i + 1];

    final cp1 = Offset(
      p1.dx + (p2.dx - p0.dx) * factor,
      p1.dy + (p2.dy - p0.dy) * factor,
    );
    final cp2 = Offset(
      p2.dx - (p3.dx - p1.dx) * factor,
      p2.dy - (p3.dy - p1.dy) * factor,
    );

    path.cubicTo(cp1.dx, cp1.dy, cp2.dx, cp2.dy, p2.dx, p2.dy);
  }

  return path;
}
