import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../shapes/shapes_barrel.dart';
import '../theme/theme_barrel.dart';

/// A quiet architectural hairline curve divider with an optional tiny `5px`
/// hollow 4-point diamond starlet or centered uppercase label pill.
class ShioriWaveDivider extends StatelessWidget {
  /// Creates a restrained hairline wave divider.
  const ShioriWaveDivider({
    super.key,
    this.height = 16.0,
    this.amplitude = 2.2,
    this.wavelength = 120.0,
    this.blossom = false,
    this.label,
    this.color,
    this.petalColor,
    this.padding,
  });

  /// Overall vertical height allotted to the wave and optional ornament.
  final double height;

  /// Vertical crest amplitude of the subtle curve (defaults to `2.2`).
  final double amplitude;

  /// Horizontal wavelength of one complete curve oscillation.
  final double wavelength;

  /// When `true` and [label] is null, renders a central `5px` hollow 4-point
  /// diamond starlet flanked by `10px` negative-space gaps.
  final bool blossom;

  /// Optional short title displayed inside a centered minimal label pill.
  final String? label;

  /// Override color for the hairline stroke and diamond starlet.
  final Color? color;

  /// Optional accent tint retained for API compatibility.
  final Color? petalColor;

  /// Optional padding surrounding the divider.
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final ShioriThemeData theme = ShioriTheme.of(context);
    final ShioriColorScheme colors = theme.colorScheme;
    final ShioriTypography typography = theme.typography;
    final Color effectiveLine = color ?? colors.borderGold;
    final String? trimmedLabel = label?.trim();
    final bool hasLabel = trimmedLabel != null && trimmedLabel.isNotEmpty;

    final Widget content;
    if (hasLabel) {
      content = LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double maxLabelWidth = constraints.maxWidth.isFinite
              ? math.max(48.0, constraints.maxWidth * 0.72)
              : double.infinity;

          return SizedBox(
            height: math.max(height, 26.0),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: ExcludeSemantics(
                    child: CustomPaint(
                      size: Size(double.infinity, height),
                      painter: _WaveSpanPainter(
                        amplitude: amplitude,
                        wavelength: wavelength,
                        lineColor: effectiveLine,
                        phase: 0.0,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10.0),
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxLabelWidth),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12.0,
                      vertical: 3.5,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: ShioriRadius.pillBorder,
                      border: Border.all(
                        color: color != null
                            ? color!.withValues(alpha: 0.38)
                            : colors.borderGold,
                        width: 0.85,
                      ),
                    ),
                    child: Text(
                      trimmedLabel.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: typography.rubric.copyWith(
                        color: color ?? colors.inkMuted,
                        letterSpacing: 1.6,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10.0),
                Expanded(
                  child: ExcludeSemantics(
                    child: CustomPaint(
                      size: Size(double.infinity, height),
                      painter: _WaveSpanPainter(
                        amplitude: amplitude,
                        wavelength: wavelength,
                        lineColor: effectiveLine,
                        phase: math.pi,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      );
    } else {
      content = ExcludeSemantics(
        child: SizedBox(
          width: double.infinity,
          height: height,
          child: CustomPaint(
            painter: _FullWaveDividerPainter(
              amplitude: amplitude,
              wavelength: wavelength,
              lineColor: effectiveLine,
              diamondColor: petalColor ?? color ?? colors.borderGoldHover,
              showBlossom: blossom,
            ),
          ),
        ),
      );
    }

    if (padding != null) {
      return Padding(padding: padding!, child: content);
    }
    return content;
  }
}

class _FullWaveDividerPainter extends CustomPainter {
  const _FullWaveDividerPainter({
    required this.amplitude,
    required this.wavelength,
    required this.lineColor,
    required this.diamondColor,
    required this.showBlossom,
  });

  final double amplitude;
  final double wavelength;
  final Color lineColor;
  final Color diamondColor;
  final bool showBlossom;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 4.0 || size.height <= 2.0) return;

    final double centerY = size.height * 0.5;
    final double centerX = size.width * 0.5;
    final double safeAmp = amplitude.clamp(
      0.0,
      math.max(0.0, (size.height - 6.0) * 0.5),
    );
    final double safeWave = wavelength > 16.0 ? wavelength : 120.0;

    final Paint strokePaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.85
      ..strokeCap = StrokeCap.round;

    if (showBlossom && size.width > 40.0) {
      const double halfDiamond = 2.5;
      const double gap = 10.0;
      final double wingWidth = math.max(0.0, centerX - gap - halfDiamond);

      if (wingWidth > 2.0) {
        final Path leftPath = buildSinusoidalVinePath(
          width: wingWidth,
          centerY: centerY,
          amplitude: safeAmp,
          wavelength: safeWave,
        );
        final Path rightPath = buildSinusoidalVinePath(
          width: wingWidth,
          centerY: centerY,
          amplitude: safeAmp,
          wavelength: safeWave,
          startX: centerX + halfDiamond + gap,
          phase: math.pi,
        );
        canvas
          ..drawPath(leftPath, strokePaint)
          ..drawPath(rightPath, strokePaint);
      }

      // Single tiny 5px hollow 4-point diamond starlet centered in the gap.
      final Path starlet = Path()
        ..moveTo(centerX, centerY - halfDiamond)
        ..lineTo(centerX + halfDiamond, centerY)
        ..lineTo(centerX, centerY + halfDiamond)
        ..lineTo(centerX - halfDiamond, centerY)
        ..close();

      canvas.drawPath(
        starlet,
        Paint()
          ..color = diamondColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.85
          ..strokeJoin = StrokeJoin.miter,
      );
      return;
    }

    final Path wave = buildSinusoidalVinePath(
      width: size.width,
      centerY: centerY,
      amplitude: safeAmp,
      wavelength: safeWave,
    );
    canvas.drawPath(wave, strokePaint);
  }

  @override
  bool shouldRepaint(covariant _FullWaveDividerPainter oldDelegate) {
    return oldDelegate.amplitude != amplitude ||
        oldDelegate.wavelength != wavelength ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.diamondColor != diamondColor ||
        oldDelegate.showBlossom != showBlossom;
  }
}

class _WaveSpanPainter extends CustomPainter {
  const _WaveSpanPainter({
    required this.amplitude,
    required this.wavelength,
    required this.lineColor,
    required this.phase,
  });

  final double amplitude;
  final double wavelength;
  final Color lineColor;
  final double phase;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 4.0 || size.height <= 2.0) return;

    final double centerY = size.height * 0.5;
    final double safeAmp = math.min(
      amplitude.clamp(0.0, 2.4),
      math.max(0.0, (size.height - 6.0) * 0.45),
    );
    final double safeWave = wavelength > 16.0 ? wavelength : 120.0;

    final Path wave = buildSinusoidalVinePath(
      width: size.width,
      centerY: centerY,
      amplitude: safeAmp,
      wavelength: safeWave,
      phase: phase,
    );
    canvas.drawPath(
      wave,
      Paint()
        ..color = lineColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.85
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _WaveSpanPainter oldDelegate) {
    return oldDelegate.amplitude != amplitude ||
        oldDelegate.wavelength != wavelength ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.phase != phase;
  }
}
