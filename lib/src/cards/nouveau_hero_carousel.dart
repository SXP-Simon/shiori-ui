import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/nouveau_labels.dart';
import '../primitives/nouveau_drag_scroll.dart';
import '../primitives/nouveau_network_image.dart';
import '../primitives/prism_press.dart';
import '../theme/nouveau_palette.dart';
import '../theme/nouveau_signature.dart';
import '../theme/nouveau_theme.dart';
import 'nouveau_poster_card.dart';

/// Data model for a slide in [NouveauHeroSpotlightCarousel].
@immutable
class NouveauHeroSlide {
  const NouveauHeroSlide({
    required this.title,
    this.backdropUrl = '',
    this.posterUrl = '',
    this.badgeText,
    this.compactBadgeText,
    this.subtitle,
    this.metaTokens = const <String>[],
    this.placeholder,
  });

  final String title;
  final String backdropUrl;
  final String posterUrl;
  final String? badgeText;

  /// A short alternative for narrow cards, such as just the episode counts.
  /// Assistive technologies still read the full badge and metadata.
  final String? compactBadgeText;
  final String? subtitle;
  final List<String> metaTokens;
  final Widget? placeholder;
}

/// Touch, mouse and keyboard carousel with an artwork-safe text area.
class NouveauHeroSpotlightCarousel extends StatefulWidget {
  const NouveauHeroSpotlightCarousel({
    super.key,
    required this.slides,
    required this.onWatch,
    required this.onDetail,
    this.controller,
    this.currentPage,
    this.onPageChanged,
    this.height = 348,
    this.primaryActionLabel,
    this.secondaryActionLabel,
    this.headers,
  });

  final List<NouveauHeroSlide> slides;
  final ValueChanged<int> onWatch;
  final ValueChanged<int> onDetail;
  final PageController? controller;
  final int? currentPage;
  final ValueChanged<int>? onPageChanged;
  final double height;
  final String? primaryActionLabel;
  final String? secondaryActionLabel;
  final Map<String, String>? headers;

  @override
  State<NouveauHeroSpotlightCarousel> createState() =>
      _NouveauHeroSpotlightCarouselState();
}

class _NouveauHeroSpotlightCarouselState
    extends State<NouveauHeroSpotlightCarousel> {
  PageController? _internalController;
  int _internalPage = 0;

  PageController get _controller => widget.controller ?? _internalController!;
  int get _activePage => widget.currentPage ?? _internalPage;

  @override
  void initState() {
    super.initState();
    _internalPage = widget.currentPage ?? widget.controller?.initialPage ?? 0;
    if (widget.controller == null) {
      _internalController = PageController(initialPage: _internalPage);
    }
    _restorePage();
  }

  @override
  void didUpdateWidget(covariant NouveauHeroSpotlightCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      _internalController?.dispose();
      _internalController = null;
      _internalPage =
          widget.currentPage ?? widget.controller?.initialPage ?? _internalPage;
      if (widget.controller == null) {
        _internalController = PageController(initialPage: _internalPage);
      }
      _restorePage();
    } else if (oldWidget.slides.length != widget.slides.length ||
        oldWidget.currentPage != widget.currentPage) {
      _restorePage();
    }
  }

  // A rebuilt PageView can restore its position from PageStorage without
  // sending onPageChanged. Align the indicator once the view is attached.
  void _restorePage() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_controller.hasClients || widget.slides.isEmpty) return;
      final page = _controller.page?.round() ?? _internalPage;
      final index = (widget.currentPage ?? page).clamp(
        0,
        widget.slides.length - 1,
      );
      if (page != index) _controller.jumpToPage(index);
      if (_internalPage != index) setState(() => _internalPage = index);
    });
  }

  @override
  void dispose() {
    _internalController?.dispose();
    super.dispose();
  }

  void _moveTo(int page) {
    if (!_controller.hasClients || widget.slides.isEmpty) return;
    final target = page % widget.slides.length;
    if (MediaQuery.disableAnimationsOf(context) ||
        (target - _activePage).abs() > 1) {
      _controller.jumpToPage(target);
    } else {
      _controller.animateToPage(
        target,
        duration: const Duration(milliseconds: 380),
        curve: NouveauMotion.curve,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.slides.isEmpty) return const SizedBox.shrink();

    final count = widget.slides.length;
    final active = _activePage.clamp(0, count - 1);
    return SizedBox(
      height: widget.height,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final (wide, inset) = _spotlightInsets(constraints.maxWidth);
          return CallbackShortcuts(
            bindings: {
              if (count > 1) ...{
                const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
                    _moveTo(active - 1),
                const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
                    _moveTo(active + 1),
              },
            },
            child: ClipRRect(
              borderRadius: BorderRadius.circular(wide ? 26 : 22),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  NouveauDragScroll(
                    child: PageView.builder(
                      controller: _controller,
                      itemCount: count,
                      onPageChanged: (index) {
                        setState(() => _internalPage = index);
                        widget.onPageChanged?.call(index);
                      },
                      itemBuilder: (context, index) => _Spotlight(
                        slide: widget.slides[index],
                        wide: wide,
                        inset: inset,
                        headers: widget.headers,
                        primaryLabel:
                            widget.primaryActionLabel ??
                            context.nouveauText('立即观看', 'Watch now'),
                        secondaryLabel:
                            widget.secondaryActionLabel ??
                            context.nouveauText('详情', 'Details'),
                        onWatch: () => widget.onWatch(index),
                        onDetail: () => widget.onDetail(index),
                      ),
                    ),
                  ),
                  if (count > 1)
                    Positioned(
                      right: wide ? 24 : 8,
                      left: wide ? null : 8,
                      bottom: wide ? 24 : 3,
                      child: _PageControls(
                        count: count,
                        active: active,
                        wide: wide,
                        onSelect: _moveTo,
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PageControls extends StatelessWidget {
  const _PageControls({
    required this.count,
    required this.active,
    required this.wide,
    required this.onSelect,
  });

  final int count;
  final int active;
  final bool wide;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final palette = context.nouveau;
    final scheme = palette.scheme;
    // The controls stay fixed as different backdrops slide past them.
    // Give just the counter and arrows a small, high-contrast surface.
    final surface = scheme.surface.withValues(alpha: .94);
    Widget arrow(int delta) => IconButton(
      tooltip: delta < 0
          ? context.nouveauText('上一张', 'Previous slide')
          : context.nouveauText('下一张', 'Next slide'),
      onPressed: () => onSelect(active + delta),
      style: IconButton.styleFrom(
        backgroundColor: surface,
        foregroundColor: scheme.onSurface,
        side: BorderSide(color: palette.accentStroke),
        fixedSize: const Size.square(42),
      ),
      icon: Icon(
        delta < 0 ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
      ),
    );
    if (wide || count > 9) {
      final counter = DecoratedBox(
        decoration: ShapeDecoration(
          color: surface,
          shape: const StadiumBorder(),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
          child: Text(
            '${active + 1} / $count',
            maxLines: 1,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: scheme.onSurface,
              fontSize: wide ? 14 : 12,
            ),
          ),
        ),
      );
      if (!wide) {
        return Center(
          child: SizedBox(
            height: 34,
            child: FittedBox(fit: BoxFit.scaleDown, child: counter),
          ),
        );
      }
      return SizedBox(
        width: 166,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Flexible(
              child: FittedBox(fit: BoxFit.scaleDown, child: counter),
            ),
            const SizedBox(width: 8),
            arrow(-1),
            const SizedBox(width: 4),
            arrow(1),
          ],
        ),
      );
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        count,
        (i) => Flexible(
          child: Semantics(
            button: true,
            label: context.nouveauText('第 ${i + 1} 张', 'Slide ${i + 1}'),
            selected: i == active,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onSelect(i),
              child: SizedBox(
                width: 32,
                height: 34,
                child: Center(
                  child: AnimatedContainer(
                    duration: reducedMotion
                        ? Duration.zero
                        : NouveauMotion.quick,
                    curve: NouveauMotion.curve,
                    width: i == active ? 22 : 6,
                    height: 5,
                    decoration: BoxDecoration(
                      color: i == active ? scheme.primary : scheme.outline,
                      borderRadius: BorderRadius.circular(4),
                      boxShadow: [BoxShadow(spreadRadius: 1, color: surface)],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Spotlight extends StatelessWidget {
  const _Spotlight({
    required this.slide,
    required this.wide,
    required this.inset,
    required this.headers,
    required this.primaryLabel,
    required this.secondaryLabel,
    required this.onWatch,
    required this.onDetail,
  });

  final NouveauHeroSlide slide;
  final bool wide;
  final double inset;
  final Map<String, String>? headers;
  final String primaryLabel;
  final String secondaryLabel;
  final VoidCallback onWatch;
  final VoidCallback onDetail;

  @override
  Widget build(BuildContext context) {
    // At large text sizes the two title lines can reach the upper corner.
    final ornament = wide || MediaQuery.textScalerOf(context).scale(14) <= 19;
    return PrismPress(
      onTap: onDetail,
      scaleDown: 0.995,
      child: NouveauNetworkImage(
        url: wide ? slide.backdropUrl : slide.posterUrl,
        fallbackUrl: wide ? slide.posterUrl : slide.backdropUrl,
        alignment: wide ? const Alignment(.4, 0) : const Alignment(0, -.65),
        headers: headers,
        loadingPlaceholder: _SpotlightPaper(loading: true, ornament: ornament),
        placeholder: slide.placeholder ?? _SpotlightPaper(ornament: ornament),
        // Fade the wallpaper alone. The actions must keep keyboard focus
        // and appear only once in the tree throughout the transition.
        frameBuilder: (context, artwork, decoded) {
          final photo = decoded || identical(artwork, slide.placeholder);
          return _SpotlightFrame(
            wide: wide,
            inset: inset,
            artwork: artwork,
            photo: photo,
            content: (context, width) => _content(context, width, photo: photo),
          );
        },
      ),
    );
  }

  Widget _content(
    BuildContext context,
    double availableWidth, {
    required bool photo,
  }) {
    final type = Theme.of(context).textTheme;
    final scheme = context.nouveau.scheme;
    final eyebrow = [
      if (slide.badgeText?.trim().isNotEmpty ?? false) slide.badgeText!.trim(),
      ...slide.metaTokens.where((s) => s.trim().isNotEmpty),
    ].join('   ·   ');
    final subtitle = slide.subtitle?.trim() ?? '';

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (eyebrow.isNotEmpty) ...[
          _badge(context, type, eyebrow, photo, availableWidth),
          SizedBox(height: wide ? 12 : 8),
        ],
        Text(
          slide.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: type.displaySmall?.copyWith(
            fontSize: wide
                ? 44
                : availableWidth < 300
                ? 27
                : 30,
            color: photo ? NouveauColors.softIvory : scheme.onSurface,
            height: 1.1,
            letterSpacing: -.5,
            shadows: !photo
                ? null
                : const [
                    Shadow(blurRadius: 4, color: Colors.black54),
                    Shadow(blurRadius: 12, color: Colors.black54),
                  ],
          ),
        ),
        if (subtitle.isNotEmpty) ...[
          const SizedBox(height: 7),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: type.bodyMedium?.copyWith(
              color: photo
                  ? Colors.white.withValues(alpha: .84)
                  : scheme.onSurfaceVariant,
              fontSize: wide ? 16 : 14,
              letterSpacing: .3,
              shadows: !photo
                  ? null
                  : const [Shadow(blurRadius: 4, color: Colors.black87)],
            ),
          ),
        ],
        SizedBox(height: wide ? 24 : 18),
        _actions(context, photo, availableWidth),
      ],
    );
  }

  Widget _badge(
    BuildContext context,
    TextTheme type,
    String eyebrow,
    bool photo,
    double width,
  ) {
    final accent = photo ? const Color(0xFFF3D797) : context.nouveau.accentInk;
    final shadows = !photo
        ? null
        : const [
            Shadow(blurRadius: 3, color: Colors.black87),
            Shadow(blurRadius: 7, color: Colors.black87),
          ];
    final style = type.labelMedium?.copyWith(
      color: accent,
      fontSize: wide ? 15 : 14,
      letterSpacing: 1.15,
      fontWeight: FontWeight.w700,
      shadows: shadows,
    );
    // Give the line ornament up before shortening the text. Never leave
    // half of an episode count on screen when the user enlarges the font.
    final space = width.clamp(0.0, _SpotlightFrame.textWidth) - 24;
    final fullWidth = TextPainter.computeWidth(
      text: TextSpan(text: eyebrow, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.maybeLocaleOf(context),
      maxLines: 1,
    ).ceilToDouble();
    final compact = slide.compactBadgeText?.trim() ?? '';
    final abbreviated = fullWidth > space && compact.isNotEmpty;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.auto_awesome_rounded,
          size: 17,
          color: accent,
          shadows: shadows,
        ),
        const SizedBox(width: 7),
        Flexible(
          child: abbreviated
              ? FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(compact, style: style, semanticsLabel: eyebrow),
                )
              : Text(
                  eyebrow,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: style,
                ),
        ),
        if (fullWidth + 47 <= space) ...[
          const SizedBox(width: 12),
          SizedBox(
            width: 35,
            child: Divider(color: accent.withValues(alpha: .66)),
          ),
        ],
      ],
    );
  }

  Widget _actions(BuildContext context, bool photo, double width) {
    final type = Theme.of(context).textTheme;
    final palette = context.nouveau;
    final scheme = palette.scheme;
    final watch = FilledButton.icon(
      onPressed: onWatch,
      style: FilledButton.styleFrom(
        // Keep the theme tint opaque over changing artwork.
        backgroundColor: scheme.primaryContainer,
        foregroundColor: scheme.onPrimaryContainer,
        side: BorderSide(color: palette.accentStroke),
        textStyle: type.bodyLarge?.copyWith(fontSize: 14.5),
        minimumSize: const Size(120, 46),
        padding: const EdgeInsets.symmetric(horizontal: 19),
      ),
      icon: const Icon(Icons.play_arrow_rounded, size: 23),
      label: Text(primaryLabel, maxLines: 1, overflow: TextOverflow.ellipsis),
    );
    final details = OutlinedButton.icon(
      onPressed: onDetail,
      style: OutlinedButton.styleFrom(
        backgroundColor: photo
            ? scheme.scrim.withValues(alpha: .32)
            : scheme.surface,
        foregroundColor: photo ? Colors.white : scheme.onSurface,
        side: BorderSide(color: photo ? Colors.white54 : palette.accentStroke),
        minimumSize: const Size(90, 46),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        textStyle: type.bodyLarge?.copyWith(fontSize: 14),
      ),
      icon: const Icon(Icons.info_outline_rounded, size: 18),
      label: Text(secondaryLabel, maxLines: 1, overflow: TextOverflow.ellipsis),
    );
    if (!wide &&
        NouveauPosterLayout.stackSpotlightActions(
          width,
          MediaQuery.textScalerOf(context),
        )) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [watch, const SizedBox(height: 8), details],
      );
    }
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [watch, const SizedBox(width: 10), details],
      ),
    );
  }
}

(bool, double) _spotlightInsets(double width) {
  final wide = width >= 620;
  return (wide, wide ? (width * .045).clamp(28.0, 54.0) : 20.0);
}

/// A quiet theme-colored surface while the feed or its artwork is pending.
/// The corner sprig is the same linework as the desktop rail.
class _SpotlightPaper extends StatelessWidget {
  const _SpotlightPaper({this.loading = false, this.ornament = true});

  final bool loading;
  final bool ornament;

  @override
  Widget build(BuildContext context) {
    final scheme = context.nouveau.scheme;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (loading)
          const NouveauStreamingShimmer()
        else
          ColoredBox(color: scheme.surfaceContainer),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [
                scheme.surface.withValues(alpha: .12),
                scheme.surface.withValues(alpha: .78),
                scheme.surfaceContainerLow,
              ],
              stops: const [0, .60, 1],
            ),
          ),
        ),
        if (ornament)
          const FractionallySizedBox(
            heightFactor: .36,
            widthFactor: .40,
            alignment: Alignment.topRight,
            child: RotatedBox(quarterTurns: 2, child: NouveauSprig()),
          ),
      ],
    );
  }
}

/// Shares the typography bounds and button clearance with a slide. Only
/// decoded artwork needs the dark contrast gradient for light lettering.
class _SpotlightFrame extends StatelessWidget {
  static const textWidth = 520.0;

  const _SpotlightFrame({
    required this.wide,
    required this.inset,
    required this.artwork,
    required this.content,
    this.photo = false,
  });

  final bool wide;
  final double inset;
  final Widget artwork;
  final bool photo;
  final Widget Function(BuildContext, double) content;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        if (!photo)
          artwork
        else ...[
          const ColoredBox(color: Color(0xFF101617)),
          FractionallySizedBox(
            widthFactor: wide ? .83 : 1,
            alignment: Alignment.centerRight,
            child: artwork,
          ),
          if (wide)
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFF101617),
                    Color(0xFF101617),
                    Color(0xA3101617),
                    Color(0x00101617),
                  ],
                  stops: [0, .17, .37, .72],
                ),
              ),
            ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: wide
                    ? const [
                        Colors.transparent,
                        Color(0x0A050708),
                        Color(0x85050708),
                      ]
                    : const [
                        Colors.transparent,
                        Color(0x10050708),
                        Color(0xC4080E11),
                        Color(0xF5080E11),
                      ],
                stops: wide ? const [0, .54, 1] : const [0, .26, .66, 1],
              ),
            ),
          ),
        ],
        Positioned(
          left: inset,
          right: wide ? 192 : inset,
          bottom: 38,
          top: 14,
          child: LayoutBuilder(
            builder: (context, area) => Align(
              alignment: Alignment.bottomLeft,
              child: FittedBox(
                alignment: Alignment.bottomLeft,
                fit: BoxFit.scaleDown,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: area.maxWidth.clamp(0.0, textWidth),
                  ),
                  child: content(context, area.maxWidth),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Placeholder for one slide, with the same responsive frame as the carousel.
class NouveauSpotlightSkeleton extends StatelessWidget {
  const NouveauSpotlightSkeleton({super.key});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final (wide, inset) = _spotlightInsets(box.maxWidth);
      final titleHeight = wide ? 33.0 : 23.0;
      return ClipRRect(
        borderRadius: BorderRadius.circular(wide ? 26 : 22),
        child: Stack(
          fit: StackFit.expand,
          children: [
            _SpotlightFrame(
              wide: wide,
              inset: inset,
              artwork: const _SpotlightPaper(loading: true),
              content: (context, width) => Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const NouveauSkeletonLine(
                    emphasized: true,
                    fraction: .41,
                    height: 12,
                  ),
                  SizedBox(height: wide ? 20 : 14),
                  NouveauSkeletonLine(
                    emphasized: true,
                    fraction: .87,
                    height: titleHeight,
                  ),
                  SizedBox(height: wide ? 12 : 9),
                  NouveauSkeletonLine(
                    emphasized: true,
                    fraction: .56,
                    height: titleHeight,
                  ),
                  const SizedBox(height: 14),
                  const NouveauSkeletonLine(
                    emphasized: true,
                    fraction: .65,
                    height: 12,
                  ),
                  SizedBox(height: wide ? 26 : 20),
                  if (!wide &&
                      NouveauPosterLayout.stackSpotlightActions(
                        width,
                        MediaQuery.textScalerOf(context),
                      )) ...[
                    const NouveauStreamingShimmer(
                      emphasized: true,
                      height: 48,
                      radius: 24,
                    ),
                    const SizedBox(height: 8),
                    const NouveauStreamingShimmer(
                      emphasized: true,
                      height: 48,
                      radius: 24,
                    ),
                  ] else
                    const Row(
                      children: [
                        Flexible(
                          child: NouveauStreamingShimmer(
                            emphasized: true,
                            width: 108,
                            height: 44,
                            radius: 22,
                          ),
                        ),
                        SizedBox(width: 10),
                        Flexible(
                          child: NouveauStreamingShimmer(
                            emphasized: true,
                            width: 90,
                            height: 44,
                            radius: 22,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            Positioned(
              right: wide ? 24 : 8,
              left: wide ? null : 8,
              bottom: wide ? 24 : 16,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < 4; i++)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: NouveauStreamingShimmer(
                        emphasized: true,
                        width: i == 0 ? 22 : 6,
                        height: 5,
                        radius: 3,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}
