import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../theme/nouveau_theme.dart';

class NouveauNetworkImage extends StatelessWidget {
  const NouveauNetworkImage({
    super.key,
    this.url = '',
    this.fallbackUrl = '',
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.borderRadius,
    this.headers,
    this.placeholder,
    this.loadingPlaceholder,
    this.decodeToDisplaySize = false,
  });

  final String url;
  final String fallbackUrl;
  final BoxFit fit;
  final AlignmentGeometry alignment;
  final BorderRadius? borderRadius;
  final Map<String, String>? headers;
  final Widget? placeholder;
  final Widget? loadingPlaceholder;

  /// Decode fixed-size thumbnails close to their physical display size.
  ///
  /// Only applies to tight, finite boxes using [BoxFit.cover] or [BoxFit.contain].
  /// Leave disabled for previews, zoomable artwork and custom transitions.
  /// This reduces decoded pixels, not the size of the network response.
  final bool decodeToDisplaySize;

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
      return ClipRRect(borderRadius: borderRadius!, child: child);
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
    final source = NetworkImage(sourceUrl, headers: headers);
    Widget frameBuilder(
      BuildContext context,
      Widget child,
      int? frame,
      bool sync,
    ) {
      if (frame == null) return loadingWidget;
      if (sync || disableMotion) return child;
      return TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: NouveauMotion.quick,
        curve: NouveauMotion.curve,
        builder: (context, opacity, image) =>
            Opacity(opacity: opacity, child: image),
        child: child,
      );
    }

    Widget image(ImageProvider provider, ImageFrameBuilder onFrame) => Image(
      image: provider,
      fit: fit,
      alignment: alignment,
      frameBuilder: onFrame,
      gaplessPlayback: provider is _ThumbnailProvider,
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

    if (!decodeToDisplaySize ||
        kIsWeb ||
        (fit != BoxFit.cover && fit != BoxFit.contain) ||
        context.findAncestorWidgetOfExactType<Hero>() != null ||
        // A Hero's in-flight child lives in the Navigator's overlay, outside
        // both its Hero and its ModalRoute.
        (Navigator.maybeOf(context) != null &&
            ModalRoute.settingsOf(context) == null)) {
      return image(source, frameBuilder);
    }
    final ratio = MediaQuery.maybeDevicePixelRatioOf(context);
    if (ratio == null || !ratio.isFinite || ratio <= 0) {
      return image(source, frameBuilder);
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest * ratio;
        if (!constraints.isTight || !size.isFinite || size.isEmpty) {
          return image(source, frameBuilder);
        }
        return _StableThumbnail(
          key: ValueKey(source),
          pixels: size,
          provider: _ThumbnailProvider(source, fit, size),
          builder: image,
          frameBuilder: frameBuilder,
        );
      },
    );
  }
}

/// Keep the previous frame while resizing the same image. A new URL or
/// different headers give this widget a new key and a fresh loading state.
class _StableThumbnail extends StatefulWidget {
  const _StableThumbnail({
    required super.key,
    required this.pixels,
    required this.provider,
    required this.builder,
    required this.frameBuilder,
  });

  final Size pixels;
  final _ThumbnailProvider provider;
  final Widget Function(ImageProvider, ImageFrameBuilder) builder;
  final ImageFrameBuilder frameBuilder;

  @override
  State<_StableThumbnail> createState() => _StableThumbnailState();
}

class _StableThumbnailState extends State<_StableThumbnail> {
  late _ThumbnailProvider _provider = widget.provider;
  Timer? _resize;
  bool _hasFrame = false;
  bool _keepFrame = false;

  @override
  void didUpdateWidget(_StableThumbnail oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.pixels == oldWidget.pixels &&
        widget.provider == oldWidget.provider) {
      return;
    }
    _resize?.cancel();
    if (widget.provider == _provider) return;
    if (widget.provider.fit != _provider.fit) {
      _provider = widget.provider;
      _keepFrame = _hasFrame;
      return;
    }
    _resize = Timer(const Duration(milliseconds: 180), () {
      setState(() {
        _provider = widget.provider;
        _keepFrame = _hasFrame;
      });
    });
  }

  @override
  void dispose() {
    _resize?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.builder(_provider, (context, child, frame, sync) {
      if (_keepFrame) return child;
      if (frame != null) _hasFrame = true;
      return widget.frameBuilder(context, child, frame, sync);
    });
  }
}

/// Reuse Flutter's network loader and multi-frame codec. Only the requested
/// decode size changes, after the decoder knows the source aspect ratio.
class _ThumbnailProvider extends ImageProvider<_ThumbnailProvider> {
  _ThumbnailProvider(this.source, this.fit, Size pixels)
    : width = _bucket(pixels.width),
      height = _bucket(pixels.height);

  final NetworkImage source;
  final BoxFit fit;
  final int width;
  final int height;

  static int _bucket(double pixels) {
    // Allow for the poster's 1.045x hover zoom. Round up in coarser steps
    // on larger displays so nearby card sizes share an ImageCache entry.
    final n = (pixels * 1.05).ceil();
    final step = n < 256 ? 32 : 1 << (n.bitLength - 3);
    return ((n + step - 1) ~/ step) * step;
  }

  ui.TargetImageSize _target(int originalWidth, int originalHeight) {
    // Cover needs the larger scale to fill both axes. Contain needs the
    // smaller one. Specify just that axis and let the codec keep the ratio.
    final widthScaleIsLarger = width * originalHeight >= height * originalWidth;
    // Extremely thin images can round a derived dimension down to zero.
    if (widthScaleIsLarger == (fit == BoxFit.cover)) {
      if (width < originalWidth && width * originalHeight >= originalWidth) {
        return ui.TargetImageSize(width: width);
      }
    } else if (height < originalHeight &&
        height * originalWidth >= originalHeight) {
      return ui.TargetImageSize(height: height);
    }
    return const ui.TargetImageSize();
  }

  @override
  Future<_ThumbnailProvider> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(
    _ThumbnailProvider key,
    ImageDecoderCallback decode,
  ) {
    final stream = source.loadImage(
      source,
      (buffer, {getTargetSize}) => decode(buffer, getTargetSize: _target),
    );
    // The network loader evicts its own key on failure. Drop the size-specific
    // key too, once ImageCache has registered the pending request.
    stream.addEphemeralErrorListener((error, stack) {
      scheduleMicrotask(() => PaintingBinding.instance.imageCache.evict(key));
    });
    return stream;
  }

  @override
  bool operator ==(Object other) =>
      other is _ThumbnailProvider &&
      other.source == source &&
      other.fit == fit &&
      other.width == width &&
      other.height == height;

  @override
  int get hashCode => Object.hash(source, fit, width, height);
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
    final highlight = dark
        ? const Color(0xFF23232A)
        : scheme.surfaceContainerHigh;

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
                colors: [scheme.surfaceContainer, scheme.surfaceContainerHigh],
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
