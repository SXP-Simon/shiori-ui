import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme/motion.dart';
import '../theme/palette.dart';
import '../theme/shapes.dart';
import '../theme/theme.dart';

/// A single weighted category segment in [ShioriProportionBar].
@immutable
class ShioriProportionSegment {
  const ShioriProportionSegment({
    required this.label,
    required this.value,
    this.color,
    this.description,
  });

  final String label;
  final double value;
  final Color? color;
  final String? description;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ShioriProportionSegment &&
          label == other.label &&
          value == other.value &&
          color == other.color &&
          description == other.description;

  @override
  int get hashCode => Object.hash(label, value, color, description);
}

/// Multi-segment rounded horizontal distribution bar (`prism_ui` homage) with
/// animated sweep expansion, linked hover emphasis across bar and legend, and
/// tabular percentage readouts.
class ShioriProportionBar extends StatefulWidget {
  const ShioriProportionBar({
    super.key,
    required this.segments,
    this.height = 14,
    this.showLegend = true,
    this.showPercentages = true,
    this.gap = 3,
    this.title,
    this.valueFormatter,
  });

  final List<ShioriProportionSegment> segments;
  final double height;
  final bool showLegend;
  final bool showPercentages;
  final double gap;
  final String? title;
  final String Function(double value)? valueFormatter;

  @override
  State<ShioriProportionBar> createState() => _ShioriProportionBarState();
}

class _ShioriProportionBarState extends State<ShioriProportionBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _expandController;
  late final Animation<double> _expandAnimation;
  bool _hasStarted = false;
  int? _activeIndex;

  @override
  void initState() {
    super.initState();
    _expandController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    _expandAnimation = CurvedAnimation(
      parent: _expandController,
      curve: ShioriEasing.emphasizedDecelerate,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_hasStarted) {
      _hasStarted = true;
      if (context.animationsDisabled) {
        _expandController.value = 1.0;
      } else {
        _expandController.duration = context.motionDuration(
          const Duration(milliseconds: 650),
        );
        _expandController.forward();
      }
    }
  }

  @override
  void didUpdateWidget(covariant ShioriProportionBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_activeIndex != null && _activeIndex! >= widget.segments.length) {
      _activeIndex = null;
    }
  }

  @override
  void dispose() {
    _expandController.dispose();
    super.dispose();
  }

  Color _segmentColor(int index, ShioriColorScheme colors) {
    final explicit = widget.segments[index].color;
    if (explicit != null) return explicit;
    final palette = <Color>[
      colors.primary,
      colors.secondary,
      colors.info,
      colors.success,
      colors.warning,
      colors.destructive,
    ];
    return palette[index % palette.length];
  }

  String _formatValue(double value) {
    if (widget.valueFormatter != null) return widget.valueFormatter!(value);
    if ((value - value.roundToDouble()).abs() < 1e-6) {
      final rounded = value.round().toString();
      return _withCommas(rounded);
    }
    return value.toStringAsFixed(1).replaceFirst(RegExp(r'\.0$'), '');
  }

  String _formatPercent(double ratio) {
    final pct = ratio * 100.0;
    if (pct >= 10 || (pct - pct.roundToDouble()).abs() < 0.05) {
      return '${pct.toStringAsFixed(1).replaceFirst(RegExp(r'\.0$'), '')}%';
    }
    return '${pct.toStringAsFixed(1)}%';
  }

  void _setActive(int? index) {
    if (_activeIndex != index) {
      setState(() => _activeIndex = index);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.shioriText;

    final positive = <int>[];
    var total = 0.0;
    for (var i = 0; i < widget.segments.length; i++) {
      final v = widget.segments[i].value;
      if (v.isFinite && v > 0) {
        positive.add(i);
        total += v;
      }
    }

    final activeSegment =
        _activeIndex != null && _activeIndex! < widget.segments.length
            ? widget.segments[_activeIndex!]
            : null;
    final activeDescription = activeSegment?.description;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (widget.title != null) ...<Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  widget.title!,
                  style: text.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (total > 0) ...<Widget>[
                const SizedBox(width: 12),
                Text(
                  _formatValue(total),
                  style: text.monoSmall.copyWith(
                    color: colors.mutedForeground,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
        ],
        SizedBox(
          height: widget.height + 6,
          child: total <= 0
              ? Center(
                  child: Container(
                    height: widget.height,
                    decoration: ShapeDecoration(
                      color: colors.inset,
                      shape: ShioriShape.pill(),
                    ),
                  ),
                )
              : LayoutBuilder(
                  builder: (context, constraints) {
                    final maxWidth = constraints.maxWidth.isFinite
                        ? constraints.maxWidth
                        : 320.0;
                    final effectiveGap =
                        positive.length > 1 ? widget.gap : 0.0;
                    final totalGaps = effectiveGap * (positive.length - 1);
                    final usableWidth = math.max(0.0, maxWidth - totalGaps);
                    final targetWidths = _allocateWidths(
                      segments: widget.segments,
                      positiveIndices: positive,
                      total: total,
                      usableWidth: usableWidth,
                    );

                    return AnimatedBuilder(
                      animation: _expandAnimation,
                      builder: (context, _) {
                        final progress = _expandAnimation.value.clamp(0.0, 1.0);
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: <Widget>[
                            for (var p = 0; p < positive.length; p++) ...<Widget>[
                              if (p > 0 && effectiveGap > 0)
                                SizedBox(width: effectiveGap),
                              _BarSegmentSlice(
                                width: targetWidths[p] * progress,
                                height: widget.height,
                                color: _segmentColor(positive[p], colors),
                                isFirst: p == 0,
                                isLast: p == positive.length - 1,
                                isActive: _activeIndex == positive[p],
                                isDimmed: _activeIndex != null &&
                                    _activeIndex != positive[p],
                                semanticLabel:
                                    '${widget.segments[positive[p]].label} ${_formatPercent(widget.segments[positive[p]].value / total)}',
                                onEnter: () => _setActive(positive[p]),
                                onExit: () {
                                  if (_activeIndex == positive[p]) {
                                    _setActive(null);
                                  }
                                },
                                onTap: () => _setActive(
                                  _activeIndex == positive[p]
                                      ? null
                                      : positive[p],
                                ),
                              ),
                            ],
                          ],
                        );
                      },
                    );
                  },
                ),
        ),
        if (activeDescription != null &&
            activeDescription.isNotEmpty) ...<Widget>[
          const SizedBox(height: 6),
          AnimatedOpacity(
            duration: context.motionDuration(const Duration(milliseconds: 160)),
            opacity: 1.0,
            child: Text(
              '${activeSegment!.label} — $activeDescription',
              style: text.bodySmall.copyWith(color: colors.mutedForeground),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
        if (widget.showLegend && widget.segments.isNotEmpty) ...<Widget>[
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: <Widget>[
              for (var i = 0; i < widget.segments.length; i++)
                _ProportionLegendEntry(
                  segment: widget.segments[i],
                  color: _segmentColor(i, colors),
                  valueText: _formatValue(widget.segments[i].value),
                  percentText: widget.showPercentages &&
                          total > 0 &&
                          widget.segments[i].value.isFinite &&
                          widget.segments[i].value > 0
                      ? _formatPercent(widget.segments[i].value / total)
                      : (widget.showPercentages ? '0%' : null),
                  isActive: _activeIndex == i,
                  isDimmed: _activeIndex != null && _activeIndex != i,
                  onEnter: () => _setActive(i),
                  onExit: () {
                    if (_activeIndex == i) _setActive(null);
                  },
                  onTap: () => _setActive(_activeIndex == i ? null : i),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

List<double> _allocateWidths({
  required List<ShioriProportionSegment> segments,
  required List<int> positiveIndices,
  required double total,
  required double usableWidth,
}) {
  if (positiveIndices.isEmpty || total <= 0 || usableWidth <= 0) {
    return List<double>.filled(positiveIndices.length, 0);
  }

  final raw = <double>[
    for (final idx in positiveIndices) (segments[idx].value / total) * usableWidth,
  ];
  const minSlice = 4.0;
  if (usableWidth <= minSlice * positiveIndices.length) {
    return raw;
  }

  var deficit = 0.0;
  var surplusTotal = 0.0;
  for (var i = 0; i < raw.length; i++) {
    if (raw[i] < minSlice) {
      deficit += minSlice - raw[i];
      raw[i] = minSlice;
    } else {
      surplusTotal += raw[i] - minSlice;
    }
  }
  if (deficit > 0 && surplusTotal > 0) {
    final scale = (deficit / surplusTotal).clamp(0.0, 1.0);
    for (var i = 0; i < raw.length; i++) {
      if (raw[i] > minSlice) {
        raw[i] -= (raw[i] - minSlice) * scale;
      }
    }
  }
  return raw;
}

class _BarSegmentSlice extends StatelessWidget {
  const _BarSegmentSlice({
    required this.width,
    required this.height,
    required this.color,
    required this.isFirst,
    required this.isLast,
    required this.isActive,
    required this.isDimmed,
    required this.semanticLabel,
    required this.onEnter,
    required this.onExit,
    required this.onTap,
  });

  final double width;
  final double height;
  final Color color;
  final bool isFirst;
  final bool isLast;
  final bool isActive;
  final bool isDimmed;
  final String semanticLabel;
  final VoidCallback onEnter;
  final VoidCallback onExit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final outer = height * 0.5;
    final inner = math.min(height * 0.34, 5.0);
    final radius = BorderRadius.horizontal(
      left: Radius.circular(isFirst ? outer : inner),
      right: Radius.circular(isLast ? outer : inner),
    );
    final duration = context.motionDuration(const Duration(milliseconds: 160));

    return Semantics(
      label: semanticLabel,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => onEnter(),
        onExit: (_) => onExit(),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: AnimatedOpacity(
            duration: duration,
            curve: ShioriEasing.standard,
            opacity: isDimmed ? 0.34 : 1.0,
            child: TweenAnimationBuilder<double>(
              duration: duration,
              curve: ShioriEasing.emphasizedDecelerate,
              tween: Tween<double>(end: isActive ? 1.24 : 1.0),
              builder: (context, scaleY, child) => Transform.scale(
                scaleX: 1.0,
                scaleY: scaleY,
                child: child,
              ),
              child: AnimatedContainer(
                duration: duration,
                curve: ShioriEasing.emphasizedDecelerate,
                width: math.max(0.0, width),
                height: height,
                decoration: BoxDecoration(
                  borderRadius: radius,
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: <Color>[
                      Color.lerp(color, const Color(0xFFFFFFFF), 0.14) ?? color,
                      color,
                    ],
                  ),
                  boxShadow: isActive
                      ? <BoxShadow>[
                          BoxShadow(
                            color: color.withValues(alpha: 0.32),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : const <BoxShadow>[],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProportionLegendEntry extends StatelessWidget {
  const _ProportionLegendEntry({
    required this.segment,
    required this.color,
    required this.valueText,
    required this.percentText,
    required this.isActive,
    required this.isDimmed,
    required this.onEnter,
    required this.onExit,
    required this.onTap,
  });

  final ShioriProportionSegment segment;
  final Color color;
  final String valueText;
  final String? percentText;
  final bool isActive;
  final bool isDimmed;
  final VoidCallback onEnter;
  final VoidCallback onExit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.shioriText;
    final duration = context.motionDuration(const Duration(milliseconds: 160));

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => onEnter(),
      onExit: (_) => onExit(),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedOpacity(
          duration: duration,
          curve: ShioriEasing.standard,
          opacity: isDimmed ? 0.42 : 1.0,
          child: AnimatedContainer(
            duration: duration,
            curve: ShioriEasing.standard,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: ShapeDecoration(
              color: isActive
                  ? color.withValues(alpha: colors.isDark ? 0.16 : 0.10)
                  : colors.muted.withValues(alpha: 0.0),
              shape: ShioriShape.xs(
                side: BorderSide(
                  color: isActive
                      ? color.withValues(alpha: 0.35)
                      : colors.border.withValues(alpha: 0.0),
                  width: 1,
                ),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 7),
                Text(
                  segment.label,
                  style: text.labelMedium.copyWith(
                    color: isActive ? colors.foreground : colors.mutedForeground,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  valueText,
                  style: text.monoSmall.copyWith(
                    fontSize: 11,
                    color: colors.foreground,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (percentText != null) ...<Widget>[
                  const SizedBox(width: 4),
                  Text(
                    '($percentText)',
                    style: text.monoSmall.copyWith(
                      fontSize: 11,
                      color: colors.faintForeground,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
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
