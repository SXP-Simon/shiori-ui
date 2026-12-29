import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../primitives/image_preview.dart';
import '../theme/nouveau_labels.dart';
import '../theme/nouveau_theme.dart';
import 'nouveau_toast.dart';

/// Opens a dark, edge-to-edge [NouveauImageGallery] with safe-area controls.
///
/// [images] is snapshotted when opening. Include only approved providers, since
/// the pager may also build neighbouring pages. The gallery never opens links
/// or accesses the clipboard on its own. The corresponding controls appear only
/// when the host supplies [onOpenOriginal] or [onCopyLink].
///
/// Use [wrap] to guard the entire gallery, including its controls, while the
/// dialog is open. This is useful when a session can change on another screen.
///
/// ```dart
/// showNouveauImageGallery(
///   context,
///   images: const [AssetImage('assets/cover.png')],
///   caption: 'Cover',
/// );
/// ```
Future<void> showNouveauImageGallery(
  BuildContext context, {
  required List<ImageProvider> images,
  int initialIndex = 0,
  String? caption,
  Future<bool> Function(int index)? onCopyLink,
  void Function(BuildContext context, int index)? onOpenOriginal,
  Widget Function(Widget gallery)? wrap,
}) async {
  if (!context.mounted || images.isEmpty) return;
  final gallery = NouveauImageGallery(
    images: List.unmodifiable(images),
    initialIndex: initialIndex,
    caption: caption,
    onCopyLink: onCopyLink,
    onOpenOriginal: onOpenOriginal,
  );
  await showDialog<void>(
    context: context,
    barrierColor: Colors.black87,
    useSafeArea: false,
    animationStyle: MediaQuery.disableAnimationsOf(context)
        ? AnimationStyle.noAnimation
        : null,
    builder: (context) => AnnotatedRegion<SystemUiOverlayStyle>(
      value: nouveauSystemBars(Brightness.dark),
      child: Theme(
        data: buildNouveauTheme(context.nouveauKind, Brightness.dark),
        child: wrap?.call(gallery) ?? gallery,
      ),
    ),
  );
}

/// A pageable, keyboard-accessible image viewer. Provide bounded constraints
/// when embedding directly, or use [showNouveauImageGallery] for a dialog.
///
/// Double-tap to zoom around a point or reset. Pinch or scroll to zoom further.
/// A zoomed page handles horizontal panning without switching images.
class NouveauImageGallery extends StatefulWidget {
  const NouveauImageGallery({
    super.key,
    required this.images,
    this.initialIndex = 0,
    this.caption,
    this.onCopyLink,
    this.onOpenOriginal,
    this.onPageChanged,
    this.onClose,
  });

  /// Network providers follow the same image scope as inline previews.
  final List<ImageProvider> images;

  /// The starting page, clamped to the available images.
  final int initialIndex;

  /// Used in place of a page counter for a single image.
  final String? caption;

  /// Copies the selected link in the host and returns whether it succeeded.
  /// No clipboard control is exposed when omitted.
  final Future<bool> Function(int index)? onCopyLink;

  /// Optional recovery action shown when the selected image fails to load.
  final void Function(BuildContext context, int index)? onOpenOriginal;

  /// Called after a swipe, arrow key or navigation button changes the page.
  final ValueChanged<int>? onPageChanged;

  /// Defaults to popping the current route.
  final VoidCallback? onClose;

  @override
  State<NouveauImageGallery> createState() => _NouveauImageGalleryState();
}

class _NouveauImageGalleryState extends State<NouveauImageGallery> {
  late int _index = _clamp(widget.initialIndex);
  late final _pages = PageController(initialPage: _index, keepPage: false);
  bool _zoomed = false;
  bool _copied = false;
  Object? _copyRequest;

  int _clamp(int index) =>
      widget.images.isEmpty ? 0 : index.clamp(0, widget.images.length - 1);

  @override
  void didUpdateWidget(NouveauImageGallery oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.onCopyLink == null) {
      _copyRequest = null;
      _copied = false;
    }
    if (listEquals(oldWidget.images, widget.images)) return;
    _index = _clamp(_index);
    _copied = false;
    _copyRequest = null;
    _zoomed = false;
  }

  Future<void> _copy() async {
    final copy = widget.onCopyLink;
    if (copy == null || _copyRequest != null) return;
    final request = _copyRequest = Object();
    bool success;
    try {
      success = await copy(_index);
    } on Exception {
      success = false;
    }
    // Navigating away and back does not make an old result current again.
    if (!mounted || _copyRequest != request) return;
    _copyRequest = null;
    if (ModalRoute.isCurrentOf(context) == false) return;
    setState(() => _copied = success);
    showNouveauToast(
      context,
      success
          ? context.nouveauText('已复制图片链接', 'Image link copied')
          : context.nouveauText('无法复制图片链接', 'Couldn’t copy image link'),
      tone: success ? NouveauToastTone.success : NouveauToastTone.error,
    );
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _move(int delta) {
    final page = _clamp(_index + delta);
    if (page == _index || !_pages.hasClients) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _pages.jumpToPage(page);
    } else {
      _pages.animateToPage(
        page,
        duration: NouveauMotion.quick,
        curve: NouveauMotion.curve,
      );
    }
  }

  void _changePage(int page) {
    setState(() {
      _index = page;
      _copied = false;
      _copyRequest = null;
      _zoomed = false;
    });
    widget.onPageChanged?.call(page);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.images.isEmpty) return const SizedBox.shrink();
    final multiple = widget.images.length > 1;
    final label = multiple
        ? '${_index + 1} / ${widget.images.length}'
        : widget.caption ?? '';
    final direction = Directionality.of(context) == TextDirection.ltr ? 1 : -1;
    final open = widget.onOpenOriginal;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
            _move(-direction),
        const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
            _move(direction),
      },
      child: Focus(
        autofocus: true,
        child: Material(
          type: MaterialType.transparency,
          child: SafeArea(
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned.fill(
                  child: PageView.builder(
                    controller: _pages,
                    physics: _zoomed
                        ? const NeverScrollableScrollPhysics()
                        : null,
                    onPageChanged: _changePage,
                    itemCount: widget.images.length,
                    itemBuilder: (context, index) => _ZoomPage(
                      key: ValueKey((index, widget.images[index])),
                      image: widget.images[index],
                      label: multiple
                          ? '${index + 1} / ${widget.images.length}'
                          : widget.caption,
                      onOpenOriginal: open == null
                          ? null
                          : () => open(context, index),
                      onZoomChanged: (zoomed) {
                        if (index == _index && _zoomed != zoomed) {
                          setState(() => _zoomed = zoomed);
                        }
                      },
                    ),
                  ),
                ),
                if (_index > 0)
                  PositionedDirectional(
                    start: 8,
                    child: IconButton.filledTonal(
                      tooltip: context.nouveauText('上一张', 'Previous image'),
                      onPressed: () => _move(-1),
                      icon: const Icon(Icons.chevron_left_rounded),
                    ),
                  ),
                if (_index < widget.images.length - 1)
                  PositionedDirectional(
                    end: 8,
                    child: IconButton.filledTonal(
                      tooltip: context.nouveauText('下一张', 'Next image'),
                      onPressed: () => _move(1),
                      icon: const Icon(Icons.chevron_right_rounded),
                    ),
                  ),
                if (widget.onCopyLink != null)
                  PositionedDirectional(
                    top: 8,
                    start: 8,
                    child: IconButton.filledTonal(
                      tooltip: _copied
                          ? context.nouveauText('已复制图片链接', 'Image link copied')
                          : context.nouveauText('复制图片链接', 'Copy image link'),
                      onPressed: _copy,
                      icon: Icon(
                        _copied ? Icons.done_rounded : Icons.link_rounded,
                      ),
                    ),
                  ),
                PositionedDirectional(
                  top: 8,
                  end: 8,
                  child: IconButton.filledTonal(
                    tooltip: context.nouveauText('关闭', 'Close'),
                    onPressed:
                        widget.onClose ??
                        () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ),
                if (label.isNotEmpty)
                  Positioned(
                    bottom: 12,
                    left: 20,
                    right: 20,
                    child: IgnorePointer(
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: .64),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            label,
                            maxLines: 2,
                            textAlign: TextAlign.center,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ZoomPage extends StatefulWidget {
  const _ZoomPage({
    super.key,
    required this.image,
    required this.onZoomChanged,
    this.onOpenOriginal,
    this.label,
  });

  final ImageProvider image;
  final ValueChanged<bool> onZoomChanged;
  final VoidCallback? onOpenOriginal;
  final String? label;

  @override
  State<_ZoomPage> createState() => _ZoomPageState();
}

class _ZoomPageState extends State<_ZoomPage> {
  final _transform = TransformationController();
  Offset _anchor = Offset.zero;

  bool get _zoomed => _transform.value.getMaxScaleOnAxis() > 1.01;

  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  void _zoom() {
    if (_zoomed) {
      _transform.value = Matrix4.identity();
    } else {
      _transform.value = Matrix4.identity()
        ..translateByDouble(-_anchor.dx, -_anchor.dy, 0, 1)
        ..scaleByDouble(2, 2, 1, 1);
    }
    widget.onZoomChanged(_zoomed);
  }

  @override
  Widget build(BuildContext context) => InteractiveViewer(
    transformationController: _transform,
    onInteractionUpdate: (_) => widget.onZoomChanged(_zoomed),
    maxScale: 6,
    child: PreviewImage(
      image: ResizeImage(
        resolvePreviewImage(context, widget.image),
        width: 3072,
        height: 3072,
        policy: ResizeImagePolicy.fit,
      ),
      semanticLabel: widget.label,
      onOpenOriginal: widget.onOpenOriginal,
      // Only decoded artwork owns the double tap. Retry and open buttons
      // should respond immediately, without waiting for a second tap.
      imageBuilder: (image) => GestureDetector(
        onDoubleTapDown: (details) => _anchor = details.localPosition,
        onDoubleTap: _zoom,
        child: image,
      ),
    ),
  );
}
