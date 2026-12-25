import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../theme/shapes.dart';
import '../theme/theme.dart';

/// Enables or disables frosted glass chrome blur effects across a subtree.
class ShioriGlassScope extends InheritedWidget {
  const ShioriGlassScope({
    super.key,
    required this.enabled,
    required super.child,
  });

  final bool enabled;

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ShioriGlassScope>()?.enabled ??
      context.shiori.useGlassChrome;

  @override
  bool updateShouldNotify(ShioriGlassScope oldWidget) =>
      enabled != oldWidget.enabled;
}

/// Optical frosted-glass container clipped to a continuous superellipse with a
/// diagonal bevel/rim shine band and graceful opaque fallback when
/// [ShioriGlassScope] is disabled.
class ShioriGlassSurface extends StatelessWidget {
  const ShioriGlassSurface({
    super.key,
    required this.child,
    this.borderRadius,
    this.blur = 16,
    this.opacity,
    this.padding = EdgeInsets.zero,
    this.tintColor,
    this.showRim = true,
    this.showShadow = true,
  });

  final Widget child;
  final BorderRadius? borderRadius;
  final double blur;
  final double? opacity;
  final EdgeInsetsGeometry padding;
  final Color? tintColor;
  final bool showRim;
  final bool showShadow;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final glassEnabled = ShioriGlassScope.of(context);
    final resolvedRadius = borderRadius ?? ShioriRadius.xl;
    final baseTint = tintColor ?? colors.card;
    final resolvedOpacity =
        opacity ??
        (glassEnabled
            ? (colors.isDark ? 0.62 : 0.72)
            : (colors.isDark ? 0.96 : 0.98));

    Widget surfaceBody = DecoratedBox(
      decoration: BoxDecoration(
        color: baseTint.withValues(alpha: resolvedOpacity.clamp(0.0, 1.0)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            const Color(0xFFFFFFFF).withValues(
              alpha: colors.isDark ? 0.065 : 0.16,
            ),
            const Color(0xFFFFFFFF).withValues(alpha: 0.0),
          ],
          stops: const <double>[0.0, 0.62],
        ),
      ),
      child: Padding(
        padding: padding,
        child: child,
      ),
    );

    if (glassEnabled && blur > 0) {
      surfaceBody = BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: surfaceBody,
      );
    }

    final clipped = ClipRSuperellipse(
      borderRadius: resolvedRadius,
      child: surfaceBody,
    );

    final rimmed = CustomPaint(
      foregroundPainter: showRim
          ? _GlassRimPainter(
              borderRadius: resolvedRadius,
              borderColor: colors.border.withValues(
                alpha: colors.isDark ? 0.42 : 0.36,
              ),
              isDark: colors.isDark,
            )
          : null,
      child: clipped,
    );

    if (!showShadow) return rimmed;

    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: ShioriShape.fromRadius(resolvedRadius),
        shadows: ShioriShadows.floating(colors),
      ),
      child: rimmed,
    );
  }
}

class _GlassRimPainter extends CustomPainter {
  const _GlassRimPainter({
    required this.borderRadius,
    required this.borderColor,
    required this.isDark,
  });

  final BorderRadius borderRadius;
  final Color borderColor;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final rect = Offset.zero & size;
    final path = ShioriShape.fromRadius(borderRadius).getOuterPath(
      rect.deflate(0.6),
    );

    // Subtle structural hairline keeps glass legible on bright paper tones.
    canvas.drawPath(
      path,
      Paint()
        ..color = borderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..isAntiAlias = true,
    );

    // Directional diagonal bevel specular rim tapering across opposite corners.
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.15
        ..isAntiAlias = true
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            const Color(0xFFFFFFFF).withValues(alpha: isDark ? 0.34 : 0.68),
            const Color(0xFFFFFFFF).withValues(alpha: isDark ? 0.10 : 0.28),
            const Color(0xFFFFFFFF).withValues(alpha: isDark ? 0.05 : 0.08),
            const Color(0xFFFFFFFF).withValues(alpha: isDark ? 0.18 : 0.14),
          ],
          stops: const <double>[0.0, 0.38, 0.68, 1.0],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_GlassRimPainter oldDelegate) =>
      borderRadius != oldDelegate.borderRadius ||
      borderColor != oldDelegate.borderColor ||
      isDark != oldDelegate.isDark;
}
