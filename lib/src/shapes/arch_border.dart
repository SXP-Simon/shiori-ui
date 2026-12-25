import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/widgets.dart';

import 'wave_path.dart';

/// An Alphonse Mucha Gothic-botanical arched frame border with optional double
/// gilded hairline rules, sweeping shoulder spandrels, and delicate corner buds.
class ShioriArchBorder extends OutlinedBorder {
  /// Creates a Mucha-inspired arched outlined border.
  const ShioriArchBorder({
    super.side = const BorderSide(color: Color(0xFFC9A227), width: 1.5),
    this.archHeightRatio = 0.38,
    this.bottomRadius = 16.0,
    this.shoulderInset = 0.0,
    this.doubleRule = true,
    this.ruleInset = 5.0,
    this.innerSide,
    this.showSpandrels = true,
    this.showCornerBuds = true,
  });

  /// Fraction of the total height occupied by the arched crown vault.
  final double archHeightRatio;

  /// Corner radius applied to the softly rounded bottom corners.
  final double bottomRadius;

  /// Horizontal inward taper where vertical rails meet the arch springing.
  final double shoulderInset;

  /// Whether to render a concentric inner hairline arch rule.
  final bool doubleRule;

  /// Gap in logical pixels between the outer border stroke and the inner rule.
  final double ruleInset;

  /// Optional stroke styling for the inner hairline rule.
  final BorderSide? innerSide;

  /// Whether to draw delicate organic spandrel curves along the arch shoulders.
  final bool showSpandrels;

  /// Whether to paint small gilded floral buds at the springing points and
  /// lower base corners.
  final bool showCornerBuds;

  BorderSide get _resolvedInnerSide {
    return innerSide ??
        side.copyWith(
          width: math.max(0.5, side.width * 0.5),
          color: side.color.withValues(alpha: side.color.a * 0.55),
        );
  }

  @override
  EdgeInsetsGeometry get dimensions {
    final total = side.width + (doubleRule ? ruleInset + _resolvedInnerSide.width : 0.0);
    return EdgeInsets.all(total);
  }

  @override
  ShioriArchBorder scale(double t) {
    return ShioriArchBorder(
      side: side.scale(t),
      archHeightRatio: archHeightRatio,
      bottomRadius: bottomRadius * t,
      shoulderInset: shoulderInset * t,
      doubleRule: doubleRule,
      ruleInset: ruleInset * t,
      innerSide: innerSide?.scale(t),
      showSpandrels: showSpandrels,
      showCornerBuds: showCornerBuds,
    );
  }

  @override
  ShioriArchBorder copyWith({
    BorderSide? side,
    double? archHeightRatio,
    double? bottomRadius,
    double? shoulderInset,
    bool? doubleRule,
    double? ruleInset,
    BorderSide? innerSide,
    bool? showSpandrels,
    bool? showCornerBuds,
  }) {
    return ShioriArchBorder(
      side: side ?? this.side,
      archHeightRatio: archHeightRatio ?? this.archHeightRatio,
      bottomRadius: bottomRadius ?? this.bottomRadius,
      shoulderInset: shoulderInset ?? this.shoulderInset,
      doubleRule: doubleRule ?? this.doubleRule,
      ruleInset: ruleInset ?? this.ruleInset,
      innerSide: innerSide ?? this.innerSide,
      showSpandrels: showSpandrels ?? this.showSpandrels,
      showCornerBuds: showCornerBuds ?? this.showCornerBuds,
    );
  }

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) {
    if (a is ShioriArchBorder) {
      return ShioriArchBorder(
        side: BorderSide.lerp(a.side, side, t),
        archHeightRatio: lerpDouble(a.archHeightRatio, archHeightRatio, t) ?? archHeightRatio,
        bottomRadius: lerpDouble(a.bottomRadius, bottomRadius, t) ?? bottomRadius,
        shoulderInset: lerpDouble(a.shoulderInset, shoulderInset, t) ?? shoulderInset,
        doubleRule: t < 0.5 ? a.doubleRule : doubleRule,
        ruleInset: lerpDouble(a.ruleInset, ruleInset, t) ?? ruleInset,
        innerSide: _lerpNullableSide(a.innerSide, innerSide, t),
        showSpandrels: t < 0.5 ? a.showSpandrels : showSpandrels,
        showCornerBuds: t < 0.5 ? a.showCornerBuds : showCornerBuds,
      );
    }
    return super.lerpFrom(a, t);
  }

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) {
    if (b is ShioriArchBorder) {
      return ShioriArchBorder(
        side: BorderSide.lerp(side, b.side, t),
        archHeightRatio: lerpDouble(archHeightRatio, b.archHeightRatio, t) ?? b.archHeightRatio,
        bottomRadius: lerpDouble(bottomRadius, b.bottomRadius, t) ?? b.bottomRadius,
        shoulderInset: lerpDouble(shoulderInset, b.shoulderInset, t) ?? b.shoulderInset,
        doubleRule: t < 0.5 ? doubleRule : b.doubleRule,
        ruleInset: lerpDouble(ruleInset, b.ruleInset, t) ?? b.ruleInset,
        innerSide: _lerpNullableSide(innerSide, b.innerSide, t),
        showSpandrels: t < 0.5 ? showSpandrels : b.showSpandrels,
        showCornerBuds: t < 0.5 ? showCornerBuds : b.showCornerBuds,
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

  Path _buildInsetArch(Rect rect, double inset) {
    final deflated = rect.deflate(inset);
    if (deflated.isEmpty) {
      return Path();
    }
    final outerArchHeight = rect.height * archHeightRatio.clamp(0.12, 0.72);
    final innerArchHeight = math.max(deflated.height * 0.12, outerArchHeight - inset);
    final innerRatio = (innerArchHeight / deflated.height).clamp(0.12, 0.72);
    final innerBottomRadius = math.max(0.0, bottomRadius - inset);
    final innerShoulder = math.max(0.0, shoulderInset - inset * 0.25);
    return buildArchClipPath(
      deflated.size,
      archHeightRatio: innerRatio,
      bottomRadius: innerBottomRadius,
      shoulderInset: innerShoulder,
    ).shift(deflated.topLeft);
  }

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    if (rect.isEmpty) {
      return Path();
    }
    return buildArchClipPath(
      rect.size,
      archHeightRatio: archHeightRatio,
      bottomRadius: bottomRadius,
      shoulderInset: shoulderInset,
    ).shift(rect.topLeft);
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) {
    final inset = side.strokeInset + (doubleRule ? ruleInset + _resolvedInnerSide.width : 0.0);
    return _buildInsetArch(rect, inset);
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (rect.isEmpty) {
      return;
    }

    final outerStrokeInset = side.width * 0.5;
    if (side.style == BorderStyle.solid && side.width > 0.0 && side.color.a > 0.0) {
      final outerPath = _buildInsetArch(rect, outerStrokeInset);
      if (!outerPath.getBounds().isEmpty) {
        final outerPaint = side.toPaint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round;
        canvas.drawPath(outerPath, outerPaint);
      }
    }

    final inner = _resolvedInnerSide;
    final innerDeflate = side.width + ruleInset + inner.width * 0.5;
    if (doubleRule &&
        inner.style == BorderStyle.solid &&
        inner.width > 0.0 &&
        inner.color.a > 0.0) {
      final innerPath = _buildInsetArch(rect, innerDeflate);
      if (!innerPath.getBounds().isEmpty) {
        final innerPaint = inner.toPaint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round;
        canvas.drawPath(innerPath, innerPaint);
      }
    }

    if (side.style != BorderStyle.solid || side.color.a <= 0.0) {
      return;
    }

    final minDim = math.min(rect.width, rect.height);
    if (minDim < 40.0) {
      return;
    }

    final frameInset = doubleRule ? innerDeflate : outerStrokeInset + ruleInset * 0.5;
    final frameRect = rect.deflate(frameInset);
    if (frameRect.width < 20.0 || frameRect.height < 28.0) {
      return;
    }

    final archH = math.min(
      frameRect.height * archHeightRatio.clamp(0.12, 0.72),
      frameRect.height * 0.75,
    );
    final springY = frameRect.top + archH;
    final sInset = shoulderInset.clamp(0.0, math.min(frameRect.width * 0.22, archH * 0.6));

    if (showSpandrels) {
      final spandrelPaint = Paint()
        ..color = side.color.withValues(alpha: side.color.a * 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(0.75, side.width * 0.5)
        ..strokeCap = StrokeCap.round;

      final spanW = math.min(frameRect.width * 0.24, 34.0);
      final spanH = math.min(archH * 0.58, 38.0);
      final leftSpringX = frameRect.left + sInset;
      final rightSpringX = frameRect.right - sInset;

      // Delicate twin cathedral spandrel arcs echoing the arch shoulders.
      final leftSpandrel = Path()
        ..moveTo(leftSpringX + 2.0, springY + spanH * 0.35)
        ..cubicTo(
          leftSpringX + spanW * 0.28,
          springY - spanH * 0.08,
          leftSpringX + spanW * 0.52,
          springY - spanH * 0.52,
          leftSpringX + spanW,
          springY - spanH * 0.78,
        );
      final rightSpandrel = Path()
        ..moveTo(rightSpringX - 2.0, springY + spanH * 0.35)
        ..cubicTo(
          rightSpringX - spanW * 0.28,
          springY - spanH * 0.08,
          rightSpringX - spanW * 0.52,
          springY - spanH * 0.52,
          rightSpringX - spanW,
          springY - spanH * 0.78,
        );

      canvas
        ..drawPath(leftSpandrel, spandrelPaint)
        ..drawPath(rightSpandrel, spandrelPaint);
    }

    if (showCornerBuds) {
      final budRadius = math.max(1.8, math.min(3.4, minDim * 0.02));
      final budFill = Paint()
        ..color = side.color.withValues(alpha: side.color.a * 0.85)
        ..style = PaintingStyle.fill;
      final budRing = Paint()
        ..color = side.color.withValues(alpha: side.color.a * 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(0.65, side.width * 0.42);

      // Springing shoulder buds.
      final leftBud = Offset(frameRect.left + sInset + budRadius * 2.1, springY);
      final rightBud = Offset(frameRect.right - sInset - budRadius * 2.1, springY);
      // Lower corner buds tucked inside bottomRadius.
      final rBot = math.max(4.0, bottomRadius - frameInset);
      final diagOffset = rBot * 0.36 + budRadius * 1.9;
      final blBud = Offset(frameRect.left + diagOffset, frameRect.bottom - diagOffset);
      final brBud = Offset(frameRect.right - diagOffset, frameRect.bottom - diagOffset);

      for (final center in <Offset>[leftBud, rightBud, blBud, brBud]) {
        canvas
          ..drawCircle(center, budRadius, budFill)
          ..drawCircle(center, budRadius * 1.75, budRing);
      }

      // Apex crown pearl nestled just beneath the cathedral peak.
      final apexCenter = Offset(frameRect.center.dx, frameRect.top + budRadius * 2.4);
      canvas.drawCircle(apexCenter, budRadius * 0.9, budFill);
    }
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is ShioriArchBorder &&
        other.side == side &&
        other.archHeightRatio == archHeightRatio &&
        other.bottomRadius == bottomRadius &&
        other.shoulderInset == shoulderInset &&
        other.doubleRule == doubleRule &&
        other.ruleInset == ruleInset &&
        other.innerSide == innerSide &&
        other.showSpandrels == showSpandrels &&
        other.showCornerBuds == showCornerBuds;
  }

  @override
  int get hashCode => Object.hash(
        side,
        archHeightRatio,
        bottomRadius,
        shoulderInset,
        doubleRule,
        ruleInset,
        innerSide,
        showSpandrels,
        showCornerBuds,
      );
}

/// A [CustomClipper] that clips a child to the smooth cathedral arch silhouette
/// produced by [buildArchClipPath].
class ShioriArchClipper extends CustomClipper<Path> {
  /// Creates a Mucha arch clipper.
  const ShioriArchClipper({
    this.archHeightRatio = 0.38,
    this.bottomRadius = 16.0,
    this.shoulderInset = 0.0,
  });

  /// Fraction of the total height occupied by the arched crown vault.
  final double archHeightRatio;

  /// Corner radius applied to the softly rounded bottom corners.
  final double bottomRadius;

  /// Horizontal inward taper where vertical rails meet the arch springing.
  final double shoulderInset;

  @override
  Path getClip(Size size) {
    return buildArchClipPath(
      size,
      archHeightRatio: archHeightRatio,
      bottomRadius: bottomRadius,
      shoulderInset: shoulderInset,
    );
  }

  @override
  bool shouldReclip(covariant ShioriArchClipper oldClipper) {
    return oldClipper.archHeightRatio != archHeightRatio ||
        oldClipper.bottomRadius != bottomRadius ||
        oldClipper.shoulderInset != shoulderInset;
  }
}
