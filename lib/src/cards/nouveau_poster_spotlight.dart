import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../primitives/nouveau_drag_scroll.dart';
import '../primitives/nouveau_network_image.dart';
import '../theme/nouveau_labels.dart';
import '../theme/nouveau_signature.dart';
import '../theme/nouveau_theme.dart';

/// A single poster with host-formatted text and independent actions.
///
/// [id] must identify the same item across refreshes and be unique among
/// siblings. Build a new list of slides when text or bookmark state changes.
@immutable
class NouveauPosterSlide {
  const NouveauPosterSlide({
    required this.id,
    required this.title,
    required this.onOpen,
    this.subtitle = '',
    this.posterUrl = '',
    this.placeholder,
    this.rating = '',
    this.metadata = const [],
    this.bookmarked = false,
    this.onBookmark,
    this.bookmarkLabel,
  });

  final Object id;
  final String title;

  /// A second title for wide layouts.
  final String subtitle;
  final String posterUrl;

  /// Fallback for absent or unavailable art. Defaults to a botanical sprig.
  final Widget? placeholder;

  /// Display-ready text beside a star. An empty string hides the rating.
  final String rating;

  /// Facts in descending priority. The visual row shows up to three and
  /// assistive technologies receive the complete list.
  final List<String> metadata;

  /// Invoked by the poster and by the primary button.
  final VoidCallback onOpen;

  /// Omit to hide the bookmark button. The host owns [bookmarked].
  final VoidCallback? onBookmark;
  final bool bookmarked;

  /// Action tooltip for the current state, such as "Remove bookmark".
  final String? bookmarkLabel;
}

/// A carousel for portrait artwork with a theme-colored wash behind the text.
///
/// Use in a width-constrained parent. An empty list shows a skeleton with the
/// same height as a loaded slide. Refreshing keeps the selected [NouveauPosterSlide.id]
/// when available. Give the widget a new key to start a different collection.
///
/// ```dart
/// NouveauPosterSpotlight(
///   label: 'Today',
///   slides: [
///     NouveauPosterSlide(id: 42, title: 'Morning tide', onOpen: openDetails),
///   ],
/// )
/// ```
class NouveauPosterSpotlight extends StatefulWidget {
  const NouveauPosterSpotlight({
    super.key,
    required this.slides,
    required this.label,
    this.icon = Icons.auto_awesome_rounded,
    this.detailLabel,
    this.previousLabel,
    this.nextLabel,
    this.posterUrlForWidth,
    this.headers,
    this.onPageChanged,
    this.empty,
  });

  final List<NouveauPosterSlide> slides;

  /// Section label above each title.
  final String label;
  final IconData icon;
  final String? detailLabel;
  final String? previousLabel;
  final String? nextLabel;

  /// Resolve an image variant from the original URL and target physical
  /// width. An unavailable variant falls back to the original URL.
  final String Function(String url, double pixels)? posterUrlForWidth;
  final Map<String, String>? headers;

  /// Reports a user-initiated selection, including swipes and keyboard moves.
  final ValueChanged<int>? onPageChanged;

  /// Optional content instead of a loading skeleton when [slides] is empty.
  final Widget? empty;

  @override
  State<NouveauPosterSpotlight> createState() => _NouveauPosterSpotlightState();
}

class _NouveauPosterSpotlightState extends State<NouveauPosterSpotlight> {
  final _pages = PageController(keepPage: false);
  int _current = 0;
  int? _restoring;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(NouveauPosterSpotlight oldWidget) {
    super.didUpdateWidget(oldWidget);
    final id = oldWidget.slides.elementAtOrNull(_current)?.id;
    final index = widget.slides.indexWhere((slide) => slide.id == id);
    final next = math.max(0, index);
    if (next == _current) return;
    _current = next;
    _restoring = next;
    // PageView can clamp its offset during layout when the list shrinks.
    // Restore by identity once the new page count is attached.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _restoring != next) return;
      if (_pages.hasClients && widget.slides.isNotEmpty) {
        _pages.jumpToPage(next);
      }
      _restoring = null;
    });
  }

  void _move(int requested) {
    if (!_pages.hasClients || widget.slides.length < 2) return;
    final index = requested % widget.slides.length;
    if (index == _current) return;
    if (MediaQuery.disableAnimationsOf(context) ||
        (index - _current).abs() > 1) {
      _pages.jumpToPage(index);
    } else {
      _pages.animateToPage(
        index,
        duration: NouveauMotion.quick,
        curve: NouveauMotion.curve,
      );
    }
  }

  void _changed(int page) {
    if (_restoring != null || page == _current) return;
    setState(() => _current = page);
    widget.onPageChanged?.call(page);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.nouveau.scheme;
    final count = widget.slides.length;
    final step = Directionality.of(context) == TextDirection.rtl ? -1 : 1;
    return LayoutBuilder(
      builder: (context, bounds) {
        final layout = _Layout(
          bounds.maxWidth,
          MediaQuery.textScalerOf(context),
        );
        return CallbackShortcuts(
          bindings: {
            if (count > 1) ...{
              const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
                  _move(_current - step),
              const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
                  _move(_current + step),
            },
          },
          child: Material(
            color: scheme.surfaceContainer,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(layout.wide ? 28 : 23),
              side: BorderSide(color: scheme.primary.withValues(alpha: .12)),
            ),
            child: SizedBox(
              height: layout.height,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (count == 0)
                    widget.empty ?? _panel(context, layout, null)
                  else
                    NouveauDragScroll(
                      child: PageView.builder(
                        controller: _pages,
                        onPageChanged: _changed,
                        itemCount: count,
                        itemBuilder: (context, i) =>
                            _panel(context, layout, widget.slides[i]),
                      ),
                    ),
                  if (count > 1)
                    PositionedDirectional(
                      start: layout.bottomPager
                          ? 10
                          : layout.width * layout.fraction + 4,
                      end: layout.wide ? 18 : 10,
                      bottom: layout.wide ? 16 : 8,
                      child: _Pager(
                        wide: layout.wide,
                        count: count,
                        current: _current,
                        move: _move,
                        previous:
                            widget.previousLabel ??
                            context.nouveauText('上一个推荐', 'Previous pick'),
                        next:
                            widget.nextLabel ??
                            context.nouveauText('下一个推荐', 'Next pick'),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _panel(
    BuildContext context,
    _Layout layout,
    NouveauPosterSlide? slide,
  ) {
    final original = slide?.posterUrl ?? '';
    final pixels =
        math.max(layout.width, layout.height * .75) *
        MediaQuery.devicePixelRatioOf(context);
    final source = original.isEmpty
        ? original
        : widget.posterUrlForWidth?.call(original, pixels) ?? original;
    return Stack(
      key: slide == null ? null : ValueKey(slide.id),
      fit: StackFit.expand,
      children: [
        ExcludeSemantics(
          child: slide == null
              ? const NouveauStreamingShimmer()
              : NouveauNetworkImage(
                  key: ValueKey(slide.id),
                  url: source,
                  fallbackUrl: original,
                  headers: widget.headers,
                  decodeToDisplaySize: true,
                  alignment: Alignment(0, layout.wide ? -.30 : -.36),
                  placeholder:
                      slide.placeholder ??
                      const Align(
                        alignment: AlignmentDirectional(.5, .4),
                        child: AspectRatio(
                          aspectRatio: .86,
                          child: NouveauSprig(),
                        ),
                      ),
                ),
        ),
        _PaperWash(fraction: layout.fraction),
        Material(
          color: Colors.transparent,
          child: InkWell(
            excludeFromSemantics: true,
            canRequestFocus: false,
            onTap: slide?.onOpen,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Padding(
                padding: EdgeInsetsDirectional.only(
                  start: layout.inset,
                  bottom: layout.bottomPager && widget.slides.length > 1
                      ? 48
                      : 0,
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: SizedBox(
                    width: layout.textWidth,
                    child: slide == null
                        ? _SpotlightSkeleton(wide: layout.wide)
                        : _FeatureInfo(
                            slide: slide,
                            layout: layout,
                            label: widget.label,
                            icon: widget.icon,
                            detailLabel:
                                widget.detailLabel ??
                                context.nouveauText('查看详情', 'View details'),
                          ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Size loading and loaded pages identically, including the extra button row
/// on layouts too narrow for two independent touch targets.
class _Layout {
  _Layout(this.width, TextScaler scaler) {
    wide = width >= 620;
    headline = wide ? 35 : 24;
    inset = wide
        ? 32
        : width < 260
        ? 12
        : 17;
    final enlarged = scaler.scale(14) > 18;
    fraction = wide
        ? math.min(.49, (inset + scaler.scale(headline) * 9.5) / width)
        : math.max(enlarged ? .68 : .56, math.min(.74, (inset + 104) / width));
    textWidth = math.max(0, width * fraction - inset);
    stackActions = textWidth < 104;
    bottomPager = width * (1 - fraction) < 80;
    height =
        math.max(
          wide ? 318.0 : 224.0,
          (wide ? 106 : 92) +
              scaler.scale(headline) * 2.45 +
              scaler.scale(15) * (wide ? 5.4 : 3.8),
        ) +
        (stackActions ? 56 : 0) +
        (bottomPager ? 48 : 0);
  }

  final double width;
  late final bool wide, stackActions, bottomPager;
  late final double headline, inset, fraction, textWidth, height;
}

class _PaperWash extends StatelessWidget {
  const _PaperWash({required this.fraction});
  final double fraction;

  @override
  Widget build(BuildContext context) {
    final scheme = context.nouveau.scheme;
    final paper = Color.alphaBlend(
      scheme.primary.withValues(alpha: .07),
      scheme.surface,
    );
    // Only fade after the text column, even over black or white artwork.
    final opacity = MediaQuery.highContrastOf(context)
        ? .92
        : scheme.brightness == Brightness.light
        ? .68
        : .72;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.centerStart,
          end: AlignmentDirectional.centerEnd,
          colors: [
            paper.withValues(alpha: opacity),
            paper.withValues(alpha: opacity + .03),
            paper.withValues(alpha: opacity),
            paper.withValues(alpha: opacity * .23),
            paper.withValues(alpha: 0),
          ],
          stops: [0, fraction * .43, fraction, fraction + .115, fraction + .26],
        ),
      ),
    );
  }
}

class _FeatureInfo extends StatelessWidget {
  const _FeatureInfo({
    required this.slide,
    required this.layout,
    required this.label,
    required this.icon,
    required this.detailLabel,
  });

  final NouveauPosterSlide slide;
  final _Layout layout;
  final String label, detailLabel;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final type = Theme.of(context).textTheme;
    final scheme = context.nouveau.scheme;
    final ink = scheme.onSurface;
    final accent = Color.lerp(ink, scheme.primary, .19)!;
    final secondary = Color.lerp(ink, scheme.onSurfaceVariant, .16)!;
    final wide = layout.wide;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label.isNotEmpty) ...[
          Row(
            children: [
              Icon(icon, size: 17, color: accent),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: type.labelLarge?.copyWith(
                    color: accent,
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: wide ? 14 : 10),
        ],
        Text(
          slide.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: type.displaySmall?.copyWith(
            fontSize: layout.headline,
            color: ink,
            height: 1.16,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (wide &&
            slide.subtitle.isNotEmpty &&
            slide.subtitle != slide.title) ...[
          const SizedBox(height: 5),
          Text(
            slide.subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: type.bodyMedium?.copyWith(
              color: secondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
        if (slide.rating.isNotEmpty || slide.metadata.isNotEmpty) ...[
          SizedBox(height: wide ? 16 : 11),
          _facts(context, accent, secondary),
        ],
        SizedBox(height: wide ? 23 : 16),
        _actions(context, accent),
      ],
    );
  }

  Widget _facts(BuildContext context, Color accent, Color secondary) {
    final type = Theme.of(context).textTheme;
    final scaler = MediaQuery.textScalerOf(context);
    final ratingStyle = type.titleSmall?.copyWith(
      color: context.nouveau.scheme.onSurface,
    );
    final gap = layout.wide ? 12.0 : 8.0;
    final font = layout.wide ? 14.0 : 12.0;
    final hasRating = slide.rating.isNotEmpty;
    final ratingWidth = hasRating
        ? 22 + _textWidth(context, slide.rating, ratingStyle)
        : 0.0;
    final available =
        layout.textWidth - ratingWidth - (hasRating ? 2 * gap + 1 : 0);
    final showFacts =
        slide.metadata.isNotEmpty &&
        (!hasRating || available >= 2 * scaler.scale(font));
    final rating = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.star_rounded, size: 19, color: accent),
        const SizedBox(width: 3),
        Text(slide.rating, style: ratingStyle),
      ],
    );
    return Semantics(
      label: [if (hasRating) slide.rating, ...slide.metadata].join(' · '),
      excludeSemantics: true,
      child: Row(
        children: [
          if (hasRating && !showFacts)
            Flexible(
              child: FittedBox(fit: BoxFit.scaleDown, child: rating),
            ),
          if (hasRating && showFacts) ...[
            rating,
            Container(
              color: accent.withValues(alpha: .52),
              height: 12,
              width: 1,
              margin: EdgeInsets.symmetric(horizontal: gap),
            ),
          ],
          if (showFacts)
            Expanded(
              child: LayoutBuilder(
                builder: (context, bounds) {
                  // Use the actual remaining width. Rounding a rating's
                  // advance can discard a fact right at the breakpoint.
                  final room = bounds.maxWidth / scaler.scale(font);
                  final count = room < 6
                      ? 1
                      : room < 10
                      ? 2
                      : 3;
                  return Text(
                    slide.metadata
                        .take(count)
                        .join(layout.wide ? '  ·  ' : ' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: type.bodySmall?.copyWith(
                      fontSize: font,
                      fontWeight: FontWeight.w500,
                      color: secondary,
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _actions(BuildContext context, Color accent) {
    final palette = context.nouveau;
    final scheme = palette.scheme;
    final side = BorderSide(color: palette.accentStroke);
    final padding = layout.wide ? 20.0 : 14.0;
    final labelStyle =
        Theme.of(context).filledButtonTheme.style?.textStyle?.resolve({}) ??
        Theme.of(context).textTheme.labelLarge;
    final hasBookmark = slide.onBookmark != null;
    final needed =
        _textWidth(context, detailLabel, labelStyle) +
        padding * 2 +
        24 +
        (hasBookmark ? 56 : 0);
    final compact = layout.textWidth < needed;
    final open = compact
        ? IconButton.filled(
            onPressed: slide.onOpen,
            tooltip: detailLabel,
            style: IconButton.styleFrom(
              backgroundColor: scheme.primaryContainer,
              foregroundColor: scheme.onPrimaryContainer,
              side: side,
            ),
            icon: const Icon(Icons.arrow_forward_rounded),
          )
        : FilledButton(
            onPressed: slide.onOpen,
            style: FilledButton.styleFrom(
              backgroundColor: scheme.primaryContainer,
              foregroundColor: scheme.onPrimaryContainer,
              side: side,
              padding: EdgeInsets.symmetric(horizontal: padding),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    detailLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 7),
                const Icon(Icons.arrow_forward_rounded, size: 17),
              ],
            ),
          );
    if (!hasBookmark) return open;
    final toggle = IconButton.outlined(
      onPressed: slide.onBookmark,
      tooltip:
          slide.bookmarkLabel ??
          (slide.bookmarked
              ? context.nouveauText('移除书签', 'Remove bookmark')
              : context.nouveauText('加入书签', 'Add bookmark')),
      style: IconButton.styleFrom(
        foregroundColor: accent,
        backgroundColor: scheme.surface.withValues(alpha: .55),
        side: BorderSide(color: scheme.primary.withValues(alpha: .32)),
      ),
      icon: Icon(
        slide.bookmarked ? Icons.bookmark_rounded : Icons.bookmark_add_outlined,
        size: 20,
      ),
    );
    if (layout.stackActions) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [open, const SizedBox(height: 8), toggle],
      );
    }
    return Row(
      children: [
        Flexible(child: open),
        const SizedBox(width: 8),
        toggle,
      ],
    );
  }
}

double _textWidth(BuildContext context, String text, TextStyle? style) =>
    TextPainter.computeWidth(
      text: TextSpan(text: text, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.maybeLocaleOf(context),
      maxLines: 1,
    ).ceilToDouble();

class _SpotlightSkeleton extends StatelessWidget {
  const _SpotlightSkeleton({required this.wide});
  final bool wide;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const NouveauSkeletonLine(fraction: .42, height: 12),
      const SizedBox(height: 19),
      NouveauSkeletonLine(
        fraction: .9,
        height: wide ? 33 : 24,
        emphasized: true,
      ),
      if (wide) ...[
        const SizedBox(height: 10),
        const NouveauSkeletonLine(fraction: .54, height: 13),
      ],
      const SizedBox(height: 19),
      const NouveauSkeletonLine(fraction: .69, height: 13),
      const SizedBox(height: 24),
      const Row(
        children: [
          Flexible(
            child: NouveauStreamingShimmer(width: 120, height: 40, radius: 22),
          ),
          SizedBox(width: 10),
          NouveauStreamingShimmer(width: 40, height: 40, radius: 20),
        ],
      ),
    ],
  );
}

class _Pager extends StatelessWidget {
  const _Pager({
    required this.wide,
    required this.count,
    required this.current,
    required this.move,
    required this.previous,
    required this.next,
  });

  final bool wide;
  final int count, current;
  final ValueChanged<int> move;
  final String previous, next;

  @override
  Widget build(BuildContext context) {
    final scheme = context.nouveau.scheme;
    final motion = !MediaQuery.disableAnimationsOf(context);
    final highContrast = MediaQuery.highContrastOf(context);
    final marker = Color.lerp(scheme.primary, scheme.onSurface, .4)!;
    Widget arrow(int by) => IconButton(
      tooltip: by < 0 ? previous : next,
      onPressed: () => move(current + by),
      color: scheme.onSurface,
      icon: Icon(
        by < 0 ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
        size: 21,
      ),
    );
    Widget dot(int index) => Semantics(
      button: true,
      selected: index == current,
      label: '${index + 1} / $count',
      child: InkResponse(
        onTap: () => move(index),
        radius: 15,
        child: SizedBox(
          width: wide ? 28 : 24,
          height: wide ? 44 : 36,
          child: Center(
            child: AnimatedContainer(
              duration: motion ? NouveauMotion.quick : Duration.zero,
              width: index == current ? 15 : 5,
              height: 5,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(5),
                color: marker.withValues(alpha: index == current ? 1 : .42),
              ),
            ),
          ),
        ),
      ),
    );

    return LayoutBuilder(
      builder: (context, bounds) {
        final padding = wide ? 1.0 : 6.0;
        final space = bounds.maxWidth - (wide ? 96 : 0) - 2 * padding;
        final useDots = count * (wide ? 28 : 24) <= space;
        final counter = '${current + 1} / $count';
        return Align(
          alignment: AlignmentDirectional.centerEnd,
          child: Material(
            color: scheme.surface.withValues(alpha: highContrast ? .95 : .78),
            borderRadius: BorderRadius.circular(99),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: padding),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (wide) arrow(-1),
                  if (useDots)
                    for (var i = 0; i < count; i++) dot(i)
                  else
                    Flexible(
                      child: Semantics(
                        button: true,
                        onTapHint: next,
                        child: InkResponse(
                          onTap: () => move(current + 1),
                          child: SizedBox(
                            height: 36,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                counter,
                                style: Theme.of(context).textTheme.labelMedium
                                    ?.copyWith(color: scheme.onSurface),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (wide) arrow(1),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
