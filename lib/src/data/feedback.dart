import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../art/editorial_art.dart';
import '../theme/motion.dart';
import '../theme/shapes.dart';
import '../theme/theme.dart';

/// Warm Washi paper skeleton placeholder with a gentle diagonal shimmer sweep.
/// Automatically pauses when `animate` is false or animations are disabled.
class ShioriSkeleton extends StatefulWidget {
  const ShioriSkeleton({
    super.key,
    this.width,
    this.height = 16,
    this.borderRadius,
    this.animate = true,
  });

  final double? width;
  final double height;
  final BorderRadius? borderRadius;
  final bool animate;

  @override
  State<ShioriSkeleton> createState() => _ShioriSkeletonState();
}

class _ShioriSkeletonState extends State<ShioriSkeleton>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncController();
  }

  @override
  void didUpdateWidget(covariant ShioriSkeleton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animate != widget.animate) {
      _syncController();
    }
  }

  void _syncController() {
    final shouldAnimate = widget.animate && !context.animationsDisabled;
    if (shouldAnimate) {
      _controller ??= AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1650),
      )..repeat();
    } else {
      _controller?.dispose();
      _controller = null;
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final resolvedRadius = widget.borderRadius ??
        BorderRadius.circular(
          math.min(ShioriCorner.sm, math.max(4.0, widget.height * 0.4)),
        );
    final baseColor = colors.muted;
    final sheenColor = colors.isDark
        ? colors.surfaceHighlight.withValues(alpha: 0.14)
        : colors.surfaceHighlight.withValues(alpha: 0.82);

    final box = _controller == null
        ? DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: resolvedRadius,
              color: baseColor,
            ),
          )
        : AnimatedBuilder(
            animation: _controller!,
            builder: (context, _) {
              final t = _controller!.value;
              final sweep = -1.6 + t * 3.2;
              return DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: resolvedRadius,
                  gradient: LinearGradient(
                    begin: Alignment(sweep - 0.85, -0.55),
                    end: Alignment(sweep + 0.85, 0.55),
                    colors: <Color>[
                      baseColor,
                      sheenColor,
                      baseColor,
                    ],
                    stops: const <double>[0.18, 0.5, 0.82],
                  ),
                ),
              );
            },
          );

    return ExcludeSemantics(
      child: SizedBox(
        width: widget.width,
        height: widget.height,
        child: box,
      ),
    );
  }
}

/// Orbital ink-arc indeterminate spinner with a subtle orbiting dot and
/// optional editorial caption beneath.
class ShioriLoading extends StatefulWidget {
  const ShioriLoading({
    super.key,
    this.size = 24,
    this.strokeWidth = 2.2,
    this.color,
    this.label,
    this.editorial = true,
  });

  final double size;
  final double strokeWidth;
  final Color? color;
  final String? label;
  final bool editorial;

  @override
  State<ShioriLoading> createState() => _ShioriLoadingState();
}

class _ShioriLoadingState extends State<ShioriLoading>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncController();
  }

  void _syncController() {
    final shouldAnimate = !context.animationsDisabled;
    if (shouldAnimate) {
      _controller ??= AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1400),
      )..repeat();
    } else {
      _controller?.dispose();
      _controller = null;
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.shioriText;
    final ink = widget.color ?? colors.primary;

    final spinner = SizedBox(
      width: widget.size,
      height: widget.size,
      child: _controller == null
          ? CustomPaint(
              painter: _OrbitalLoaderPainter(
                progress: 0.18,
                color: ink,
                strokeWidth: widget.strokeWidth,
                editorial: widget.editorial,
              ),
            )
          : AnimatedBuilder(
              animation: _controller!,
              builder: (context, _) {
                return CustomPaint(
                  painter: _OrbitalLoaderPainter(
                    progress: _controller!.value,
                    color: ink,
                    strokeWidth: widget.strokeWidth,
                    editorial: widget.editorial,
                  ),
                );
              },
            ),
    );

    final content = widget.label == null
        ? spinner
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              spinner,
              const SizedBox(height: 10),
              Text(
                widget.label!,
                style: text.bodySmall.copyWith(color: colors.mutedForeground),
                textAlign: TextAlign.center,
              ),
            ],
          );

    return Semantics(
      label: widget.label ?? '加载中',
      child: content,
    );
  }
}

class _OrbitalLoaderPainter extends CustomPainter {
  const _OrbitalLoaderPainter({
    required this.progress,
    required this.color,
    required this.strokeWidth,
    required this.editorial,
  });

  final double progress;
  final Color color;
  final double strokeWidth;
  final bool editorial;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.5, size.height * 0.5);
    final radius = math.max(1.0, (size.shortestSide - strokeWidth * 2) * 0.5);
    final rect = Rect.fromCircle(center: center, radius: radius);

    // Subtle full orbital track.
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = color.withValues(alpha: editorial ? 0.16 : 0.14)
        ..style = PaintingStyle.stroke
        ..strokeWidth = editorial ? math.max(1.0, strokeWidth * 0.58) : strokeWidth,
    );

    final startAngle = progress * 2 * math.pi - math.pi / 2;
    final breathe = 0.5 - 0.5 * math.cos(progress * 2 * math.pi);
    final sweepAngle = editorial
        ? (math.pi * 0.92 + math.pi * 0.42 * breathe)
        : (math.pi * 0.65 + math.pi * 0.7 * breathe);

    // Calligraphic ink arc.
    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        startAngle: 0.0,
        endAngle: sweepAngle,
        transform: GradientRotation(startAngle),
        colors: <Color>[
          color.withValues(alpha: editorial ? 0.12 : 0.78),
          color,
        ],
      ).createShader(rect);
    canvas.drawArc(rect, startAngle, sweepAngle, false, arcPaint);

    if (editorial) {
      // Leading orbiting dot at arc head.
      final headAngle = startAngle + sweepAngle;
      final head = Offset(
        center.dx + radius * math.cos(headAngle),
        center.dy + radius * math.sin(headAngle),
      );
      canvas.drawCircle(
        head,
        strokeWidth * 1.15,
        Paint()..color = color.withValues(alpha: 0.24),
      );
      canvas.drawCircle(
        head,
        math.max(1.5, strokeWidth * 0.68),
        Paint()..color = color,
      );

      // Quiet counter-orbit inner hairline arc for celestial balance.
      if (size.shortestSide >= 24) {
        final innerRadius = radius * 0.56;
        final innerRect = Rect.fromCircle(center: center, radius: innerRadius);
        canvas.drawArc(
          innerRect,
          -startAngle * 0.85,
          math.pi * 0.48,
          false,
          Paint()
            ..color = color.withValues(alpha: 0.34)
            ..style = PaintingStyle.stroke
            ..strokeWidth = math.max(0.9, strokeWidth * 0.45)
            ..strokeCap = StrokeCap.round,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _OrbitalLoaderPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.color != color ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.editorial != editorial;
}

/// Smooth animated rounded linear progress bar with optional label and tabular
/// percentage readout.
class ShioriProgressBar extends StatelessWidget {
  const ShioriProgressBar({
    super.key,
    required this.value,
    this.height = 6,
    this.color,
    this.trackColor,
    this.showPercentage = false,
    this.label,
  });

  /// Normalized progress in the `[0.0, 1.0]` range.
  final double value;
  final double height;
  final Color? color;
  final Color? trackColor;
  final bool showPercentage;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.shioriText;
    final clamped = value.isFinite ? value.clamp(0.0, 1.0) : 0.0;
    final resolvedFill = color ?? colors.primary;
    final resolvedTrack = trackColor ?? colors.inset;
    final duration = context.motionDuration(const Duration(milliseconds: 360));

    final bar = Semantics(
      label: label,
      value: '${(clamped * 100).round()}%',
      child: ClipRRect(
        borderRadius: ShioriRadius.full,
        child: Container(
          height: height,
          width: double.infinity,
          color: resolvedTrack,
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(end: clamped),
            duration: duration,
            curve: ShioriEasing.emphasizedDecelerate,
            builder: (context, animatedValue, _) {
              final factor = animatedValue.clamp(0.0, 1.0);
              return Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: factor,
                  heightFactor: 1.0,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: ShioriRadius.full,
                      gradient: LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: <Color>[
                          resolvedFill,
                          Color.lerp(
                                resolvedFill,
                                const Color(0xFFFFFFFF),
                                colors.isDark ? 0.16 : 0.10,
                              ) ??
                              resolvedFill,
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );

    if (label == null && !showPercentage) {
      return bar;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: label == null
                  ? const SizedBox.shrink()
                  : Text(
                      label!,
                      style: text.labelMedium.copyWith(
                        color: colors.mutedForeground,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
            ),
            if (showPercentage) ...<Widget>[
              const SizedBox(width: 8),
              Text(
                '${(clamped * 100).round()}%',
                style: text.monoSmall.copyWith(
                  fontSize: 11.5,
                  color: colors.mutedForeground,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 6),
        bar,
      ],
    );
  }
}

/// Editorial empty state (`prism_ui` `NullStatus` homage) centered around
/// [ShioriPlanetIllustration] (or a custom illustration), serif title, muted
/// description, and optional action slot.
class ShioriEmptyState extends StatelessWidget {
  const ShioriEmptyState({
    super.key,
    required this.title,
    this.description,
    this.illustration,
    this.action,
    this.compact = false,
  });

  final String title;
  final String? description;
  final Widget? illustration;
  final Widget? action;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.shioriText;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 18 : 28,
        vertical: compact ? 24 : 44,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: compact ? 320 : 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              illustration ??
                  ShioriPlanetIllustration(
                    size: compact ? 104 : 152,
                    animate: false,
                  ),
              SizedBox(height: compact ? 14 : 20),
              Text(
                title,
                style: (compact ? text.headlineSmall : text.headlineMedium)
                    .copyWith(color: colors.foreground),
                textAlign: TextAlign.center,
              ),
              if (description != null && description!.isNotEmpty) ...<Widget>[
                SizedBox(height: compact ? 6 : 8),
                Text(
                  description!,
                  style: (compact ? text.bodySmall : text.bodyMedium).copyWith(
                    color: colors.mutedForeground,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
              if (action != null) ...<Widget>[
                SizedBox(height: compact ? 16 : 24),
                action!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
