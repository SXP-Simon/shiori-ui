import 'package:flutter/material.dart';

import '../cards/nouveau_hero_carousel.dart';
import '../cards/nouveau_poster_card.dart';
import '../cards/nouveau_taste_portrait.dart' show NouveauMascotMood;
import '../cards/nouveau_vine_timeline.dart';
import '../primitives/nouveau_network_image.dart';
import '../theme/nouveau_ornaments.dart';
import '../theme/nouveau_theme.dart';

const _emptyAlignment = Alignment(0, -.06);
const _emptyGap = 28.0;

// Keep a short, wide panel's primary action in the same reading line. Large
// text needs the full line width, even when the device is in landscape.
bool _useInlineAction(BuildContext context, double width, double height) =>
    width.isFinite &&
    width >= 504 &&
    height < 292 &&
    MediaQuery.textScalerOf(context).scale(16) <= 20;

/// A final vertical sliver that centers a custom message, notice or other
/// non-scrolling [child] in the space left by the preceding slivers.
///
/// The group has at least 28 logical pixels above and below it. If the header
/// or group is taller than the viewport, the parent [CustomScrollView] scrolls
/// them together. The child can use [LayoutBuilder] and does not need to
/// support intrinsic measurements. For the standard crest and actions, use
/// [NouveauCrestEmptyState.sliver] directly.
class NouveauSliverRemainingSpace extends StatelessWidget {
  const NouveauSliverRemainingSpace({
    super.key,
    required this.child,
    this.bottomPadding = 0,
    this.horizontalPadding = 0,
  }) : assert(bottomPadding >= 0),
       assert(horizontalPadding >= 0);

  /// A box widget with a natural height. Supply its own readable width limit.
  final Widget child;

  /// Additional reserved space for overlaid navigation, in logical pixels.
  final double bottomPadding;

  /// Logical pixels of padding on each side of the child.
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) => _remainingSliver(
    horizontalPadding: horizontalPadding,
    bottomPadding: bottomPadding,
    child: child,
  );
}

Widget _remainingSliver({
  required double horizontalPadding,
  required double bottomPadding,
  required Widget child,
  Widget? horizontal,
}) => SliverLayoutBuilder(
  builder: (context, constraints) {
    assert(constraints.axis == Axis.vertical);
    // Base the minimum extent on the original viewport. The remaining
    // paint extent changes while scrolling and would move the group.
    final remaining =
        constraints.viewportMainAxisExtent - constraints.precedingScrollExtent;
    final inline =
        horizontal != null &&
        _useInlineAction(
          context,
          constraints.crossAxisExtent - 2 * horizontalPadding,
          remaining - bottomPadding,
        );
    return SliverToBoxAdapter(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: remaining.isFinite && remaining > 0 ? remaining : 0,
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            horizontalPadding,
            _emptyGap,
            horizontalPadding,
            _emptyGap + bottomPadding,
          ),
          child: Align(
            alignment: _emptyAlignment,
            heightFactor: 1,
            child: inline ? horizontal : child,
          ),
        ),
      ),
    );
  },
);

/// A crest, message, primary action and optional [footer] arranged as a group.
///
/// In a short, wide panel the crest, message and action share a row. Narrow
/// panels and enlarged text keep the stacked layout and can scroll.
///
/// Use the default constructor in a box or an inline list item. In a vertical
/// [CustomScrollView], use [NouveauCrestEmptyState.sliver] as the last sliver
/// to center the whole group below preceding sections.
class NouveauCrestEmptyState extends StatelessWidget {
  /// Centers within a bounded panel, scrolling on short screens. An inline
  /// state takes its content height plus [bottomPadding]. Set that to zero
  /// when the surrounding card or list already provides spacing.
  const NouveauCrestEmptyState({
    super.key,
    required this.title,
    this.subtitle,
    this.crestSize = 84,
    this.mascotMood,
    this.actionLabel,
    this.actionIcon,
    this.onAction,
    this.secondaryAction = false,
    this.footer,
    this.horizontalPadding = 28,
    this.bottomPadding = 96,
  }) : _sliver = false;

  /// Fills the remaining vertical viewport after headers and other slivers.
  ///
  /// The parent handles all scrolling, including pull-to-refresh. Tall content
  /// follows the header naturally, with at least 28 logical pixels above and
  /// below the group. Reserve any overlaid navigation in [bottomPadding] once.
  /// Place this directly in the slivers list. Wrapping a box containing a
  /// [LayoutBuilder] in a [SliverFillRemaining] that requests intrinsic height
  /// would require measuring the footer before its constraints are known.
  ///
  /// ```dart
  /// CustomScrollView(
  ///   physics: const AlwaysScrollableScrollPhysics(),
  ///   slivers: [
  ///     const SliverToBoxAdapter(child: Text('Bookmarks')),
  ///     NouveauCrestEmptyState.sliver(
  ///       title: 'No bookmarks yet',
  ///       actionLabel: 'Explore',
  ///       onAction: openCatalog,
  ///       bottomPadding: NouveauAdaptiveShell.bottomInsetOf(context),
  ///     ),
  ///   ],
  /// )
  /// ```
  const NouveauCrestEmptyState.sliver({
    super.key,
    required this.title,
    this.subtitle,
    this.crestSize = 84,
    this.mascotMood,
    this.actionLabel,
    this.actionIcon,
    this.onAction,
    this.secondaryAction = false,
    this.footer,
    this.horizontalPadding = 28,
    this.bottomPadding = 0,
  }) : _sliver = true;

  final bool _sliver;

  /// Short, localized heading announced separately from the actions.
  final String title;

  /// Optional explanation, allowed to wrap at the system text scale.
  final String? subtitle;

  /// Preferred side length of the decorative crest, in logical pixels.
  final double crestSize;

  /// Optional expression for the large [ShioriCrest] mascot.
  ///
  /// When omitted, retry/offline/error actions infer [NouveauMascotMood.oops]
  /// (`> <`), lock/restricted icons infer [NouveauMascotMood.shy], open-link
  /// actions infer [NouveauMascotMood.explorer], and standard empty states
  /// default to [NouveauMascotMood.curious].
  final NouveauMascotMood? mascotMood;

  /// Localized primary action, shown when [onAction] is supplied.
  final String? actionLabel;
  final IconData? actionIcon;
  final VoidCallback? onAction;
  final bool secondaryAction;

  /// Additional content below the message and action. A [Wrap] works well
  /// for secondary links that may need multiple rows at large text sizes.
  final Widget? footer;

  /// Space on either side of the group, in logical pixels.
  final double horizontalPadding;

  /// Reserved space below the usable area, such as a floating navigation bar.
  /// Defaults to 96 for the original box and zero for the sliver.
  final double bottomPadding;

  /// Resolves the active [NouveauMascotMood], honoring [mascotMood] first and
  /// otherwise inferring from [actionIcon] and action presence.
  NouveauMascotMood get resolvedMascotMood {
    if (mascotMood != null) return mascotMood!;
    final hasAction =
        onAction != null && (actionLabel?.trim().isNotEmpty ?? false);
    final icon = actionIcon;
    if (icon == Icons.wifi_off_rounded ||
        icon == Icons.cloud_off_outlined ||
        icon == Icons.cloud_off_rounded ||
        icon == Icons.error_outline_rounded ||
        icon == Icons.sync_problem_rounded) {
      return NouveauMascotMood.oops;
    }
    if (hasAction && (icon == Icons.refresh_rounded || icon == Icons.refresh)) {
      return NouveauMascotMood.oops;
    }
    if (icon == Icons.lock_outline_rounded ||
        icon == Icons.lock_rounded ||
        icon == Icons.visibility_off_outlined) {
      return NouveauMascotMood.shy;
    }
    if (hasAction && icon == Icons.open_in_new_rounded) {
      return NouveauMascotMood.explorer;
    }
    return NouveauMascotMood.curious;
  }

  @override
  Widget build(BuildContext context) {
    final content = _CrestContent(state: this);
    if (_sliver) {
      return _remainingSliver(
        horizontalPadding: horizontalPadding,
        bottomPadding: bottomPadding,
        child: content,
        horizontal: _CrestContent(state: this, inline: true),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final panel = constraints.hasBoundedHeight;
        final gap = panel ? _emptyGap : 0.0;
        final inline =
            panel &&
            _useInlineAction(
              context,
              constraints.maxWidth - 2 * horizontalPadding,
              constraints.maxHeight - bottomPadding,
            );
        final padded = Padding(
          padding: EdgeInsets.fromLTRB(
            horizontalPadding,
            gap,
            horizontalPadding,
            gap + bottomPadding,
          ),
          child: inline ? _CrestContent(state: this, inline: true) : content,
        );
        return Align(
          alignment: _emptyAlignment,
          child: panel
              ? SingleChildScrollView(primary: false, child: padded)
              : padded,
        );
      },
    );
  }
}

class _CrestContent extends StatelessWidget {
  const _CrestContent({required this.state, this.inline = false});

  final NouveauCrestEmptyState state;
  final bool inline;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final text = theme.textTheme;
    final align = inline ? TextAlign.start : TextAlign.center;
    final crest = ExcludeFocus(
      child: ExcludeSemantics(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: ShioriCrest(
            size: inline && state.crestSize > 64 ? 64 : state.crestSize,
            mood: state.resolvedMascotMood,
            interactive: true,
          ),
        ),
      ),
    );
    final message = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: inline
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        Semantics(
          header: true,
          child: Text(
            state.title,
            textAlign: align,
            style: text.sectionHeading?.copyWith(color: scheme.onSurface),
          ),
        ),
        if (state.subtitle?.trim().isNotEmpty ?? false) ...[
          const SizedBox(height: 8),
          Text(
            state.subtitle!,
            textAlign: align,
            style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ],
    );
    final action =
        state.onAction != null &&
            (state.actionLabel?.trim().isNotEmpty ?? false)
        ? NouveauVineButton(
            onPressed: state.onAction,
            icon: state.actionIcon,
            label: state.actionLabel!,
            secondary: state.secondaryAction,
            maxLines: null,
          )
        : null;
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: inline ? 608 : 480),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (inline)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                crest,
                const SizedBox(width: 22),
                Flexible(child: message),
                if (action != null) ...[
                  const SizedBox(width: 20),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 180),
                    child: action,
                  ),
                ],
              ],
            )
          else ...[
            crest,
            const SizedBox(height: 20),
            message,
            if (action != null) ...[const SizedBox(height: 24), action],
          ],
          if (state.footer != null) ...[
            const SizedBox(height: 12),
            state.footer!,
          ],
        ],
      ),
    );
  }
}

/// Use [NouveauHomeSkeleton.spotlight] when other sections are available
/// independently and can stay interactive while the feed is loading.
class NouveauHomeSkeleton extends StatelessWidget {
  const NouveauHomeSkeleton({super.key, this.shrinkWrap = false, this.header})
    : _spotlightOnly = false;

  const NouveauHomeSkeleton.spotlight({super.key})
    : _spotlightOnly = true,
      shrinkWrap = false,
      header = null;

  final bool shrinkWrap;
  final bool _spotlightOnly;
  final Widget? header;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final inset = _spotlightOnly
          ? 0.0
          : NouveauPosterLayout.inset(constraints.maxWidth);
      final width = constraints.maxWidth - inset * 2;
      final spotlight = SizedBox(
        height: NouveauPosterLayout.spotlightHeight(
          width,
          textScaler: MediaQuery.textScalerOf(context),
        ),
        child: const RepaintBoundary(child: NouveauSpotlightSkeleton()),
      );
      if (_spotlightOnly) return spotlight;
      return ListView(
        primary: false,
        shrinkWrap: shrinkWrap,
        padding: EdgeInsets.only(bottom: shrinkWrap ? 24 : 112),
        physics: const NeverScrollableScrollPhysics(),
        children: [
          header ??
              SizedBox(
                height:
                    (shrinkWrap ? 0 : MediaQuery.paddingOf(context).top) + 24,
              ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: inset),
            child: spotlight,
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(inset, 24, inset, 6),
            child: const Row(
              children: [
                Flexible(
                  child: NouveauStreamingShimmer(
                    width: 140,
                    height: 22,
                    radius: 7,
                  ),
                ),
                Spacer(),
                Flexible(
                  child: NouveauStreamingShimmer(
                    width: 154,
                    height: 36,
                    radius: 18,
                  ),
                ),
              ],
            ),
          ),
          const NouveauPosterGridSkeleton(shrinkWrap: true),
        ],
      );
    },
  );
}

/// A grid cell matching [NouveauPosterCard], including its two-line caption.
class NouveauPosterSkeleton extends StatelessWidget {
  const NouveauPosterSkeleton({super.key, this.index = 0, this.badge = true});

  final int index;
  final bool badge;

  @override
  Widget build(BuildContext context) {
    final font = MediaQuery.textScalerOf(context).scale(15);
    final line = font * 1.28;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AspectRatio(
          aspectRatio: .67,
          child: Stack(
            fit: StackFit.expand,
            children: [
              const NouveauStreamingShimmer(radius: 16),
              if (badge)
                const PositionedDirectional(
                  start: 9,
                  bottom: 9,
                  child: NouveauStreamingShimmer(
                    width: 64,
                    height: 20,
                    radius: 7,
                    emphasized: true,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Column(
            children: [
              NouveauSkeletonLine(
                fraction: [1.0, .78, .92][index % 3],
                height: font * .8,
                lineHeight: line,
              ),
              if (index % 3 != 1)
                NouveauSkeletonLine(
                  fraction: index.isEven ? .58 : .39,
                  height: font * .8,
                  lineHeight: line,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class NouveauPosterGridSkeleton extends StatelessWidget {
  const NouveauPosterGridSkeleton({super.key, this.shrinkWrap = false});

  final bool shrinkWrap;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final layout = NouveauPosterLayout.of(context, constraints.maxWidth);
      return GridView.builder(
        primary: false,
        shrinkWrap: shrinkWrap,
        padding: EdgeInsets.fromLTRB(
          layout.padding,
          8,
          layout.padding,
          shrinkWrap ? 16 : 112,
        ),
        physics: const NeverScrollableScrollPhysics(),
        itemCount: layout.grid.crossAxisCount * 2,
        gridDelegate: layout.grid,
        itemBuilder: (context, index) => NouveauPosterSkeleton(index: index),
      );
    },
  );
}

/// The same vine, time column, card and artwork slots as a schedule entry.
class NouveauTimelineSkeleton extends StatelessWidget {
  const NouveauTimelineSkeleton({
    super.key,
    this.itemCount = 6,
    this.shrinkWrap = false,
  });

  final int itemCount;
  final bool shrinkWrap;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 880),
      child: ListView.builder(
        primary: false,
        shrinkWrap: shrinkWrap,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(16, 12, 16, shrinkWrap ? 16 : 112),
        itemCount: itemCount,
        itemBuilder: (context, index) => NouveauVineTimelineRow.loading(
          isFirst: index == 0,
          isLast: index == itemCount - 1,
        ),
      ),
    ),
  );
}

/// A short text block, respecting the reader's configured text scale.
class NouveauParagraphSkeleton extends StatelessWidget {
  const NouveauParagraphSkeleton({super.key, this.lines = 3});

  final int lines;

  @override
  Widget build(BuildContext context) {
    final font = MediaQuery.textScalerOf(context).scale(14);
    return Column(
      children: [
        for (var i = 0; i < lines; i++)
          NouveauSkeletonLine(
            fraction: i == lines - 1
                ? .59
                : i.isEven
                ? 1
                : .93,
            height: font * .76,
            lineHeight: font * 1.6,
          ),
      ],
    );
  }
}
