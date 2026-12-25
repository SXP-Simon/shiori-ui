import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../shapes/shapes_barrel.dart';
import '../theme/theme_barrel.dart';

/// A horizontal sinusoidal gilded vine divider dotted with alternating dewdrop
/// nodes, an optional central 5-petal blossom, or an enclosed parchment label
/// cartouche.
class ShioriWaveDivider extends StatelessWidget {
  /// Creates an organic Art Nouveau wave divider.
  const ShioriWaveDivider({
    super.key,
    this.height = 24.0,
    this.amplitude = 8.0,
    this.wavelength = 120.0,
    this.blossom = false,
    this.label,
    this.color,
    this.petalColor,
    this.padding,
  });

  /// Overall vertical height allotted to the wave and optional ornament.
  final double height;

  /// Vertical crest amplitude of the sinusoidal vine wave.
  final double amplitude;

  /// Horizontal wavelength of one complete vine oscillation.
  final double wavelength;

  /// When `true` and [label] is null, renders a central 5-petal rosette.
  final bool blossom;

  /// Optional short title displayed inside a centered parchment cartouche.
  final String? label;

  /// Override color for the gilded vine stroke and gold dewdrop nodes.
  final Color? color;

  /// Override color for the central blossom petals and alternating accents.
  final Color? petalColor;

  /// Optional padding surrounding the divider.
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final ShioriThemeData theme = ShioriTheme.of(context);
    final ShioriColorScheme colors = theme.colorScheme;
    final ShioriTypography typography = theme.typography;
    final Color effectiveLine =
        color?.withValues(alpha: 0.72) ??
        colors.primary.withValues(alpha: 0.28);
    final Color effectiveNode =
        color ?? colors.borderGoldHover.withValues(alpha: 0.55);
    final Color effectiveStamen = color ?? colors.gold;
    final Color effectiveLeaf = colors.leaf;
    final Color effectivePetal =
        petalColor ?? colors.wisteria.withValues(alpha: 0.72);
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
            height: math.max(height, 28.0),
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
                        nodeColor: effectiveNode,
                        stamenColor: effectiveStamen,
                        leafColor: effectiveLeaf,
                        phase: 0.0,
                        drawRightCurl: true,
                        drawLeftCurl: false,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8.0),
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxLabelWidth),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14.0,
                      vertical: 4.0,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surfaceElevated,
                      borderRadius: ShioriRadius.pillBorder,
                      border: Border.all(
                        color: color != null
                            ? color!.withValues(alpha: 0.45)
                            : colors.borderGold,
                        width: 1.0,
                      ),
                      boxShadow: ShioriShadows.softForest(colors),
                    ),
                    child: Text(
                      trimmedLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: typography.rubric.copyWith(
                        color: color ?? colors.primary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8.0),
                Expanded(
                  child: ExcludeSemantics(
                    child: CustomPaint(
                      size: Size(double.infinity, height),
                      painter: _WaveSpanPainter(
                        amplitude: amplitude,
                        wavelength: wavelength,
                        lineColor: effectiveLine,
                        nodeColor: effectiveNode,
                        stamenColor: effectiveStamen,
                        leafColor: effectiveLeaf,
                        phase: math.pi,
                        drawRightCurl: false,
                        drawLeftCurl: true,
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
              nodeColor: effectiveNode,
              stamenColor: effectiveStamen,
              leafColor: effectiveLeaf,
              petalColor: effectivePetal,
              centerFillColor: colors.surfaceElevated,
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
    required this.nodeColor,
    required this.stamenColor,
    required this.leafColor,
    required this.petalColor,
    required this.centerFillColor,
    required this.showBlossom,
  });

  final double amplitude;
  final double wavelength;
  final Color lineColor;
  final Color nodeColor;
  final Color stamenColor;
  final Color leafColor;
  final Color petalColor;
  final Color centerFillColor;
  final bool showBlossom;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 4.0 || size.height <= 2.0) return;

    final double centerY = size.height * 0.5;
    final double safeAmp = amplitude.clamp(
      0.0,
      math.max(0.0, (size.height - 6.0) * 0.5),
    );
    final double safeWave = wavelength > 16.0 ? wavelength : 120.0;

    final Path wave = buildSinusoidalVinePath(
      width: size.width,
      centerY: centerY,
      amplitude: safeAmp,
      wavelength: safeWave,
    );

    // Whisper-elegant sinusoidal vine with a subtle airy halo.
    canvas
      ..drawPath(
        wave,
        Paint()
          ..color = lineColor.withValues(alpha: lineColor.a * 0.28)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..strokeCap = StrokeCap.round,
      )
      ..drawPath(
        wave,
        Paint()
          ..color = lineColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0
          ..strokeCap = StrokeCap.round,
      );

    final double omega = (2.0 * math.pi) / safeWave;
    final double halfWave = safeWave * 0.5;
    final double centerX = size.width * 0.5;
    final double blossomClear = showBlossom ? math.min(size.height * 0.9, 22.0) : 0.0;

    // Delicate alternating primary & leaf dewdrop buds at peaks and troughs.
    int nodeIndex = 0;
    for (double x = safeWave * 0.25; x < size.width - 8.0; x += halfWave) {
      if (showBlossom && (x - centerX).abs() < blossomClear) {
        nodeIndex++;
        continue;
      }
      final double y = centerY + safeAmp * math.sin(x * omega);
      final bool isAccent = nodeIndex.isEven;
      final Color dotColor = isAccent ? nodeColor : leafColor.withValues(alpha: 0.62);
      final double dir = math.sin(x * omega) >= 0 ? 1.0 : -1.0;

      // Tiny companion leaf bud sprouting gently from alternate troughs.
      if (!isAccent && size.height >= 14.0) {
        final Path leaf = buildNouveauLeafPath(
          base: Offset(x, y),
          tip: Offset(x + 9.0, y - dir * math.min(6.5, size.height * 0.28)),
          widthFactor: 0.44,
          curveOffset: dir * 0.12,
        );
        canvas
          ..drawPath(
            leaf,
            Paint()
              ..color = leafColor.withValues(alpha: 0.20)
              ..style = PaintingStyle.fill,
          )
          ..drawPath(
            leaf,
            Paint()
              ..color = leafColor.withValues(alpha: 0.48)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 0.65,
          );
      }

      canvas
        ..drawCircle(
          Offset(x, y),
          isAccent ? 2.1 : 1.9,
          Paint()
            ..color = dotColor
            ..style = PaintingStyle.fill,
        )
        ..drawCircle(
          Offset(x, y),
          isAccent ? 3.8 : 3.4,
          Paint()
            ..color = dotColor.withValues(alpha: dotColor.a * 0.36)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.7,
        );
      nodeIndex++;
    }

    if (showBlossom && size.width > 40.0) {
      final double outerR = (size.height * 0.42).clamp(5.5, 11.5);
      final Offset center = Offset(centerX, centerY);

      // Clear behind the rosette so the wave passes cleanly behind it.
      canvas.drawCircle(
        center,
        outerR * 0.96,
        Paint()
          ..color = centerFillColor.withValues(alpha: 0.94)
          ..style = PaintingStyle.fill,
      );

      final Path leftLeaf = buildNouveauLeafPath(
        base: center + Offset(-outerR * 0.6, 0.0),
        tip: center + Offset(-outerR * 1.9, -outerR * 0.35),
        widthFactor: 0.42,
        curveOffset: 0.14,
      );
      final Path rightLeaf = buildNouveauLeafPath(
        base: center + Offset(outerR * 0.6, 0.0),
        tip: center + Offset(outerR * 1.9, outerR * 0.35),
        widthFactor: 0.42,
        curveOffset: -0.14,
      );
      final Paint flankFill = Paint()
        ..color = leafColor.withValues(alpha: 0.24)
        ..style = PaintingStyle.fill;
      final Paint flankStroke = Paint()
        ..color = leafColor.withValues(alpha: 0.56)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.7;
      canvas
        ..drawPath(leftLeaf, flankFill)
        ..drawPath(leftLeaf, flankStroke)
        ..drawPath(rightLeaf, flankFill)
        ..drawPath(rightLeaf, flankStroke);

      final Path petals = buildBlossomPath(
        center: center,
        outerRadius: outerR,
        petals: 5,
        innerRadiusRatio: 0.32,
        petalWidthRatio: 0.62,
        rotation: -math.pi * 0.5,
      );
      canvas
        ..drawPath(
          petals,
          Paint()
            ..color = petalColor
            ..style = PaintingStyle.fill,
        )
        ..drawPath(
          petals,
          Paint()
            ..color = nodeColor
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.9,
        )
        ..drawCircle(
          center,
          outerR * 0.24,
          Paint()
            ..color = stamenColor
            ..style = PaintingStyle.fill,
        )
        ..drawCircle(
          center,
          outerR * 0.10,
          Paint()
            ..color = centerFillColor
            ..style = PaintingStyle.fill,
        );
    }
  }

  @override
  bool shouldRepaint(covariant _FullWaveDividerPainter oldDelegate) {
    return oldDelegate.amplitude != amplitude ||
        oldDelegate.wavelength != wavelength ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.nodeColor != nodeColor ||
        oldDelegate.stamenColor != stamenColor ||
        oldDelegate.leafColor != leafColor ||
        oldDelegate.petalColor != petalColor ||
        oldDelegate.centerFillColor != centerFillColor ||
        oldDelegate.showBlossom != showBlossom;
  }
}

class _WaveSpanPainter extends CustomPainter {
  const _WaveSpanPainter({
    required this.amplitude,
    required this.wavelength,
    required this.lineColor,
    required this.nodeColor,
    required this.stamenColor,
    required this.leafColor,
    required this.phase,
    required this.drawRightCurl,
    required this.drawLeftCurl,
  });

  final double amplitude;
  final double wavelength;
  final Color lineColor;
  final Color nodeColor;
  final Color stamenColor;
  final Color leafColor;
  final double phase;
  final bool drawRightCurl;
  final bool drawLeftCurl;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 4.0 || size.height <= 2.0) return;

    final double centerY = size.height * 0.5;
    final double safeAmp = amplitude.clamp(
      0.0,
      math.max(0.0, (size.height - 8.0) * 0.45),
    );
    final double safeWave = wavelength > 16.0 ? wavelength : 120.0;
    final double curlReserve = (drawRightCurl || drawLeftCurl) ? 14.0 : 0.0;
    final double waveW = math.max(0.0, size.width - curlReserve);
    final double startX = drawLeftCurl ? curlReserve : 0.0;

    if (waveW > 2.0) {
      final Path wave = buildSinusoidalVinePath(
        width: waveW,
        centerY: centerY,
        amplitude: safeAmp,
        wavelength: safeWave,
        phase: phase,
        startX: startX,
      );
      canvas.drawPath(
        wave,
        Paint()
          ..color = lineColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0
          ..strokeCap = StrokeCap.round,
      );

      final double omega = (2.0 * math.pi) / safeWave;
      final double halfWave = safeWave * 0.5;
      int i = 0;
      for (double x = startX + safeWave * 0.25; x < startX + waveW - 8.0; x += halfWave) {
        final double y = centerY + safeAmp * math.sin((x - startX) * omega + phase);
        canvas.drawCircle(
          Offset(x, y),
          1.8,
          Paint()
            ..color = i.isEven ? nodeColor : leafColor.withValues(alpha: 0.62)
            ..style = PaintingStyle.fill,
        );
        i++;
      }
    }

    // Flanking tiny leaf curls pointing gracefully toward the cartouche.
    final Paint leafFill = Paint()
      ..color = leafColor.withValues(alpha: 0.22)
      ..style = PaintingStyle.fill;
    final Paint leafStroke = Paint()
      ..color = leafColor.withValues(alpha: 0.52)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7;

    if (drawRightCurl) {
      final Offset tip = Offset(size.width, centerY);
      final Path upperLeaf = buildNouveauLeafPath(
        base: tip + const Offset(-13.0, 0.0),
        tip: tip + const Offset(-2.0, -5.5),
        widthFactor: 0.45,
        curveOffset: 0.14,
      );
      final Path lowerLeaf = buildNouveauLeafPath(
        base: tip + const Offset(-13.0, 0.0),
        tip: tip + const Offset(-2.0, 5.5),
        widthFactor: 0.45,
        curveOffset: -0.14,
      );
      canvas
        ..drawPath(upperLeaf, leafFill)
        ..drawPath(upperLeaf, leafStroke)
        ..drawPath(lowerLeaf, leafFill)
        ..drawPath(lowerLeaf, leafStroke)
        ..drawCircle(
          tip + const Offset(-1.5, 0.0),
          1.6,
          Paint()..color = stamenColor,
        );
    }

    if (drawLeftCurl) {
      final Offset tip = Offset(0.0, centerY);
      final Path upperLeaf = buildNouveauLeafPath(
        base: tip + const Offset(13.0, 0.0),
        tip: tip + const Offset(2.0, -5.5),
        widthFactor: 0.45,
        curveOffset: -0.14,
      );
      final Path lowerLeaf = buildNouveauLeafPath(
        base: tip + const Offset(13.0, 0.0),
        tip: tip + const Offset(2.0, 5.5),
        widthFactor: 0.45,
        curveOffset: 0.14,
      );
      canvas
        ..drawPath(upperLeaf, leafFill)
        ..drawPath(upperLeaf, leafStroke)
        ..drawPath(lowerLeaf, leafFill)
        ..drawPath(lowerLeaf, leafStroke)
        ..drawCircle(
          tip + const Offset(1.5, 0.0),
          1.6,
          Paint()..color = stamenColor,
        );
    }
  }

  @override
  bool shouldRepaint(covariant _WaveSpanPainter oldDelegate) {
    return oldDelegate.amplitude != amplitude ||
        oldDelegate.wavelength != wavelength ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.nodeColor != nodeColor ||
        oldDelegate.stamenColor != stamenColor ||
        oldDelegate.leafColor != leafColor ||
        oldDelegate.phase != phase ||
        oldDelegate.drawRightCurl != drawRightCurl ||
        oldDelegate.drawLeftCurl != drawLeftCurl;
  }
}
