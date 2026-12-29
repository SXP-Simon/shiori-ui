import 'package:flutter/material.dart';

import '../primitives/nouveau_button.dart';
import '../primitives/nouveau_chip.dart';
import '../primitives/nouveau_progress.dart';
import '../primitives/prism_kits.dart';
import '../primitives/prism_press.dart';
import '../theme/nouveau_labels.dart';
import '../theme/nouveau_metrics.dart';
import '../theme/nouveau_ornaments.dart';
import '../theme/nouveau_signature.dart';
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
      padding: const EdgeInsets.symmetric(vertical: 9),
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

/// Interactive choice item rendered inside [NouveauTasteGuideBanner].
@immutable
class NouveauTasteSeedOption {
  const NouveauTasteSeedOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
}

/// Compact botanical facet row used inside [NouveauTasteShareCard].
@immutable
class NouveauTasteFacetSummary {
  const NouveauTasteFacetSummary({
    required this.label,
    required this.stageLabel,
    required this.tone,
    required this.strength,
  });

  final String label;
  final String stageLabel;
  final NouveauVitalityTone tone;
  final double strength;
}

class _PrivacySealPill extends StatelessWidget {
  const _PrivacySealPill({required this.label, this.compact = false});

  final String label;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final text = Theme.of(context).textTheme;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 7 : 9,
        vertical: compact ? 2 : 3.5,
      ),
      decoration: BoxDecoration(
        color: palette.accentFill,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: palette.accentStroke, width: 0.8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.verified_user_outlined,
            size: compact ? 11.5 : 13,
            color: palette.accentInk,
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.labelSmall?.copyWith(
                color: palette.accentInk,
                fontSize: compact ? 10.5 : 11,
                fontWeight: FontWeight.w600,
                height: 1.1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Compact, responsive botanical taste strip placed under the Home
/// recommendation header to surface the user's current persona, recipe,
/// on-device privacy seal, and a single contextual action.
class NouveauTasteStrip extends StatelessWidget {
  const NouveauTasteStrip({
    super.key,
    required this.title,
    this.subtitle,
    this.privacyLabel,
    this.recipeLabel,
    this.actionLabel,
    this.actionIcon = Icons.auto_awesome_outlined,
    this.onTap,
    this.onAction,
    this.tone,
  });

  final String title;
  final String? subtitle;
  final String? privacyLabel;
  final String? recipeLabel;
  final String? actionLabel;
  final IconData actionIcon;
  final VoidCallback? onTap;
  final VoidCallback? onAction;
  final NouveauVitalityTone? tone;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final scheme = palette.scheme;
    final text = Theme.of(context).textTheme;
    final accent = tone?.accentIn(context) ?? palette.accentInk;
    final hasSubtitle = subtitle != null && subtitle!.isNotEmpty;
    final hasAction =
        onAction != null && actionLabel != null && actionLabel!.isNotEmpty;

    Widget headerSummary() => Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const ExcludeSemantics(child: ShioriCrest(size: 30)),
        const SizedBox(width: 10),
        Expanded(
          child: Wrap(
            spacing: 6,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                title,
                style: text.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurface,
                ),
              ),
              if (recipeLabel != null && recipeLabel!.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.13),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    recipeLabel!,
                    style: text.labelSmall?.copyWith(
                      color: accent,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      height: 1.1,
                    ),
                  ),
                ),
              if (privacyLabel != null && privacyLabel!.isNotEmpty)
                _PrivacySealPill(label: privacyLabel!, compact: true),
            ],
          ),
        ),
      ],
    );

    Widget wrapTap(Widget child) => onTap == null
        ? child
        : PrismPress(
            onTap: onTap,
            borderRadius: BorderRadius.circular(14),
            scaleDown: 0.99,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: child,
            ),
          );

    return NouveauVineCard(
      radius: 20,
      showVine: true,
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
      color: Color.alphaBlend(palette.accentFill, scheme.surfaceContainerLow),
      child: LayoutBuilder(
        builder: (context, bounds) {
          final stack =
              bounds.maxWidth < 330 ||
              MediaQuery.textScalerOf(context).scale(14) > 19;
          final actionButton = hasAction
              ? NouveauButton(
                  variant: NouveauButtonVariant.tonal,
                  size: NouveauControlSize.compact,
                  onPressed: onAction,
                  icon: Icon(actionIcon, size: 15),
                  label: Text(actionLabel!),
                )
              : null;
          final subtitleLine = hasSubtitle
              ? Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    subtitle!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      height: 1.38,
                    ),
                  ),
                )
              : null;
          if (!hasAction) {
            return wrapTap(
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [headerSummary(), ?subtitleLine],
              ),
            );
          }
          if (stack) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                wrapTap(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [headerSummary(), ?subtitleLine],
                  ),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: actionButton,
                ),
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(child: wrapTap(headerSummary())),
                  const SizedBox(width: 10),
                  actionButton!,
                ],
              ),
              if (subtitleLine != null) wrapTap(subtitleLine),
            ],
          );
        },
      ),
    );
  }
}

/// Botanical hero card presenting a synthesized taste persona, local-only
/// privacy seal, summary badges, and share/copy actions inside the lab.
class NouveauTastePersonaCard extends StatelessWidget {
  const NouveauTastePersonaCard({
    super.key,
    required this.title,
    required this.narrative,
    this.kicker,
    this.privacyLabel,
    this.badges = const [],
    this.shareLabel,
    this.onShare,
    this.copyLabel,
    this.onCopy,
  });

  final String? kicker;
  final String title;
  final String narrative;
  final String? privacyLabel;
  final List<String> badges;
  final String? shareLabel;
  final VoidCallback? onShare;
  final String? copyLabel;
  final VoidCallback? onCopy;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final scheme = palette.scheme;
    final text = Theme.of(context).textTheme;
    final dark = palette.brightness == Brightness.dark;
    final hasActions =
        (shareLabel != null && onShare != null) ||
        (copyLabel != null && onCopy != null);
    final hasKicker = kicker != null && kicker!.isNotEmpty;
    final hasPrivacy = privacyLabel != null && privacyLabel!.isNotEmpty;

    return NouveauVineCard(
      radius: 24,
      showVine: true,
      padding: EdgeInsets.zero,
      color: Color.alphaBlend(
        palette.accentInk.withValues(alpha: dark ? 0.08 : 0.04),
        scheme.surfaceContainerLow,
      ),
      child: Stack(
        children: [
          Positioned(
            right: -24,
            bottom: -22,
            width: 132,
            height: 148,
            child: IgnorePointer(
              child: Opacity(
                opacity: dark ? 0.22 : 0.28,
                child: const NouveauSprig(),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const ExcludeSemantics(child: ShioriCrest(size: 38)),
                    if (hasKicker)
                      Text(
                        kicker!,
                        style: text.labelMedium?.copyWith(
                          color: palette.accentInk,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                        ),
                      ),
                    if (hasPrivacy) _PrivacySealPill(label: privacyLabel!),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  title,
                  style: text.headlineSmall?.copyWith(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w700,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  narrative,
                  style: text.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.5,
                  ),
                ),
                if (badges.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final badge in badges)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: scheme.surface.withValues(
                              alpha: dark ? 0.45 : 0.72,
                            ),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: palette.hairline,
                              width: 0.9,
                            ),
                          ),
                          child: Text(
                            badge,
                            style: text.labelSmall?.copyWith(
                              color: scheme.onSurface,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
                if (hasActions) ...[
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      if (shareLabel != null && onShare != null)
                        NouveauVineButton(
                          onPressed: onShare,
                          icon: Icons.photo_library_outlined,
                          label: shareLabel!,
                          maxLines: null,
                        ),
                      if (copyLabel != null && onCopy != null)
                        NouveauButton(
                          variant: NouveauButtonVariant.outlined,
                          size: NouveauControlSize.compact,
                          onPressed: onCopy,
                          icon: const Icon(Icons.copy_rounded, size: 17),
                          label: Text(copyLabel!),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Friendly botanical banner used for cold-start genre seeding and protective
/// guardrail recovery (echo chamber, browsing fatigue, over-filtering).
class NouveauTasteGuideBanner extends StatelessWidget {
  const NouveauTasteGuideBanner({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.privacyNote,
    this.seeds = const [],
    this.actionLabel,
    this.actionIcon = Icons.air_rounded,
    this.onAction,
    this.dismissTooltip,
    this.onDismiss,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? privacyNote;
  final List<NouveauTasteSeedOption> seeds;
  final String? actionLabel;
  final IconData actionIcon;
  final VoidCallback? onAction;
  final String? dismissTooltip;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final scheme = palette.scheme;
    final text = Theme.of(context).textTheme;
    final dark = palette.brightness == Brightness.dark;
    final bg = Color.alphaBlend(palette.accentFill, scheme.surfaceContainerLow);

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: palette.goldStroke.withValues(alpha: dark ? 0.65 : 0.8),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              PrismGlyphBadge(icon: icon, size: 30, iconSize: 16),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: text.titleSmall?.copyWith(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (onDismiss != null)
                NouveauIconButton(
                  size: NouveauControlSize.inline,
                  tooltip:
                      dismissTooltip ?? context.nouveauText('关闭', 'Dismiss'),
                  icon: const Icon(Icons.close_rounded, size: 18),
                  onPressed: onDismiss,
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: text.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.48,
            ),
          ),
          if (seeds.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (final seed in seeds)
                  NouveauChip.choice(
                    label: Text(seed.label),
                    selected: seed.selected,
                    size: NouveauControlSize.compact,
                    onSelected: (_) => seed.onTap(),
                  ),
              ],
            ),
          ],
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 12),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: NouveauVineButton(
                onPressed: onAction,
                icon: actionIcon,
                label: actionLabel!,
                maxLines: null,
              ),
            ),
          ],
          if (privacyNote != null && privacyNote!.isNotEmpty) ...[
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Icon(
                  Icons.phonelink_lock_rounded,
                  size: 13.5,
                  color: palette.accentInk,
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    privacyNote!,
                    style: text.labelSmall?.copyWith(
                      color: palette.accentInk,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Fixed-width botanical bookplate poster for exporting an anonymized local
/// taste portrait to PNG via [captureKey].
///
/// Mirrors [NouveauShareCard]'s scaling and [RepaintBoundary] export contract:
/// text scaling is frozen inside the poster so exported cards stay consistent
/// across screen sizes and accessibility zoom levels.
class NouveauTasteShareCard extends StatelessWidget {
  const NouveauTasteShareCard({
    super.key,
    required this.title,
    required this.slices,
    this.kicker,
    this.subtitle,
    this.recipeLabel,
    this.compositionTitle,
    this.facetsTitle,
    this.facets = const [],
    this.privacyBadge,
    this.footerNote,
    this.brand = const ShioriWordmark(),
    this.captureKey,
    this.width = 360,
  }) : assert(width >= 260 && width < double.infinity);

  final String? kicker;
  final String title;
  final String? subtitle;
  final String? privacyBadge;
  final String? compositionTitle;
  final List<NouveauCompositionSlice> slices;
  final String? recipeLabel;
  final String? facetsTitle;
  final List<NouveauTasteFacetSummary> facets;
  final String? footerNote;
  final Widget? brand;
  final GlobalKey? captureKey;
  final double width;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final scheme = palette.scheme;
    final text = Theme.of(context).textTheme;
    final dark = palette.brightness == Brightness.dark;
    final paper = Color.alphaBlend(
      palette.accentInk.withValues(alpha: dark ? 0.075 : 0.055),
      scheme.surface.withValues(alpha: 1),
    );
    final hasKicker = kicker != null && kicker!.isNotEmpty;
    final hasRecipe = recipeLabel != null && recipeLabel!.isNotEmpty;
    final hasSubtitle = subtitle != null && subtitle!.isNotEmpty;
    final hasPrivacy = privacyBadge != null && privacyBadge!.isNotEmpty;
    final hasFooterNote = footerNote != null && footerNote!.isNotEmpty;
    final hasRightFooter = hasPrivacy || hasFooterNote;

    final poster = SizedBox(
      width: width,
      child: ColoredBox(
        color: paper,
        child: Stack(
          children: [
            Positioned(
              right: -28,
              bottom: -24,
              width: 170,
              height: 192,
              child: IgnorePointer(
                child: Opacity(
                  opacity: dark ? 0.14 : 0.18,
                  child: const NouveauSprig(),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: palette.goldStroke.withValues(alpha: 0.78),
                    width: 1,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const ExcludeSemantics(child: ShioriCrest(size: 38)),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (hasKicker) ...[
                                  Text(
                                    kicker!,
                                    style: text.labelSmall?.copyWith(
                                      color: palette.accentInk,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 1.1,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                ],
                                Text(
                                  title,
                                  style: text.headlineSmall?.copyWith(
                                    color: scheme.onSurface,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w700,
                                    height: 1.24,
                                  ),
                                ),
                                if (hasRecipe) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    recipeLabel!,
                                    style: text.labelMedium?.copyWith(
                                      color: palette.accentInk,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (hasSubtitle) ...[
                        const SizedBox(height: 10),
                        Text(
                          subtitle!,
                          style: text.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontSize: 13.5,
                            height: 1.5,
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      const NouveauWaveDivider(blossom: true, height: 22),
                      if (facets.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        if (facetsTitle != null && facetsTitle!.isNotEmpty) ...[
                          Text(
                            facetsTitle!,
                            style: text.labelMedium?.copyWith(
                              color: palette.accentInk,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.4,
                            ),
                          ),
                          const SizedBox(height: 10),
                        ],
                        for (final facet in facets.take(5))
                          Padding(
                            padding: const EdgeInsets.only(bottom: 13),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        facet.label,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: text.titleSmall?.copyWith(
                                          color: scheme.onSurface,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: facet.tone.surfaceIn(context),
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
                                      ),
                                      child: Text(
                                        facet.stageLabel,
                                        style: text.labelSmall?.copyWith(
                                          color: facet.tone.accentIn(context),
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w600,
                                          height: 1.1,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                NouveauProgressBar(
                                  value: facet.strength.isFinite
                                      ? facet.strength.clamp(0.0, 1.0)
                                      : 0.0,
                                  height: 6,
                                  color: facet.tone.accentIn(context),
                                  backgroundColor:
                                      scheme.surfaceContainerHighest,
                                ),
                              ],
                            ),
                          ),
                      ],
                      if (slices.isNotEmpty) ...[
                        SizedBox(height: facets.isNotEmpty ? 10 : 14),
                        if (compositionTitle != null &&
                            compositionTitle!.isNotEmpty) ...[
                          Text(
                            compositionTitle!,
                            style: text.labelMedium?.copyWith(
                              color: palette.accentInk,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.4,
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],
                        NouveauCompositionMeter(slices: slices, height: 8),
                      ],
                      if (brand != null || hasRightFooter) ...[
                        const SizedBox(height: 18),
                        Divider(
                          height: 1,
                          color: palette.goldStroke.withValues(alpha: 0.72),
                        ),
                        const SizedBox(height: 13),
                        if (!hasRightFooter)
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: SizedBox(height: 29, child: brand),
                          )
                        else
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              if (brand != null)
                                SizedBox(height: 29, child: brand),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    if (hasPrivacy)
                                      _PrivacySealPill(
                                        label: privacyBadge!,
                                        compact: true,
                                      ),
                                    if (hasFooterNote) ...[
                                      if (hasPrivacy) const SizedBox(height: 4),
                                      Text(
                                        footerNote!,
                                        textAlign: TextAlign.end,
                                        style: text.labelSmall?.copyWith(
                                          color: scheme.onSurfaceVariant,
                                          fontSize: 10,
                                          height: 1.25,
                                        ),
                                      ),
                                    ],
                                  ],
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
          ],
        ),
      ),
    );

    return FittedBox(
      fit: BoxFit.contain,
      child: MediaQuery.withNoTextScaling(
        child: RepaintBoundary(key: captureKey, child: poster),
      ),
    );
  }
}
