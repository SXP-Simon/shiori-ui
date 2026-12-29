import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/nouveau_labels.dart';
import 'image_preview.dart';
import 'prism_press.dart';

/// An uncropped post image with bounded decoding, retry and tap-to-preview.
///
/// Pass [width] in logical pixels or [widthFactor] as a fraction of the
/// available width. Both are capped to the content column. The default
/// reserved slot prevents a feed from jumping when a portrait loads.
/// Set [reserveSpace] to false for small, intrinsically sized illustrations.
///
/// The host chooses which images may load and what [onTap] opens. For example,
/// open a gallery containing only the images visible to the current reader.
class NouveauInlineImage extends StatelessWidget {
  const NouveauInlineImage({
    super.key,
    required this.image,
    required this.onTap,
    this.width,
    this.widthFactor,
    this.height,
    this.alignment = AlignmentDirectional.centerStart,
    this.compact = false,
    this.reserveSpace = true,
    this.semanticLabel,
    this.onOpenOriginal,
  }) : assert(width == null || widthFactor == null);

  /// A network provider is resolved through the nearest image scope.
  final ImageProvider image;

  /// Typically calls `showNouveauImageGallery`.
  final VoidCallback onTap;

  /// Optional requested width in logical pixels.
  final double? width;

  /// Optional fraction of the parent width, e.g. 0.5 for half width.
  final double? widthFactor;

  /// Optional height in logical pixels, subject to the preview height limit.
  final double? height;

  /// Position of the image when it is narrower than its column.
  final AlignmentGeometry alignment;

  /// Uses a tighter maximum size for collapsed posts and feeds.
  final bool compact;

  /// Keep a stable slot throughout loading, successful display and failure.
  final bool reserveSpace;

  /// Accessible description, including the operation triggered by [onTap].
  final String? semanticLabel;

  /// Offers an external source when loading fails. Omit for protected content.
  final VoidCallback? onOpenOriginal;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final limit = reserveSpace
          ? (compact ? const Size(560, 280) : const Size(880, 460))
          : (compact ? const Size(420, 220) : const Size(720, 380));
      final maxWidth = math.min(box.maxWidth, limit.width);
      final maxHeight = math.min(box.maxHeight, limit.height);
      if (maxWidth <= 0 || maxHeight <= 0) return const SizedBox.shrink();
      final requested =
          width ??
          (box.hasBoundedWidth ? box.maxWidth * (widthFactor ?? 1) : maxWidth);
      final w = requested > 0 ? math.min(maxWidth, requested) : maxWidth;
      final h = math.min(
        maxHeight,
        (height ?? 0) > 0 ? height! : w * (reserveSpace ? .68 : .62),
      );
      final ratio = MediaQuery.devicePixelRatioOf(context).clamp(1.0, 3.0);
      final provider = ResizeImage(
        resolvePreviewImage(context, image),
        width: (w * ratio).ceil().clamp(
          reserveSpace ? 48 : 64,
          reserveSpace ? 1600 : 1440,
        ),
        height: (h * ratio).ceil().clamp(
          reserveSpace ? 48 : 64,
          reserveSpace ? 1800 : 1600,
        ),
        policy: ResizeImagePolicy.fit,
      );
      final radius = reserveSpace ? (w < 64 ? 6.0 : 14.0) : 12.0;
      final picture = PreviewImage(
        image: provider,
        size: Size(w, h),
        reserveSpace: reserveSpace,
        radius: radius,
        onOpenOriginal: onOpenOriginal,
      );
      return Align(
        alignment: alignment,
        child: Semantics(
          image: true,
          label:
              semanticLabel ??
              context.nouveauText('图片，轻触放大', 'Image. Tap to zoom.'),
          child: PrismPress(
            borderRadius: BorderRadius.circular(radius),
            onTap: onTap,
            child: reserveSpace
                ? SizedBox(width: w, height: h, child: picture)
                : ColoredBox(
                    color: Theme.of(context).colorScheme.surfaceContainerHigh,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: w,
                        maxHeight: h,
                        minWidth: math.min(w, 84),
                        minHeight: math.min(h, 64),
                      ),
                      child: picture,
                    ),
                  ),
          ),
        ),
      );
    },
  );
}

/// Small image for a rich-text span. A failed image falls back to its text code.
class NouveauInlineEmote extends StatelessWidget {
  const NouveauInlineEmote({
    super.key,
    required this.image,
    required this.fallback,
    this.size = 21,
  }) : assert(size > 0);

  final ImageProvider image;
  final String fallback;
  final double size;

  @override
  Widget build(BuildContext context) {
    final pixels = (size * 3).ceil().clamp(64, 256);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 1.5),
      child: Image(
        image: ResizeImage(
          resolvePreviewImage(context, image),
          width: pixels,
          height: pixels,
          policy: ResizeImagePolicy.fit,
        ),
        semanticLabel: fallback,
        width: size,
        height: size,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
        errorBuilder: (context, _, _) => Text(
          fallback,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
