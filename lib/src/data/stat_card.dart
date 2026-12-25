import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../art/icons.dart';
import '../theme/motion.dart';
import '../theme/shapes.dart';
import '../theme/theme.dart';

/// Editorial KPI metric card combining a quiet label, optional icon badge,
/// bold serif tabular value, trend delta pill, caption, and inline monotone
/// spline sparkline with soft gradient fill.
class ShioriStatCard extends StatelessWidget {
  const ShioriStatCard({
    super.key,
    required this.label,
    required this.value,
    this.delta,
    this.deltaPositive,
    this.caption,
    this.sparkline,
    this.icon,
    this.accentColor,
    this.onTap,
  });

  final String label;
  final String value;
  final String? delta;
  final bool? deltaPositive;
  final String? caption;
  final List<double>? sparkline;
  final ShioriIcons? icon;
  final Color? accentColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.shioriText;
    final accent = accentColor ?? colors.primary;
    final hasSparkline = sparkline != null && sparkline!.length >= 2;

    final deltaFg = switch (deltaPositive) {
      true => colors.success,
      false => colors.destructive,
      null => colors.mutedForeground,
    };
    final deltaBg = switch (deltaPositive) {
      true => colors.successSoft,
      false => colors.destructiveSoft,
      null => colors.muted,
    };

    final body = Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  label,
                  style: text.labelMedium.copyWith(
                    color: colors.mutedForeground,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (icon != null) ...<Widget>[
                const SizedBox(width: 8),
                Container(
                  width: 30,
                  height: 30,
                  decoration: ShapeDecoration(
                    color: accent.withValues(alpha: colors.isDark ? 0.16 : 0.10),
                    shape: ShioriShape.xs(
                      side: BorderSide(
                        color: accent.withValues(alpha: 0.22),
                        width: 1,
                      ),
                    ),
                  ),
                  alignment: Alignment.center,
                  child: ShioriIcon(icon!, size: 15, color: accent),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              Text(
                value,
                style: text.headlineLarge.copyWith(
                  fontSize: 28,
                  height: 1.15,
                  color: colors.foreground,
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures(),
                  ],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (delta != null && delta!.isNotEmpty)
                DecoratedBox(
                  decoration: ShapeDecoration(
                    color: deltaBg,
                    shape: ShioriShape.pill(),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7.5,
                      vertical: 3,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        if (deltaPositive != null) ...<Widget>[
                          Transform.rotate(
                            angle: deltaPositive! ? 0.0 : math.pi / 2,
                            child: ShioriIcon(
                              ShioriIcons.arrowUpRight,
                              size: 11.5,
                              color: deltaFg,
                              strokeWidth: 2.1,
                            ),
                          ),
                          const SizedBox(width: 2.5),
                        ],
                        Text(
                          delta!,
                          style: text.monoSmall.copyWith(
                            fontSize: 11,
                            color: deltaFg,
                            fontWeight: FontWeight.w600,
                            height: 1.1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          if (caption != null || hasSparkline) ...<Widget>[
            const SizedBox(height: 12),
            if (caption != null && hasSparkline)
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Expanded(
                    child: Text(
                      caption!,
                      style: text.bodySmall.copyWith(
                        fontSize: 12,
                        color: colors.faintForeground,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 88,
                    height: 36,
                    child: _MiniSparkline(
                      values: sparkline!,
                      color: accent,
                      dotBackingColor: colors.card,
                    ),
                  ),
                ],
              )
            else if (hasSparkline)
              SizedBox(
                height: 40,
                child: _MiniSparkline(
                  values: sparkline!,
                  color: accent,
                  dotBackingColor: colors.card,
                ),
              )
            else
              Text(
                caption!,
                style: text.bodySmall.copyWith(
                  fontSize: 12,
                  color: colors.faintForeground,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
          ],
        ],
      ),
    );

    if (onTap == null) {
      return DecoratedBox(
        decoration: ShapeDecoration(
          color: colors.card,
          shape: ShioriShape.lg(
            side: BorderSide(color: colors.border, width: 1),
          ),
          shadows: ShioriShadows.card(colors),
        ),
        child: ShioriSurfaceScope(
          level: ShioriSurfaceLevel.card,
          child: body,
        ),
      );
    }

    return _InteractiveStatShell(
      onTap: onTap!,
      accent: accent,
      semanticLabel: '$label $value${delta != null ? ' $delta' : ''}',
      child: ShioriSurfaceScope(
        level: ShioriSurfaceLevel.card,
        child: body,
      ),
    );
  }
}

class _InteractiveStatShell extends StatefulWidget {
  const _InteractiveStatShell({
    required this.onTap,
    required this.accent,
    required this.semanticLabel,
    required this.child,
  });

  final VoidCallback onTap;
  final Color accent;
  final String semanticLabel;
  final Widget child;

  @override
  State<_InteractiveStatShell> createState() => _InteractiveStatShellState();
}

class _InteractiveStatShellState extends State<_InteractiveStatShell> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final duration = context.motionDuration(const Duration(milliseconds: 160));
    final borderColor = _hovered || _pressed
        ? widget.accent.withValues(alpha: 0.42)
        : colors.border;

    return Semantics(
      button: true,
      label: widget.semanticLabel,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() {
          _hovered = false;
          _pressed = false;
        }),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => setState(() => _pressed = true),
          onTapCancel: () => setState(() => _pressed = false),
          onTapUp: (_) => setState(() => _pressed = false),
          onTap: widget.onTap,
          child: AnimatedScale(
            duration: duration,
            curve: ShioriEasing.emphasizedDecelerate,
            scale: _pressed ? 0.985 : 1.0,
            child: AnimatedContainer(
              duration: duration,
              curve: ShioriEasing.standard,
              decoration: ShapeDecoration(
                color: colors.card,
                shape: ShioriShape.lg(
                  side: BorderSide(color: borderColor, width: 1),
                ),
                shadows: _hovered
                    ? ShioriShadows.panel(colors)
                    : ShioriShadows.card(colors),
              ),
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}

class _MiniSparkline extends StatelessWidget {
  const _MiniSparkline({
    required this.values,
    required this.color,
    required this.dotBackingColor,
  });

  final List<double> values;
  final Color color;
  final Color dotBackingColor;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _MiniSparklinePainter(
        values: values,
        color: color,
        dotBackingColor: dotBackingColor,
        isDark: context.colors.isDark,
      ),
    );
  }
}

class _MiniSparklinePainter extends CustomPainter {
  const _MiniSparklinePainter({
    required this.values,
    required this.color,
    required this.dotBackingColor,
    required this.isDark,
  });

  final List<double> values;
  final Color color;
  final Color dotBackingColor;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final finite = values.where((v) => v.isFinite).toList(growable: false);
    if (finite.length < 2 || size.width <= 0 || size.height <= 0) return;

    var minVal = finite.first;
    var maxVal = finite.first;
    for (final v in finite) {
      if (v < minVal) minVal = v;
      if (v > maxVal) maxVal = v;
    }

    const padX = 3.0;
    const padY = 4.0;
    final drawW = math.max(1.0, size.width - padX * 2);
    final drawH = math.max(1.0, size.height - padY * 2);
    final span = maxVal - minVal;

    final points = <Offset>[];
    for (var i = 0; i < finite.length; i++) {
      final x = padX + (i / (finite.length - 1)) * drawW;
      final norm = span <= 1e-9 ? 0.5 : (finite[i] - minVal) / span;
      final y = padY + drawH - norm * drawH;
      points.add(Offset(x, y));
    }

    final spline = _buildSparklineSpline(points);
    final fillPath = Path.from(spline)
      ..lineTo(points.last.dx, size.height)
      ..lineTo(points.first.dx, size.height)
      ..close();

    final rect = Offset.zero & size;
    canvas.drawPath(
      fillPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            color.withValues(alpha: isDark ? 0.28 : 0.20),
            color.withValues(alpha: 0.0),
          ],
        ).createShader(rect),
    );

    canvas.drawPath(
      spline,
      Paint()
        ..color = color
        ..strokeWidth = 1.9
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    final last = points.last;
    canvas.drawCircle(
      last,
      5.2,
      Paint()..color = color.withValues(alpha: isDark ? 0.28 : 0.18),
    );
    canvas.drawCircle(last, 3.0, Paint()..color = dotBackingColor);
    canvas.drawCircle(last, 2.2, Paint()..color = color);
  }

  Path _buildSparklineSpline(List<Offset> points) {
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    if (points.length == 2) {
      path.lineTo(points[1].dx, points[1].dy);
      return path;
    }

    final n = points.length;
    final dx = List<double>.filled(n - 1, 0);
    final m = List<double>.filled(n - 1, 0);
    for (var i = 0; i < n - 1; i++) {
      dx[i] = points[i + 1].dx - points[i].dx;
      m[i] = dx[i].abs() < 1e-6 ? 0.0 : (points[i + 1].dy - points[i].dy) / dx[i];
    }

    final d = List<double>.filled(n, 0);
    d[0] = m[0];
    d[n - 1] = m[n - 2];
    for (var i = 1; i < n - 1; i++) {
      d[i] = (m[i - 1] * m[i] <= 0) ? 0.0 : (m[i - 1] + m[i]) * 0.5;
    }

    for (var i = 0; i < n - 1; i++) {
      final slope = m[i];
      if (slope.abs() < 1e-9) {
        d[i] = 0.0;
        d[i + 1] = 0.0;
        continue;
      }
      final a = d[i] / slope;
      final b = d[i + 1] / slope;
      final s = a * a + b * b;
      if (s > 9.0) {
        final tau = 3.0 / math.sqrt(s);
        d[i] = tau * a * slope;
        d[i + 1] = tau * b * slope;
      }
    }

    for (var i = 0; i < n - 1; i++) {
      final h = dx[i];
      final p0 = points[i];
      final p1 = points[i + 1];
      path.cubicTo(
        p0.dx + h / 3.0,
        p0.dy + d[i] * h / 3.0,
        p1.dx - h / 3.0,
        p1.dy - d[i + 1] * h / 3.0,
        p1.dx,
        p1.dy,
      );
    }
    return path;
  }

  @override
  bool shouldRepaint(covariant _MiniSparklinePainter oldDelegate) {
    if (oldDelegate.color != color ||
        oldDelegate.dotBackingColor != dotBackingColor ||
        oldDelegate.isDark != isDark ||
        oldDelegate.values.length != values.length) {
      return true;
    }
    for (var i = 0; i < values.length; i++) {
      if (oldDelegate.values[i] != values[i]) return true;
    }
    return false;
  }
}
