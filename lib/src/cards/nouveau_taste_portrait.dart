import 'package:flutter/material.dart';

import '../primitives/nouveau_progress.dart';
import '../theme/nouveau_theme.dart';

/// Semantic vitality tone mapping to the five living recommendation phases.
enum NouveauVitalityTone {
  sprouting,
  rising,
  core,
  cooling,
  reviving;

  /// Resolves a theme-aware foreground accent for this lifecycle phase.
  Color accentIn(BuildContext context) {
    final scheme = context.nouveau.scheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final base = switch (this) {
      NouveauVitalityTone.core => scheme.primary,
      NouveauVitalityTone.rising => scheme.tertiary,
      NouveauVitalityTone.reviving => scheme.secondary,
      NouveauVitalityTone.sprouting =>
        Color.lerp(scheme.primary, scheme.tertiary, 0.45) ?? scheme.primary,
      NouveauVitalityTone.cooling => scheme.onSurfaceVariant,
    };
    return dark
        ? Color.lerp(base, Colors.white, 0.22) ?? base
        : Color.lerp(base, Colors.black, 0.14) ?? base;
  }

  /// Resolves a soft container fill paired with [accentIn].
  Color surfaceIn(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return accentIn(context).withValues(alpha: dark ? 0.20 : 0.12);
  }
}

/// One proportional ingredient in a [NouveauCompositionMeter].
@immutable
class NouveauCompositionSlice {
  const NouveauCompositionSlice({
    required this.label,
    required this.fraction,
    required this.color,
    this.valueLabel,
  });

  final String label;
  final double fraction;
  final Color color;
  final String? valueLabel;
}

/// Proportional stacked meter with an accessible wrapping legend for
/// recommendation score recipes and taste compositions.
///
/// Non-positive, `NaN`, or infinite fractions remain readable in the legend
/// without reserving bar width or throwing.
class NouveauCompositionMeter extends StatelessWidget {
  const NouveauCompositionMeter({
    super.key,
    required this.slices,
    this.height = 10,
    this.semanticsLabel,
  });

  final List<NouveauCompositionSlice> slices;
  final double height;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = context.nouveau.scheme;
    final valid = <({NouveauCompositionSlice slice, int flex})>[];
    for (final slice in slices) {
      if (slice.fraction.isFinite && slice.fraction > 0) {
        final flex = (slice.fraction.clamp(0.0, 1.0) * 1000).round();
        if (flex > 0) valid.add((slice: slice, flex: flex));
      }
    }
    final summary =
        semanticsLabel ??
        slices
            .map(
              (s) =>
                  s.valueLabel == null ? s.label : '${s.label} ${s.valueLabel}',
            )
            .join(', ');
    final barHeight = height.clamp(4.0, 24.0);
    return Semantics(
      container: true,
      label: summary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ExcludeSemantics(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(barHeight / 2),
              child: Container(
                height: barHeight,
                color: scheme.surfaceContainerHighest,
                child: valid.isEmpty
                    ? null
                    : Row(
                        children: [
                          for (final item in valid)
                            Expanded(
                              flex: item.flex,
                              child: ColoredBox(
                                color: item.slice.color,
                                child: SizedBox(height: barHeight),
                              ),
                            ),
                        ],
                      ),
              ),
            ),
          ),
          if (slices.isNotEmpty) ...[
            const SizedBox(height: 10),
            ExcludeSemantics(
              child: Wrap(
                spacing: 12,
                runSpacing: 6,
                children: [
                  for (final slice in slices)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 9,
                          height: 9,
                          decoration: BoxDecoration(
                            color: slice.color,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            slice.label,
                            style: text.labelMedium?.copyWith(
                              color: scheme.onSurface,
                            ),
                          ),
                        ),
                        if (slice.valueLabel != null) ...[
                          const SizedBox(width: 4),
                          Text(
                            slice.valueLabel!,
                            style: text.labelMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Interactive row representing one facet inside a taste portrait lab,
/// combining its lifecycle stage badge, strength meter, local funnel metrics,
/// and optional boost / snooze tuning buttons.
class NouveauVitalityRow extends StatelessWidget {
  const NouveauVitalityRow({
    super.key,
    required this.label,
    required this.stageLabel,
    required this.tone,
    required this.strength,
    this.categoryLabel,
    this.metricsLabel,
    this.conversionLabel,
    this.boosted = false,
    this.snoozed = false,
    this.boostTooltip,
    this.snoozeTooltip,
    this.onBoost,
    this.onSnooze,
  });

  final String label;
  final String stageLabel;
  final NouveauVitalityTone tone;
  final double strength;
  final String? categoryLabel;
  final String? metricsLabel;
  final String? conversionLabel;
  final bool boosted;
  final bool snoozed;
  final String? boostTooltip;
  final String? snoozeTooltip;
  final VoidCallback? onBoost;
  final VoidCallback? onSnooze;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = context.nouveau.scheme;
    final accent = tone.accentIn(context);
    final fill = tone.surfaceIn(context);
    final ratio = strength.isFinite ? strength.clamp(0.0, 1.0) : 0.0;
    final hasActions = onBoost != null || onSnooze != null;

    Widget actionButton({
      required IconData icon,
      required IconData activeIcon,
      required bool active,
      required String tooltip,
      required VoidCallback onPressed,
      required Color activeColor,
    }) {
      return Semantics(
        toggled: active,
        child: IconButton(
          tooltip: tooltip,
          onPressed: onPressed,
          constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
          style: IconButton.styleFrom(
            backgroundColor: active
                ? activeColor.withValues(alpha: 0.16)
                : Colors.transparent,
            foregroundColor: active ? activeColor : scheme.onSurfaceVariant,
          ),
          icon: Icon(active ? activeIcon : icon, size: 19),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          label,
                          style: text.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: scheme.onSurface,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: fill,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            stageLabel,
                            style: text.labelSmall?.copyWith(
                              color: accent,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (categoryLabel != null && categoryLabel!.isNotEmpty)
                          Text(
                            categoryLabel!,
                            style: text.labelSmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                    if (metricsLabel != null || conversionLabel != null) ...[
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 10,
                        runSpacing: 2,
                        children: [
                          if (metricsLabel != null)
                            Text(
                              metricsLabel!,
                              style: text.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          if (conversionLabel != null)
                            Text(
                              conversionLabel!,
                              style: text.bodySmall?.copyWith(
                                color: accent,
                                fontWeight: FontWeight.w600,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              if (hasActions)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (onBoost != null)
                      actionButton(
                        icon: Icons.thumb_up_outlined,
                        activeIcon: Icons.thumb_up_rounded,
                        active: boosted,
                        tooltip: boostTooltip ?? 'Boost',
                        onPressed: onBoost!,
                        activeColor: scheme.primary,
                      ),
                    if (onSnooze != null)
                      actionButton(
                        icon: Icons.bedtime_outlined,
                        activeIcon: Icons.bedtime_rounded,
                        active: snoozed,
                        tooltip: snoozeTooltip ?? 'Snooze',
                        onPressed: onSnooze!,
                        activeColor: scheme.onSurfaceVariant,
                      ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 6),
          ExcludeSemantics(
            child: NouveauProgressBar(
              value: ratio,
              height: 6,
              color: accent,
              backgroundColor: scheme.surfaceContainerHighest,
            ),
          ),
        ],
      ),
    );
  }
}
