import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../primitives/nouveau_button.dart';
import '../primitives/nouveau_chip.dart';
import '../primitives/nouveau_progress.dart';
import '../primitives/prism_kits.dart';
import '../primitives/prism_press.dart';
import '../theme/nouveau_labels.dart';
import '../theme/nouveau_metrics.dart';
import '../theme/nouveau_oklch.dart';
import '../theme/nouveau_ornaments.dart';
import '../theme/nouveau_palette.dart';
import '../theme/nouveau_signature.dart';
import '../theme/nouveau_theme.dart';
import 'nouveau_repo_attribution.dart';

/// Semantic vitality tone mapping to the five living recommendation phases.
enum NouveauVitalityTone {
  sprouting,
  rising,
  core,
  cooling,
  reviving;

  /// Resolves a theme-aware foreground accent following the 1/3/6 botanical hierarchy.
  Color accentIn(BuildContext context) {
    final palette = context.nouveau;
    final dark = palette.brightness == Brightness.dark;
    return switch (this) {
      NouveauVitalityTone.core => palette.compositionAnchor,
      NouveauVitalityTone.rising =>
        dark
            ? Color.lerp(palette.compositionAnchor, Colors.white, 0.20)!
            : palette.swatchColor,
      NouveauVitalityTone.reviving => Color.lerp(
        palette.compositionAnchor,
        palette.compositionSpark,
        0.42,
      )!,
      NouveauVitalityTone.sprouting => palette.compositionSpark,
      NouveauVitalityTone.cooling => palette.compositionSupport,
    };
  }

  /// Resolves a soft container fill paired with [accentIn].
  Color surfaceIn(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return accentIn(context).withValues(alpha: dark ? 0.20 : 0.13);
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
              child: SizedBox(
                height: barHeight,
                child: valid.isEmpty
                    ? ColoredBox(color: scheme.surfaceContainerHighest)
                    : Row(
                        children: [
                          for (var i = 0; i < valid.length; i++) ...[
                            if (i > 0) const SizedBox(width: 2.5),
                            Expanded(
                              flex: valid[i].flex,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(2),
                                child: ColoredBox(
                                  color: valid[i].slice.color,
                                  child: SizedBox(height: barHeight),
                                ),
                              ),
                            ),
                          ],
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
    final dark = palette.brightness == Brightness.dark;
    final accent = tone?.accentIn(context) ?? palette.companionInk;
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
                    color: palette.companionFill,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: palette.companionStroke,
                      width: 0.7,
                    ),
                  ),
                  child: Text(
                    recipeLabel!,
                    style: text.labelSmall?.copyWith(
                      color: palette.companionInk,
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
      color: dark
          ? scheme.surfaceContainerLow
          : Color.alphaBlend(
              accent.withValues(alpha: 0.06),
              scheme.surfaceContainerLow,
            ),
      child: LayoutBuilder(
        builder: (context, bounds) {
          final stack =
              bounds.maxWidth < 330 ||
              MediaQuery.textScalerOf(context).scale(14) > 19;
          final actionButton = hasAction
              ? NouveauButton(
                  variant: NouveauButtonVariant.tonal,
                  size: NouveauControlSize.compact,
                  secondary: true,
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

/// Shareable botanical bookplate poster summarizing an anonymized taste portrait.
///
/// Follows the restrained 60/30/10 OKLCH dual-token system from
/// [NouveauPalette.tokens]: quiet paper/obsidian surfaces (60%), low-chroma
/// fused tonal stones (30%), and a single dual-token focal stone plus ring
/// accents (10%).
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
    this.footerLink,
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

  /// Optional repository address shown with a GitHub mark beneath [footerNote].
  final String? footerLink;
  final Widget? brand;
  final GlobalKey? captureKey;
  final double width;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final tokens = palette.tokens;
    final scheme = palette.scheme;
    final text = Theme.of(context).textTheme;
    final dark = palette.brightness == Brightness.dark;

    final hasKicker = kicker != null && kicker!.isNotEmpty;
    final hasRecipe = recipeLabel != null && recipeLabel!.isNotEmpty;
    final hasSubtitle = subtitle != null && subtitle!.isNotEmpty;
    final hasPrivacy = privacyBadge != null && privacyBadge!.isNotEmpty;
    final hasFooterNote = footerNote != null && footerNote!.isNotEmpty;
    final hasFooterLink = footerLink != null && footerLink!.isNotEmpty;
    final hasRightFooter = hasPrivacy || hasFooterNote || hasFooterLink;

    final frameColor = dark
        ? Colors.white.withValues(alpha: 0.11)
        : palette.goldStroke.withValues(alpha: 0.85);
    final dividerColor = dark
        ? Colors.white.withValues(alpha: 0.13)
        : palette.goldStroke.withValues(alpha: 0.88);
    final pillSurface = dark
        ? Colors.white.withValues(alpha: 0.05)
        : Colors.white.withValues(alpha: 0.84);
    final pillBorder = dark
        ? Colors.white.withValues(alpha: 0.10)
        : palette.hairline;

    final poster = SizedBox(
      width: width,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: dark ? NouveauColors.obsidian : null,
          gradient: dark
              ? null
              : LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [tokens.surfacePrimary, tokens.surfaceSecondary],
                ),
        ),
        child: Stack(
          children: [
            Positioned(
              right: -28,
              bottom: -24,
              width: 170,
              height: 192,
              child: IgnorePointer(
                child: Opacity(
                  opacity: dark ? 0.09 : 0.16,
                  child: const NouveauSprig(),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: dark ? Colors.white.withValues(alpha: 0.035) : null,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: frameColor, width: 1.0),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const ExcludeSemantics(
                            child: NouveauBookmarkMascot(size: 46),
                          ),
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
                                      color: tokens.primaryInk,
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
                                      color: tokens.primaryInk,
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
                      const SizedBox(height: 15),
                      NouveauWaveDivider(
                        blossom: true,
                        height: 20,
                        strokeColor: dividerColor,
                        blossomColor: tokens.series[1],
                      ),
                      if (facets.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        if (facetsTitle != null && facetsTitle!.isNotEmpty) ...[
                          Text(
                            facetsTitle!,
                            style: text.labelMedium?.copyWith(
                              color: tokens.primaryInk,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.4,
                            ),
                          ),
                          const SizedBox(height: 10),
                        ],
                        NouveauTasteMap(
                          interactive: false,
                          spacing: 6.5,
                          tiles: [
                            for (final facet in facets.take(6))
                              NouveauTasteTileData(
                                label: facet.label,
                                stageLabel: facet.stageLabel,
                                tone: facet.tone,
                                strength: facet.strength,
                              ),
                          ],
                        ),
                      ],
                      if (slices.isNotEmpty) ...[
                        SizedBox(height: facets.isNotEmpty ? 16 : 14),
                        if (compositionTitle != null &&
                            compositionTitle!.isNotEmpty) ...[
                          Text(
                            compositionTitle!,
                            style: text.labelMedium?.copyWith(
                              color: tokens.primaryInk,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.4,
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],
                        NouveauCompositionRing(
                          slices: slices,
                          ringSize: 68,
                          strokeWidth: 7.5,
                          interactive: false,
                          center: const ShioriCrest(size: 30),
                          pillSurfaceColor: pillSurface,
                          pillBorderColor: pillBorder,
                          trackColor: scheme.onSurface.withValues(
                            alpha: dark ? 0.10 : 0.08,
                          ),
                        ),
                      ],
                      if (brand != null || hasRightFooter) ...[
                        const SizedBox(height: 18),
                        Divider(
                          height: 1,
                          color: dividerColor.withValues(alpha: 0.72),
                        ),
                        const SizedBox(height: 13),
                        if (!hasRightFooter)
                          Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: SizedBox(height: 29, child: brand),
                          )
                        else
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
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
                                        textAlign: TextAlign.start,
                                        style: text.labelMedium?.copyWith(
                                          color: scheme.onSurfaceVariant
                                              .withValues(alpha: 0.86),
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w500,
                                          letterSpacing: 0.25,
                                          height: 1.25,
                                        ),
                                      ),
                                    ],
                                    if (hasFooterLink) ...[
                                      if (hasPrivacy || hasFooterNote)
                                        const SizedBox(height: 5),
                                      NouveauRepoAttribution(
                                        label: footerLink!,
                                        color: scheme.onSurfaceVariant
                                            .withValues(alpha: 0.78),
                                        iconSize: 11,
                                        fontSize: 9.8,
                                        gap: 4.5,
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              const SizedBox(width: 10),
                              if (brand != null)
                                SizedBox(height: 29, child: brand),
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

/// Expression and botanical sprout charm displayed by [NouveauBookmarkMascot].
enum NouveauMascotMood {
  /// Bright, attentive eyes for empty lists, search prompts, and fresh starts.
  curious,

  /// Soft crescent-closed eyes (`^ ^`) for cozy taste or calm cover fallbacks.
  cozy,

  /// Classic round eyes and cat-curl smile for everyday summaries.
  balanced,

  /// Starry eyes and floating star charm for discovery and open-link states.
  explorer,

  /// Serene closed-eye reminisce with a floating petal for classic taste.
  nostalgic,

  /// Squeezed `> <` eyes, wavy mouth, sweat drop, and drooping leaf for load
  /// failures, offline states, and other recoverable experience hiccups.
  oops,

  /// Shy averted gaze with extra rosy blush for restricted (R18), private, or
  /// account-switched states.
  shy,
}

/// Cute interactive bookmark-sprout mascot evolved from [ShioriBookmark].
///
/// Tapping triggers a subtle squash-and-wink toggle so taste summaries and
/// share posters feel lively while honoring reduced-motion preferences.
class NouveauBookmarkMascot extends StatefulWidget {
  const NouveauBookmarkMascot({
    super.key,
    this.mood = NouveauMascotMood.balanced,
    this.size = 58,
    this.semanticLabel,
    this.onTap,
    this.interactive = true,
  }) : assert(size >= 24);

  final NouveauMascotMood mood;
  final double size;
  final String? semanticLabel;
  final VoidCallback? onTap;

  /// When false, renders as a quiet non-interactive illustration so parent
  /// cards or placeholders keep full hit-testing control.
  final bool interactive;

  @override
  State<NouveauBookmarkMascot> createState() => _NouveauBookmarkMascotState();
}

class _NouveauBookmarkMascotState extends State<NouveauBookmarkMascot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bounce = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
  );
  bool _winking = false;
  bool _tiltRight = true;

  @override
  void initState() {
    super.initState();
    _bounce.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted && _winking) {
        setState(() => _winking = false);
      }
    });
  }

  @override
  void didUpdateWidget(covariant NouveauBookmarkMascot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.mood != widget.mood) {
      _winking = false;
      if (!MediaQuery.disableAnimationsOf(context)) {
        _tiltRight = !_tiltRight;
        _bounce.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    _bounce.dispose();
    super.dispose();
  }

  void _handleTap() {
    HapticFeedback.lightImpact();
    _tiltRight = !_tiltRight;
    final reduced = MediaQuery.disableAnimationsOf(context);
    if (reduced) {
      setState(() => _winking = !_winking);
    } else {
      setState(() => _winking = true);
      _bounce.forward(from: 0);
    }
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final tokens = palette.tokens;
    final scheme = palette.scheme;
    final dark = palette.brightness == Brightness.dark;
    final isShy = widget.mood == NouveauMascotMood.shy;
    final isOops = widget.mood == NouveauMascotMood.oops;
    final topColor = dark
        ? Color.alphaBlend(
            palette.compositionAnchor.withValues(alpha: isOops ? 0.22 : 0.28),
            const Color(0xFF1A1A20),
          )
        : Color.alphaBlend(
            tokens.primarySoft.withValues(alpha: isOops ? 0.72 : 0.88),
            scheme.surface,
          );
    final bottomColor = dark
        ? Color.alphaBlend(
            palette.compositionMomentum.withValues(alpha: isOops ? 0.16 : 0.20),
            const Color(0xFF121216),
          )
        : Color.alphaBlend(
            tokens.secondarySoft.withValues(alpha: isOops ? 0.50 : 0.65),
            scheme.surface,
          );
    final strokeColor = dark
        ? palette.compositionAnchor.withValues(alpha: 0.72)
        : Color.lerp(scheme.primary, palette.goldStroke, 0.22)!;
    final inkColor = dark
        ? scheme.onSurface
        : Color.lerp(scheme.onSurface, palette.accentInk, 0.25)!;
    final blushColor = Color.lerp(
      palette.companionAccent,
      const Color(0xFFF48FB1),
      isShy ? 0.62 : 0.42,
    )!.withValues(alpha: dark ? (isShy ? 0.72 : 0.56) : (isShy ? 0.78 : 0.64));
    final auraColor = (isOops ? scheme.error : palette.compositionAnchor)
        .withValues(alpha: dark ? 0.14 : (isOops ? 0.14 : 0.22));
    final sweatColor = Color.lerp(
      dark ? const Color(0xFF81CCF8) : const Color(0xFF56ADE8),
      palette.companionAccent,
      0.16,
    )!;

    final art = SizedBox(
      width: widget.size,
      height: widget.size * (68 / 64),
      child: CustomPaint(
        painter: _BookmarkMascotPainter(
          mood: widget.mood,
          winking: _winking,
          dark: dark,
          topFill: topColor,
          bottomFill: bottomColor,
          stroke: strokeColor,
          ink: inkColor,
          blush: blushColor,
          aura: auraColor,
          leafPrimary: palette.compositionAnchor,
          leafSecondary: palette.compositionMomentum,
          spark: palette.compositionSpark,
          blossom: palette.companionAccent,
          gold: palette.goldStroke,
          sweat: sweatColor,
        ),
      ),
    );

    if (!widget.interactive) {
      return ExcludeSemantics(child: art);
    }

    final bouncy = AnimatedBuilder(
      animation: _bounce,
      builder: (context, child) {
        final t = _bounce.value;
        if (t <= 0 || t >= 1) return child!;
        // Lively mochi physics: squash wide -> hop tall with playful tilt -> rebound.
        double sx = 1.0, sy = 1.0, dy = 0.0, rot = 0.0;
        final dir = _tiltRight ? 1.0 : -1.0;
        if (t < 0.20) {
          final u = Curves.easeOut.transform(t / 0.20);
          sx = 1.0 + 0.16 * u;
          sy = 1.0 - 0.16 * u;
          dy = 2.0 * u;
          rot = -0.04 * dir * u;
        } else if (t < 0.52) {
          final u = Curves.easeOutCubic.transform((t - 0.20) / 0.32);
          sx = 1.16 - 0.24 * u;
          sy = 0.84 + 0.28 * u;
          dy = 2.0 - 9.0 * u;
          rot = (-0.04 + 0.12 * u) * dir;
        } else if (t < 0.78) {
          final u = Curves.easeInOut.transform((t - 0.52) / 0.26);
          sx = 0.92 + 0.16 * u;
          sy = 1.12 - 0.19 * u;
          dy = -7.0 + 8.0 * u;
          rot = (0.08 - 0.12 * u) * dir;
        } else {
          final u = Curves.easeOutBack.transform((t - 0.78) / 0.22);
          sx = 1.08 - 0.08 * u;
          sy = 0.93 + 0.07 * u;
          dy = 1.0 * (1.0 - u);
          rot = -0.04 * dir * (1.0 - u);
        }
        return Transform.translate(
          offset: Offset(0, dy),
          child: Transform.rotate(
            angle: rot,
            alignment: Alignment.bottomCenter,
            child: Transform.scale(
              scaleX: sx,
              scaleY: sy,
              alignment: Alignment.bottomCenter,
              child: child,
            ),
          ),
        );
      },
      child: art,
    );

    final interactive = PrismPress(
      onTap: _handleTap,
      scaleDown: 0.92,
      borderRadius: BorderRadius.circular(widget.size * 0.6),
      child: bouncy,
    );

    if (widget.semanticLabel != null && widget.semanticLabel!.isNotEmpty) {
      return Semantics(
        button: true,
        label: widget.semanticLabel,
        excludeSemantics: true,
        child: interactive,
      );
    }
    return ExcludeFocus(child: ExcludeSemantics(child: interactive));
  }
}

class _BookmarkMascotPainter extends CustomPainter {
  const _BookmarkMascotPainter({
    required this.mood,
    required this.winking,
    required this.dark,
    required this.topFill,
    required this.bottomFill,
    required this.stroke,
    required this.ink,
    required this.blush,
    required this.aura,
    required this.leafPrimary,
    required this.leafSecondary,
    required this.spark,
    required this.blossom,
    required this.gold,
    required this.sweat,
  });

  final NouveauMascotMood mood;
  final bool winking;
  final bool dark;
  final Color topFill;
  final Color bottomFill;
  final Color stroke;
  final Color ink;
  final Color blush;
  final Color aura;
  final Color leafPrimary;
  final Color leafSecondary;
  final Color spark;
  final Color blossom;
  final Color gold;
  final Color sweat;

  void _drawStar(
    Canvas canvas,
    Offset center,
    double outer,
    double inner,
    Paint paint,
  ) {
    final path = Path();
    for (var i = 0; i < 8; i++) {
      final angle = -math.pi / 2 + i * (math.pi / 4);
      final r = i.isEven ? outer : inner;
      final pt = Offset(
        center.dx + math.cos(angle) * r,
        center.dy + math.sin(angle) * r,
      );
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  void _drawSweatDrop(Canvas canvas, Offset tip) {
    // Classic anime sweat drop floating crisply beside the upper-left temple.
    canvas.save();
    canvas.translate(tip.dx, tip.dy);
    canvas.rotate(-0.24);
    final drop = Path()
      ..moveTo(0, -4.8)
      ..cubicTo(2.0, -1.0, 3.4, 1.2, 3.2, 3.3)
      ..cubicTo(2.9, 5.2, -2.9, 5.2, -3.2, 3.3)
      ..cubicTo(-3.4, 1.2, -2.0, -1.0, 0, -4.8)
      ..close();
    canvas.drawPath(drop, Paint()..color = sweat);
    canvas.drawPath(
      drop,
      Paint()
        ..color = stroke.withValues(alpha: dark ? 0.85 : 0.76)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.15
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawCircle(
      const Offset(-0.95, 1.85),
      0.9,
      Paint()..color = Colors.white.withValues(alpha: 0.92),
    );
    canvas.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 64.0, size.height / 68.0);

    // Soft botanical glow beneath the squishy mochi bookmark spirit.
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(32, 43), width: 54, height: 38),
      Paint()
        ..shader = RadialGradient(colors: [aura, aura.withValues(alpha: 0)])
            .createShader(
              Rect.fromCenter(
                center: const Offset(32, 43),
                width: 56,
                height: 40,
              ),
            ),
    );

    // Subtle grounded contact shadow for a soft resting silhouette.
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(32, 54.5), width: 42, height: 7.5),
      Paint()
        ..color = Colors.black.withValues(alpha: dark ? 0.30 : 0.08)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.2),
    );

    // Clean, ultra-squishy mochi/mendako bookmark blob body:
    // smooth rounded dome tapering gently into a soft 3-bump ruffled skirt.
    final body = Path()
      ..moveTo(32.0, 21.5)
      ..cubicTo(43.8, 21.5, 51.0, 29.8, 52.6, 42.4)
      ..cubicTo(53.5, 48.2, 54.2, 51.4, 51.8, 53.0)
      ..cubicTo(49.2, 54.6, 46.2, 52.0, 42.4, 52.2)
      ..cubicTo(38.8, 52.4, 36.2, 55.0, 32.0, 55.0)
      ..cubicTo(27.8, 55.0, 25.2, 52.4, 21.6, 52.2)
      ..cubicTo(17.8, 52.0, 14.8, 54.6, 12.2, 53.0)
      ..cubicTo(9.8, 51.4, 10.5, 48.2, 11.4, 42.4)
      ..cubicTo(13.0, 29.8, 20.2, 21.5, 32.0, 21.5)
      ..close();

    // Soft cel-shaded gradient fill — clean, warm, and uncluttered.
    canvas.drawPath(
      body,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [topFill, bottomFill],
        ).createShader(const Rect.fromLTWH(10, 21, 44, 35)),
    );

    // Single crisp gloss highlight pill on the upper-left dome.
    canvas.save();
    canvas.clipPath(body);
    canvas.save();
    canvas.translate(22.5, 28.5);
    canvas.rotate(-0.55);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: 9.5, height: 3.6),
        const Radius.circular(2),
      ),
      Paint()..color = Colors.white.withValues(alpha: dark ? 0.16 : 0.62),
    );
    canvas.restore();
    // Very soft lower bounce glow along the base rim.
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(32, 54), width: 42, height: 8),
      Paint()..color = Colors.white.withValues(alpha: dark ? 0.08 : 0.28),
    );
    canvas.restore();

    // Crisp, friendly rounded mascot outline.
    canvas.drawPath(
      body,
      Paint()
        ..color = stroke.withValues(alpha: dark ? 0.92 : 0.88)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.9
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );

    // Signature side accessory: chunky, glossy dual-petal botanical clip
    // tucked softly on the upper-right temple; droops gently in `oops`.
    final clipOffset = switch (mood) {
      NouveauMascotMood.oops => const Offset(45.8, 27.6),
      NouveauMascotMood.explorer => const Offset(45.2, 25.8),
      NouveauMascotMood.shy => const Offset(45.5, 26.8),
      _ => const Offset(45.4, 26.2),
    };
    final clipAngle = switch (mood) {
      NouveauMascotMood.oops => 0.78,
      NouveauMascotMood.explorer => 0.30,
      NouveauMascotMood.shy => 0.56,
      _ => 0.42,
    };
    canvas.save();
    canvas.translate(clipOffset.dx, clipOffset.dy);
    canvas.rotate(clipAngle);
    final upperCharm = Path()
      ..moveTo(0, 0)
      ..cubicTo(3.4, -7.2, 9.8, -8.8, 12.0, -5.0)
      ..cubicTo(13.2, -2.0, 6.2, 2.2, 0, 0)
      ..close();
    final lowerCharm = Path()
      ..moveTo(0, 0.8)
      ..cubicTo(6.2, 0.4, 10.8, 3.6, 9.6, 7.2)
      ..cubicTo(8.2, 10.2, 2.4, 7.0, 0, 0.8)
      ..close();
    final charmStroke = Paint()
      ..color = stroke.withValues(alpha: dark ? 0.88 : 0.82)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.45
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(lowerCharm, Paint()..color = spark);
    canvas.drawPath(lowerCharm, charmStroke);
    canvas.drawPath(upperCharm, Paint()..color = leafPrimary);
    canvas.drawPath(upperCharm, charmStroke);
    canvas.drawCircle(
      const Offset(0.2, 0.4),
      1.7,
      Paint()..color = dark ? Colors.white.withValues(alpha: 0.9) : topFill,
    );
    canvas.drawCircle(
      const Offset(0.2, 0.4),
      1.7,
      Paint()
        ..color = stroke.withValues(alpha: dark ? 0.88 : 0.82)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    canvas.restore();

    // Minimalist, ultra-expressive low-set face (zero clutter!).
    final blushPaint = Paint()..color = blush;
    final blushWidth = mood == NouveauMascotMood.shy ? 8.6 : 7.4;
    final blushHeight = mood == NouveauMascotMood.shy ? 4.3 : 3.8;
    canvas.drawOval(
      Rect.fromCenter(
        center: const Offset(19.2, 43.2),
        width: blushWidth,
        height: blushHeight,
      ),
      blushPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: const Offset(44.8, 43.2),
        width: blushWidth,
        height: blushHeight,
      ),
      blushPaint,
    );
    if (mood == NouveauMascotMood.shy) {
      final shyLine = Paint()
        ..color = ink.withValues(alpha: 0.28)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.05
        ..strokeCap = StrokeCap.round;
      for (final cx in [18.0, 20.4, 43.6, 46.0]) {
        canvas.drawLine(
          Offset(cx - 0.8, 44.5),
          Offset(cx + 0.8, 42.1),
          shyLine,
        );
      }
    }

    final eyeFill = Paint()..color = ink;
    final eyeStroke = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.1
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final catchlight = Paint()..color = Colors.white;

    void drawSqueezeEye(Offset c, {required bool left}) {
      final dir = left ? 1.0 : -1.0;
      canvas.drawPath(
        Path()
          ..moveTo(c.dx - 3.7 * dir, c.dy - 2.7)
          ..lineTo(c.dx + 2.7 * dir, c.dy)
          ..lineTo(c.dx - 3.7 * dir, c.dy + 2.7),
        eyeStroke,
      );
    }

    void drawHappyArc(Offset c) {
      canvas.drawPath(
        Path()
          ..moveTo(c.dx - 3.2, c.dy + 1.0)
          ..quadraticBezierTo(c.dx, c.dy - 2.8, c.dx + 3.2, c.dy + 1.0),
        eyeStroke,
      );
    }

    void drawDreamyArc(Offset c) {
      canvas.drawPath(
        Path()
          ..moveTo(c.dx - 3.2, c.dy - 0.6)
          ..quadraticBezierTo(c.dx, c.dy + 2.7, c.dx + 3.2, c.dy - 0.6),
        eyeStroke,
      );
    }

    void drawRoundEye(
      Offset c, {
      bool star = false,
      double width = 4.8,
      double height = 5.8,
    }) {
      canvas.drawOval(
        Rect.fromCenter(
          center: c,
          width: star ? 5.6 : width,
          height: star ? 5.6 : height,
        ),
        eyeFill,
      );
      if (star) {
        _drawStar(
          canvas,
          Offset(c.dx - 0.7, c.dy - 0.8),
          1.9,
          0.65,
          catchlight,
        );
      } else {
        canvas.drawCircle(Offset(c.dx - 0.9, c.dy - 1.2), 1.15, catchlight);
        canvas.drawCircle(Offset(c.dx + 0.95, c.dy + 1.1), 0.5, catchlight);
      }
    }

    const leftEye = Offset(24.0, 39.2);
    const rightEye = Offset(40.0, 39.2);
    if (winking) {
      if (mood == NouveauMascotMood.oops) {
        // Tapping a flustered `> <` mascot gives a cheering `^ ^` bounce!
        drawHappyArc(leftEye);
        drawHappyArc(rightEye);
      } else {
        drawSqueezeEye(leftEye, left: true);
        drawSqueezeEye(rightEye, left: false);
      }
    } else {
      switch (mood) {
        case NouveauMascotMood.oops:
          drawSqueezeEye(leftEye, left: true);
          drawSqueezeEye(rightEye, left: false);
        case NouveauMascotMood.cozy:
          drawHappyArc(leftEye);
          drawHappyArc(rightEye);
        case NouveauMascotMood.nostalgic:
          drawDreamyArc(leftEye);
          drawDreamyArc(rightEye);
        case NouveauMascotMood.explorer:
          drawRoundEye(leftEye, star: true);
          drawRoundEye(rightEye, star: true);
        case NouveauMascotMood.shy:
          drawRoundEye(
            Offset(leftEye.dx + 0.9, leftEye.dy + 0.7),
            width: 4.1,
            height: 4.6,
          );
          drawRoundEye(
            Offset(rightEye.dx - 0.9, rightEye.dy + 0.7),
            width: 4.1,
            height: 4.6,
          );
        case NouveauMascotMood.curious:
          drawRoundEye(Offset(leftEye.dx + 0.5, leftEye.dy - 0.4));
          drawRoundEye(Offset(rightEye.dx + 0.5, rightEye.dy - 0.4));
        case NouveauMascotMood.balanced:
          drawRoundEye(leftEye);
          drawRoundEye(rightEye);
      }
    }

    // Mouth tailored to the active mood.
    final mouthPaint = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.55
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    if (!winking && mood == NouveauMascotMood.oops) {
      // Wavy flustered mouth (`﹏`) paired with `> <` eyes.
      canvas.drawPath(
        Path()
          ..moveTo(27.8, 43.7)
          ..quadraticBezierTo(29.2, 41.9, 30.6, 43.6)
          ..quadraticBezierTo(32.0, 45.1, 33.4, 43.6)
          ..quadraticBezierTo(34.8, 41.9, 36.2, 43.7),
        mouthPaint,
      );
    } else if (!winking && mood == NouveauMascotMood.shy) {
      // Tiny quiet curve for shy / restricted states.
      canvas.drawPath(
        Path()
          ..moveTo(30.3, 43.4)
          ..quadraticBezierTo(32.0, 44.5, 33.7, 43.4),
        mouthPaint,
      );
    } else if (!winking && mood == NouveauMascotMood.nostalgic) {
      // Gentle, serene closed smile.
      canvas.drawPath(
        Path()
          ..moveTo(29.8, 42.9)
          ..quadraticBezierTo(32.0, 44.7, 34.2, 42.9),
        mouthPaint,
      );
    } else {
      // Playful cat-curl mouth (ω) centered between the cheeks.
      canvas.drawPath(
        Path()
          ..moveTo(29.6, 42.6)
          ..quadraticBezierTo(30.8, 44.3, 32.0, 42.7)
          ..quadraticBezierTo(33.2, 44.3, 34.4, 42.6),
        mouthPaint,
      );
    }

    // Subtle floating mood charm beside the upper-left dome.
    switch (mood) {
      case NouveauMascotMood.oops:
        _drawSweatDrop(canvas, const Offset(10.4, 21.8));
      case NouveauMascotMood.explorer:
        _drawStar(
          canvas,
          const Offset(11.0, 21.0),
          3.8,
          1.25,
          Paint()..color = spark,
        );
      case NouveauMascotMood.nostalgic:
        canvas.drawCircle(
          const Offset(11.8, 23.0),
          2.1,
          Paint()..color = blossom.withValues(alpha: 0.92),
        );
      case NouveauMascotMood.shy:
        canvas.drawCircle(
          const Offset(12.4, 23.4),
          1.8,
          Paint()..color = blossom.withValues(alpha: 0.85),
        );
      case NouveauMascotMood.curious:
        // Dainty floating question hook + dot in secondary spark accent.
        final qPaint = Paint()
          ..color = spark
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.75
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round;
        canvas.drawPath(
          Path()
            ..moveTo(10.0, 17.8)
            ..cubicTo(10.0, 15.0, 14.6, 15.0, 14.6, 17.6)
            ..cubicTo(14.6, 19.3, 12.4, 19.5, 12.4, 21.1),
          qPaint,
        );
        canvas.drawCircle(
          const Offset(12.4, 23.7),
          1.15,
          Paint()..color = spark,
        );
      case NouveauMascotMood.cozy:
      case NouveauMascotMood.balanced:
        canvas.drawCircle(
          const Offset(12.0, 22.8),
          2.1,
          Paint()..color = spark,
        );
        canvas.drawCircle(
          const Offset(15.4, 18.8),
          1.05,
          Paint()..color = spark.withValues(alpha: 0.72),
        );
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _BookmarkMascotPainter old) =>
      old.mood != mood ||
      old.winking != winking ||
      old.dark != dark ||
      old.topFill != topFill ||
      old.bottomFill != bottomFill ||
      old.stroke != stroke ||
      old.ink != ink ||
      old.blush != blush ||
      old.aura != aura ||
      old.leafPrimary != leafPrimary ||
      old.leafSecondary != leafSecondary ||
      old.spark != spark ||
      old.blossom != blossom ||
      old.gold != gold ||
      old.sweat != sweat;
}

/// Interactive rounded-arc botanical composition ring cradling a central charm
/// (defaulting to [NouveauBookmarkMascot]) and petal-pip ingredient pills.
class NouveauCompositionRing extends StatefulWidget {
  const NouveauCompositionRing({
    super.key,
    required this.slices,
    this.title,
    this.subtitle,
    this.center,
    this.ringSize = 104,
    this.strokeWidth = 9.5,
    this.interactive = true,
    this.semanticsLabel,
    this.pillSurfaceColor,
    this.pillBorderColor,
    this.inkColor,
    this.mutedInkColor,
    this.trackColor,
  }) : assert(ringSize >= 56),
       assert(strokeWidth >= 4);

  final List<NouveauCompositionSlice> slices;
  final String? title;
  final String? subtitle;
  final Widget? center;
  final double ringSize;
  final double strokeWidth;
  final bool interactive;
  final String? semanticsLabel;
  final Color? pillSurfaceColor;
  final Color? pillBorderColor;
  final Color? inkColor;
  final Color? mutedInkColor;
  final Color? trackColor;

  @override
  State<NouveauCompositionRing> createState() => _NouveauCompositionRingState();
}

class _NouveauCompositionRingState extends State<NouveauCompositionRing> {
  int? _activeIndex;

  void _toggle(int index) {
    if (!widget.interactive) return;
    setState(() => _activeIndex = _activeIndex == index ? null : index);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final scheme = palette.scheme;
    final text = Theme.of(context).textTheme;
    final dark = palette.brightness == Brightness.dark;
    final pillInk = widget.inkColor ?? scheme.onSurface;
    final pillMutedInk = widget.mutedInkColor ?? scheme.onSurfaceVariant;
    final hasHeading =
        (widget.title != null && widget.title!.isNotEmpty) ||
        (widget.subtitle != null && widget.subtitle!.isNotEmpty);

    final summary =
        widget.semanticsLabel ??
        widget.slices
            .map(
              (s) =>
                  s.valueLabel == null ? s.label : '${s.label} ${s.valueLabel}',
            )
            .join(', ');

    final validEntries = <({int index, double fraction, Color color})>[];
    for (var i = 0; i < widget.slices.length; i++) {
      final s = widget.slices[i];
      if (s.fraction.isFinite && s.fraction > 0) {
        validEntries.add((
          index: i,
          fraction: s.fraction.clamp(0.0, 1.0),
          color: s.color,
        ));
      }
    }

    final ringWidget = SizedBox(
      width: widget.ringSize,
      height: widget.ringSize,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: Semantics(
              container: true,
              label: summary,
              excludeSemantics: true,
              child: CustomPaint(
                painter: _CompositionRingPainter(
                  entries: validEntries,
                  activeSliceIndex: _activeIndex,
                  strokeWidth: widget.strokeWidth,
                  trackColor:
                      widget.trackColor ??
                      scheme.surfaceContainerHighest.withValues(
                        alpha: dark ? 0.40 : 0.65,
                      ),
                  goldColor: (widget.pillBorderColor ?? palette.goldStroke)
                      .withValues(alpha: dark ? 0.25 : 0.36),
                ),
              ),
            ),
          ),
          widget.center ??
              NouveauBookmarkMascot(
                size: widget.ringSize * 0.56,
                onTap: widget.interactive && _activeIndex != null
                    ? () => setState(() => _activeIndex = null)
                    : null,
              ),
        ],
      ),
    );

    Widget buildPill(int index, NouveauCompositionSlice slice) {
      final selected = _activeIndex == index;
      final dimmed = _activeIndex != null && !selected;
      final pill = AnimatedContainer(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : NouveauMotion.quick,
        padding: EdgeInsets.symmetric(
          horizontal: hasHeading ? 7.5 : 8.5,
          vertical: hasHeading ? 4.5 : 4.2,
        ),
        decoration: BoxDecoration(
          color: selected
              ? slice.color.withValues(alpha: dark ? 0.20 : 0.13)
              : (widget.pillSurfaceColor ??
                    (dark
                        ? scheme.surfaceContainerLow
                        : scheme.surfaceContainerLowest)),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected
                ? slice.color.withValues(alpha: 0.65)
                : (widget.pillBorderColor ?? palette.hairline),
            width: 1,
          ),
        ),
        child: Opacity(
          opacity: dimmed ? 0.55 : 1.0,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 8.5,
                height: 8.5,
                child: CustomPaint(painter: _PetalPipPainter(slice.color)),
              ),
              const SizedBox(width: 4.5),
              Flexible(
                child: Text(
                  slice.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.labelMedium?.copyWith(
                    fontSize: 12.2,
                    color: pillInk,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ),
              if (slice.valueLabel != null) ...[
                const SizedBox(width: 3.0),
                Text(
                  slice.valueLabel!,
                  style: text.labelMedium?.copyWith(
                    fontSize: 12.2,
                    color: selected ? slice.color : pillMutedInk,
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ],
          ),
        ),
      );

      if (!widget.interactive) return ExcludeSemantics(child: pill);
      return Semantics(
        button: true,
        selected: selected,
        label: slice.valueLabel == null
            ? slice.label
            : '${slice.label} ${slice.valueLabel}',
        excludeSemantics: true,
        child: PrismPress(
          onTap: () => _toggle(index),
          borderRadius: BorderRadius.circular(999),
          scaleDown: 0.96,
          child: pill,
        ),
      );
    }

    Widget pillsWrap({bool center = false}) => Wrap(
      alignment: center ? WrapAlignment.center : WrapAlignment.start,
      spacing: 6,
      runSpacing: 6,
      children: [
        for (var i = 0; i < widget.slices.length; i++)
          buildPill(i, widget.slices[i]),
      ],
    );

    return LayoutBuilder(
      builder: (context, bounds) {
        final stacked =
            bounds.maxWidth < 310 ||
            MediaQuery.textScalerOf(context).scale(14) > 19.5;
        if (!hasHeading) {
          if (stacked) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ringWidget,
                if (widget.slices.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: widget.slices.length == 4
                          ? 236
                          : bounds.maxWidth,
                    ),
                    child: pillsWrap(center: true),
                  ),
                ],
              ],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ringWidget,
              if (widget.slices.isNotEmpty) ...[
                const SizedBox(width: 14),
                Expanded(child: pillsWrap()),
              ],
            ],
          );
        }

        final headingColumn = Column(
          crossAxisAlignment: stacked
              ? CrossAxisAlignment.center
              : CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.title != null && widget.title!.isNotEmpty)
              Semantics(
                header: true,
                child: Text(
                  widget.title!,
                  textAlign: stacked ? TextAlign.center : TextAlign.start,
                  style: text.headlineSmall?.copyWith(color: scheme.onSurface),
                ),
              ),
            if (widget.subtitle != null && widget.subtitle!.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                widget.subtitle!,
                textAlign: stacked ? TextAlign.center : TextAlign.start,
                style: text.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        );

        return Column(
          crossAxisAlignment: stacked
              ? CrossAxisAlignment.center
              : CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (stacked) ...[
              ringWidget,
              const SizedBox(height: 14),
              headingColumn,
            ] else
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  ringWidget,
                  const SizedBox(width: 18),
                  Expanded(child: headingColumn),
                ],
              ),
            if (widget.slices.isNotEmpty) ...[
              const SizedBox(height: 16),
              pillsWrap(),
            ],
          ],
        );
      },
    );
  }
}

class _CompositionRingPainter extends CustomPainter {
  const _CompositionRingPainter({
    required this.entries,
    required this.activeSliceIndex,
    required this.strokeWidth,
    required this.trackColor,
    required this.goldColor,
  });

  final List<({int index, double fraction, Color color})> entries;
  final int? activeSliceIndex;
  final double strokeWidth;
  final Color trackColor;
  final Color goldColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth - 5) / 2;
    if (radius <= 0) return;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth * 0.72,
    );

    final innerRadius = radius - strokeWidth * 0.96;
    if (innerRadius > 4) {
      canvas.drawCircle(
        center,
        innerRadius,
        Paint()
          ..color = goldColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.85,
      );
    }

    if (entries.isEmpty) return;
    final total = entries.fold<double>(0, (sum, e) => sum + e.fraction);
    if (total <= 0) return;

    final rect = Rect.fromCircle(center: center, radius: radius);
    if (entries.length == 1) {
      final only = entries.first;
      canvas.drawArc(
        rect,
        0,
        math.pi * 2,
        false,
        Paint()
          ..color = only.color
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth,
      );
      return;
    }

    // Reserve enough angular gap so round end-caps always breathe cleanly.
    final centerGap = math.min(
      (math.pi * 2 * 0.36) / entries.length,
      (strokeWidth / radius) + 0.068,
    );
    final available = math.pi * 2 - entries.length * centerGap;
    var cursor = -math.pi / 2 + centerGap / 2;
    for (final entry in entries) {
      final sweep = math.max(0.03, available * (entry.fraction / total));
      final isActive = activeSliceIndex == entry.index;
      final isDimmed = activeSliceIndex != null && !isActive;

      if (isActive) {
        canvas.drawArc(
          rect,
          cursor,
          sweep,
          false,
          Paint()
            ..color = entry.color.withValues(alpha: 0.24)
            ..style = PaintingStyle.stroke
            ..strokeWidth = strokeWidth + 4.8
            ..strokeCap = StrokeCap.round,
        );
      }

      canvas.drawArc(
        rect,
        cursor,
        sweep,
        false,
        Paint()
          ..color = isDimmed ? entry.color.withValues(alpha: 0.45) : entry.color
          ..style = PaintingStyle.stroke
          ..strokeWidth = isActive ? strokeWidth + 1.8 : strokeWidth
          ..strokeCap = StrokeCap.round,
      );
      cursor += sweep + centerGap;
    }
  }

  @override
  bool shouldRepaint(covariant _CompositionRingPainter old) =>
      old.activeSliceIndex != activeSliceIndex ||
      old.strokeWidth != strokeWidth ||
      old.trackColor != trackColor ||
      old.goldColor != goldColor ||
      old.entries.length != entries.length ||
      _entriesChanged(old.entries, entries);

  bool _entriesChanged(
    List<({int index, double fraction, Color color})> a,
    List<({int index, double fraction, Color color})> b,
  ) {
    for (var i = 0; i < a.length; i++) {
      if (a[i].index != b[i].index ||
          a[i].fraction != b[i].fraction ||
          a[i].color != b[i].color) {
        return true;
      }
    }
    return false;
  }
}

class _PetalPipPainter extends CustomPainter {
  const _PetalPipPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(-0.42);
    final w = size.width;
    final h = size.height;
    final leaf = Path()
      ..moveTo(0, h * 0.48)
      ..cubicTo(w * 0.56, h * 0.16, w * 0.46, -h * 0.36, 0, -h * 0.48)
      ..cubicTo(-w * 0.46, -h * 0.36, -w * 0.56, h * 0.16, 0, h * 0.48)
      ..close();
    canvas.drawPath(leaf, Paint()..color = color);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _PetalPipPainter old) => old.color != color;
}

/// User override state displayed by [NouveauTasteMap] stones and
/// [NouveauTasteTagChip] tokens.
enum NouveauTasteOverrideState { normal, boost, snooze }

/// Immutable display entry inside [NouveauTasteMap].
@immutable
class NouveauTasteTileData {
  const NouveauTasteTileData({
    required this.label,
    required this.stageLabel,
    required this.tone,
    required this.strength,
    this.overrideState = NouveauTasteOverrideState.normal,
    this.semanticLabel,
    this.onTap,
  });

  final String label;
  final String stageLabel;
  final NouveauVitalityTone tone;
  final double strength;
  final NouveauTasteOverrideState overrideState;
  final String? semanticLabel;
  final VoidCallback? onTap;
}

@immutable
class _TileVisual {
  const _TileVisual({
    required this.topFill,
    required this.bottomFill,
    required this.borderColor,
    required this.borderWidth,
    required this.titleInk,
    required this.badgeFill,
    required this.badgeInk,
    required this.watermarkInk,
    required this.glintAlpha,
  });

  final Color topFill;
  final Color bottomFill;
  final Color borderColor;
  final double borderWidth;
  final Color titleInk;
  final Color badgeFill;
  final Color badgeInk;
  final Color watermarkInk;
  final double glintAlpha;

  static _TileVisual fromTokens({
    required int index,
    required NouveauPalette palette,
    required bool boost,
    required bool active,
  }) {
    final tokens = palette.tokens;
    final scheme = palette.scheme;
    final dark = palette.brightness == Brightness.dark;
    final slot = index % tokens.glazeFills.length;

    // Unified same-family ceramic glaze ladder: every tile breathes within one
    // cohesive OKLCH tonal family, stepping gently in lightness and chroma by
    // rank instead of forcing hierarchy with an abrupt opaque brick.
    final glaze = tokens.glazeFills[slot];
    final glazeOklch = NouveauOklch.fromColor(glaze);
    final isPrimary = index == 0;
    final isSecondary = index == 1;
    final accent = tokens.series[slot];
    final ink = tokens.glazeInks[slot];
    final line = tokens.glazeLines[slot];

    final Color top;
    final Color bot;
    if (dark) {
      // Crisp translucent smoked obsidian tiles: neutral dark glass base with
      // restrained rank-stepped dual-token sheen, zero muddy dark gradients.
      const smokedBase = Color(0xFF131317);
      const rankAlphas = [0.23, 0.18, 0.13, 0.105, 0.085, 0.070, 0.060];
      final baseAlpha = (rankAlphas[slot] + (active ? 0.07 : 0.0)).clamp(
        0.04,
        0.34,
      );
      top = Color.alphaBlend(accent.withValues(alpha: baseAlpha), smokedBase);
      bot = Color.alphaBlend(
        accent.withValues(alpha: (baseAlpha * 0.72).clamp(0.03, 0.28)),
        smokedBase,
      );
    } else {
      top = glazeOklch
          .copyWith(
            l: (glazeOklch.l + 0.015 + (active ? 0.020 : 0.0)).clamp(0.0, 1.0),
          )
          .toColor();
      bot = glazeOklch
          .copyWith(
            l: (glazeOklch.l - 0.010 + (active ? 0.010 : 0.0)).clamp(0.0, 1.0),
          )
          .toColor();
    }

    return _TileVisual(
      topFill: top,
      bottomFill: bot,
      borderColor: boost
          ? palette.goldStroke.withValues(alpha: active ? 0.96 : 0.86)
          : (dark
                ? (isPrimary || isSecondary
                      ? line.withValues(
                          alpha: active ? 0.78 : (isPrimary ? 0.56 : 0.44),
                        )
                      : Colors.white.withValues(alpha: active ? 0.28 : 0.13))
                : line.withValues(
                    alpha: active
                        ? 0.72
                        : (isPrimary ? 0.56 : (isSecondary ? 0.44 : 0.34)),
                  )),
      borderWidth: active ? 1.85 : (isPrimary ? 1.3 : (boost ? 1.35 : 1.0)),
      titleInk: (isPrimary || isSecondary) ? ink : scheme.onSurface,
      badgeFill: accent.withValues(
        alpha: isPrimary ? (dark ? 0.20 : 0.14) : (dark ? 0.14 : 0.11),
      ),
      badgeInk: ink,
      watermarkInk: accent.withValues(
        alpha: isPrimary ? (dark ? 0.20 : 0.18) : (dark ? 0.15 : 0.14),
      ),
      glintAlpha: dark ? (isPrimary ? 0.10 : 0.06) : (isPrimary ? 0.52 : 0.42),
    );
  }
}

/// Organic botanical pebble mosaic whose weighted stone areas directly express
/// each topic's relative influence via a deterministic Power Diagram
/// (Laguerre–Voronoi) packed inside a rounded superellipse cushion.
///
/// Falls back to soft wrapping organic capsules for single items, narrow
/// panels, or large accessibility text scaling (`> 1.45×`).
class NouveauTasteMap extends StatefulWidget {
  const NouveauTasteMap({
    super.key,
    required this.tiles,
    this.spacing = 7,
    this.interactive = true,
  });

  final List<NouveauTasteTileData> tiles;
  final double spacing;
  final bool interactive;

  @override
  State<NouveauTasteMap> createState() => _NouveauTasteMapState();
}

class _NouveauTasteMapState extends State<NouveauTasteMap> {
  int? _hoveredIndex;
  int? _focusedIndex;
  int? _pressedIndex;

  @override
  Widget build(BuildContext context) {
    final tiles = widget.tiles;
    if (tiles.isEmpty) return const SizedBox.shrink();

    final palette = context.nouveau;

    return LayoutBuilder(
      builder: (context, bounds) {
        final textScale = MediaQuery.textScalerOf(context).scale(14) / 14.0;
        final useMosaic =
            tiles.length >= 2 && bounds.maxWidth >= 288 && textScale <= 1.45;
        if (!useMosaic) {
          return Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < tiles.length; i++)
                _OrganicTasteCapsule(
                  index: i,
                  data: tiles[i],
                  interactive: widget.interactive,
                ),
            ],
          );
        }

        final items = tiles.take(8).toList(growable: false);
        final width = bounds.maxWidth;
        final height = items.length == 2
            ? 116.0
            : (items.length <= 4 ? 178.0 : (items.length <= 6 ? 232.0 : 258.0));
        final cells = _computePebbleMosaic(
          items,
          width: width,
          height: height,
          gap: widget.spacing.clamp(4.0, 12.0),
        );
        final text = Theme.of(context).textTheme;
        final disableMotion = MediaQuery.disableAnimationsOf(context);
        final visuals = [
          for (var i = 0; i < items.length; i++)
            _TileVisual.fromTokens(
              index: i,
              palette: palette,
              boost: items[i].overrideState == NouveauTasteOverrideState.boost,
              active:
                  _hoveredIndex == i ||
                  _focusedIndex == i ||
                  _pressedIndex == i,
            ),
        ];

        return SizedBox(
          width: width,
          height: height,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: ExcludeSemantics(
                  child: CustomPaint(
                    painter: _TastePebbleMosaicPainter(
                      cells: cells,
                      visuals: visuals,
                    ),
                  ),
                ),
              ),
              for (var i = 0; i < cells.length; i++)
                _buildPebbleOverlay(
                  context,
                  index: i,
                  cell: cells[i],
                  data: items[i],
                  visual: visuals[i],
                  text: text,
                  disableMotion: disableMotion,
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPebbleOverlay(
    BuildContext context, {
    required int index,
    required _PebbleCell cell,
    required NouveauTasteTileData data,
    required _TileVisual visual,
    required TextTheme text,
    required bool disableMotion,
  }) {
    final bounds = cell.path.getBounds();
    if (bounds.isEmpty) return const SizedBox.shrink();

    final localPath = cell.path.shift(-bounds.topLeft);
    final safe = cell.safeRect;
    final localSafe = safe.shift(-bounds.topLeft);
    final enabled = widget.interactive && data.onTap != null;
    final pressed = _pressedIndex == index;
    final overrideIcon = switch (data.overrideState) {
      NouveauTasteOverrideState.boost => Icons.north_rounded,
      NouveauTasteOverrideState.snooze => Icons.south_rounded,
      NouveauTasteOverrideState.normal => null,
    };

    final titleSize = index == 0 && safe.width >= 96
        ? 18.5
        : (index == 1 && safe.width >= 88
              ? 15.8
              : (safe.width >= 86 && safe.height >= 48 ? 14.4 : 12.2));
    final inlineBadge = safe.height < 48 && safe.width >= 82;

    final stageChip = Container(
      padding: const EdgeInsets.symmetric(horizontal: 6.5, vertical: 2.0),
      decoration: BoxDecoration(
        color: visual.badgeFill,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (overrideIcon != null) ...[
            Icon(overrideIcon, size: 10.0, color: visual.badgeInk),
            const SizedBox(width: 1.5),
          ],
          Flexible(
            child: Text(
              data.stageLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.labelSmall?.copyWith(
                color: visual.badgeInk,
                fontSize: 10.0,
                fontWeight: FontWeight.w600,
                height: 1.05,
              ),
            ),
          ),
        ],
      ),
    );

    final titleText = Text(
      data.label,
      textAlign: TextAlign.center,
      maxLines: safe.height >= 50 ? 2 : 1,
      overflow: TextOverflow.ellipsis,
      style: text.titleSmall?.copyWith(
        color: visual.titleInk,
        fontSize: titleSize,
        fontWeight: index == 0 ? FontWeight.w700 : FontWeight.w600,
        height: 1.12,
      ),
    );

    final labelContent = inlineBadge
        ? Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(child: titleText),
              const SizedBox(width: 4),
              Flexible(child: stageChip),
            ],
          )
        : Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              titleText,
              if (safe.height >= 36) ...[
                const SizedBox(height: 3.5),
                stageChip,
              ],
            ],
          );

    final inner = Stack(
      children: [
        Positioned.fromRect(
          rect: localSafe,
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: math.max(54.0, localSafe.width),
                ),
                child: labelContent,
              ),
            ),
          ),
        ),
      ],
    );

    final animatedVisual = AnimatedScale(
      scale: pressed ? 0.968 : 1.0,
      duration: disableMotion ? Duration.zero : NouveauMotion.quick,
      curve: NouveauMotion.curve,
      child: SizedBox(width: bounds.width, height: bounds.height, child: inner),
    );

    if (!enabled) {
      return Positioned.fromRect(
        rect: bounds,
        child: Semantics(
          label: data.semanticLabel ?? '${data.label}, ${data.stageLabel}',
          excludeSemantics: true,
          child: animatedVisual,
        ),
      );
    }

    return Positioned.fromRect(
      rect: bounds,
      child: Semantics(
        button: true,
        label: data.semanticLabel ?? '${data.label}, ${data.stageLabel}',
        excludeSemantics: true,
        child: ClipPath(
          clipper: _SinglePebbleClipper(localPath),
          child: FocusableActionDetector(
            mouseCursor: SystemMouseCursors.click,
            onShowHoverHighlight: (hover) =>
                setState(() => _hoveredIndex = hover ? index : null),
            onShowFocusHighlight: (focus) =>
                setState(() => _focusedIndex = focus ? index : null),
            shortcuts: const {
              SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
              SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
            },
            actions: {
              ActivateIntent: CallbackAction<ActivateIntent>(
                onInvoke: (_) {
                  data.onTap?.call();
                  return null;
                },
              ),
            },
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: data.onTap,
              onTapDown: (_) => setState(() => _pressedIndex = index),
              onTapUp: (_) {
                if (_pressedIndex == index) {
                  setState(() => _pressedIndex = null);
                }
              },
              onTapCancel: () {
                if (_pressedIndex == index) {
                  setState(() => _pressedIndex = null);
                }
              },
              child: animatedVisual,
            ),
          ),
        ),
      ),
    );
  }
}

class _OrganicTasteCapsule extends StatelessWidget {
  const _OrganicTasteCapsule({
    required this.index,
    required this.data,
    required this.interactive,
  });

  final int index;
  final NouveauTasteTileData data;
  final bool interactive;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final text = Theme.of(context).textTheme;
    final visual = _TileVisual.fromTokens(
      index: index,
      palette: palette,
      boost: data.overrideState == NouveauTasteOverrideState.boost,
      active: false,
    );
    final overrideIcon = switch (data.overrideState) {
      NouveauTasteOverrideState.boost => Icons.north_rounded,
      NouveauTasteOverrideState.snooze => Icons.south_rounded,
      NouveauTasteOverrideState.normal => null,
    };
    final strength = data.strength.isFinite
        ? data.strength.clamp(0.0, 1.0)
        : 0.3;

    final capsule = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [visual.topFill, visual.bottomFill],
        ),
        border: Border.all(
          color: visual.borderColor,
          width: visual.borderWidth,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 13 + strength * 5,
          vertical: 9 + strength * 2.5,
        ),
        child: Wrap(
          spacing: 6,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              data.label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: text.titleSmall?.copyWith(
                color: visual.titleInk,
                fontWeight: index == 0 ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6.5, vertical: 2),
              decoration: BoxDecoration(
                color: visual.badgeFill,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (overrideIcon != null) ...[
                    Icon(overrideIcon, size: 11, color: visual.badgeInk),
                    const SizedBox(width: 2),
                  ],
                  Text(
                    data.stageLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.labelSmall?.copyWith(
                      color: visual.badgeInk,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      height: 1.1,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    final enabled = interactive && data.onTap != null;
    return Semantics(
      button: enabled,
      label: data.semanticLabel ?? '${data.label}, ${data.stageLabel}',
      excludeSemantics: true,
      child: enabled
          ? PrismPress(
              onTap: data.onTap,
              borderRadius: BorderRadius.circular(22),
              scaleDown: 0.97,
              child: capsule,
            )
          : capsule,
    );
  }
}

class _PebbleCell {
  const _PebbleCell({
    required this.path,
    required this.centroid,
    required this.safeRect,
    required this.area,
  });

  final Path path;
  final Offset centroid;
  final Rect safeRect;
  final double area;
}

class _SinglePebbleClipper extends CustomClipper<Path> {
  const _SinglePebbleClipper(this.path);

  final Path path;

  @override
  Path getClip(Size size) => path;

  @override
  bool shouldReclip(covariant _SinglePebbleClipper old) => old.path != path;
}

double _polygonAreaAndCentroid(
  List<Offset> poly, {
  required Offset fallback,
  required ValueSetter<Offset> onCentroid,
}) {
  if (poly.length < 3) {
    onCentroid(fallback);
    return 0;
  }
  var signed = 0.0;
  var cx = 0.0;
  var cy = 0.0;
  for (var i = 0; i < poly.length; i++) {
    final a = poly[i];
    final b = poly[(i + 1) % poly.length];
    final cross = a.dx * b.dy - b.dx * a.dy;
    signed += cross;
    cx += (a.dx + b.dx) * cross;
    cy += (a.dy + b.dy) * cross;
  }
  final area = signed * 0.5;
  if (area.abs() < 1e-4) {
    onCentroid(fallback);
    return 0;
  }
  onCentroid(Offset(cx / (6 * area), cy / (6 * area)));
  return area.abs();
}

List<Offset> _clipConvexHalfPlane(
  List<Offset> poly,
  Offset normal,
  double maxDot,
) {
  if (poly.isEmpty) return const [];
  final out = <Offset>[];
  var prev = poly.last;
  var prevDist = prev.dx * normal.dx + prev.dy * normal.dy - maxDot;
  var prevInside = prevDist <= 1e-6;
  for (final curr in poly) {
    final currDist = curr.dx * normal.dx + curr.dy * normal.dy - maxDot;
    final currInside = currDist <= 1e-6;
    if (currInside != prevInside) {
      final denom = prevDist - currDist;
      final t = denom.abs() < 1e-9 ? 0.5 : (prevDist / denom).clamp(0.0, 1.0);
      out.add(Offset.lerp(prev, curr, t)!);
    }
    if (currInside) out.add(curr);
    prev = curr;
    prevDist = currDist;
    prevInside = currInside;
  }
  return out;
}

List<Offset> _simplifyShortEdges(List<Offset> poly, {double minEdge = 6.5}) {
  if (poly.length <= 3) return poly;
  final out = List<Offset>.from(poly);
  var changed = true;
  while (changed && out.length > 3) {
    changed = false;
    for (var i = 0; i < out.length; i++) {
      final next = (i + 1) % out.length;
      if ((out[next] - out[i]).distance < minEdge) {
        out[i] = Offset.lerp(out[i], out[next], 0.5)!;
        out.removeAt(next);
        changed = true;
        break;
      }
    }
  }
  return out;
}

Path _roundedPebblePath(List<Offset> poly) {
  final path = Path();
  final count = poly.length;
  if (count < 3) return path;

  final enters = List<Offset>.filled(count, Offset.zero);
  final exits = List<Offset>.filled(count, Offset.zero);
  for (var i = 0; i < count; i++) {
    final prev = poly[(i - 1 + count) % count];
    final curr = poly[i];
    final next = poly[(i + 1) % count];
    final dPrev = (prev - curr).distance;
    final dNext = (next - curr).distance;
    final r = math.min(24.0, 0.42 * math.min(dPrev, dNext));
    enters[i] = dPrev > 1e-4 ? curr + (prev - curr) * (r / dPrev) : curr;
    exits[i] = dNext > 1e-4 ? curr + (next - curr) * (r / dNext) : curr;
  }

  path.moveTo(exits[0].dx, exits[0].dy);
  for (var i = 1; i <= count; i++) {
    final idx = i % count;
    final v = poly[idx];
    final enter = enters[idx];
    final exit = exits[idx];
    path.lineTo(enter.dx, enter.dy);
    final c1 = Offset.lerp(enter, v, 0.60)!;
    final c2 = Offset.lerp(exit, v, 0.60)!;
    path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, exit.dx, exit.dy);
  }
  path.close();
  return path;
}

(double, double)? _scanlineXSpan(List<Offset> poly, double y) {
  var minX = double.infinity;
  var maxX = double.negativeInfinity;
  for (var i = 0; i < poly.length; i++) {
    final a = poly[i];
    final b = poly[(i + 1) % poly.length];
    if ((a.dy <= y && b.dy >= y) || (b.dy <= y && a.dy >= y)) {
      final dy = b.dy - a.dy;
      if (dy.abs() < 1e-6) {
        minX = math.min(minX, math.min(a.dx, b.dx));
        maxX = math.max(maxX, math.max(a.dx, b.dx));
      } else {
        final t = ((y - a.dy) / dy).clamp(0.0, 1.0);
        final x = a.dx + (b.dx - a.dx) * t;
        minX = math.min(minX, x);
        maxX = math.max(maxX, x);
      }
    }
  }
  if (!minX.isFinite || !maxX.isFinite || maxX <= minX) return null;
  return (minX, maxX);
}

(double, double)? _scanlineYSpan(List<Offset> poly, double x) {
  var minY = double.infinity;
  var maxY = double.negativeInfinity;
  for (var i = 0; i < poly.length; i++) {
    final a = poly[i];
    final b = poly[(i + 1) % poly.length];
    if ((a.dx <= x && b.dx >= x) || (b.dx <= x && a.dx >= x)) {
      final dx = b.dx - a.dx;
      if (dx.abs() < 1e-6) {
        minY = math.min(minY, math.min(a.dy, b.dy));
        maxY = math.max(maxY, math.max(a.dy, b.dy));
      } else {
        final t = ((x - a.dx) / dx).clamp(0.0, 1.0);
        final y = a.dy + (b.dy - a.dy) * t;
        minY = math.min(minY, y);
        maxY = math.max(maxY, y);
      }
    }
  }
  if (!minY.isFinite || !maxY.isFinite || maxY <= minY) return null;
  return (minY, maxY);
}

Rect _safeInscribedRect(List<Offset> poly, Offset centroid) {
  if (poly.length < 3) {
    return Rect.fromCenter(center: centroid, width: 48, height: 28);
  }
  var minY = double.infinity;
  var maxY = double.negativeInfinity;
  for (final p in poly) {
    if (p.dy < minY) minY = p.dy;
    if (p.dy > maxY) maxY = p.dy;
  }
  final midY = (minY + maxY) * 0.5;
  final candidates = <double>[
    centroid.dy - 14,
    centroid.dy - 7,
    centroid.dy,
    centroid.dy + 7,
    centroid.dy + 14,
    midY,
  ];
  var bestScore = -1.0;
  var bestRect = Rect.fromCenter(center: centroid, width: 40, height: 24);
  for (final y in candidates) {
    final topSpan = _scanlineXSpan(poly, y - 12);
    final midSpan = _scanlineXSpan(poly, y);
    final botSpan = _scanlineXSpan(poly, y + 12);
    if (midSpan == null) continue;
    final left = math.max(
      midSpan.$1,
      math.max(topSpan?.$1 ?? midSpan.$1, botSpan?.$1 ?? midSpan.$1),
    );
    final right = math.min(
      midSpan.$2,
      math.min(topSpan?.$2 ?? midSpan.$2, botSpan?.$2 ?? midSpan.$2),
    );
    final spanW = right - left;
    if (spanW <= 10) continue;
    final cx = (left + right) * 0.5;
    final vSpan = _scanlineYSpan(poly, cx);
    final spanH = vSpan == null ? 28.0 : (vSpan.$2 - vSpan.$1);
    final safeW = math.max(12.0, spanW - 8);
    final safeH = math.max(12.0, spanH - 10);
    final score = safeW * math.min(safeH, 58.0);
    if (score > bestScore) {
      bestScore = score;
      final cy = vSpan == null ? y : (vSpan.$1 + vSpan.$2) * 0.5;
      bestRect = Rect.fromCenter(
        center: Offset(cx, cy),
        width: safeW,
        height: safeH,
      );
    }
  }
  return bestRect;
}

List<_PebbleCell> _computePebbleMosaic(
  List<NouveauTasteTileData> items, {
  required double width,
  required double height,
  required double gap,
}) {
  final n = items.length;
  const vertexCount = 24;
  const exp = 3.4;
  final cx = width * 0.5;
  final cy = height * 0.5;
  final rx = math.max(20.0, cx - 2.0);
  final ry = math.max(20.0, cy - 2.0);
  final cushion = <Offset>[];
  for (var m = 0; m < vertexCount; m++) {
    final t = (math.pi * 2 * m) / vertexCount;
    final c = math.cos(t);
    final s = math.sin(t);
    final sx = c.sign * math.pow(c.abs(), 2.0 / exp).toDouble();
    final sy = s.sign * math.pow(s.abs(), 2.0 / exp).toDouble();
    cushion.add(Offset(cx + rx * sx, cy + ry * sy));
  }
  var dummyCentroid = Offset(cx, cy);
  final totalArea = math.max(
    1.0,
    _polygonAreaAndCentroid(
      cushion,
      fallback: Offset(cx, cy),
      onCentroid: (v) => dummyCentroid = v,
    ),
  );
  assert(dummyCentroid.dx.isFinite);

  // Compute high-contrast target area shares so leading tastes visibly anchor
  // the mosaic while corner pebbles stay readable.
  final raw = <double>[];
  for (var i = 0; i < n; i++) {
    final s = items[i].strength.isFinite
        ? items[i].strength.clamp(0.08, 1.0)
        : 0.25;
    raw.add(math.pow(s, 2.0).toDouble() * (1.0 + 0.14 * (n - 1 - i)));
  }
  final rawSum = raw.fold<double>(0, (a, b) => a + b);
  final minShare = math.min(0.092, 0.68 / n);
  final targets = <double>[
    for (final v in raw) math.max(minShare, rawSum > 0 ? v / rawSum : 1.0 / n),
  ];
  final tSum = targets.fold<double>(0, (a, b) => a + b);
  for (var i = 0; i < n; i++) {
    targets[i] /= tSum;
  }

  // Deterministic golden-angle spiral seeding around the hero stone.
  final sites = <Offset>[];
  final psi = List<double>.filled(n, 0.0);
  for (var i = 0; i < n; i++) {
    if (i == 0) {
      sites.add(Offset(width * 0.35, height * 0.43));
    } else {
      final theta = -0.58 + i * 2.39996323;
      final r = 0.23 + 0.22 * math.sqrt(i / n);
      sites.add(
        Offset(
          (width * (0.5 + r * math.cos(theta))).clamp(
            width * 0.12,
            width * 0.88,
          ),
          (height * (0.5 + r * math.sin(theta))).clamp(
            height * 0.14,
            height * 0.86,
          ),
        ),
      );
    }
  }

  List<Offset> buildCell(int i, {double halfGap = 0}) {
    var poly = cushion;
    final pi = sites[i];
    final wi = psi[i];
    for (var j = 0; j < n; j++) {
      if (j == i) continue;
      final pj = sites[j];
      final diff = pj - pi;
      final len = diff.distance;
      if (len < 1e-4) continue;
      final unit = Offset(diff.dx / len, diff.dy / len);
      final mid = (pi + pj) * 0.5;
      final c =
          unit.dx * mid.dx +
          unit.dy * mid.dy +
          (wi - psi[j]) / (2.0 * len) -
          halfGap;
      poly = _clipConvexHalfPlane(poly, unit, c);
      if (poly.length < 3) break;
    }
    return poly;
  }

  // Capacity-relaxed Laguerre–Voronoi Lloyd iterations.
  for (var iter = 0; iter < 18; iter++) {
    final areas = List<double>.filled(n, 0.0);
    final centroids = List<Offset>.filled(n, Offset(cx, cy));
    for (var i = 0; i < n; i++) {
      final poly = buildCell(i);
      var c = sites[i];
      final area = _polygonAreaAndCentroid(
        poly,
        fallback: sites[i],
        onCentroid: (v) => c = v,
      );
      areas[i] = area;
      centroids[i] = c;
    }
    var maxPsi = psi[0];
    for (final v in psi) {
      if (v > maxPsi) maxPsi = v;
    }
    for (var i = 0; i < n; i++) {
      if (areas[i] < totalArea * 0.01) {
        psi[i] = maxPsi + 180.0;
        final away = sites[i] - Offset(cx, cy);
        sites[i] = Offset.lerp(
          sites[i],
          Offset(cx + away.dx * 0.85, cy + away.dy * 0.85),
          0.35,
        )!;
      } else {
        sites[i] = Offset.lerp(sites[i], centroids[i], 0.50)!;
        psi[i] += 0.36 * (targets[i] * totalArea - areas[i]);
      }
    }
    final meanPsi = psi.fold<double>(0, (a, b) => a + b) / n;
    for (var i = 0; i < n; i++) {
      psi[i] -= meanPsi;
    }
  }

  final halfGap = gap * 0.5;
  final result = <_PebbleCell>[];
  for (var i = 0; i < n; i++) {
    var poly = buildCell(i, halfGap: halfGap);
    if (poly.length < 3) {
      poly = buildCell(i, halfGap: 1.0);
    }
    poly = _simplifyShortEdges(poly, minEdge: 6.5);
    var centroid = sites[i];
    final area = _polygonAreaAndCentroid(
      poly,
      fallback: sites[i],
      onCentroid: (v) => centroid = v,
    );
    final path = _roundedPebblePath(poly);
    final safeRect = _safeInscribedRect(poly, centroid);
    result.add(
      _PebbleCell(
        path: path,
        centroid: centroid,
        safeRect: safeRect,
        area: area,
      ),
    );
  }
  return result;
}

class _TastePebbleMosaicPainter extends CustomPainter {
  const _TastePebbleMosaicPainter({required this.cells, required this.visuals});

  final List<_PebbleCell> cells;
  final List<_TileVisual> visuals;

  void _drawBlossomWatermark(Canvas canvas, Rect rect, Color color) {
    final cx = rect.right - rect.width * 0.22;
    final cy = rect.bottom - rect.height * 0.26;
    final r = math.min(rect.width, rect.height) * 0.22;
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.05
      ..strokeCap = StrokeCap.round;
    final fill = Paint()..color = color.withValues(alpha: color.a * 0.48);

    canvas.save();
    canvas.translate(cx, cy);
    canvas.rotate(-0.35);
    for (var i = 0; i < 3; i++) {
      canvas.rotate(math.pi * 2 / 3);
      final petal = Path()
        ..moveTo(0, 0)
        ..cubicTo(-r * 0.55, -r * 0.35, -r * 0.35, -r * 1.1, 0, -r * 1.2)
        ..cubicTo(r * 0.35, -r * 1.1, r * 0.55, -r * 0.35, 0, 0)
        ..close();
      canvas.drawPath(petal, fill);
      canvas.drawPath(petal, stroke);
    }
    canvas.drawCircle(Offset.zero, r * 0.16, Paint()..color = color);
    canvas.restore();
  }

  void _drawLeafWatermark(Canvas canvas, Rect rect, Color color) {
    final cx = rect.right - rect.width * 0.24;
    final cy = rect.bottom - rect.height * 0.26;
    final s = math.min(rect.width, rect.height) * 0.28;
    canvas.save();
    canvas.translate(cx, cy);
    canvas.rotate(0.55);
    final leaf = Path()
      ..moveTo(0, s * 0.8)
      ..cubicTo(s * 0.75, s * 0.2, s * 0.55, -s * 0.65, 0, -s * 0.9)
      ..cubicTo(-s * 0.55, -s * 0.65, -s * 0.75, s * 0.2, 0, s * 0.8)
      ..close();
    canvas.drawPath(
      leaf,
      Paint()..color = color.withValues(alpha: color.a * 0.45),
    );
    canvas.drawPath(
      leaf,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.05,
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, s * 0.7)
        ..quadraticBezierTo(s * 0.10, -s * 0.1, 0, -s * 0.65),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9,
    );
    canvas.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < cells.length; i++) {
      final cell = cells[i];
      final visual = visuals[i];
      final rect = cell.path.getBounds();
      if (rect.isEmpty) continue;

      final fill = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [visual.topFill, visual.bottomFill],
        ).createShader(rect);
      canvas.drawPath(cell.path, fill);

      // Clip interior crescent glass highlight & debossed botanical watermarks.
      canvas.save();
      canvas.clipPath(cell.path);
      final glint = Rect.fromLTWH(
        rect.left - rect.width * 0.12,
        rect.top - rect.height * 0.22,
        rect.width * 0.78,
        rect.height * 0.56,
      );
      canvas.drawOval(
        glint,
        Paint()
          ..shader = RadialGradient(
            colors: [
              Colors.white.withValues(alpha: visual.glintAlpha),
              Colors.white.withValues(alpha: 0),
            ],
          ).createShader(glint),
      );

      if (i == 0 && math.min(rect.width, rect.height) >= 68) {
        _drawBlossomWatermark(canvas, rect, visual.watermarkInk);
      } else if (i == 1 && math.min(rect.width, rect.height) >= 58) {
        _drawLeafWatermark(canvas, rect, visual.watermarkInk);
      }
      canvas.restore();

      canvas.drawPath(
        cell.path,
        Paint()
          ..color = visual.borderColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = visual.borderWidth
          ..strokeJoin = StrokeJoin.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TastePebbleMosaicPainter old) {
    if (old.cells.length != cells.length ||
        old.visuals.length != visuals.length) {
      return true;
    }
    for (var i = 0; i < visuals.length; i++) {
      final a = old.visuals[i];
      final b = visuals[i];
      if (a.topFill != b.topFill ||
          a.bottomFill != b.bottomFill ||
          a.borderColor != b.borderColor ||
          a.borderWidth != b.borderWidth) {
        return true;
      }
    }
    return false;
  }
}

/// Compact interactive tag token displaying neutral, boosted (`↑`), or
/// snoozed (`↓`) taste preference state inside override strips and tag modals.
class NouveauTasteTagChip extends StatelessWidget {
  const NouveauTasteTagChip({
    super.key,
    required this.label,
    this.state = NouveauTasteOverrideState.normal,
    this.subtitle,
    this.semanticLabel,
    this.onTap,
  });

  final String label;
  final NouveauTasteOverrideState state;
  final String? subtitle;
  final String? semanticLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final scheme = palette.scheme;
    final text = Theme.of(context).textTheme;
    final (bg, border, fg, icon) = switch (state) {
      NouveauTasteOverrideState.boost => (
        palette.accentFill,
        palette.accentStroke,
        palette.accentInk,
        Icons.north_rounded,
      ),
      NouveauTasteOverrideState.snooze => (
        scheme.surfaceContainer,
        palette.hairline,
        scheme.onSurfaceVariant,
        Icons.south_rounded,
      ),
      NouveauTasteOverrideState.normal => (
        Colors.transparent,
        palette.hairline,
        scheme.onSurface,
        null,
      ),
    };
    final hasSubtitle = subtitle != null && subtitle!.isNotEmpty;
    final spoken = semanticLabel ?? (hasSubtitle ? '$label, $subtitle' : label);

    return Semantics(
      button: onTap != null,
      selected: state != NouveauTasteOverrideState.normal,
      label: spoken,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: border, width: 1),
        ),
        child: PrismPress(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 13.5, color: fg),
                  const SizedBox(width: 4),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.labelLarge?.copyWith(
                      color: fg,
                      fontWeight: state == NouveauTasteOverrideState.boost
                          ? FontWeight.w600
                          : FontWeight.w500,
                      height: 1.15,
                    ),
                  ),
                ),
                if (hasSubtitle &&
                    state == NouveauTasteOverrideState.normal) ...[
                  const SizedBox(width: 5),
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontSize: 10.5,
                      height: 1.1,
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
