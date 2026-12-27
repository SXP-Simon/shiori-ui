import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../theme/nouveau_theme.dart';
import 'nouveau_streaming_shimmer.dart';

export 'nouveau_streaming_shimmer.dart';

// A failed primary image delegates to another Image. Keep the interactive
// frame attached to the outer element when that inner subtree is replaced.
class _FrameKey extends GlobalObjectKey {
  const _FrameKey(BuildContext super.value);
}

/// Lets the app replace the loader for selected [NouveauNetworkImage] URLs.
/// Place above the Navigator to cover Hero flights and route overlays.
class NouveauNetworkImageScope extends InheritedWidget {
  const NouveauNetworkImageScope({
    super.key,
    required this.resolve,
    required super.child,
  });

  /// Return the original image for hosts that need no special handling.
  /// The returned provider also supplies the cache key for thumbnails.
  final NetworkImage Function(NetworkImage image) resolve;

  @override
  bool updateShouldNotify(NouveauNetworkImageScope oldWidget) =>
      resolve != oldWidget.resolve;
}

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
    this.waitingBuilder,
    this.imageBuilder,
    this.frameBuilder,
    this.decodeToDisplaySize = false,
  });

  final String url;
  final String fallbackUrl;
  final BoxFit fit;
  final AlignmentGeometry alignment;
  final BorderRadius? borderRadius;
  final Map<String, String>? headers;

  /// Shown once the available URLs are exhausted, or if none was supplied.
  final Widget? placeholder;

  /// Shown only while waiting for a frame. Defaults to a streaming surface,
  /// independently of any empty or failure artwork in [placeholder].
  final Widget? loadingPlaceholder;

  /// Decorate a pending placeholder until the first frame arrives. The
  /// decoration does not participate in the fade over decoded artwork.
  final Widget Function(BuildContext context, Widget loading)? waitingBuilder;

  /// Optional presentation for decoded artwork only. A white-on-photo caption
  /// or a scrim can then appear with the image, never over a loading surface.
  final Widget Function(BuildContext context, Widget image)? imageBuilder;

  /// Wraps the whole reveal once, including empty and failed states.
  /// Useful for interactive controls that must stay mounted through a fade.
  final Widget Function(BuildContext context, Widget child, bool decoded)?
  frameBuilder;

  Widget _present(BuildContext owner, Widget child, bool decoded) {
    final builder = frameBuilder;
    if (builder == null) return child;
    return KeyedSubtree(
      key: _FrameKey(owner),
      child: builder(owner, child, decoded),
    );
  }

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
    final loadingWidget = loadingPlaceholder ?? const NouveauStreamingShimmer();

    Widget child;
    if (primary.isEmpty && fallback.isEmpty) {
      child = _present(context, emptyOrErrorWidget, false);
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
    final original = NetworkImage(sourceUrl, headers: headers);
    final scope = context
        .dependOnInheritedWidgetOfExactType<NouveauNetworkImageScope>();
    final source = scope?.resolve(original) ?? original;
    Widget onFrameDecoded(
      BuildContext imageContext,
      Widget child,
      int? frame,
      bool sync,
    ) {
      final reveal = NouveauImageReveal.frame(
        imageContext,
        frame == null
            ? child
            : imageBuilder?.call(imageContext, child) ?? child,
        frame,
        sync,
        frame == null
            ? waitingBuilder?.call(imageContext, loadingWidget) ?? loadingWidget
            : loadingWidget,
      );
      return _present(context, reveal, frame != null);
    }

    Widget image(ImageProvider provider, ImageFrameBuilder onFrame) => Image(
      image: provider,
      fit: fit,
      alignment: alignment,
      frameBuilder: onFrame,
      gaplessPlayback: provider is _ThumbnailProvider,
      errorBuilder: (_, error, stackTrace) {
        if (fallbackOnError && fallback.isNotEmpty) {
          return _buildImage(
            context,
            fallback,
            fallbackOnError: false,
            emptyOrErrorWidget: emptyOrErrorWidget,
            loadingWidget: loadingWidget,
          );
        }
        return _present(context, emptyOrErrorWidget, false);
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
      return image(source, onFrameDecoded);
    }
    final ratio = MediaQuery.maybeDevicePixelRatioOf(context);
    if (ratio == null || !ratio.isFinite || ratio <= 0) {
      return image(source, onFrameDecoded);
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest * ratio;
        if (!constraints.isTight || !size.isFinite || size.isEmpty) {
          return image(source, onFrameDecoded);
        }
        return _StableThumbnail(
          key: ValueKey(source),
          pixels: size,
          provider: _ThumbnailProvider(source, fit, size),
          builder: image,
          frameBuilder: onFrameDecoded,
        );
      },
    );
  }
}

/// A single transition from a placeholder to the first decoded frame.
/// Cached frames appear directly. Animated images keep the same Image state.
abstract final class NouveauImageReveal {
  static Widget frame(
    BuildContext context,
    Widget child,
    int? frame,
    bool synchronous,
    Widget loading,
  ) {
    if (frame == null) return RepaintBoundary(child: loading);
    if (synchronous) return child;
    return _FirstFrame(loading: loading, child: child);
  }
}

class _FirstFrame extends StatefulWidget {
  const _FirstFrame({required this.loading, required this.child});

  final Widget loading;
  final Widget child;

  @override
  State<_FirstFrame> createState() => _FirstFrameState();
}

class _FirstFrameState extends State<_FirstFrame> {
  bool _revealed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // A tab can receive the first frame while its clock is stopped. Do not
    // replay the transition on every tab switch or motion-setting change.
    if (!TickerMode.of(context) ||
        (MediaQuery.maybeDisableAnimationsOf(context) ?? false)) {
      _revealed = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_revealed) return widget.child;
    return Stack(
      fit: StackFit.passthrough,
      children: [
        widget.child,
        Positioned.fill(
          child: IgnorePointer(
            child: ExcludeSemantics(
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 1, end: 0),
                duration: NouveauMotion.quick,
                curve: NouveauMotion.curve,
                onEnd: () => setState(() => _revealed = true),
                builder: (_, opacity, child) =>
                    Opacity(opacity: opacity, child: child),
                child: ExcludeFocus(
                  child: TickerMode(
                    enabled: false,
                    child: RepaintBoundary(child: widget.loading),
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
