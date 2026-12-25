import 'dart:ui';

import 'package:flutter/material.dart';

import '../primitives/nouveau_network_image.dart';
import '../primitives/nouveau_pills.dart';
import '../primitives/prism_press.dart';
import '../theme/nouveau_ornaments.dart';
import '../theme/nouveau_palette.dart';
import '../theme/nouveau_theme.dart';

/// Data model for a slide in [NouveauHeroSpotlightCarousel].
@immutable
class NouveauHeroSlide {
  const NouveauHeroSlide({
    required this.title,
    this.backdropUrl = '',
    this.posterUrl = '',
    this.badgeText,
    this.metaTokens = const <String>[],
    this.placeholder,
  });

  final String title;
  final String backdropUrl;
  final String posterUrl;
  final String? badgeText;
  final List<String> metaTokens;
  final Widget? placeholder;
}

/// Spotlight carousel extracted verbatim from HomeScreen.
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
    this.primaryActionLabel = '立即观看',
    this.secondaryActionLabel = '详情',
    this.headers,
  });

  final List<NouveauHeroSlide> slides;
  final ValueChanged<int> onWatch;
  final ValueChanged<int> onDetail;
  final PageController? controller;
  final int? currentPage;
  final ValueChanged<int>? onPageChanged;
  final double height;
  final String primaryActionLabel;
  final String secondaryActionLabel;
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
    if (widget.controller == null) {
      _internalController = PageController();
    }
  }

  @override
  void didUpdateWidget(covariant NouveauHeroSpotlightCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller == null && widget.controller != null) {
      _internalController?.dispose();
      _internalController = null;
    } else if (oldWidget.controller != null && widget.controller == null) {
      _internalController = PageController(initialPage: _internalPage);
    }
  }

  @override
  void dispose() {
    _internalController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.slides.isEmpty) return const SizedBox.shrink();

    final palette = context.nouveau;
    final dark = palette.brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;
    final disableMotion = MediaQuery.disableAnimationsOf(context);
    final safePage = _activePage.clamp(0, widget.slides.length - 1);
    const radius = BorderRadius.all(Radius.circular(32));

    return Container(
      height: widget.height,
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(
          color: palette.goldStroke,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: palette.shadowColor,
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          fit: StackFit.expand,
          children: [
            PageView.builder(
              controller: _controller,
              itemCount: widget.slides.length,
              onPageChanged: (index) {
                if (widget.currentPage == null) {
                  setState(() => _internalPage = index);
                }
                widget.onPageChanged?.call(index);
              },
              itemBuilder: (context, index) {
                final slide = widget.slides[index];
                final badgeText = slide.badgeText?.trim();

                return PrismPress(
                  onTap: () => widget.onDetail(index),
                  scaleDown: 0.99,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      NouveauNetworkImage(
                        url: slide.backdropUrl,
                        fallbackUrl: slide.posterUrl,
                        headers: widget.headers,
                        placeholder: slide.placeholder,
                        fit: BoxFit.cover,
                      ),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withValues(alpha: 0.18),
                              Colors.black.withValues(alpha: 0.20),
                              Colors.black.withValues(alpha: 0.86),
                            ],
                            stops: const [0.0, 0.48, 1.0],
                          ),
                        ),
                      ),
                      if (badgeText != null && badgeText.isNotEmpty)
                        Positioned(
                          top: 16,
                          left: 16,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 11,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.56),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: dark
                                        ? Colors.white.withValues(alpha: 0.22)
                                        : NouveauColors.gold.withValues(
                                            alpha: 0.55,
                                          ),
                                    width: 0.9,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.auto_awesome_rounded,
                                      size: 13,
                                      color: NouveauColors.gold,
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      badgeText,
                                      maxLines: 1,
                                      style: textTheme.labelSmall?.copyWith(
                                        color: NouveauColors.softIvory,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      Positioned(
                        left: 22,
                        right: 22,
                        bottom: 36,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (slide.metaTokens.isNotEmpty) ...[
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: slide.metaTokens
                                    .map((t) => NouveauTokenPill(label: t))
                                    .toList(),
                              ),
                              const SizedBox(height: 10),
                            ],
                            Text(
                              slide.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.headlineMedium?.copyWith(
                                color: NouveauColors.softIvory,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                NouveauVineButton(
                                  onPressed: () => widget.onWatch(index),
                                  icon: Icons.play_arrow_rounded,
                                  label: widget.primaryActionLabel,
                                ),
                                const SizedBox(width: 10),
                                PrismPress(
                                  onTap: () => widget.onDetail(index),
                                  scaleDown: 0.94,
                                  borderRadius: BorderRadius.circular(999),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(999),
                                    child: BackdropFilter(
                                      filter: ImageFilter.blur(
                                        sigmaX: 10,
                                        sigmaY: 10,
                                      ),
                                      child: Container(
                                        height: 44,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                        ),
                                        decoration: BoxDecoration(
                                          color: NouveauColors.softIvory
                                              .withValues(alpha: 0.16),
                                          borderRadius:
                                              BorderRadius.circular(999),
                                          border: Border.all(
                                            color: NouveauColors.softIvory
                                                .withValues(alpha: 0.34),
                                            width: 1,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                              Icons.info_outline_rounded,
                                              size: 16,
                                              color: NouveauColors.softIvory,
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              widget.secondaryActionLabel,
                                              style: textTheme.labelMedium
                                                  ?.copyWith(
                                                color: NouveauColors.softIvory,
                                                fontSize: 13,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            if (widget.slides.length > 1)
              Positioned(
                left: 0,
                right: 0,
                bottom: 14,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List<Widget>.generate(widget.slides.length, (index) {
                    final active = index == safePage;
                    return AnimatedContainer(
                      duration: disableMotion
                          ? Duration.zero
                          : const Duration(milliseconds: 340),
                      curve: NouveauMotion.curve,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: active ? 20 : 6,
                      height: 6,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(999),
                        color: active
                            ? NouveauColors.gold
                            : NouveauColors.softIvory.withValues(alpha: 0.42),
                      ),
                    );
                  }),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
