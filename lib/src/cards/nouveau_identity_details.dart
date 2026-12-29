import 'package:flutter/material.dart';

import '../theme/nouveau_theme.dart';

/// Optional details for an identity card. Use [about] for a longer description
/// or rich text. The content is mounted only when the reader expands it.
class NouveauIdentityDetails extends StatelessWidget {
  const NouveauIdentityDetails({
    super.key,
    this.signature = '',
    this.metadata = '',
    this.aboutLabel,
    this.about,
  }) : assert(about == null || aboutLabel != null);

  final String signature;
  final String metadata;
  final String? aboutLabel;
  final Widget? about;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (signature.isNotEmpty)
          Text(
            signature,
            style: text.bodyMedium,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
          ),
        if (metadata.isNotEmpty) ...[
          if (signature.isNotEmpty) const SizedBox(height: 10),
          Text(
            metadata,
            style: text.labelMedium?.copyWith(
              color: context.nouveau.scheme.onSurfaceVariant,
            ),
          ),
        ],
        if (about != null)
          Material(
            type: MaterialType.transparency,
            child: ExpansionTile(
              tilePadding: EdgeInsets.zero,
              childrenPadding: EdgeInsets.zero,
              shape: const Border(),
              collapsedShape: const Border(),
              title: Text(aboutLabel!, style: text.titleSmall),
              expandedAlignment: AlignmentDirectional.centerStart,
              children: [about!],
            ),
          ),
      ],
    );
  }
}
