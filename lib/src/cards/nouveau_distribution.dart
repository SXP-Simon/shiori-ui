import 'package:flutter/material.dart';

import '../primitives/nouveau_progress.dart';
import '../primitives/prism_press.dart';
import '../theme/nouveau_theme.dart';

/// A category in a proportional bar. Include the formatted value in [label]
/// so the legend can be read without relying on color.
@immutable
class NouveauStatusSegment {
  const NouveauStatusSegment({
    required this.label,
    required this.value,
    required this.color,
    this.onTap,
  });

  final String label;
  final int value;
  final Color color;
  final VoidCallback? onTap;
}

/// A proportional bar with an independently actionable legend.
///
/// Zero or negative values still have legend entries but take no bar space.
class NouveauStatusLegend extends StatelessWidget {
  const NouveauStatusLegend({super.key, required this.segments, this.gap = 0});

  final List<NouveauStatusSegment> segments;

  /// Optional visual gap between adjacent non-zero segments in logical pixels.
  final double gap;

  @override
  Widget build(BuildContext context) {
    final entries = segments.where((row) => row.value > 0).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (entries.isNotEmpty) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Row(
              children: [
                for (var i = 0; i < entries.length; i++) ...[
                  if (i > 0 && gap > 0) SizedBox(width: gap),
                  Expanded(
                    flex: entries[i].value,
                    child: gap > 0
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(2),
                            child: Container(
                              height: 9,
                              color: entries[i].color,
                            ),
                          )
                        : Container(height: 9, color: entries[i].color),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 6),
        ],
        Wrap(
          spacing: 14,
          children: [
            for (final row in segments)
              PrismPress(
                onTap: row.onTap,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        height: 10,
                        width: 10,
                        decoration: BoxDecoration(
                          color: row.color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          row.label,
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// One score column inside [NouveauScoreHistogram].
@immutable
class NouveauScoreBucket {
  const NouveauScoreBucket({
    required this.label,
    required this.count,
    this.detailLabel,
    this.semanticLabel,
  });

  final String label;
  final int count;
  final String? detailLabel;
  final String? semanticLabel;
}

/// Compact vertical score histogram inspired by modern anime trackers.
///
/// Highlights the mode/peak bucket by default and updates the summary strip on
/// tap, hover, or keyboard focus across the columns using the active theme's
/// 1/3/6 composition tokens.
class NouveauScoreHistogram extends StatefulWidget {
  const NouveauScoreHistogram({
    super.key,
    required this.buckets,
    this.barAreaHeight = 84,
    this.trailingLabel,
    this.summaryBuilder,
  });

  final List<NouveauScoreBucket> buckets;
  final double barAreaHeight;
  final String? trailingLabel;
  final String Function(NouveauScoreBucket bucket, double share, bool isPeak)?
  summaryBuilder;

  @override
  State<NouveauScoreHistogram> createState() => _NouveauScoreHistogramState();
}

class _NouveauScoreHistogramState extends State<NouveauScoreHistogram> {
  int? _selectedIndex;

  @override
  Widget build(BuildContext context) {
    if (widget.buckets.isEmpty) return const SizedBox.shrink();
    final palette = context.nouveau;
    final scheme = palette.scheme;
    final text = Theme.of(context).textTheme;
    final dark = palette.brightness == Brightness.dark;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    var peak = 0;
    var peakIndex = 0;
    var total = 0;
    for (var i = 0; i < widget.buckets.length; i++) {
      final count = widget.buckets[i].count > 0 ? widget.buckets[i].count : 0;
      total += count;
      if (count > peak) {
        peak = count;
        peakIndex = i;
      }
    }

    final activeIndex =
        _selectedIndex != null &&
            _selectedIndex! >= 0 &&
            _selectedIndex! < widget.buckets.length
        ? _selectedIndex!
        : peakIndex;
    final active = widget.buckets[activeIndex];
    final activeCount = active.count > 0 ? active.count : 0;
    final activeShare = total > 0 ? activeCount / total : 0.0;
    final isPeak = peak > 0 && activeCount == peak;
    final summaryText = widget.summaryBuilder != null
        ? widget.summaryBuilder!(active, activeShare, isPeak)
        : total == 0
        ? '${active.detailLabel ?? active.label} · 0'
        : '${active.detailLabel ?? active.label} · $activeCount (${(activeShare * 100).toStringAsFixed(1)}%)';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 10,
          runSpacing: 4,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: palette.compositionAnchor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    summaryText,
                    style: text.labelLarge?.copyWith(
                      color: scheme.onSurface,
                      fontWeight: FontWeight.w600,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
            ),
            if (widget.trailingLabel != null &&
                widget.trailingLabel!.isNotEmpty)
              Text(
                widget.trailingLabel!,
                style: text.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: widget.barAreaHeight + 22,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < widget.buckets.length; i++) ...[
                if (i > 0) const SizedBox(width: 4),
                Expanded(
                  child: _HistogramColumn(
                    bucket: widget.buckets[i],
                    peak: peak,
                    total: total,
                    isActive: i == activeIndex,
                    dark: dark,
                    reduceMotion: reduceMotion,
                    onActivate: () {
                      if (_selectedIndex != i) {
                        setState(() => _selectedIndex = i);
                      }
                    },
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _HistogramColumn extends StatelessWidget {
  const _HistogramColumn({
    required this.bucket,
    required this.peak,
    required this.total,
    required this.isActive,
    required this.dark,
    required this.reduceMotion,
    required this.onActivate,
  });

  final NouveauScoreBucket bucket;
  final int peak;
  final int total;
  final bool isActive;
  final bool dark;
  final bool reduceMotion;
  final VoidCallback onActivate;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final scheme = palette.scheme;
    final text = Theme.of(context).textTheme;
    final count = bucket.count > 0 ? bucket.count : 0;
    final heightFactor = count <= 0 || peak <= 0
        ? 0.04
        : (0.08 + 0.92 * (count / peak)).clamp(0.04, 1.0);
    final barColor = count <= 0
        ? scheme.onSurface.withValues(alpha: 0.12)
        : isActive
        ? palette.compositionAnchor
        : palette.compositionMomentum.withValues(alpha: dark ? 0.62 : 0.72);
    final share = total > 0 ? (count * 100 / total).toStringAsFixed(1) : '0.0';
    final spoken =
        bucket.semanticLabel ??
        '${bucket.detailLabel ?? bucket.label}: $count ($share%)';

    return Semantics(
      button: true,
      selected: isActive,
      label: spoken,
      excludeSemantics: true,
      child: MouseRegion(
        onEnter: (_) => onActivate(),
        child: Focus(
          onFocusChange: (focused) {
            if (focused) onActivate();
          },
          child: PrismPress(
            onTap: onActivate,
            borderRadius: BorderRadius.circular(6),
            scaleDown: 0.97,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(5),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerHighest.withValues(
                          alpha: dark ? 0.36 : 0.50,
                        ),
                      ),
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: AnimatedFractionallySizedBox(
                          duration: reduceMotion
                              ? Duration.zero
                              : const Duration(milliseconds: 220),
                          curve: Curves.easeOutCubic,
                          heightFactor: heightFactor,
                          widthFactor: 1.0,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: ColoredBox(color: barColor),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                SizedBox(
                  height: 16,
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        bucket.label,
                        maxLines: 1,
                        style: text.labelSmall?.copyWith(
                          color: isActive
                              ? palette.compositionAnchor
                              : scheme.onSurfaceVariant,
                          fontWeight: isActive
                              ? FontWeight.w700
                              : FontWeight.w500,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A labeled distribution bar, optionally linked to a drill-down view.
///
/// [fraction] expresses the magnitude relative to the largest row. Since it
/// isn't progress toward a goal, only the formatted [value] and [suffix] are
/// announced. Invalid fractions are treated as zero.
class NouveauDistributionRow extends StatelessWidget {
  const NouveauDistributionRow({
    super.key,
    required this.label,
    required this.value,
    required this.fraction,
    this.leading,
    this.secondaryLabel,
    this.suffix,
    this.onTap,
    this.dense = false,
  });

  final String label;
  final String value;
  final double fraction;
  final Widget? leading;
  final String? secondaryLabel;
  final String? suffix;
  final VoidCallback? onTap;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = context.nouveau.scheme;
    final ratio = fraction.isFinite ? fraction.clamp(0.0, 1.0) : 0.0;
    return PrismPress(
      onTap: onTap,
      child: Padding(
        padding: dense
            ? const EdgeInsets.symmetric(vertical: 7, horizontal: 2)
            : const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            if (leading != null) ...[leading!, const SizedBox(width: 10)],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: dense ? 10 : 8,
                    runSpacing: 4,
                    children: [
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 6,
                        children: [
                          Text(
                            label,
                            style: dense
                                ? text.labelLarge?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  )
                                : text.labelLarge,
                          ),
                          if (secondaryLabel != null)
                            Text(
                              secondaryLabel!,
                              style: text.labelSmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        alignment: WrapAlignment.end,
                        children: [
                          Text(
                            value,
                            style: (dense ? text.labelMedium : text.labelLarge)
                                ?.copyWith(
                                  color: scheme.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          if (suffix != null)
                            Text(suffix!, style: text.labelSmall),
                          if (onTap != null)
                            const Icon(Icons.chevron_right_rounded, size: 16),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: dense ? 6 : 7),
                  ExcludeSemantics(
                    child: NouveauProgressBar(
                      value: ratio,
                      height: 7,
                      color: ratio == 1
                          ? scheme.primary
                          : scheme.primary.withValues(alpha: .58),
                      backgroundColor: scheme.surfaceContainerHighest,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
