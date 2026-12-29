import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:flutter/services.dart';

import '../primitives/nouveau_network_image.dart';
import '../primitives/prism_press.dart';
import '../theme/nouveau_labels.dart';
import '../theme/nouveau_palette.dart';
import '../theme/nouveau_theme.dart';
import 'nouveau_taste_portrait.dart';

/// Shared spacing and two-line title height for the feed, library and skeletons.
@immutable
class NouveauPosterLayout {
  const NouveauPosterLayout._(
    this.padding,
    this.contentWidth,
    this.cardWidth,
    this.grid,
  );

  static const double maxContentWidth = 1200;
  final double padding;

  /// Available width after applying [padding] to both sides.
  final double contentWidth;

  /// Width of a single grid tile, useful for selecting a poster resolution.
  final double cardWidth;

  final SliverGridDelegateWithFixedCrossAxisCount grid;

  static double inset(double width) =>
      math.max(width >= 820 ? 28.0 : 16.0, (width - maxContentWidth) / 2);

  /// The compact slide has 20 logical pixels of inset on each side.
  /// Keep a second action row when scaling would shrink both touch targets.
  static bool stackSpotlightActions(double contentWidth, TextScaler scaler) =>
      scaler.scale(14) > 22 && contentWidth < scaler.scale(14) * 11.5;

  /// Height shared by the hero carousel and its loading placeholder.
  ///
  /// Pass the width of the carousel itself, such as [contentWidth] for an
  /// inset feed. Leave room for a second action row at large text sizes.
  static double spotlightHeight(
    double width, {
    TextScaler textScaler = TextScaler.noScaling,
  }) {
    if (width >= 620) return (width * .34).clamp(300.0, 376.0);
    if (textScaler.scale(14) <= 18) return (width * .72).clamp(248.0, 284.0);
    final regular = (width + 14).clamp(260.0, 334.0);
    if (!stackSpotlightActions(width - 40, textScaler)) return regular;
    // Two title lines, one badge, one subtitle, two actions and their gaps.
    final title = textScaler.scale(width < 340 ? 27 : 30);
    return math.max(regular, 200 + 2.2 * title + 2.8 * textScaler.scale(14));
  }

  static double captionHeight(BuildContext context) =>
      (MediaQuery.textScalerOf(context).scale(15) * 1.28 * 2).ceilToDouble() +
      12;

  factory NouveauPosterLayout.of(BuildContext context, double width) {
    final padding = inset(width);
    final available = math.max(0.0, width - padding * 2);
    final gap = width < 520 ? 14.0 : 18.0;
    final columns = available < 244
        ? 1
        : available < 480
        ? 2
        : available < 690
        ? 3
        : available < 900
        ? 4
        : available < 1110
        ? 5
        : 6;
    final tile = (available - gap * (columns - 1)) / columns;
    return NouveauPosterLayout._(
      padding,
      available,
      tile,
      SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        crossAxisSpacing: gap,
        mainAxisSpacing: 16,
        mainAxisExtent: tile / .67 + captionHeight(context),
      ),
    );
  }
}

/// Vertical poster with a two-line caption and optional track counts.
class NouveauPosterCard extends StatefulWidget {
  const NouveauPosterCard({
    super.key,
    required this.title,
    required this.onTap,
    this.onSecondaryAction,
    this.secondaryActionLabel,
    this.posterUrl = '',
    this.fallbackUrl = '',
    this.subCount = 0,
    this.dubCount = 0,
    this.badgeFallback,
    this.recommendationBadge,
    this.recommendationTone,
    this.aspectRatio = 0.67,
    this.headers,
    this.placeholder,
  });

  final String title;
  final VoidCallback onTap;

  /// Optional action for long press, right-click, Shift+F10, the context menu
  /// key and the screen reader's long-press gesture. Enter and Space still
  /// trigger [onTap]. Return the menu's future to prevent duplicate openings.
  final FutureOr<void> Function()? onSecondaryAction;

  /// Accessible action name, for example "Recommendation preferences".
  /// Defaults to the locale's "More actions" when [onSecondaryAction] is set.
  final String? secondaryActionLabel;

  final String posterUrl;
  final String fallbackUrl;
  final int subCount;
  final int dubCount;
  final String? badgeFallback;

  /// Optional concise living recommendation pill shown at the top-start corner.
  /// Rendered purely decoratively without adding extra focus stops.
  final String? recommendationBadge;

  /// Optional vitality accent dot paired with [recommendationBadge].
  final NouveauVitalityTone? recommendationTone;
  final double aspectRatio;
  final Map<String, String>? headers;
  final Widget? placeholder;

  @override
  State<NouveauPosterCard> createState() => _NouveauPosterCardState();
}

/// Backwards-compatible alias matching the original Shiori widget name.
typedef AnimePosterCard = NouveauPosterCard;

class _NouveauPosterCardState extends State<NouveauPosterCard> {
  bool _hovered = false;
  bool _secondaryPending = false;

  Future<void> _invokeSecondary() async {
    final action = widget.onSecondaryAction;
    if (action == null || _secondaryPending) return;
    _secondaryPending = true;
    try {
      await action();
    } finally {
      _secondaryPending = false;
    }
  }

  Widget _button(BuildContext context, {required Widget child}) {
    final secondary = widget.onSecondaryAction == null
        ? null
        : _invokeSecondary;
    final primary = PrismPress(
      onTap: widget.onTap,
      onLongPress: secondary,
      scaleDown: 0.972,
      child: child,
    );
    // Keep the ancestry of the focusable button stable when filtering a
    // recommendation adds or removes the menu on an already focused tile.
    final label = widget.secondaryActionLabel?.trim() ?? '';
    final name = secondary == null
        ? null
        : label.isNotEmpty
        ? label
        : context.nouveauText('更多操作', 'More actions');
    // Android can name the standard long-press gesture. VoiceOver ignores
    // hint overrides, so expose a named action on the other platforms.
    final useHint = Theme.of(context).platform == TargetPlatform.android;
    return CallbackShortcuts(
      bindings: secondary == null
          ? const {}
          : {
              const SingleActivator(
                LogicalKeyboardKey.f10,
                shift: true,
                includeRepeats: false,
              ): secondary,
              const SingleActivator(
                LogicalKeyboardKey.contextMenu,
                includeRepeats: false,
              ): secondary,
            },
      child: GestureDetector(
        excludeFromSemantics: true,
        onSecondaryTap: secondary,
        child: Semantics(
          onLongPressHint: useHint ? name : null,
          customSemanticsActions: useHint || secondary == null || name == null
              ? null
              : {CustomSemanticsAction(label: name): secondary},
          child: primary,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final textTheme = Theme.of(context).textTheme;
    final disableMotion = MediaQuery.disableAnimationsOf(context);
    final hasSub = widget.subCount > 0;
    final hasDub = widget.dubCount > 0;
    final epFallback =
        !hasSub && !hasDub && (widget.badgeFallback?.trim().isNotEmpty ?? false)
        ? widget.badgeFallback!.trim()
        : null;
    const cardRadius = BorderRadius.all(Radius.circular(16));

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: _button(
        context,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            AspectRatio(
              aspectRatio: widget.aspectRatio,
              child: AnimatedContainer(
                duration: disableMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 220),
                curve: NouveauMotion.curve,
                decoration: BoxDecoration(
                  borderRadius: cardRadius,
                  border: Border.all(
                    color: _hovered ? palette.accentStroke : palette.hairline,
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: palette.shadowColor,
                      blurRadius: _hovered ? 18 : 10,
                      spreadRadius: _hovered ? 0 : -2,
                      offset: Offset(0, _hovered ? 5 : 3),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: cardRadius,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      AnimatedScale(
                        scale: _hovered && !disableMotion ? 1.045 : 1.0,
                        duration: disableMotion
                            ? Duration.zero
                            : NouveauMotion.quick,
                        curve: NouveauMotion.curve,
                        child: NouveauNetworkImage(
                          decodeToDisplaySize: true,
                          url: widget.posterUrl,
                          fallbackUrl: widget.fallbackUrl,
                          headers: widget.headers,
                          placeholder: widget.placeholder,
                          fit: BoxFit.cover,
                        ),
                      ),
                      if (widget.recommendationBadge != null &&
                          widget.recommendationBadge!.trim().isNotEmpty)
                        PositionedDirectional(
                          top: 8,
                          start: 8,
                          end: 8,
                          child: IgnorePointer(
                            child: ExcludeSemantics(
                              child: Align(
                                alignment: AlignmentDirectional.centerStart,
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: _RecommendationPill(
                                    label: widget.recommendationBadge!.trim(),
                                    tone: widget.recommendationTone,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      if (hasSub || hasDub || epFallback != null)
                        Positioned(
                          left: 8,
                          right: 8,
                          bottom: 8,
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: NouveauAudioDualBadge(
                                subCount: widget.subCount,
                                dubCount: widget.dubCount,
                                fallback: epFallback,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Text(
                widget.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleMedium?.copyWith(
                  fontSize: 15,
                  height: 1.28,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Dual SUB / DUB capsule badge overlaid on poster cards.
class NouveauAudioDualBadge extends StatelessWidget {
  const NouveauAudioDualBadge({
    super.key,
    required this.subCount,
    required this.dubCount,
    this.fallback,
  });

  final int subCount;
  final int dubCount;
  final String? fallback;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final hasSub = subCount > 0;
    final hasDub = dubCount > 0;

    final baseStyle = textTheme.labelSmall?.copyWith(
      fontSize: 11,
      fontWeight: FontWeight.w700,
      height: 1.0,
      letterSpacing: 0.2,
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xDB0B1115),
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: Colors.white24, width: 0.8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.24),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hasSub)
            Text(
              'SUB $subCount',
              maxLines: 1,
              style: baseStyle?.copyWith(color: NouveauColors.softIvory),
            ),
          if (hasSub && hasDub)
            Container(
              width: 1,
              height: 9,
              margin: const EdgeInsets.symmetric(horizontal: 5),
              color: Colors.white38,
            ),
          if (hasDub)
            Text(
              'DUB $dubCount',
              maxLines: 1,
              style: baseStyle?.copyWith(color: const Color(0xFFFFDA91)),
            ),
          if (!hasSub && !hasDub && fallback != null)
            Text(
              fallback!,
              maxLines: 1,
              style: baseStyle?.copyWith(color: NouveauColors.softIvory),
            ),
        ],
      ),
    );
  }
}

class _RecommendationPill extends StatelessWidget {
  const _RecommendationPill({required this.label, this.tone});

  final String label;
  final NouveauVitalityTone? tone;

  @override
  Widget build(BuildContext context) {
    final baseDot = switch (tone) {
      NouveauVitalityTone.rising => const Color(0xFFFFB76B),
      NouveauVitalityTone.reviving => const Color(0xFF9BE7CE),
      NouveauVitalityTone.core => const Color(0xFFEBC87A),
      NouveauVitalityTone.sprouting => const Color(0xFFA7D8F5),
      NouveauVitalityTone.cooling => const Color(0xFFB7B7C2),
      null => NouveauColors.gold,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3.5),
      decoration: BoxDecoration(
        color: const Color(0xD8111419),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white24, width: 0.8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.24),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: baseDot, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            maxLines: 1,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: NouveauColors.softIvory,
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              height: 1.0,
            ),
          ),
        ],
      ),
    );
  }
}
