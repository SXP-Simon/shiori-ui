import 'package:flutter/material.dart';

import '../primitives/nouveau_network_image.dart';
import '../primitives/prism_press.dart';
import '../theme/nouveau_theme.dart';

/// A screenshot chooser with an optional local preview and a disabled loading
/// state. The caller owns the image and decides when to send it for a search.
class NouveauSceneChooser extends StatelessWidget {
  const NouveauSceneChooser({
    super.key,
    required this.onChoose,
    required this.chooseLabel,
    required this.previewLabel,
    required this.formats,
    this.image,
    this.busy = false,
  });

  final VoidCallback? onChoose;
  final String chooseLabel;
  final String previewLabel;
  final String formats;
  final ImageProvider? image;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final text = Theme.of(context).textTheme;
    final helper = text.bodySmall?.copyWith(
      color: palette.scheme.onSurfaceVariant,
      height: 1.55,
    );
    return PrismPress(
      borderRadius: BorderRadius.circular(24),
      onTap: busy ? null : onChoose,
      child: Container(
        clipBehavior: Clip.antiAlias,
        constraints: const BoxConstraints(minHeight: 156),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: palette.accentStroke),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [palette.accentFill, palette.scheme.surfaceContainerLow],
          ),
        ),
        child: busy
            ? const NouveauStreamingShimmer(height: 168, radius: 24)
            : image != null
            ? Image(
                image: image!,
                fit: BoxFit.contain,
                height: 208,
                semanticLabel: previewLabel,
              )
            : Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  children: [
                    Icon(
                      Icons.add_photo_alternate_outlined,
                      size: 44,
                      color: palette.accentInk,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      chooseLabel,
                      style: text.titleMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    Text(formats, style: helper, textAlign: TextAlign.center),
                  ],
                ),
              ),
      ),
    );
  }
}

/// A thumbnail of the selected image and a heading for the result list.
/// Omit [changeTooltip] to hide the change button while searching.
class NouveauSceneHeader extends StatelessWidget {
  const NouveauSceneHeader({
    super.key,
    required this.image,
    required this.title,
    this.changeTooltip,
    this.onChange,
  }) : assert(onChange == null || changeTooltip != null);

  final ImageProvider image;
  final String title;
  final String? changeTooltip;
  final VoidCallback? onChange;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image(
            image: image,
            width: 94,
            height: 56,
            fit: BoxFit.contain,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(child: Text(title, style: text.titleMedium)),
        if (changeTooltip != null)
          IconButton(
            tooltip: changeTooltip,
            onPressed: onChange,
            icon: const Icon(Icons.add_photo_alternate_outlined),
          ),
      ],
    );
  }
}

Widget _frame(String imageUrl) => AspectRatio(
  aspectRatio: 16 / 9,
  child: NouveauNetworkImage(
    url: imageUrl,
    fit: BoxFit.contain,
    borderRadius: BorderRadius.circular(12),
    placeholder: const Center(child: Icon(Icons.movie_filter_outlined)),
  ),
);

/// Show two undistorted frames side by side or stacked on narrow screens.
Future<void> showNouveauSceneComparison({
  required BuildContext context,
  required String title,
  required ImageProvider preview,
  required String imageUrl,
  required String closeTooltip,
  required String previewCaption,
  required String resultCaption,
}) => showDialog<void>(
  context: context,
  builder: (dialog) => Dialog(
    insetPadding: const EdgeInsets.all(14),
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 920),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(dialog).textTheme.titleMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(dialog),
                  tooltip: closeTooltip,
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 8),
            LayoutBuilder(
              builder: (_, box) {
                final source = Column(
                  children: [
                    AspectRatio(
                      aspectRatio: 16 / 9,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image(image: preview, fit: BoxFit.contain),
                      ),
                    ),
                    Text(previewCaption),
                  ],
                );
                final result = Column(
                  children: [_frame(imageUrl), Text(resultCaption)],
                );
                return box.maxWidth > 560
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: source),
                          const SizedBox(width: 14),
                          Expanded(child: result),
                        ],
                      )
                    : Column(
                        children: [source, const SizedBox(height: 14), result],
                      );
              },
            ),
          ],
        ),
      ),
    ),
  ),
);

/// A responsive scene match. [actions] wraps under the frame, and [onCompare]
/// is disabled when no remote frame is available.
class NouveauSceneMatchCard extends StatelessWidget {
  const NouveauSceneMatchCard({
    super.key,
    required this.title,
    required this.scene,
    required this.similarityLabel,
    this.imageUrl = '',
    this.lowConfidence = false,
    this.compareTooltip,
    this.onCompare,
    this.actions = const [],
  }) : assert(onCompare == null || compareTooltip != null);

  final String title;
  final String scene;
  final String similarityLabel;
  final String imageUrl;
  final bool lowConfidence;
  final String? compareTooltip;
  final VoidCallback? onCompare;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final type = Theme.of(context).textTheme;
    final caption = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: type.titleSmall,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        Text(
          scene,
          style: type.bodySmall?.copyWith(
            color: palette.scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          similarityLabel,
          style: type.labelMedium?.copyWith(
            color: lowConfidence ? palette.brassInk : palette.accentInk,
          ),
        ),
      ],
    );
    final frame = _frame(imageUrl);
    final picture = imageUrl.isEmpty || onCompare == null
        ? frame
        : Tooltip(
            message: compareTooltip!,
            child: PrismPress(
              onTap: onCompare,
              borderRadius: BorderRadius.circular(12),
              child: frame,
            ),
          );
    return Container(
      padding: const EdgeInsets.all(14),
      margin: const EdgeInsets.only(top: 12),
      decoration: BoxDecoration(
        color: palette.scheme.surfaceContainerLow,
        border: Border.all(color: palette.hairline),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _MatchRow(picture: picture, caption: caption),
          if (actions.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(spacing: 7, runSpacing: 6, children: actions),
          ],
        ],
      ),
    );
  }
}

class _MatchRow extends StatelessWidget {
  const _MatchRow({required this.picture, required this.caption});
  final Widget picture;
  final Widget caption;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      if (box.maxWidth < 264 ||
          box.maxWidth < 420 &&
              MediaQuery.textScalerOf(context).scale(14) > 20) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [picture, const SizedBox(height: 12), caption],
        );
      }
      return Row(
        children: [
          SizedBox(width: (box.maxWidth * .42).clamp(96, 218), child: picture),
          const SizedBox(width: 12),
          Expanded(child: caption),
        ],
      );
    },
  );
}

/// Loading placeholder that follows the match card layout.
class NouveauSceneMatchSkeleton extends StatelessWidget {
  const NouveauSceneMatchSkeleton({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.fromLTRB(14, 26, 14, 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _MatchRow(
          picture: AspectRatio(
            aspectRatio: 16 / 9,
            child: NouveauStreamingShimmer(radius: 12),
          ),
          caption: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              NouveauSkeletonLine(fraction: .84, height: 16),
              SizedBox(height: 10),
              NouveauSkeletonLine(fraction: .6, height: 13),
              SizedBox(height: 8),
              NouveauSkeletonLine(fraction: .45, height: 12),
            ],
          ),
        ),
        SizedBox(height: 12),
        NouveauStreamingShimmer(width: 204, height: 32, radius: 16),
      ],
    ),
  );
}
