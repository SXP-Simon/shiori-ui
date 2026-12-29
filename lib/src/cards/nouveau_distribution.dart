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
  const NouveauStatusLegend({super.key, required this.segments});

  final List<NouveauStatusSegment> segments;

  @override
  Widget build(BuildContext context) {
    final entries = segments.where((row) => row.value > 0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (entries.isNotEmpty) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Row(
              children: [
                for (final row in entries)
                  Expanded(
                    flex: row.value,
                    child: Container(height: 9, color: row.color),
                  ),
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
