import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/widgets.dart';

import 'wave_path.dart';

/// A grand `48px`-radius Art Nouveau poster frame border inspired by Alphonse
/// Mucha lithographs.
///
/// Features an outer silhouette with subtle top and bottom scalloped crest
/// indentations, an inner inset arch hairline, and four ornate circular corner
/// medallions rendered as concentric gilded rings with central pearls.
class ShioriMuchaPosterBorder extends OutlinedBorder {
  /// Creates an ornate Mucha poster frame border.
  const ShioriMuchaPosterBorder({
    super.side = const BorderSide(color: Color(0xFFC9A227), width: 1.75),
    this.borderRadius = 48.0,
    this.ruleInset = 10.0,
    this.archHeightRatio = 0.26,
    this.innerSide,
    this.medallionRadius = 10.0,
    this.crestDepth = 6.0,
    this.crestWidthRatio = 0.34,
  });

  /// Outer corner rounding radius in logical pixels (defaults to `48.0`).
  final double borderRadius;

  /// Inset distance from the outer frame to the inner hairline arch.
  final double ruleInset;

  /// Fraction of the inner height occupied by the decorative arch vault.
  final double archHeightRatio;

  /// Optional stroke styling for the inner arch hairline.
  final BorderSide? innerSide;

  /// Radius of the four ornate corner circular medallions.
  final double medallionRadius;

  /// Subtle inward depth of the top and bottom scalloped crest indentations.
  final double crestDepth;

  /// Fraction of horizontal width spanned by each crest indentation curve.
  final double crestWidthRatio;

  BorderSide get _resolvedInnerSide {
    return innerSide ??
        side.copyWith(
          width: math.max(0.6, side.width * 0.52),
          color: side.color.withValues(alpha: side.color.a * 0.62),
        );
  }

  @override
  EdgeInsetsGeometry get dimensions {
    return EdgeInsets.all(side.width + ruleInset + _resolvedInnerSide.width);
  }

  @override
  ShioriMuchaPosterBorder scale(double t) {
    return ShioriMuchaPosterBorder(
      side: side.scale(t),
      borderRadius: borderRadius * t,
      ruleInset: ruleInset * t,
      archHeightRatio: archHeightRatio,
      innerSide: innerSide?.scale(t),
      medallionRadius: medallionRadius * t,
      crestDepth: crestDepth * t,
      crestWidthRatio: crestWidthRatio,
    );
  }

  @override
  ShioriMuchaPosterBorder copyWith({
    BorderSide? side,
    double? borderRadius,
    double? ruleInset,
    double? archHeightRatio,
    BorderSide? innerSide,
    double? medallionRadius,
    double? crestDepth,
    double? crestWidthRatio,
  }) {
    return ShioriMuchaPosterBorder(
      side: side ?? this.side,
      borderRadius: borderRadius ?? this.borderRadius,
      ruleInset: ruleInset ?? this.ruleInset,
      archHeightRatio: archHeightRatio ?? this.archHeightRatio,
      innerSide: innerSide ?? this.innerSide,
      medallionRadius: medallionRadius ?? this.medallionRadius,
      crestDepth: crestDepth ?? this.crestDepth,
      crestWidthRatio: crestWidthRatio ?? this.crestWidthRatio,
    );
  }

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) {
    if (a is ShioriMuchaPosterBorder) {
      return ShioriMuchaPosterBorder(
        side: BorderSide.lerp(a.side, side, t),
        borderRadius: lerpDouble(a.borderRadius, borderRadius, t) ?? borderRadius,
        ruleInset: lerpDouble(a.ruleInset, ruleInset, t) ?? ruleInset,
        archHeightRatio: lerpDouble(a.archHeightRatio, archHeightRatio, t) ?? archHeightRatio,
        innerSide: _lerpNullableSide(a.innerSide, innerSide, t),
        medallionRadius: lerpDouble(a.medallionRadius, medallionRadius, t) ?? medallionRadius,
        crestDepth: lerpDouble(a.crestDepth, crestDepth, t) ?? crestDepth,
        crestWidthRatio: lerpDouble(a.crestWidthRatio, crestWidthRatio, t) ?? crestWidthRatio,
      );
    }
    return super.lerpFrom(a, t);
  }

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) {
    if (b is ShioriMuchaPosterBorder) {
      return ShioriMuchaPosterBorder(
        side: BorderSide.lerp(side, b.side, t),
        borderRadius: lerpDouble(borderRadius, b.borderRadius, t) ?? b.borderRadius,
        ruleInset: lerpDouble(ruleInset, b.ruleInset, t) ?? b.ruleInset,
        archHeightRatio: lerpDouble(archHeightRatio, b.archHeightRatio, t) ?? b.archHeightRatio,
        innerSide: _lerpNullableSide(innerSide, b.innerSide, t),
        medallionRadius: lerpDouble(medallionRadius, b.medallionRadius, t) ?? b.medallionRadius,
        crestDepth: lerpDouble(crestDepth, b.crestDepth, t) ?? b.crestDepth,
        crestWidthRatio: lerpDouble(crestWidthRatio, b.crestWidthRatio, t) ?? b.crestWidthRatio,
      );
    }
    return super.lerpTo(b, t);
  }

  static BorderSide? _lerpNullableSide(BorderSide? a, BorderSide? b, double t) {
    if (a == null && b == null) {
      return null;
    }
    return BorderSide.lerp(a ?? BorderSide.none, b ?? BorderSide.none, t);
  }

  Path _buildPosterPath(Rect rect, double inset) {
    final box = rect.deflate(inset);
    if (box.isEmpty) {
      return Path();
    }

    final w = box.width;
    final h = box.height;
    final maxR = math.min(w, h) * 0.5;
    final r = math.max(0.0, borderRadius - inset).clamp(0.0, maxR);
    final midX = w * 0.5;

    final usableSpan = math.max(0.0, w - r * 2.0);
    final crestHalf = math.min(usableSpan * 0.45, w * crestWidthRatio.clamp(0.0, 0.7) * 0.5);
    final depth = crestHalf > 8.0 ? crestDepth.clamp(0.0, math.min(h * 0.08, 12.0)).toDouble() : 0.0;

    const k = 0.5522847498;
    final path = Path()..moveTo(r, 0.0);

    // Top rail with subtle scalloped crest indentation dipping inward.
    if (depth > 0.1) {
      path
        ..lineTo(midX - crestHalf, 0.0)
        ..cubicTo(
          midX - crestHalf * 0.55,
          0.0,
          midX - crestHalf * 0.42,
          depth,
          midX,
          depth,
        )
        ..cubicTo(
          midX + crestHalf * 0.42,
          depth,
          midX + crestHalf * 0.55,
          0.0,
          midX + crestHalf,
          0.0,
        );
    }
    path.lineTo(w - r, 0.0);

    // Top-right rounded corner.
    if (r > 0.01) {
      path.cubicTo(w - r * (1.0 - k), 0.0, w, r * (1.0 - k), w, r);
    }

    // Right rail.
    path.lineTo(w, h - r);

    // Bottom-right rounded corner.
    if (r > 0.01) {
      path.cubicTo(w, h - r * (1.0 - k), w - r * (1.0 - k), h, w - r, h);
    }

    // Bottom rail with subtle scalloped crest indentation rising inward.
    if (depth > 0.1) {
      path
        ..lineTo(midX + crestHalf, h)
        ..cubicTo(
          midX + crestHalf * 0.55,
          h,
          midX + crestHalf * 0.42,
          h - depth,
          midX,
          h - depth,
        )
        ..cubicTo(
          midX - crestHalf * 0.42,
          h - depth,
          midX - crestHalf * 0.55,
          h,
          midX - crestHalf,
          h,
        );
    }
    path.lineTo(r, h);

    // Bottom-left rounded corner.
    if (r > 0.01) {
      path.cubicTo(r * (1.0 - k), h, 0.0, h - r * (1.0 - k), 0.0, h - r);
    }

    // Left rail.
    path.lineTo(0.0, r);

    // Top-left rounded corner.
    if (r > 0.01) {
      path.cubicTo(0.0, r * (1.0 - k), r * (1.0 - k), 0.0, r, 0.0);
    }

    path.close();
    return path.shift(box.topLeft);
  }

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    return _buildPosterPath(rect, 0.0);
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) {
    final inset = side.strokeInset + ruleInset + _resolvedInnerSide.width;
    return _buildPosterPath(rect, inset);
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (rect.isEmpty) {
      return;
    }

    final outerStrokeInset = side.width * 0.5;
    if (side.style == BorderStyle.solid && side.width > 0.0 && side.color.a > 0.0) {
      final outerPath = _buildPosterPath(rect, outerStrokeInset);
      if (!outerPath.getBounds().isEmpty) {
        final outerPaint = side.toPaint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round;
        canvas.drawPath(outerPath, outerPaint);
      }
    }

    final inner = _resolvedInnerSide;
    final innerInset = side.width + ruleInset + inner.width * 0.5;
    final innerRect = rect.deflate(innerInset);

    if (innerRect.width > 24.0 &&
        innerRect.height > 24.0 &&
        inner.style == BorderStyle.solid &&
        inner.width > 0.0 &&
        inner.color.a > 0.0) {
      // Shift top edge slightly downward when crest indentation is active.
      final safeDepth = crestDepth.clamp(0.0, math.min(rect.height * 0.08, 12.0));
      final archRect = Rect.fromLTRB(
        innerRect.left,
        innerRect.top + safeDepth * 0.65,
        innerRect.right,
        innerRect.bottom - safeDepth * 0.65,
      );
      if (archRect.width > 20.0 && archRect.height > 28.0) {
        final innerArch = buildArchClipPath(
          archRect.size,
          archHeightRatio: archHeightRatio,
          bottomRadius: math.max(8.0, (borderRadius - innerInset) * 0.68),
        ).shift(archRect.topLeft);

        final innerPaint = inner.toPaint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round;
        canvas.drawPath(innerArch, innerPaint);
      }
    }

    if (side.style != BorderStyle.solid || side.color.a <= 0.0) {
      return;
    }

    final minDim = math.min(rect.width, rect.height);
    if (minDim < 56.0) {
      return;
    }

    // Ornate circular corner medallions (concentric gold ring + halo + dot).
    final clampedCornerR = borderRadius.clamp(0.0, minDim * 0.5);
    final medR = medallionRadius.clamp(3.0, math.min(14.0, minDim * 0.09)).toDouble();
    final diagOffset = outerStrokeInset + clampedCornerR * 0.293 + medR * 1.15;

    final ringPaint = Paint()
      ..color = side.color.withValues(alpha: side.color.a * 0.92)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(0.85, side.width * 0.65);
    final innerRingPaint = Paint()
      ..color = side.color.withValues(alpha: side.color.a * 0.48)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(0.55, side.width * 0.36);
    final dotPaint = Paint()
      ..color = side.color
      ..style = PaintingStyle.fill;

    final corners = <Offset>[
      Offset(rect.left + diagOffset, rect.top + diagOffset),
      Offset(rect.right - diagOffset, rect.top + diagOffset),
      Offset(rect.left + diagOffset, rect.bottom - diagOffset),
      Offset(rect.right - diagOffset, rect.bottom - diagOffset),
    ];

    for (final center in corners) {
      canvas
        ..drawCircle(center, medR, ringPaint)
        ..drawCircle(center, medR * 0.62, innerRingPaint)
        ..drawCircle(center, medR * 0.26, dotPaint);
    }

    // Subtle crest pearls centered at top and bottom scalloped indentations.
    final safeDepth = crestDepth.clamp(0.0, math.min(rect.height * 0.08, 12.0));
    if (safeDepth > 1.0) {
      final pearlR = math.max(1.8, math.min(3.2, safeDepth * 0.42));
      canvas
        ..drawCircle(
          Offset(rect.center.dx, rect.top + outerStrokeInset + safeDepth * 0.4),
          pearlR,
          dotPaint,
        )
        ..drawCircle(
          Offset(rect.center.dx, rect.bottom - outerStrokeInset - safeDepth * 0.4),
          pearlR,
          dotPaint,
        );
    }
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is ShioriMuchaPosterBorder &&
        other.side == side &&
        other.borderRadius == borderRadius &&
        other.ruleInset == ruleInset &&
        other.archHeightRatio == archHeightRatio &&
        other.innerSide == innerSide &&
        other.medallionRadius == medallionRadius &&
        other.crestDepth == crestDepth &&
        other.crestWidthRatio == crestWidthRatio;
  }

  @override
  int get hashCode => Object.hash(
        side,
        borderRadius,
        ruleInset,
        archHeightRatio,
        innerSide,
        medallionRadius,
        crestDepth,
        crestWidthRatio,
      );
}
