import 'package:flutter/material.dart';

import '../theme/nouveau_theme.dart';

class NouveauNetworkImage extends StatelessWidget {
  const NouveauNetworkImage({
    super.key,
    this.url = '',
    this.fallbackUrl = '',
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.headers,
    this.placeholder,
    this.loadingPlaceholder,
  });

  final String url;
  final String fallbackUrl;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final Map<String, String>? headers;
  final Widget? placeholder;
  final Widget? loadingPlaceholder;

  @override
  Widget build(BuildContext context) {
    final primary = url.trim();
    final fallback = fallbackUrl.trim();
    final emptyOrErrorWidget = placeholder ?? const NouveauEmptyImageFrame();
    final loadingWidget =
        loadingPlaceholder ?? placeholder ?? const NouveauStreamingShimmer();

    Widget child;
    if (primary.isEmpty && fallback.isEmpty) {
      child = emptyOrErrorWidget;
    } else if (primary.isEmpty) {
      child = _buildImage(
        context,
        fallback,
        fallbackOnError: false,
        emptyOrErrorWidget: emptyOrErrorWidget,
        loadingWidget: loadingWidget,
      );
    } else {
      child = _buildImage(
        context,
        primary,
        fallbackOnError: fallback.isNotEmpty && fallback != primary,
        fallback: fallback,
        emptyOrErrorWidget: emptyOrErrorWidget,
        loadingWidget: loadingWidget,
      );
    }

    if (borderRadius != null) {
      return ClipRRect(
        borderRadius: borderRadius!,
        child: child,
      );
    }
    return child;
  }

  Widget _buildImage(
    BuildContext context,
    String sourceUrl, {
    required bool fallbackOnError,
    required Widget emptyOrErrorWidget,
    required Widget loadingWidget,
    String fallback = '',
  }) {
    final disableMotion = MediaQuery.disableAnimationsOf(context);
    return Image.network(
      sourceUrl,
      headers: headers,
      fit: fit,
      gaplessPlayback: true,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (wasSynchronouslyLoaded || disableMotion) return child;
        if (frame != null) {
          return AnimatedOpacity(
            opacity: 1,
            duration: const Duration(milliseconds: 260),
            curve: NouveauMotion.ease,
            child: child,
          );
        }
        return Stack(
          fit: StackFit.expand,
          children: [
            loadingWidget,
            AnimatedOpacity(
              opacity: 0,
              duration: const Duration(milliseconds: 260),
              curve: NouveauMotion.ease,
              child: child,
            ),
          ],
        );
      },
      errorBuilder: (context, error, stackTrace) {
        if (fallbackOnError && fallback.isNotEmpty) {
          return _buildImage(
            context,
            fallback,
            fallbackOnError: false,
            emptyOrErrorWidget: emptyOrErrorWidget,
            loadingWidget: loadingWidget,
          );
        }
        return emptyOrErrorWidget;
      },
    );
  }
}

/// Smooth streaming shimmer skeleton box shown while images are loading.
class NouveauStreamingShimmer extends StatefulWidget {
  const NouveauStreamingShimmer({super.key});

  @override
  State<NouveauStreamingShimmer> createState() =>
      _NouveauStreamingShimmerState();
}

class _NouveauStreamingShimmerState extends State<NouveauStreamingShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1350),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
      _controller.value = 0.5;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final scheme = palette.scheme;
    final dark = palette.brightness == Brightness.dark;
    final base = dark ? const Color(0xFF141418) : scheme.surfaceContainer;
    final highlight =
        dark ? const Color(0xFF23232A) : scheme.surfaceContainerHigh;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final shift = (_controller.value * 2.4) - 1.2;
        return DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment(shift - 0.85, -0.35),
              end: Alignment(shift + 0.85, 0.35),
              colors: [base, highlight, base],
              stops: const [0.1, 0.5, 0.9],
            ),
          ),
        );
      },
    );
  }
}

/// Clean tonal surface used when no image URL exists or loading fails—zero cheap placeholder icon.
class NouveauEmptyImageFrame extends StatelessWidget {
  const NouveauEmptyImageFrame({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final scheme = palette.scheme;
    final dark = palette.brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: dark ? const Color(0xFF121216) : scheme.surfaceContainer,
      ),
    );
  }
}

class NouveauBotanicalPlaceholder extends StatelessWidget {
  const NouveauBotanicalPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final scheme = palette.scheme;
    final dark = palette.brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: dark ? const Color(0x99141418) : null,
        gradient: dark
            ? null
            : LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  scheme.surfaceContainer,
                  scheme.surfaceContainerHigh,
                ],
              ),
      ),
      child: Center(
        child: Icon(
          Icons.spa_outlined,
          size: 28,
          color: dark
              ? Colors.white.withValues(alpha: 0.16)
              : palette.vineStroke.withValues(alpha: 0.65),
        ),
      ),
    );
  }
}
