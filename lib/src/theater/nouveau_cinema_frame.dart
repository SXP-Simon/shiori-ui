import 'dart:ui' as ui show Image;

import 'package:flutter/material.dart';

import '../primitives/nouveau_streaming_shimmer.dart';
import '../primitives/prism_kits.dart';
import '../theme/nouveau_palette.dart';
import '../theme/nouveau_theme.dart';
import 'nouveau_captions.dart';

/// Draws the same image and optional subtitles for preview and export, at
/// the frame's native resolution. The caller owns [image] and its lifetime.
class NouveauCinemaFramePainter extends CustomPainter {
  const NouveauCinemaFramePainter({
    required this.image,
    required this.style,
    required this.direction,
    required this.locale,
    this.cue = '',
  });

  final ui.Image image;
  final NouveauCaptionStyle style;
  final String cue;
  final TextDirection direction;
  final Locale locale;

  Size get frameSize => Size(image.width.toDouble(), image.height.toDouble());

  /// Wrap the preview in a FittedBox or a [NouveauCinemaFrameDialog].
  Widget preview() => CustomPaint(size: frameSize, painter: this);

  /// Draw on a recorder at the native pixel size.
  void render(Canvas canvas) {
    canvas.drawImage(image, Offset.zero, Paint());
    style.paint(canvas, frameSize, cue, direction, locale);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    canvas.save();
    canvas.scale(size.width / image.width, size.height / image.height);
    render(canvas);
    canvas.restore();
  }

  @override
  bool shouldRepaint(NouveauCinemaFramePainter oldDelegate) =>
      image != oldDelegate.image ||
      cue != oldDelegate.cue ||
      style != oldDelegate.style ||
      direction != oldDelegate.direction ||
      locale != oldDelegate.locale;
}

/// Data for the currently selected frame variant. [preview] is painted in
/// [size] coordinates and scaled to fit the zoomable viewport. The host owns
/// the image, the current caption choice, export and all file operations.
@immutable
class NouveauCinemaFrame {
  const NouveauCinemaFrame({
    required this.preview,
    required this.size,
    required this.semanticLabel,
    required this.details,
    required this.saveLabel,
    required this.onSave,
    this.saved = false,
    this.savedMessage,
    this.errorMessage,
    this.captionHint,
    this.captions,
    this.share,
  });

  final Widget preview;
  final Size size;
  final String semanticLabel;
  final String details;
  final String saveLabel;
  final VoidCallback onSave;
  final bool saved;
  final String? savedMessage;
  final String? errorMessage;

  /// Optional supporting text when there is no active subtitle.
  final String? captionHint;

  /// Omit to hide the choice between original and subtitled variants.
  final ({
    bool value,
    String originalLabel,
    String captionedLabel,
    ValueChanged<bool> onChanged,
  })?
  captions;

  /// Omit on platforms without a share action.
  final ({String label, VoidCallback onPressed})? share;
}

/// Adaptive screenshot dialog. While [frame] is absent a placeholder or
/// [loadError] is displayed. [busy] prevents dismissal and concurrent exports.
class NouveauCinemaFrameDialog extends StatelessWidget {
  const NouveauCinemaFrameDialog({
    super.key,
    required this.title,
    required this.onClose,
    this.closeTooltip,
    this.frame,
    this.loadError,
    this.busy = false,
  });

  final String title;
  final String? closeTooltip;
  final VoidCallback onClose;
  final NouveauCinemaFrame? frame;
  final String? loadError;
  final bool busy;

  Widget _preview(NouveauCinemaFrame frame) => ClipRRect(
    borderRadius: BorderRadius.circular(16),
    child: ColoredBox(
      color: NouveauColors.cinemaBackground,
      child: AspectRatio(
        aspectRatio: frame.size.aspectRatio,
        child: InteractiveViewer(
          maxScale: 6,
          child: Semantics(
            image: true,
            label: frame.semanticLabel,
            child: FittedBox(
              child: SizedBox.fromSize(size: frame.size, child: frame.preview),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _options(BuildContext context, NouveauCinemaFrame frame) {
    final status =
        frame.errorMessage ?? (frame.saved ? frame.savedMessage : null);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          frame.details,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: context.nouveau.scheme.onSurfaceVariant,
          ),
        ),
        if (frame.captions case final captions?) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            children: [
              for (final selected in [false, true])
                ChoiceChip(
                  label: Text(
                    selected ? captions.captionedLabel : captions.originalLabel,
                  ),
                  selected: captions.value == selected,
                  onSelected: busy ? null : (_) => captions.onChanged(selected),
                ),
            ],
          ),
        ] else if (frame.captionHint != null) ...[
          const SizedBox(height: 10),
          Text(frame.captionHint!),
        ],
        const SizedBox(height: 14),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          children: [
            FilledButton.icon(
              icon: Icon(
                frame.saved ? Icons.check_rounded : Icons.save_alt_rounded,
              ),
              label: Text(frame.saveLabel),
              onPressed: busy || frame.saved ? null : frame.onSave,
            ),
            if (frame.share case final share?)
              OutlinedButton.icon(
                icon: const Icon(Icons.share_outlined),
                label: Text(share.label),
                onPressed: busy ? null : share.onPressed,
              ),
          ],
        ),
        if (busy)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: NouveauStreamingShimmer(height: 4, radius: 2),
          ),
        if (status != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Semantics(
              liveRegion: true,
              child: Text(
                status,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: frame.errorMessage != null
                      ? context.nouveau.scheme.error
                      : context.nouveau.accentInk,
                ),
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final frame = this.frame;
    return PopScope(
      canPop: !busy,
      child: Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        constraints: const BoxConstraints(maxWidth: 900),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const PrismGlyphBadge(icon: Icons.photo_camera_outlined),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    tooltip:
                        closeTooltip ??
                        MaterialLocalizations.of(context).closeButtonTooltip,
                    onPressed: busy ? null : onClose,
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Flexible(
                child: LayoutBuilder(
                  builder: (context, box) {
                    if (frame == null) {
                      return loadError != null
                          ? SingleChildScrollView(
                              child: Semantics(
                                liveRegion: true,
                                child: Text(loadError!),
                              ),
                            )
                          : const AspectRatio(
                              aspectRatio: 16 / 9,
                              child: NouveauStreamingShimmer(radius: 16),
                            );
                    }
                    if (box.maxWidth >= 560 && box.maxHeight < 500) {
                      return Row(
                        children: [
                          Expanded(child: Center(child: _preview(frame))),
                          const SizedBox(width: 16),
                          SizedBox(
                            width: 235,
                            child: SingleChildScrollView(
                              child: _options(context, frame),
                            ),
                          ),
                        ],
                      );
                    }
                    return SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                maxHeight: box.maxHeight * .64,
                              ),
                              child: _preview(frame),
                            ),
                          ),
                          const SizedBox(height: 14),
                          _options(context, frame),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
