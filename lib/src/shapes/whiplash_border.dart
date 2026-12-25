import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/widgets.dart';

import 'wave_path.dart';

/// An organic Art Nouveau capsule or rounded-rectangle border with an outer
/// gilded stroke, optional inner hairline double-rule, and optional corner
/// whiplash tendril curls.
class ShioriWhiplashBorder extends OutlinedBorder {
  /// Creates a whiplash-inspired double-ruled outlined border.
  const ShioriWhiplashBorder({
    super.side = const BorderSide(color: Color(0xFFC9A227), width: 1.5),
    this.borderRadius = const BorderRadius.all(Radius.circular(32.0)),
    this.doubleRule = true,
    this.ruleInset = 4.0,
    this.innerSide,
    this.cornerCurls = false,
  });

  /// The radii for each corner of the border.
  final BorderRadiusGeometry borderRadius;

  /// Whether to draw a delicate inner concentric hairline rule.
  final bool doubleRule;

  /// Distance in logical pixels between the outer border stroke and inner rule.
  final double ruleInset;

  /// Optional stroke styling for the inner hairline rule.
  ///
  /// When omitted, a thinner semi-translucent gold-harmonized stroke derived
  /// from [side] is used.
  final BorderSide? innerSide;

  /// Whether to paint delicate whiplash tendril curls at the four corners.
  final bool cornerCurls;

  @override
  EdgeInsetsGeometry get dimensions {
    final total = side.width + (doubleRule ? ruleInset + _resolvedInnerSide.width : 0.0);
    return EdgeInsets.all(total);
  }

  BorderSide get _resolvedInnerSide {
    return innerSide ??
        side.copyWith(
          width: math.max(0.5, side.width * 0.5),
          color: side.color.withValues(alpha: side.color.a * 0.55),
        );
  }

  @override
  ShioriWhiplashBorder scale(double t) {
    return ShioriWhiplashBorder(
      side: side.scale(t),
      borderRadius: borderRadius * t,
      doubleRule: doubleRule,
      ruleInset: ruleInset * t,
      innerSide: innerSide?.scale(t),
      cornerCurls: cornerCurls,
    );
  }

  @override
  ShioriWhiplashBorder copyWith({
    BorderSide? side,
    BorderRadiusGeometry? borderRadius,
    bool? doubleRule,
    double? ruleInset,
    BorderSide? innerSide,
    bool? cornerCurls,
  }) {
    return ShioriWhiplashBorder(
      side: side ?? this.side,
      borderRadius: borderRadius ?? this.borderRadius,
      doubleRule: doubleRule ?? this.doubleRule,
      ruleInset: ruleInset ?? this.ruleInset,
      innerSide: innerSide ?? this.innerSide,
      cornerCurls: cornerCurls ?? this.cornerCurls,
    );
  }

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) {
    if (a is ShioriWhiplashBorder) {
      return ShioriWhiplashBorder(
        side: BorderSide.lerp(a.side, side, t),
        borderRadius: BorderRadiusGeometry.lerp(a.borderRadius, borderRadius, t) ?? borderRadius,
        doubleRule: t < 0.5 ? a.doubleRule : doubleRule,
        ruleInset: lerpDouble(a.ruleInset, ruleInset, t) ?? ruleInset,
        innerSide: _lerpNullableSide(a.innerSide, innerSide, t),
        cornerCurls: t < 0.5 ? a.cornerCurls : cornerCurls,
      );
    }
    return super.lerpFrom(a, t);
  }

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) {
    if (b is ShioriWhiplashBorder) {
      return ShioriWhiplashBorder(
        side: BorderSide.lerp(side, b.side, t),
        borderRadius: BorderRadiusGeometry.lerp(borderRadius, b.borderRadius, t) ?? b.borderRadius,
        doubleRule: t < 0.5 ? doubleRule : b.doubleRule,
        ruleInset: lerpDouble(ruleInset, b.ruleInset, t) ?? b.ruleInset,
        innerSide: _lerpNullableSide(innerSide, b.innerSide, t),
        cornerCurls: t < 0.5 ? cornerCurls : b.cornerCurls,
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

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final resolved = borderRadius.resolve(textDirection);
    return Path()..addRRect(resolved.toRRect(rect));
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) {
    final resolved = borderRadius.resolve(textDirection);
    final inset = side.strokeInset + (doubleRule ? ruleInset + _resolvedInnerSide.width : 0.0);
    return Path()..addRRect(resolved.toRRect(rect).deflate(inset));
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (rect.isEmpty) {
      return;
    }

    final resolvedRadius = borderRadius.resolve(textDirection);
    final outerRRect = resolvedRadius.toRRect(rect);

    if (side.style == BorderStyle.solid && side.width > 0.0 && side.color.a > 0.0) {
      final outerPaint = side.toPaint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      final strokeRect = outerRRect.deflate(side.width * 0.5);
      if (strokeRect.width > 0.0 && strokeRect.height > 0.0) {
        canvas.drawRRect(strokeRect, outerPaint);
      }
    }

    if (doubleRule) {
      final inner = _resolvedInnerSide;
      if (inner.style == BorderStyle.solid && inner.width > 0.0 && inner.color.a > 0.0) {
        final innerDeflate = side.width + ruleInset + inner.width * 0.5;
        final innerRRect = outerRRect.deflate(innerDeflate);
        if (innerRRect.width > 0.0 && innerRRect.height > 0.0) {
          final innerPaint = inner.toPaint()
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round;
          canvas.drawRRect(innerRRect, innerPaint);
        }
      }
    }

    if (cornerCurls && side.style == BorderStyle.solid && side.color.a > 0.0) {
      final minDim = math.min(rect.width, rect.height);
      if (minDim >= 36.0) {
        final curlSize = (minDim * 0.28).clamp(14.0, 42.0);
        final curlMargin = math.max(2.0, side.width + ruleInset * 0.65);
        final curlPath = buildCornerVinePath(size: curlSize, margin: curlMargin);
        final curlPaint = Paint()
          ..color = side.color.withValues(alpha: side.color.a * 0.85)
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(0.8, side.width * 0.68)
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round;

        Offset cornerOffset(double rx, double ry, double sx, double sy) {
          final clampedRx = rx.clamp(0.0, rect.width * 0.5);
          final clampedRy = ry.clamp(0.0, rect.height * 0.5);
          return Offset(sx * clampedRx * 0.24, sy * clampedRy * 0.24);
        }

        _paintCornerCurl(
          canvas,
          curlPath,
          curlPaint,
          rect.topLeft + cornerOffset(resolvedRadius.topLeft.x, resolvedRadius.topLeft.y, 1.0, 1.0),
          1.0,
          1.0,
        );
        _paintCornerCurl(
          canvas,
          curlPath,
          curlPaint,
          rect.topRight + cornerOffset(resolvedRadius.topRight.x, resolvedRadius.topRight.y, -1.0, 1.0),
          -1.0,
          1.0,
        );
        _paintCornerCurl(
          canvas,
          curlPath,
          curlPaint,
          rect.bottomLeft + cornerOffset(resolvedRadius.bottomLeft.x, resolvedRadius.bottomLeft.y, 1.0, -1.0),
          1.0,
          -1.0,
        );
        _paintCornerCurl(
          canvas,
          curlPath,
          curlPaint,
          rect.bottomRight + cornerOffset(resolvedRadius.bottomRight.x, resolvedRadius.bottomRight.y, -1.0, -1.0),
          -1.0,
          -1.0,
        );
      }
    }
  }

  void _paintCornerCurl(
    Canvas canvas,
    Path path,
    Paint paint,
    Offset anchor,
    double scaleX,
    double scaleY,
  ) {
    canvas
      ..save()
      ..translate(anchor.dx, anchor.dy)
      ..scale(scaleX, scaleY)
      ..drawPath(path, paint)
      ..restore();
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is ShioriWhiplashBorder &&
        other.side == side &&
        other.borderRadius == borderRadius &&
        other.doubleRule == doubleRule &&
        other.ruleInset == ruleInset &&
        other.innerSide == innerSide &&
        other.cornerCurls == cornerCurls;
  }

  @override
  int get hashCode => Object.hash(
        side,
        borderRadius,
        doubleRule,
        ruleInset,
        innerSide,
        cornerCurls,
      );
}
