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
  });

  final String url;
  final String fallbackUrl;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final Map<String, String>? headers;
  final Widget? placeholder;

  @override
  Widget build(BuildContext context) {
    final primary = url.trim();
    final fallback = fallbackUrl.trim();
    final fallbackWidget = placeholder ?? const NouveauBotanicalPlaceholder();

    Widget child;
    if (primary.isEmpty && fallback.isEmpty) {
      child = fallbackWidget;
    } else if (primary.isEmpty) {
      child = _buildImage(
        context,
        fallback,
        fallbackOnError: false,
        fallbackWidget: fallbackWidget,
      );
    } else {
      child = _buildImage(
        context,
        primary,
        fallbackOnError: fallback.isNotEmpty && fallback != primary,
        fallback: fallback,
        fallbackWidget: fallbackWidget,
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
    required Widget fallbackWidget,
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
        return Stack(
          fit: StackFit.expand,
          children: [
            fallbackWidget,
            AnimatedOpacity(
              opacity: frame == null ? 0 : 1,
              duration: const Duration(milliseconds: 280),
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
            fallbackWidget: fallbackWidget,
          );
        }
        return fallbackWidget;
      },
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
