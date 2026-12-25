import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/widgets.dart';

import '../theme/motion.dart';
import '../theme/palette.dart';
import '../theme/shapes.dart';
import '../theme/theme.dart';

/// Formats a numeric chart value for axis ticks and hover tooltips.
typedef ShioriChartValueFormatter = String Function(double value);

/// A single named data series rendered inside [ShioriLineChart].
@immutable
class ShioriChartSeries {
  const ShioriChartSeries({
    required this.name,
    required this.values,
    this.color,
    this.fillArea = true,
    this.dashed = false,
    this.strokeWidth = 2.2,
  });

  /// Display label shown in the legend and tooltip.
  final String name;

  /// Ordered numeric observations along the horizontal axis.
  final List<double> values;

  /// Optional explicit series color. Falls back to the active theme palette.
  final Color? color;

  /// Whether to render a soft vertical gradient fill beneath the spline.
  final bool fillArea;

  /// Whether to draw the series line with clean editorial dashes.
  final bool dashed;

  /// Stroke width in logical pixels.
  final double strokeWidth;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ShioriChartSeries) return false;
    if (name != other.name ||
        color != other.color ||
        fillArea != other.fillArea ||
        dashed != other.dashed ||
        strokeWidth != other.strokeWidth ||
        values.length != other.values.length) {
      return false;
    }
    for (var i = 0; i < values.length; i++) {
      if (values[i] != other.values[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(
    name,
    Object.hashAll(values),
    color,
    fillArea,
    dashed,
    strokeWidth,
  );
}

/// Editorial multi-series line chart with monotone cubic Hermite splines,
/// soft gradient area fills, dashed gridlines, finite sweep-in motion,
/// interactive legend isolation, and pointer crosshair tooltips.
class ShioriLineChart extends StatefulWidget {
  const ShioriLineChart({
    super.key,
    required this.series,
    this.labels = const <String>[],
    this.height = 220,
    this.showGrid = true,
    this.showLegend = true,
    this.interactive = true,
    this.valueFormatter,
    this.title,
    this.subtitle,
  });

  final List<ShioriChartSeries> series;
  final List<String> labels;
  final double height;
  final bool showGrid;
  final bool showLegend;
  final bool interactive;
  final ShioriChartValueFormatter? valueFormatter;
  final String? title;
  final String? subtitle;

  @override
  State<ShioriLineChart> createState() => _ShioriLineChartState();
}

class _ShioriLineChartState extends State<ShioriLineChart>
    with SingleTickerProviderStateMixin {
  late final AnimationController _revealController;
  late final Animation<double> _revealAnimation;
  bool _hasStartedReveal = false;

  int? _hoverIndex;
  int? _hoveredLegendIndex;
  final Set<int> _hiddenSeries = <int>{};

  @override
  void initState() {
    super.initState();
    _revealController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _revealAnimation = CurvedAnimation(
      parent: _revealController,
      curve: ShioriEasing.emphasizedDecelerate,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_hasStartedReveal) {
      _hasStartedReveal = true;
      if (context.animationsDisabled) {
        _revealController.value = 1.0;
      } else {
        _revealController.duration = context.motionDuration(
          const Duration(milliseconds: 700),
        );
        _revealController.forward();
      }
    }
  }

  @override
  void didUpdateWidget(covariant ShioriLineChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.series.length != widget.series.length) {
      _hiddenSeries.removeWhere((index) => index >= widget.series.length);
      _hoveredLegendIndex = null;
    }
    if (!widget.interactive && _hoverIndex != null) {
      _hoverIndex = null;
    }
    final maxPoints = _maxPointCount(widget.series);
    if (_hoverIndex != null && _hoverIndex! >= maxPoints) {
      _hoverIndex = maxPoints > 0 ? maxPoints - 1 : null;
    }
  }

  @override
  void dispose() {
    _revealController.dispose();
    super.dispose();
  }

  List<Color> _palette(ShioriColorScheme colors) => <Color>[
    colors.primary,
    colors.secondary,
    colors.info,
    colors.success,
    colors.warning,
    colors.destructive,
  ];

  Color _seriesColor(int index, ShioriColorScheme colors) {
    final explicit = widget.series[index].color;
    if (explicit != null) return explicit;
    final palette = _palette(colors);
    return palette[index % palette.length];
  }

  void _toggleSeries(int index) {
    if (widget.series.length <= 1) return;
    setState(() {
      if (_hiddenSeries.contains(index)) {
        _hiddenSeries.remove(index);
      } else if (_hiddenSeries.length < widget.series.length - 1) {
        _hiddenSeries.add(index);
      }
    });
  }

  void _updateHover(Offset localPos, Rect plotRect, int maxPoints) {
    if (!widget.interactive || maxPoints <= 0) return;
    if (localPos.dx < plotRect.left - 12 || localPos.dx > plotRect.right + 12) {
      return;
    }
    final clampedX = localPos.dx.clamp(plotRect.left, plotRect.right);
    final int nextIndex;
    if (maxPoints == 1 || plotRect.width <= 0) {
      nextIndex = 0;
    } else {
      final ratio = (clampedX - plotRect.left) / plotRect.width;
      nextIndex = (ratio * (maxPoints - 1)).round().clamp(0, maxPoints - 1);
    }
    if (nextIndex != _hoverIndex) {
      setState(() => _hoverIndex = nextIndex);
    }
  }

  void _clearHover() {
    if (_hoverIndex != null) {
      setState(() => _hoverIndex = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.shioriText;
    final maxPoints = _maxPointCount(widget.series);
    final hasHeader =
        widget.title != null ||
        widget.subtitle != null ||
        (widget.showLegend && widget.series.isNotEmpty);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (hasHeader) ...<Widget>[
          _buildHeader(colors),
          const SizedBox(height: 16),
        ],
        SizedBox(
          height: widget.height,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth.isFinite
                  ? constraints.maxWidth
                  : 360.0;
              final height = constraints.maxHeight.isFinite
                  ? constraints.maxHeight
                  : widget.height;

              final visibleIndices = <int>[
                for (var i = 0; i < widget.series.length; i++)
                  if (!_hiddenSeries.contains(i)) i,
              ];
              final axisInfo = _computeYAxis(
                widget.series,
                visibleIndices,
                widget.valueFormatter,
                text.monoSmall,
              );
              final labelGutter = widget.labels.isEmpty ? 12.0 : 26.0;
              final leftGutter = axisInfo.gutterWidth;
              const topPad = 14.0;
              const rightPad = 12.0;

              final plotRect = Rect.fromLTRB(
                leftGutter,
                topPad,
                math.max(leftGutter + 1, width - rightPad),
                math.max(topPad + 1, height - labelGutter),
              );

              final resolvedColors = <Color>[
                for (var i = 0; i < widget.series.length; i++)
                  _seriesColor(i, colors),
              ];

              final chartCanvas = AnimatedBuilder(
                animation: _revealAnimation,
                builder: (context, _) {
                  return CustomPaint(
                    size: Size(width, height),
                    painter: _ShioriLineChartPainter(
                      series: widget.series,
                      seriesColors: resolvedColors,
                      visibleIndices: visibleIndices,
                      labels: widget.labels,
                      axis: axisInfo,
                      plotRect: plotRect,
                      maxPoints: maxPoints,
                      progress: _revealAnimation.value,
                      hoverIndex: widget.interactive ? _hoverIndex : null,
                      focusedSeriesIndex: _hoveredLegendIndex,
                      showGrid: widget.showGrid,
                      colors: colors,
                      tickStyle: text.monoSmall.copyWith(
                        fontSize: 10.5,
                        color: colors.faintForeground,
                      ),
                      axisLabelStyle: text.monoSmall.copyWith(
                        fontSize: 10.5,
                        color: colors.faintForeground,
                      ),
                      emptyStyle: text.bodySmall.copyWith(
                        color: colors.faintForeground,
                      ),
                    ),
                  );
                },
              );

              final interactiveCanvas = widget.interactive && maxPoints > 0
                  ? MouseRegion(
                      cursor: SystemMouseCursors.precise,
                      onHover: (event) =>
                          _updateHover(event.localPosition, plotRect, maxPoints),
                      onExit: (_) => _clearHover(),
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTapDown: (details) =>
                            _updateHover(details.localPosition, plotRect, maxPoints),
                        onHorizontalDragStart: (details) =>
                            _updateHover(details.localPosition, plotRect, maxPoints),
                        onHorizontalDragUpdate: (details) =>
                            _updateHover(details.localPosition, plotRect, maxPoints),
                        onHorizontalDragEnd: (_) => _clearHover(),
                        child: chartCanvas,
                      ),
                    )
                  : chartCanvas;

              final activeIndex = widget.interactive ? _hoverIndex : null;
              if (activeIndex == null || maxPoints == 0) {
                return interactiveCanvas;
              }

              final entries = <_TooltipEntry>[];
              double sumY = 0;
              var validCount = 0;
              for (final idx in visibleIndices) {
                final s = widget.series[idx];
                if (activeIndex < s.values.length) {
                  final val = s.values[activeIndex];
                  if (val.isFinite) {
                    entries.add(
                      _TooltipEntry(
                        name: s.name,
                        valueText: _formatTooltipValue(val, widget.valueFormatter),
                        color: resolvedColors[idx],
                      ),
                    );
                    sumY += _yForValue(val, axisInfo, plotRect);
                    validCount++;
                  }
                }
              }

              if (entries.isEmpty) {
                return interactiveCanvas;
              }

              final xPos = _xForIndex(activeIndex, maxPoints, plotRect);
              final anchorY = validCount > 0 ? sumY / validCount : plotRect.center.dy;
              final headerLabel = activeIndex < widget.labels.length
                  ? widget.labels[activeIndex]
                  : '#${activeIndex + 1}';

              return Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  interactiveCanvas,
                  _PositionedTooltip(
                    containerWidth: width,
                    containerHeight: height,
                    plotRect: plotRect,
                    anchorX: xPos,
                    anchorY: anchorY,
                    header: headerLabel,
                    entries: entries,
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildHeader(ShioriColorScheme colors) {
    final textTheme = context.shioriText;
    final hasTitle = widget.title != null || widget.subtitle != null;
    final legendWidget = widget.showLegend && widget.series.isNotEmpty
        ? Wrap(
            spacing: 14,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              for (var i = 0; i < widget.series.length; i++)
                _LegendItem(
                  name: widget.series[i].name,
                  color: _seriesColor(i, colors),
                  dashed: widget.series[i].dashed,
                  hidden: _hiddenSeries.contains(i),
                  dimmed:
                      _hoveredLegendIndex != null && _hoveredLegendIndex != i,
                  interactive: widget.interactive && widget.series.length > 1,
                  onHoverChanged: (hovering) {
                    setState(() {
                      if (hovering) {
                        _hoveredLegendIndex = i;
                      } else if (_hoveredLegendIndex == i) {
                        _hoveredLegendIndex = null;
                      }
                    });
                  },
                  onTap: () => _toggleSeries(i),
                ),
            ],
          )
        : null;

    if (!hasTitle && legendWidget != null) {
      return legendWidget;
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 460;
        final titleBlock = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (widget.title != null)
              Text(
                widget.title!,
                style: textTheme.headlineSmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            if (widget.subtitle != null) ...<Widget>[
              const SizedBox(height: 2),
              Text(
                widget.subtitle!,
                style: textTheme.bodySmall,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ],
        );

        if (legendWidget == null) return titleBlock;
        if (compact) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              titleBlock,
              const SizedBox(height: 10),
              legendWidget,
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            Expanded(child: titleBlock),
            const SizedBox(width: 16),
            Flexible(child: legendWidget),
          ],
        );
      },
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.name,
    required this.color,
    required this.dashed,
    required this.hidden,
    required this.dimmed,
    required this.interactive,
    required this.onHoverChanged,
    required this.onTap,
  });

  final String name;
  final Color color;
  final bool dashed;
  final bool hidden;
  final bool dimmed;
  final bool interactive;
  final ValueChanged<bool> onHoverChanged;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.shioriText;
    final effectiveOpacity = hidden ? 0.38 : (dimmed ? 0.48 : 1.0);

    final content = AnimatedOpacity(
      duration: context.motionDuration(const Duration(milliseconds: 160)),
      curve: ShioriEasing.standard,
      opacity: effectiveOpacity,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (dashed)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  width: 5,
                  height: 2.5,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: ShioriRadius.full,
                  ),
                ),
                const SizedBox(width: 2),
                Container(
                  width: 5,
                  height: 2.5,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: ShioriRadius.full,
                  ),
                ),
              ],
            )
          else
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: color.withValues(alpha: 0.25),
                    blurRadius: 4,
                  ),
                ],
              ),
            ),
          const SizedBox(width: 6),
          Text(
            name,
            style: text.labelMedium.copyWith(
              color: hidden ? colors.faintForeground : colors.mutedForeground,
              decoration:
                  hidden ? TextDecoration.lineThrough : TextDecoration.none,
            ),
          ),
        ],
      ),
    );

    if (!interactive) return content;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => onHoverChanged(true),
      onExit: (_) => onHoverChanged(false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: content,
        ),
      ),
    );
  }
}

class _TooltipEntry {
  const _TooltipEntry({
    required this.name,
    required this.valueText,
    required this.color,
  });

  final String name;
  final String valueText;
  final Color color;
}

class _PositionedTooltip extends StatelessWidget {
  const _PositionedTooltip({
    required this.containerWidth,
    required this.containerHeight,
    required this.plotRect,
    required this.anchorX,
    required this.anchorY,
    required this.header,
    required this.entries,
  });

  final double containerWidth;
  final double containerHeight;
  final Rect plotRect;
  final double anchorX;
  final double anchorY;
  final String header;
  final List<_TooltipEntry> entries;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.shioriText;

    final maxTooltipWidth = math.min(200.0, math.max(124.0, containerWidth * 0.56));
    final estimatedHeight = 32.0 + entries.length * 20.0;
    const gap = 14.0;

    final placeRight = anchorX + gap + maxTooltipWidth <= containerWidth - 4.0;
    final double maxLeft = math.max(4.0, containerWidth - maxTooltipWidth - 4.0);
    final double left = (placeRight
            ? anchorX + gap
            : anchorX - gap - maxTooltipWidth)
        .clamp(4.0, maxLeft)
        .toDouble();

    final double maxTop = math.max(4.0, containerHeight - estimatedHeight - 8.0);
    final double top = (anchorY - estimatedHeight * 0.5).clamp(4.0, maxTop).toDouble();

    return Positioned(
      left: left,
      top: top,
      child: IgnorePointer(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: 112,
            maxWidth: maxTooltipWidth,
          ),
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: colors.card.withValues(alpha: colors.isDark ? 0.94 : 0.97),
              shape: ShioriShape.sm(
                side: BorderSide(
                  color: colors.border.withValues(alpha: 0.9),
                  width: 1,
                ),
              ),
              shadows: ShioriShadows.panel(colors),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    header,
                    style: text.monoSmall.copyWith(
                      fontSize: 10.5,
                      color: colors.faintForeground,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 5),
                  for (var i = 0; i < entries.length; i++) ...<Widget>[
                    if (i > 0) const SizedBox(height: 3),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Container(
                          width: 6.5,
                          height: 6.5,
                          decoration: BoxDecoration(
                            color: entries[i].color,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            entries[i].name,
                            style: text.labelSmall.copyWith(
                              color: colors.mutedForeground,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          entries[i].valueText,
                          style: text.monoSmall.copyWith(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: colors.foreground,
                          ),
                        ),
                      ],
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

class _YAxisInfo {
  const _YAxisInfo({
    required this.min,
    required this.max,
    required this.ticks,
    required this.tickLabels,
    required this.gutterWidth,
  });

  final double min;
  final double max;
  final List<double> ticks;
  final List<String> tickLabels;
  final double gutterWidth;
}

class _ShioriLineChartPainter extends CustomPainter {
  const _ShioriLineChartPainter({
    required this.series,
    required this.seriesColors,
    required this.visibleIndices,
    required this.labels,
    required this.axis,
    required this.plotRect,
    required this.maxPoints,
    required this.progress,
    required this.hoverIndex,
    required this.focusedSeriesIndex,
    required this.showGrid,
    required this.colors,
    required this.tickStyle,
    required this.axisLabelStyle,
    required this.emptyStyle,
  });

  final List<ShioriChartSeries> series;
  final List<Color> seriesColors;
  final List<int> visibleIndices;
  final List<String> labels;
  final _YAxisInfo axis;
  final Rect plotRect;
  final int maxPoints;
  final double progress;
  final int? hoverIndex;
  final int? focusedSeriesIndex;
  final bool showGrid;
  final ShioriColorScheme colors;
  final TextStyle tickStyle;
  final TextStyle axisLabelStyle;
  final TextStyle emptyStyle;

  @override
  void paint(Canvas canvas, Size size) {
    if (plotRect.width <= 0 || plotRect.height <= 0) return;

    // 1. Horizontal dashed gridlines + Y-axis tabular ticks.
    final gridPaint = Paint()
      ..color = colors.border.withValues(alpha: colors.isDark ? 0.55 : 0.78)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    final baselinePaint = Paint()
      ..color = colors.border
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    for (var i = 0; i < axis.ticks.length; i++) {
      final tickVal = axis.ticks[i];
      final y = _yForValue(tickVal, axis, plotRect);
      final isBottom = i == 0;

      if (showGrid) {
        if (isBottom) {
          canvas.drawLine(
            Offset(plotRect.left, y),
            Offset(plotRect.right, y),
            baselinePaint,
          );
        } else {
          _drawDashedLine(
            canvas,
            Offset(plotRect.left, y),
            Offset(plotRect.right, y),
            gridPaint,
            dashLength: 4.0,
            gapLength: 4.5,
          );
        }
      }

      final tp = TextPainter(
        text: TextSpan(text: axis.tickLabels[i], style: tickStyle),
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout();
      tp.paint(
        canvas,
        Offset(
          math.max(0, plotRect.left - tp.width - 8),
          y - tp.height * 0.5,
        ),
      );
    }

    // 2. X-axis labels thinned cleanly to prevent overlap.
    if (labels.isNotEmpty) {
      _paintXAxisLabels(canvas);
    }

    // Empty state fallback inside the chart frame.
    if (maxPoints == 0 || visibleIndices.isEmpty) {
      final emptyPainter = TextPainter(
        text: TextSpan(text: '暂无数据', style: emptyStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      emptyPainter.paint(
        canvas,
        Offset(
          plotRect.center.dx - emptyPainter.width * 0.5,
          plotRect.center.dy - emptyPainter.height * 0.5,
        ),
      );
      return;
    }

    // 3. Finite sweep-in clip for spline curves & gradient area fills.
    final clampedProgress = progress.clamp(0.0, 1.0);
    canvas.save();
    canvas.clipRect(
      Rect.fromLTRB(
        plotRect.left - 8,
        plotRect.top - 12,
        plotRect.left - 8 + (plotRect.width + 16) * clampedProgress,
        plotRect.bottom + 12,
      ),
    );

    // Draw area fills first so overlapping lines remain razor sharp above fills.
    for (final idx in visibleIndices) {
      final s = series[idx];
      if (!s.fillArea) continue;
      final points = _extractSeriesPoints(s.values, maxPoints, axis, plotRect);
      if (points.length < 2) continue;

      final color = seriesColors[idx];
      final focusFactor =
          focusedSeriesIndex == null || focusedSeriesIndex == idx ? 1.0 : 0.25;
      final spline = _buildMonotoneSplinePath(points);
      final fillPath = Path.from(spline)
        ..lineTo(points.last.dx, plotRect.bottom)
        ..lineTo(points.first.dx, plotRect.bottom)
        ..close();

      final topAlpha = (colors.isDark ? 0.24 : 0.16) * focusFactor;
      final fillPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            color.withValues(alpha: topAlpha),
            color.withValues(alpha: topAlpha * 0.18),
            color.withValues(alpha: 0.0),
          ],
          stops: const <double>[0.0, 0.72, 1.0],
        ).createShader(plotRect);
      canvas.drawPath(fillPath, fillPaint);
    }

    // Draw spline strokes.
    for (final idx in visibleIndices) {
      final s = series[idx];
      final points = _extractSeriesPoints(s.values, maxPoints, axis, plotRect);
      if (points.isEmpty) continue;

      final color = seriesColors[idx];
      final isDimmed =
          focusedSeriesIndex != null && focusedSeriesIndex != idx;
      final effectiveColor = color.withValues(alpha: isDimmed ? 0.26 : 1.0);

      if (points.length == 1) {
        _drawDataDot(
          canvas,
          points.first,
          effectiveColor,
          radius: 4.5,
          haloRadius: 9.0,
        );
        continue;
      }

      final spline = _buildMonotoneSplinePath(points);
      final strokePaint = Paint()
        ..color = effectiveColor
        ..strokeWidth = isDimmed ? s.strokeWidth * 0.85 : s.strokeWidth
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;

      if (s.dashed) {
        _drawDashedPath(canvas, spline, strokePaint, dashLength: 6.5, gapLength: 5.0);
      } else {
        canvas.drawPath(spline, strokePaint);
      }

      // Quiet anchor dot on sparse datasets (<= 14 points).
      if (points.length <= 14 && hoverIndex == null) {
        for (final pt in points) {
          canvas.drawCircle(pt, s.strokeWidth + 1.1, Paint()..color = colors.card);
          canvas.drawCircle(pt, s.strokeWidth * 0.78, Paint()..color = effectiveColor);
        }
      }
    }

    canvas.restore();

    // 4. Interactive crosshair guide rule + glowing halo dots.
    final activeIdx = hoverIndex;
    if (activeIdx != null && activeIdx >= 0 && activeIdx < maxPoints) {
      final x = _xForIndex(activeIdx, maxPoints, plotRect);
      final guidePaint = Paint()
        ..color = colors.mutedForeground.withValues(alpha: colors.isDark ? 0.45 : 0.35)
        ..strokeWidth = 1.0
        ..style = PaintingStyle.stroke;
      _drawDashedLine(
        canvas,
        Offset(x, plotRect.top - 4),
        Offset(x, plotRect.bottom),
        guidePaint,
        dashLength: 3.0,
        gapLength: 3.5,
      );

      for (final idx in visibleIndices) {
        final s = series[idx];
        if (activeIdx >= s.values.length) continue;
        final val = s.values[activeIdx];
        if (!val.isFinite) continue;
        final y = _yForValue(val, axis, plotRect);
        _drawDataDot(
          canvas,
          Offset(x, y),
          seriesColors[idx],
          radius: 4.0,
          haloRadius: 9.5,
        );
      }
    }
  }

  void _paintXAxisLabels(Canvas canvas) {
    final count = maxPoints > 0 ? math.min(labels.length, maxPoints) : labels.length;
    if (count == 0) return;

    final painters = <TextPainter>[
      for (var i = 0; i < count; i++)
        TextPainter(
          text: TextSpan(text: labels[i], style: axisLabelStyle),
          textDirection: TextDirection.ltr,
          maxLines: 1,
        )..layout(),
    ];

    var maxLabelWidth = 0.0;
    for (final p in painters) {
      if (p.width > maxLabelWidth) maxLabelWidth = p.width;
    }

    final minSlot = math.max(36.0, maxLabelWidth + 14.0);
    final maxVisible = math.max(1, (plotRect.width / minSlot).floor());
    final step = math.max(1, ((count - 1) / math.max(1, maxVisible - 1)).ceil());
    final labelY = plotRect.bottom + 8.0;

    double lastRightEdge = -double.infinity;
    for (var i = 0; i < count; i++) {
      final isFirst = i == 0;
      final isLast = i == count - 1;
      final isTick = i % step == 0;
      if (!isFirst && !isLast && !isTick) continue;

      final tp = painters[i];
      final centerX = _xForIndex(i, maxPoints > 0 ? maxPoints : count, plotRect);
      double drawX = centerX - tp.width * 0.5;
      if (isFirst) {
        drawX = math.max(plotRect.left, drawX);
      } else if (isLast) {
        drawX = math.min(plotRect.right - tp.width, drawX);
      }

      if (!isLast && drawX < lastRightEdge + 8) continue;
      if (isLast && drawX < lastRightEdge + 8 && lastRightEdge > 0) {
        continue;
      }

      tp.paint(canvas, Offset(drawX, labelY));
      lastRightEdge = drawX + tp.width;
    }
  }

  void _drawDataDot(
    Canvas canvas,
    Offset center,
    Color color, {
    required double radius,
    required double haloRadius,
  }) {
    canvas.drawCircle(
      center,
      haloRadius,
      Paint()..color = color.withValues(alpha: colors.isDark ? 0.28 : 0.18),
    );
    canvas.drawCircle(
      center,
      radius + 1.4,
      Paint()..color = colors.card,
    );
    canvas.drawCircle(
      center,
      radius,
      Paint()..color = color,
    );
  }

  void _drawDashedLine(
    Canvas canvas,
    Offset start,
    Offset end,
    Paint paint, {
    required double dashLength,
    required double gapLength,
  }) {
    final dx = end.dx - start.dx;
    final dy = end.dy - start.dy;
    final distance = math.sqrt(dx * dx + dy * dy);
    if (distance <= 0) return;

    final ux = dx / distance;
    final uy = dy / distance;
    var walked = 0.0;
    while (walked < distance) {
      final segEnd = math.min(walked + dashLength, distance);
      canvas.drawLine(
        Offset(start.dx + ux * walked, start.dy + uy * walked),
        Offset(start.dx + ux * segEnd, start.dy + uy * segEnd),
        paint,
      );
      walked += dashLength + gapLength;
    }
  }

  void _drawDashedPath(
    Canvas canvas,
    Path source,
    Paint paint, {
    required double dashLength,
    required double gapLength,
  }) {
    final dashed = Path();
    for (final PathMetric metric in source.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = math.min(distance + dashLength, metric.length);
        dashed.addPath(metric.extractPath(distance, next), Offset.zero);
        distance += dashLength + gapLength;
      }
    }
    canvas.drawPath(dashed, paint);
  }

  @override
  bool shouldRepaint(covariant _ShioriLineChartPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.hoverIndex != hoverIndex ||
        oldDelegate.focusedSeriesIndex != focusedSeriesIndex ||
        oldDelegate.showGrid != showGrid ||
        oldDelegate.colors != colors ||
        oldDelegate.plotRect != plotRect ||
        oldDelegate.maxPoints != maxPoints ||
        oldDelegate.visibleIndices.length != visibleIndices.length ||
        oldDelegate.series != series;
  }
}

int _maxPointCount(List<ShioriChartSeries> series) {
  var maxLen = 0;
  for (final s in series) {
    if (s.values.length > maxLen) maxLen = s.values.length;
  }
  return maxLen;
}

double _xForIndex(int index, int count, Rect plotRect) {
  if (count <= 1) return plotRect.center.dx;
  return plotRect.left + (index / (count - 1)) * plotRect.width;
}

double _yForValue(double value, _YAxisInfo axis, Rect plotRect) {
  final span = axis.max - axis.min;
  if (span <= 0) return plotRect.center.dy;
  final ratio = ((value - axis.min) / span).clamp(0.0, 1.0);
  return plotRect.bottom - ratio * plotRect.height;
}

List<Offset> _extractSeriesPoints(
  List<double> values,
  int maxPoints,
  _YAxisInfo axis,
  Rect plotRect,
) {
  final points = <Offset>[];
  for (var i = 0; i < values.length; i++) {
    final v = values[i];
    if (!v.isFinite) continue;
    points.add(Offset(_xForIndex(i, maxPoints, plotRect), _yForValue(v, axis, plotRect)));
  }
  return points;
}

/// Builds a Fritsch–Carlson monotone cubic Hermite spline passing strictly
/// through every point without overshooting local extrema.
Path _buildMonotoneSplinePath(List<Offset> points) {
  final path = Path();
  if (points.isEmpty) return path;
  path.moveTo(points.first.dx, points.first.dy);
  if (points.length == 1) return path;
  if (points.length == 2) {
    path.lineTo(points[1].dx, points[1].dy);
    return path;
  }

  final n = points.length;
  final dx = List<double>.filled(n - 1, 0);
  final slopes = List<double>.filled(n - 1, 0);
  for (var i = 0; i < n - 1; i++) {
    dx[i] = points[i + 1].dx - points[i].dx;
    slopes[i] = dx[i].abs() < 1e-6
        ? 0.0
        : (points[i + 1].dy - points[i].dy) / dx[i];
  }

  final tangents = List<double>.filled(n, 0);
  tangents[0] = slopes[0];
  tangents[n - 1] = slopes[n - 2];
  for (var i = 1; i < n - 1; i++) {
    final prev = slopes[i - 1];
    final next = slopes[i];
    if (prev * next <= 0) {
      tangents[i] = 0.0;
    } else {
      tangents[i] = (prev + next) * 0.5;
    }
  }

  // Enforce monotonicity constraint per interval.
  for (var i = 0; i < n - 1; i++) {
    final m = slopes[i];
    if (m.abs() < 1e-9) {
      tangents[i] = 0.0;
      tangents[i + 1] = 0.0;
      continue;
    }
    final alpha = tangents[i] / m;
    final beta = tangents[i + 1] / m;
    final magSq = alpha * alpha + beta * beta;
    if (magSq > 9.0) {
      final tau = 3.0 / math.sqrt(magSq);
      tangents[i] = tau * alpha * m;
      tangents[i + 1] = tau * beta * m;
    }
  }

  for (var i = 0; i < n - 1; i++) {
    final h = dx[i];
    final p0 = points[i];
    final p1 = points[i + 1];
    final cp1 = Offset(p0.dx + h / 3.0, p0.dy + tangents[i] * h / 3.0);
    final cp2 = Offset(p1.dx - h / 3.0, p1.dy - tangents[i + 1] * h / 3.0);
    path.cubicTo(cp1.dx, cp1.dy, cp2.dx, cp2.dy, p1.dx, p1.dy);
  }
  return path;
}

_YAxisInfo _computeYAxis(
  List<ShioriChartSeries> series,
  List<int> visibleIndices,
  ShioriChartValueFormatter? formatter,
  TextStyle tickStyle,
) {
  var minVal = double.infinity;
  var maxVal = -double.infinity;

  for (final idx in visibleIndices) {
    for (final v in series[idx].values) {
      if (!v.isFinite) continue;
      if (v < minVal) minVal = v;
      if (v > maxVal) maxVal = v;
    }
  }

  if (!minVal.isFinite || !maxVal.isFinite) {
    minVal = 0;
    maxVal = 100;
  } else if (minVal == maxVal) {
    if (minVal == 0) {
      minVal = 0;
      maxVal = 10;
    } else {
      final pad = minVal.abs() * 0.25;
      minVal = minVal >= 0 ? math.max(0.0, minVal - pad) : minVal - pad;
      maxVal = maxVal + pad;
    }
  } else {
    final span = maxVal - minVal;
    if (minVal >= 0 && minVal <= span * 0.65) {
      minVal = 0;
    } else {
      minVal -= span * 0.08;
    }
    maxVal += span * 0.08;
  }

  const targetTicks = 4;
  final rawStep = (maxVal - minVal) / targetTicks;
  final step = _niceStep(rawStep);
  final niceMin = (minVal / step).floor() * step;
  final niceMax = (maxVal / step).ceil() * step;

  final ticks = <double>[];
  for (var v = niceMin; v <= niceMax + step * 0.001; v += step) {
    ticks.add(v.abs() < 1e-10 ? 0.0 : v);
  }
  if (ticks.length < 2) {
    ticks.add(niceMax == niceMin ? niceMin + 1 : niceMax);
  }

  final tickLabels = <String>[
    for (final t in ticks) _formatAxisTick(t, formatter),
  ];

  var maxWidth = 0.0;
  for (final label in tickLabels) {
    final tp = TextPainter(
      text: TextSpan(
        text: label,
        style: tickStyle.copyWith(fontSize: 10.5),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    if (tp.width > maxWidth) maxWidth = tp.width;
  }

  return _YAxisInfo(
    min: ticks.first,
    max: ticks.last,
    ticks: ticks,
    tickLabels: tickLabels,
    gutterWidth: (maxWidth + 12.0).clamp(32.0, 74.0),
  );
}

double _niceStep(double raw) {
  if (!raw.isFinite || raw <= 0) return 1.0;
  final exp = (math.log(raw) / math.ln10).floor();
  final mag = math.pow(10, exp).toDouble();
  final norm = raw / mag;
  final double nice;
  if (norm <= 1.0) {
    nice = 1.0;
  } else if (norm <= 2.0) {
    nice = 2.0;
  } else if (norm <= 2.5) {
    nice = 2.5;
  } else if (norm <= 5.0) {
    nice = 5.0;
  } else {
    nice = 10.0;
  }
  return nice * mag;
}

String _formatAxisTick(double value, ShioriChartValueFormatter? formatter) {
  if (formatter != null) return formatter(value);
  final abs = value.abs();
  if (abs >= 1000000) {
    return '${_trimZero((value / 1000000).toStringAsFixed(1))}M';
  }
  if (abs >= 1000) {
    return '${_trimZero((value / 1000).toStringAsFixed(1))}k';
  }
  if ((value - value.roundToDouble()).abs() < 1e-6) {
    return value.round().toString();
  }
  return _trimZero(value.toStringAsFixed(abs >= 10 ? 1 : 2));
}

String _formatTooltipValue(double value, ShioriChartValueFormatter? formatter) {
  if (formatter != null) return formatter(value);
  final abs = value.abs();
  if ((value - value.roundToDouble()).abs() < 1e-6 && abs >= 1000) {
    return _withCommas(value.round().toString());
  }
  if ((value - value.roundToDouble()).abs() < 1e-6) {
    return value.round().toString();
  }
  return _trimZero(value.toStringAsFixed(abs >= 100 ? 1 : 2));
}

String _trimZero(String input) {
  if (!input.contains('.')) return input;
  return input.replaceFirst(RegExp(r'\.?0+$'), '');
}

String _withCommas(String digits) {
  final neg = digits.startsWith('-');
  final raw = neg ? digits.substring(1) : digits;
  final buf = StringBuffer();
  for (var i = 0; i < raw.length; i++) {
    if (i > 0 && (raw.length - i) % 3 == 0) buf.write(',');
    buf.write(raw[i]);
  }
  return neg ? '-$buf' : buf.toString();
}
