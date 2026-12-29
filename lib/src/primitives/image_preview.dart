import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/nouveau_labels.dart';
import 'nouveau_network_image.dart';

/// Resolve at display time, inside the host's content and transport scopes.
ImageProvider resolvePreviewImage(
  BuildContext context,
  ImageProvider provider,
) {
  if (provider is! NetworkImage) return provider;
  final scope = context
      .dependOnInheritedWidgetOfExactType<NouveauNetworkImageScope>();
  return scope?.resolve(provider) ?? provider;
}

/// Shared frame, placeholder and recovery path for inline and gallery images.
/// A null size means the image fills an interactive viewer.
class PreviewImage extends StatefulWidget {
  const PreviewImage({
    super.key,
    required this.image,
    this.size,
    this.radius = 14,
    this.reserveSpace = true,
    this.onOpenOriginal,
    this.semanticLabel,
    this.imageBuilder,
  });

  final ImageProvider image;
  final Size? size;
  final double radius;
  final bool reserveSpace;
  final VoidCallback? onOpenOriginal;
  final String? semanticLabel;
  final Widget Function(Widget image)? imageBuilder;

  @override
  State<PreviewImage> createState() => _PreviewImageState();
}

class _PreviewImageState extends State<PreviewImage> {
  int _attempt = 0;

  Future<void> _retry() async {
    final provider = widget.image;
    await provider.evict();
    if (mounted && widget.image == provider) setState(() => _attempt++);
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.size;
    final loading = size == null
        ? const Center(
            child: FractionallySizedBox(
              widthFactor: .86,
              heightFactor: .67,
              child: NouveauStreamingShimmer(onDark: true, radius: 16),
            ),
          )
        : NouveauStreamingShimmer(
            width: size.width,
            height: widget.reserveSpace
                ? size.height
                : math.min(size.height, 160),
            radius: widget.radius,
          );
    return Image(
      key: ValueKey((widget.image, _attempt)),
      image: widget.image,
      semanticLabel: widget.semanticLabel,
      excludeFromSemantics: widget.semanticLabel == null,
      width: widget.reserveSpace ? size?.width : null,
      height: widget.reserveSpace ? size?.height : null,
      fit: BoxFit.contain,
      frameBuilder: (context, child, frame, sync) => NouveauImageReveal.frame(
        context,
        frame == null ? child : widget.imageBuilder?.call(child) ?? child,
        frame,
        sync,
        loading,
      ),
      errorBuilder: (context, _, _) => _failure(context),
    );
  }

  Widget _failure(BuildContext context) {
    final size = widget.size;
    final gallery = size == null;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final foreground = gallery ? Colors.white : scheme.onSurface;
    final retry = context.nouveauText('重试', 'Retry');
    final failed = context.nouveauText('图片加载失败', 'Couldn’t load image');
    final open = widget.onOpenOriginal;
    final small = size != null && (size.width < 146 || size.height < 78);
    final buttonStyle = gallery
        ? TextButton.styleFrom(foregroundColor: foreground)
        : null;

    Widget body;
    if (small) {
      body = IconButton(
        tooltip: context.nouveauText('重新加载图片', 'Reload image'),
        padding: EdgeInsets.zero,
        onPressed: _retry,
        icon: Icon(
          Icons.refresh_rounded,
          size: math.min(size.shortestSide * .6, 22),
        ),
      );
    } else if (!widget.reserveSpace && open == null) {
      body = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(width: 12),
          Icon(
            Icons.broken_image_outlined,
            size: 18,
            color: scheme.onSurfaceVariant,
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              failed,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          IconButton(
            tooltip: retry,
            onPressed: _retry,
            icon: const Icon(Icons.refresh_rounded, size: 17),
          ),
        ],
      );
    } else {
      body = FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.broken_image_outlined,
              color: gallery ? Colors.white70 : scheme.onSurfaceVariant,
            ),
            const SizedBox(height: 4),
            Text(
              failed,
              style: theme.textTheme.labelMedium?.copyWith(color: foreground),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextButton(
                  style: buttonStyle,
                  onPressed: _retry,
                  child: Text(retry),
                ),
                if (open != null)
                  TextButton(
                    style: buttonStyle,
                    onPressed: open,
                    child: Text(context.nouveauText('打开原图', 'Open original')),
                  ),
              ],
            ),
          ],
        ),
      );
    }
    final panel = Container(
      alignment: Alignment.center,
      width: size == null
          ? 300
          : widget.reserveSpace
          ? size.width
          : math.min(size.width, 260),
      height: size == null
          ? 150
          : widget.reserveSpace
          ? size.height
          : math.min(size.height, 64),
      decoration: BoxDecoration(
        color: gallery ? const Color(0xFF101617) : scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(widget.radius),
      ),
      child: body,
    );
    return gallery ? Center(child: panel) : panel;
  }
}
