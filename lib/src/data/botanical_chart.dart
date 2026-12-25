import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../shapes/shapes_barrel.dart';
import '../theme/theme_barrel.dart';

/// Immutable datum rendered by [ShioriBotanicalChart].
@immutable
class ShioriChartPoint {
  const ShioriChartPoint({
    required this.label,
    required this.value,
    this.detail,
  });

  /// X-axis category label (e.g., month, chapter, or season).
  final String label;

  /// Numeric vertical value plotted on the spline curve.
  final double value;

  /// Optional extra annotation displayed inside the parchment tooltip.
  final String? detail;
}

String _defaultNumberFormat(double value) {
  if ((value - value.roundToDouble()).abs() < 0.05) {
    return value.round().toString();
  }
  return value.toStringAsFixed(1);
}

/// Smooth Catmull-Rom botanical area chart featuring gilded spline strokes,
/// wisteria-to-transparent vertical wash, wavy golden baseline guides, serif
/// axis ticks, optional secondary series, and interactive blossom tooltips.
class ShioriBotanicalChart extends StatefulWidget {
  const ShioriBotanicalChart({
    super.key,
    required this.data,
    this.secondaryData,
    this.height = 240.0,
    this.lineColor,
    this.fillColor,
    this.secondaryLineColor,
    this.secondaryFillColor,
    this.yTickCount = 4,
    this.valueFormatter,
    this.primaryLabel,
    this.secondaryLabel,
    this.showLegend,
    this.onPointSelected,
    this.semanticLabel,
  });

  /// Primary data series plotted with the gilded spline and wisteria wash.
  final List<ShioriChartPoint> data;

  /// Optional secondary comparison series plotted in sage leaf ink.
  final List<ShioriChartPoint>? secondaryData;

  /// Total plot height including axes in logical pixels (defaults to `240.0`).
  final double height;

  /// Primary spline stroke color (defaults to `colors.gold`).
  final Color? lineColor;

  /// Primary vertical gradient wash pigment (defaults to `colors.wisteria`).
  final Color? fillColor;

  /// Secondary spline stroke color (defaults to `colors.leaf`).
  final Color? secondaryLineColor;

  /// Secondary vertical gradient wash pigment (defaults to `colors.leaf`).
  final Color? secondaryFillColor;

  /// Number of wavy horizontal baseline ticks along the Y axis.
  final int yTickCount;

  /// Formats numeric tick labels and tooltip values.
  final String Function(double value)? valueFormatter;

  /// Optional legend name for [data].
  final String? primaryLabel;

  /// Optional legend name for [secondaryData].
  final String? secondaryLabel;

  /// Explicitly shows or hides the top dewdrop legend.
  ///
  /// Defaults to `true` when [primaryLabel] or [secondaryLabel] is provided.
  final bool? showLegend;

  /// Invoked when the user taps a datum point.
  final ValueChanged<int>? onPointSelected;

  /// Optional screen-reader summary of the chart.
  final String? semanticLabel;

  @override
  State<ShioriBotanicalChart> createState() => _ShioriBotanicalChartState();
}

class _ShioriBotanicalChartState extends State<ShioriBotanicalChart>
    with SingleTickerProviderStateMixin {
  late final AnimationController _unfurlController;
  late final CurvedAnimation _unfurlCurve;
  int? _activeIndex;
  bool _hasStarted = false;

  static const double _leftMargin = 46.0;
  static const double _rightMargin = 18.0;
  static const double _topMargin = 20.0;
  static const double _bottomMargin = 32.0;

  @override
  void initState() {
    super.initState();
    _unfurlController = AnimationController(
      vsync: this,
      duration: ShioriMotion.bloomDuration,
    );
    _unfurlCurve = CurvedAnimation(
      parent: _unfurlController,
      curve: ShioriMotion.unfurlCurve,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final Duration resolved = ShioriMotion.resolveDuration(
      context,
      ShioriMotion.bloomDuration,
    );
    _unfurlController.duration = resolved;
    if (!_hasStarted) {
      _hasStarted = true;
      if (resolved == Duration.zero) {
        _unfurlController.value = 1.0;
      } else {
        _unfurlController.forward(from: 0.0);
      }
    }
  }

  @override
  void didUpdateWidget(covariant ShioriBotanicalChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_activeIndex != null && _activeIndex! >= widget.data.length) {
      _activeIndex = null;
    }
  }

  @override
  void dispose() {
    _unfurlCurve.dispose();
    _unfurlController.dispose();
    super.dispose();
  }

  int? _nearestIndex(double localX, double width) {
    if (widget.data.isEmpty) return null;
    if (widget.data.length == 1) return 0;
    final double plotWidth = math.max(1.0, width - _leftMargin - _rightMargin);
    final double clamped = ((localX - _leftMargin) / plotWidth).clamp(0.0, 1.0);
    return (clamped * (widget.data.length - 1)).round().clamp(
      0,
      widget.data.length - 1,
    );
  }

  ({double minVal, double maxVal}) _computeBounds() {
    double minV = double.infinity;
    double maxV = double.negativeInfinity;
    for (final ShioriChartPoint p in widget.data) {
      if (p.value < minV) minV = p.value;
      if (p.value > maxV) maxV = p.value;
    }
    final List<ShioriChartPoint>? secondary = widget.secondaryData;
    if (secondary != null) {
      for (final ShioriChartPoint p in secondary) {
        if (p.value < minV) minV = p.value;
        if (p.value > maxV) maxV = p.value;
      }
    }
    if (!minV.isFinite || !maxV.isFinite) {
      return (minVal: 0.0, maxVal: 1.0);
    }
    // Anchor gently at zero when all data points are non-negative.
    if (minV >= 0.0) minV = 0.0;
    if ((maxV - minV).abs() < 1e-6) {
      maxV = minV + (minV.abs() > 1e-6 ? minV.abs() * 0.5 : 10.0);
    } else {
      maxV += (maxV - minV) * 0.12;
    }
    return (minVal: minV, maxVal: maxV);
  }

  List<Offset> _mapPoints(
    List<ShioriChartPoint> points,
    Rect plotRect,
    double minVal,
    double maxVal,
  ) {
    if (points.isEmpty) return const <Offset>[];
    final double range = math.max(1e-6, maxVal - minVal);
    if (points.length == 1) {
      final double norm = ((points.first.value - minVal) / range).clamp(0.0, 1.0);
      return <Offset>[
        Offset(plotRect.center.dx, plotRect.bottom - norm * plotRect.height),
      ];
    }
    final int last = points.length - 1;
    return List<Offset>.generate(points.length, (int i) {
      final double x = plotRect.left + (plotRect.width * i) / last;
      final double norm = ((points[i].value - minVal) / range).clamp(0.0, 1.0);
      final double y = plotRect.bottom - norm * plotRect.height;
      return Offset(x, y);
    });
  }

  @override
  Widget build(BuildContext context) {
    final ShioriColorScheme colors = context.shioriColors;
    final ShioriTypography text = context.shioriText;
    final String Function(double) format =
        widget.valueFormatter ?? _defaultNumberFormat;
    final Color primaryLine = widget.lineColor ?? colors.primary;
    final Color primaryFill = widget.fillColor ?? colors.primary;
    final Color secondaryLine = widget.secondaryLineColor ?? colors.wisteria;
    final Color secondaryFill = widget.secondaryFillColor ?? colors.wisteria;
    final bool displayLegend =
        widget.showLegend ??
        (widget.primaryLabel != null || widget.secondaryLabel != null);
    final Color tooltipBg = colors.surfaceElevated;
    final Color tooltipInk = shioriEnsureContrast(
      colors.ink,
      tooltipBg,
      minContrast: 4.5,
      preferLighter: colors.isDark,
    );

    final ({double minVal, double maxVal}) bounds = _computeBounds();

    final Widget chart = LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : 360.0;
        final double plotHeight = widget.height;
        final Rect plotRect = Rect.fromLTRB(
          _leftMargin,
          _topMargin,
          math.max(_leftMargin + 1.0, width - _rightMargin),
          math.max(_topMargin + 1.0, plotHeight - _bottomMargin),
        );
        final List<Offset> primaryCoords = _mapPoints(
          widget.data,
          plotRect,
          bounds.minVal,
          bounds.maxVal,
        );
        final List<Offset> secondaryCoords = widget.secondaryData != null
            ? _mapPoints(
                widget.secondaryData!,
                plotRect,
                bounds.minVal,
                bounds.maxVal,
              )
            : const <Offset>[];

        final int? activeIdx = _activeIndex;
        final bool hasTooltip =
            activeIdx != null &&
            activeIdx >= 0 &&
            activeIdx < widget.data.length &&
            activeIdx < primaryCoords.length;

        return MouseRegion(
          onHover: (PointerEvent event) {
            final int? idx = _nearestIndex(event.localPosition.dx, width);
            if (idx != _activeIndex) setState(() => _activeIndex = idx);
          },
          onExit: (_) {
            if (_activeIndex != null) setState(() => _activeIndex = null);
          },
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (TapDownDetails details) {
              final int? idx = _nearestIndex(details.localPosition.dx, width);
              if (idx != null) {
                setState(() => _activeIndex = idx);
                widget.onPointSelected?.call(idx);
              }
            },
            child: SizedBox(
              width: width,
              height: plotHeight,
              child: Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  Positioned.fill(
                    child: AnimatedBuilder(
                      animation: _unfurlCurve,
                      builder: (BuildContext context, Widget? _) {
                        return CustomPaint(
                          painter: _BotanicalChartPainter(
                            plotRect: plotRect,
                            primaryCoords: primaryCoords,
                            secondaryCoords: secondaryCoords,
                            primaryLabels: widget.data
                                .map((ShioriChartPoint p) => p.label)
                                .toList(),
                            minVal: bounds.minVal,
                            maxVal: bounds.maxVal,
                            yTickCount: math.max(2, widget.yTickCount),
                            formatter: format,
                            primaryLine: primaryLine,
                            primaryFill: primaryFill,
                            secondaryLine: secondaryLine,
                            secondaryFill: secondaryFill,
                            guideColor: colors.borderGold,
                            stamenColor: colors.gold,
                            dotCoreColor: colors.surface,
                            mutedInk: colors.inkSubtle,
                            isDark: colors.isDark,
                            labelStyle: text.captionItalic.copyWith(
                              fontSize: 11.5,
                              height: 1.15,
                              color: colors.inkSubtle,
                            ),
                            activeIndex: hasTooltip ? activeIdx : null,
                            progress: _unfurlCurve.value.clamp(0.0, 1.0),
                          ),
                        );
                      },
                    ),
                  ),
                  if (hasTooltip)
                    _buildTooltip(
                      point: widget.data[activeIdx],
                      secondaryPoint:
                          widget.secondaryData != null &&
                              activeIdx < widget.secondaryData!.length
                          ? widget.secondaryData![activeIdx]
                          : null,
                      anchor: primaryCoords[activeIdx],
                      chartWidth: width,
                      tooltipBg: tooltipBg,
                      tooltipInk: tooltipInk,
                      colors: colors,
                      text: text,
                      format: format,
                      primaryLine: primaryLine,
                      secondaryLine: secondaryLine,
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );

    return Semantics(
      container: true,
      label: widget.semanticLabel,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (displayLegend) ...<Widget>[
            Padding(
              padding: const EdgeInsets.only(bottom: ShioriSpacing.sm),
              child: Wrap(
                spacing: ShioriSpacing.md,
                runSpacing: ShioriSpacing.xs,
                children: <Widget>[
                  if (widget.primaryLabel != null)
                    _DewdropLegendItem(
                      label: widget.primaryLabel!,
                      color: primaryLine,
                    ),
                  if (widget.secondaryLabel != null &&
                      widget.secondaryData != null)
                    _DewdropLegendItem(
                      label: widget.secondaryLabel!,
                      color: secondaryLine,
                    ),
                ],
              ),
            ),
          ],
          chart,
        ],
      ),
    );
  }

  Widget _buildTooltip({
    required ShioriChartPoint point,
    required ShioriChartPoint? secondaryPoint,
    required Offset anchor,
    required double chartWidth,
    required Color tooltipBg,
    required Color tooltipInk,
    required ShioriColorScheme colors,
    required ShioriTypography text,
    required String Function(double) format,
    required Color primaryLine,
    required Color secondaryLine,
  }) {
    const double estimatedWidth = 148.0;
    final double clampedLeft = (anchor.dx - estimatedWidth * 0.5).clamp(
      8.0,
      math.max(8.0, chartWidth - estimatedWidth - 8.0),
    );
    final bool placeBelow = anchor.dy < 72.0;
    final double top = placeBelow ? anchor.dy + 16.0 : math.max(0.0, anchor.dy - 68.0);

    return Positioned(
      left: clampedLeft,
      top: top,
      child: IgnorePointer(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: 96.0,
            maxWidth: estimatedWidth,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: tooltipBg,
              borderRadius: ShioriRadius.petalBorder,
              border: Border.all(color: colors.borderGoldHover, width: 1.0),
              boxShadow: ShioriShadows.goldBloom(colors, intensity: 0.48),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 12.0,
                vertical: 8.0,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    point.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.rubric.copyWith(
                      fontSize: 10.5,
                      letterSpacing: 1.2,
                      color: colors.inkSubtle,
                    ),
                  ),
                  const SizedBox(height: 2.0),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      _DewdropDot(color: primaryLine, size: 7.0),
                      const SizedBox(width: 6.0),
                      Text(
                        format(point.value),
                        style: text.title.copyWith(
                          fontSize: 15.0,
                          color: tooltipInk,
                          height: 1.15,
                        ),
                      ),
                    ],
                  ),
                  if (secondaryPoint != null) ...<Widget>[
                    const SizedBox(height: 2.0),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        _DewdropDot(color: secondaryLine, size: 7.0),
                        const SizedBox(width: 6.0),
                        Text(
                          format(secondaryPoint.value),
                          style: text.bodySm.copyWith(
                            fontSize: 12.5,
                            color: colors.inkMuted,
                            height: 1.15,
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (point.detail != null &&
                      point.detail!.trim().isNotEmpty) ...<Widget>[
                    const SizedBox(height: 2.0),
                    Text(
                      point.detail!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.captionItalic.copyWith(
                        fontSize: 11.0,
                        color: colors.inkMuted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BotanicalChartPainter extends CustomPainter {
  const _BotanicalChartPainter({
    required this.plotRect,
    required this.primaryCoords,
    required this.secondaryCoords,
    required this.primaryLabels,
    required this.minVal,
    required this.maxVal,
    required this.yTickCount,
    required this.formatter,
    required this.primaryLine,
    required this.primaryFill,
    required this.secondaryLine,
    required this.secondaryFill,
    required this.guideColor,
    required this.stamenColor,
    required this.dotCoreColor,
    required this.mutedInk,
    required this.isDark,
    required this.labelStyle,
    required this.activeIndex,
    required this.progress,
  });

  final Rect plotRect;
  final List<Offset> primaryCoords;
  final List<Offset> secondaryCoords;
  final List<String> primaryLabels;
  final double minVal;
  final double maxVal;
  final int yTickCount;
  final String Function(double) formatter;
  final Color primaryLine;
  final Color primaryFill;
  final Color secondaryLine;
  final Color secondaryFill;
  final Color guideColor;
  final Color stamenColor;
  final Color dotCoreColor;
  final Color mutedInk;
  final bool isDark;
  final TextStyle labelStyle;
  final int? activeIndex;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Whisper-fine wavy baseline guides + Y-axis serif tick labels.
    final int intervals = yTickCount - 1;
    final Paint guidePaint = Paint()
      ..color = guideColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.85
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i <= intervals; i++) {
      final double frac = intervals == 0 ? 0.0 : i / intervals;
      final double y = plotRect.bottom - frac * plotRect.height;
      final Path waveGuide = buildSinusoidalVinePath(
        width: plotRect.width,
        startX: plotRect.left,
        centerY: y,
        amplitude: i == 0 ? 0.8 : 1.2,
        wavelength: 96.0,
        phase: i * 0.7,
      );
      canvas.drawPath(waveGuide, guidePaint);

      final double tickVal = minVal + frac * (maxVal - minVal);
      final TextPainter tp = TextPainter(
        text: TextSpan(text: formatter(tickVal), style: labelStyle),
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout(maxWidth: plotRect.left - 8.0);
      tp.paint(
        canvas,
        Offset(plotRect.left - tp.width - 8.0, y - tp.height * 0.5),
      );
    }

    // 2. X-axis category labels.
    final int count = primaryLabels.length;
    if (count > 0) {
      // Gently stride labels if chart is very dense.
      final int maxLabels = math.max(2, (plotRect.width / 54.0).floor());
      final int stride = count > maxLabels ? (count / maxLabels).ceil() : 1;
      for (int i = 0; i < count; i++) {
        if (i % stride != 0 && i != count - 1) continue;
        final double x = i < primaryCoords.length
            ? primaryCoords[i].dx
            : plotRect.left;
        final bool isHighlighted = activeIndex == i;
        final TextPainter tp = TextPainter(
          text: TextSpan(
            text: primaryLabels[i],
            style: isHighlighted
                ? labelStyle.copyWith(
                    color: primaryLine,
                    fontWeight: FontWeight.w600,
                  )
                : labelStyle,
          ),
          textDirection: TextDirection.ltr,
          maxLines: 1,
        )..layout(maxWidth: 68.0);
        final double dx = (x - tp.width * 0.5).clamp(
          plotRect.left - 6.0,
          math.max(plotRect.left, size.width - tp.width - 2.0),
        );
        tp.paint(canvas, Offset(dx, plotRect.bottom + 10.0));
      }
    }

    // 3. Unfurl clip region for Catmull-Rom curves.
    final double clipRight = plotRect.left + plotRect.width * progress + 12.0;
    canvas
      ..save()
      ..clipRect(
        Rect.fromLTRB(
          plotRect.left - 12.0,
          plotRect.top - 16.0,
          clipRight,
          plotRect.bottom + 12.0,
        ),
      );

    if (secondaryCoords.length >= 2) {
      _paintSeries(
        canvas,
        secondaryCoords,
        secondaryLine,
        secondaryFill,
        fillAlpha: isDark ? 0.14 : 0.11,
        strokeWidth: 1.65,
      );
    }

    if (primaryCoords.length >= 2) {
      _paintSeries(
        canvas,
        primaryCoords,
        primaryLine,
        primaryFill,
        fillAlpha: isDark ? 0.24 : 0.18,
        strokeWidth: 2.25,
      );
    } else if (primaryCoords.length == 1) {
      canvas.drawCircle(
        primaryCoords.first,
        4.0,
        Paint()..color = primaryLine,
      );
    }

    canvas.restore();

    // 4. Crisp ambient datum pearls when idle.
    for (int i = 0; i < primaryCoords.length; i++) {
      final Offset p = primaryCoords[i];
      if (p.dx > clipRight - 6.0) continue;
      if (i == activeIndex) continue;
      canvas
        ..drawCircle(
          p,
          3.2,
          Paint()
            ..color = primaryLine.withValues(alpha: 0.92)
            ..style = PaintingStyle.fill,
        )
        ..drawCircle(
          p,
          1.4,
          Paint()
            ..color = dotCoreColor
            ..style = PaintingStyle.fill,
        );
    }

    // 5. Interactive blossom data node & vertical drop stem.
    final int? idx = activeIndex;
    if (idx != null && idx >= 0 && idx < primaryCoords.length) {
      final Offset focus = primaryCoords[idx];
      canvas.drawLine(
        Offset(focus.dx, plotRect.top),
        Offset(focus.dx, plotRect.bottom),
        Paint()
          ..color = primaryLine.withValues(alpha: 0.34)
          ..strokeWidth = 1.0,
      );

      if (idx < secondaryCoords.length) {
        final Offset sec = secondaryCoords[idx];
        canvas
          ..drawCircle(
            sec,
            6.5,
            Paint()..color = secondaryLine.withValues(alpha: 0.22),
          )
          ..drawCircle(sec, 3.6, Paint()..color = secondaryLine);
      }

      _paintBlossomNode(canvas, focus, primaryLine);
    }
  }

  void _paintSeries(
    Canvas canvas,
    List<Offset> coords,
    Color strokeColor,
    Color washColor, {
    required double fillAlpha,
    required double strokeWidth,
  }) {
    final Path linePath = buildCatmullRomPath(coords, tension: 0.5);
    final Path areaPath = Path.from(linePath)
      ..lineTo(coords.last.dx, plotRect.bottom)
      ..lineTo(coords.first.dx, plotRect.bottom)
      ..close();

    canvas.drawPath(
      areaPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            washColor.withValues(alpha: fillAlpha),
            washColor.withValues(alpha: fillAlpha * 0.28),
            washColor.withValues(alpha: 0.0),
          ],
          stops: const <double>[0.0, 0.62, 1.0],
        ).createShader(plotRect)
        ..style = PaintingStyle.fill,
    );

    canvas.drawPath(
      linePath,
      Paint()
        ..color = strokeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  void _paintBlossomNode(Canvas canvas, Offset center, Color color) {
    canvas.drawCircle(
      center,
      14.0,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            color.withValues(alpha: isDark ? 0.36 : 0.26),
            secondaryLine.withValues(alpha: 0.14),
            color.withValues(alpha: 0.0),
          ],
          stops: const <double>[0.0, 0.54, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: 14.0)),
    );
    final Path blossom = buildBlossomPath(
      center: center,
      outerRadius: 8.0,
      petals: 5,
      innerRadiusRatio: 0.34,
      rotation: -math.pi / 2.0,
    );
    canvas
      ..drawPath(
        blossom,
        Paint()
          ..color = primaryFill.withValues(alpha: 0.26)
          ..style = PaintingStyle.fill,
      )
      ..drawPath(
        blossom,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.15,
      )
      ..drawCircle(
        center,
        2.3,
        Paint()
          ..color = stamenColor
          ..style = PaintingStyle.fill,
      );
  }

  @override
  bool shouldRepaint(covariant _BotanicalChartPainter oldDelegate) {
    return oldDelegate.plotRect != plotRect ||
        !_listEquals<Offset>(oldDelegate.primaryCoords, primaryCoords) ||
        !_listEquals<Offset>(oldDelegate.secondaryCoords, secondaryCoords) ||
        !_listEquals<String>(oldDelegate.primaryLabels, primaryLabels) ||
        oldDelegate.minVal != minVal ||
        oldDelegate.maxVal != maxVal ||
        oldDelegate.yTickCount != yTickCount ||
        oldDelegate.primaryLine != primaryLine ||
        oldDelegate.primaryFill != primaryFill ||
        oldDelegate.secondaryLine != secondaryLine ||
        oldDelegate.secondaryFill != secondaryFill ||
        oldDelegate.guideColor != guideColor ||
        oldDelegate.stamenColor != stamenColor ||
        oldDelegate.dotCoreColor != dotCoreColor ||
        oldDelegate.mutedInk != mutedInk ||
        oldDelegate.labelStyle != labelStyle ||
        oldDelegate.activeIndex != activeIndex ||
        oldDelegate.progress != progress ||
        oldDelegate.isDark != isDark;
  }
}

bool _listEquals<T>(List<T> a, List<T> b) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (int i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// Immutable slice descriptor for [ShioriProportionBar].
@immutable
class ShioriProportionSegment {
  const ShioriProportionSegment({
    required this.label,
    required this.value,
    this.color,
  });

  /// Segment legend name.
  final String label;

  /// Relative non-negative weight of this slice.
  final double value;

  /// Optional stained-glass pigment overriding the botanical palette cycle.
  final Color? color;
}

/// Multi-segment `999px` capsule stained-glass proportion bar bordered in
/// antique gold with delicate vertical divider seams and an optional dewdrop
/// legend below.
class ShioriProportionBar extends StatelessWidget {
  const ShioriProportionBar({
    super.key,
    required this.segments,
    this.height = 18.0,
    this.showLegend = true,
    this.showPercentages = true,
    this.valueFormatter,
    this.semanticLabel,
  });

  /// Ordered slices displayed across the stained-glass capsule.
  final List<ShioriProportionSegment> segments;

  /// Capsule thickness in logical pixels (defaults to `18.0`).
  final double height;

  /// Whether to render a wrap of dewdrop legend swatches beneath the bar.
  final bool showLegend;

  /// Shows computed percentage beside each legend label when `true`.
  final bool showPercentages;

  /// Optional custom formatter for segment values when [showPercentages] is
  /// `false`.
  final String Function(double value)? valueFormatter;

  /// Optional accessibility description of the bar.
  final String? semanticLabel;

  Color _defaultSegmentColor(ShioriColorScheme colors, int index) {
    final List<Color> palette = <Color>[
      colors.primary,
      colors.wisteria,
      colors.leaf,
      colors.gold,
      colors.springBud,
      colors.error,
    ];
    return palette[index % palette.length];
  }

  @override
  Widget build(BuildContext context) {
    final ShioriColorScheme colors = context.shioriColors;
    final ShioriTypography text = context.shioriText;
    final List<({ShioriProportionSegment segment, Color color, double value})>
    resolved =
        <({ShioriProportionSegment segment, Color color, double value})>[];
    double total = 0.0;
    for (int i = 0; i < segments.length; i++) {
      final double v = math.max(0.0, segments[i].value);
      resolved.add((
        segment: segments[i],
        color: segments[i].color ?? _defaultSegmentColor(colors, i),
        value: v,
      ));
      total += v;
    }

    final Widget bar = SizedBox(
      height: height,
      width: double.infinity,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: ShioriRadius.pillBorder,
          color: colors.surfaceAlcove,
          border: Border.all(color: colors.borderGold, width: 1.0),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: colors.auraForest.withValues(
                alpha: colors.auraForest.a * 0.45,
              ),
              blurRadius: 8.0,
              offset: const Offset(0.0, 2.0),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: ShioriRadius.pillBorder,
          child: total <= 1e-6
              ? const SizedBox.expand()
              : CustomPaint(
                  painter: _StainedGlassBarPainter(
                    segments: resolved
                        .map((item) => (color: item.color, fraction: item.value / total))
                        .toList(),
                    seamColor: colors.surface.withValues(alpha: 0.85),
                  ),
                ),
        ),
      ),
    );

    final String Function(double) format =
        valueFormatter ?? _defaultNumberFormat;

    return Semantics(
      container: true,
      label: semanticLabel,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          bar,
          if (showLegend && resolved.isNotEmpty) ...<Widget>[
            const SizedBox(height: ShioriSpacing.sm + 4.0),
            Wrap(
              spacing: ShioriSpacing.md,
              runSpacing: ShioriSpacing.sm,
              children: <Widget>[
                for (final item in resolved)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: <Widget>[
                      _DewdropDot(color: item.color, size: 9.0),
                      const SizedBox(width: 6.0),
                      Text(
                        item.segment.label,
                        style: text.bodySm.copyWith(
                          fontSize: 13.0,
                          height: 1.2,
                          color: colors.ink,
                        ),
                      ),
                      const SizedBox(width: 4.0),
                      Text(
                        showPercentages
                            ? '${total > 1e-6 ? ((item.value / total) * 100.0).round() : 0}%'
                            : format(item.value),
                        style: text.captionItalic.copyWith(
                          fontSize: 12.0,
                          height: 1.2,
                          color: colors.inkSubtle,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _StainedGlassBarPainter extends CustomPainter {
  const _StainedGlassBarPainter({
    required this.segments,
    required this.seamColor,
  });

  final List<({Color color, double fraction})> segments;
  final Color seamColor;

  @override
  void paint(Canvas canvas, Size size) {
    double cursorX = 0.0;
    final Paint seamPaint = Paint()
      ..color = seamColor
      ..strokeWidth = 1.25;

    for (int i = 0; i < segments.length; i++) {
      final ({Color color, double fraction}) seg = segments[i];
      if (seg.fraction <= 1e-5) continue;
      final double segW = i == segments.length - 1
          ? math.max(0.0, size.width - cursorX)
          : size.width * seg.fraction;
      final Rect rect = Rect.fromLTWH(cursorX, 0.0, segW, size.height);

      // Clean luminous top-lit stained-glass sheen across each vibrant pane.
      final Color highlight =
          Color.lerp(seg.color, const Color(0xFFFFFFFF), 0.22) ?? seg.color;
      final Color shade =
          Color.lerp(seg.color, const Color(0xFF0B1220), 0.08) ?? seg.color;
      canvas.drawRect(
        rect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[highlight, seg.color, shade],
            stops: const <double>[0.0, 0.45, 1.0],
          ).createShader(rect),
      );

      if (i > 0 && cursorX > 1.0) {
        canvas.drawLine(
          Offset(cursorX, 0.0),
          Offset(cursorX, size.height),
          seamPaint,
        );
      }
      cursorX += segW;
    }
  }

  @override
  bool shouldRepaint(covariant _StainedGlassBarPainter oldDelegate) {
    return oldDelegate.seamColor != seamColor ||
        !_listEquals<({Color color, double fraction})>(
          oldDelegate.segments,
          segments,
        );
  }
}

class _DewdropLegendItem extends StatelessWidget {
  const _DewdropLegendItem({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final ShioriTypography text = context.shioriText;
    final ShioriColorScheme colors = context.shioriColors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        _DewdropDot(color: color, size: 8.5),
        const SizedBox(width: 6.0),
        Text(
          label,
          style: text.captionItalic.copyWith(
            fontSize: 12.5,
            height: 1.2,
            color: colors.inkMuted,
          ),
        ),
      ],
    );
  }
}

class _DewdropDot extends StatelessWidget {
  const _DewdropDot({required this.color, this.size = 8.0});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: _DewdropPainter(color: color)),
    );
  }
}

class _DewdropPainter extends CustomPainter {
  const _DewdropPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Path drop = Path()
      ..moveTo(w * 0.5, 0.0)
      ..cubicTo(w * 0.85, h * 0.36, w, h * 0.62, w * 0.5, h)
      ..cubicTo(0.0, h * 0.62, w * 0.15, h * 0.36, w * 0.5, 0.0)
      ..close();
    canvas.drawPath(
      drop,
      Paint()
        ..color = color
        ..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(covariant _DewdropPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
