import 'package:flutter/material.dart';

import '../primitives/nouveau_network_image.dart';
import '../theme/nouveau_theme.dart';

/// A rounded poster thumbnail for compact result rows and library entries.
///
/// Decodes at the displayed size to keep lists of posters inexpensive.
/// The [fallbackUrl] is tried before the optional [placeholder] appears.
class NouveauPosterThumbnail extends StatelessWidget {
  const NouveauPosterThumbnail({
    super.key,
    required this.url,
    this.fallbackUrl = '',
    this.placeholder,
    this.size = const Size(44, 60),
    this.headers,
  });

  final String url;
  final String fallbackUrl;
  final Widget? placeholder;
  final Size size;
  final Map<String, String>? headers;

  @override
  Widget build(BuildContext context) => SizedBox.fromSize(
    size: size,
    child: NouveauNetworkImage(
      url: url,
      fallbackUrl: fallbackUrl,
      decodeToDisplaySize: true,
      placeholder: placeholder,
      headers: headers,
      borderRadius: BorderRadius.circular(10),
    ),
  );
}

/// A non-interactive poster and title for a compact list of search results.
class NouveauPosterResult extends StatelessWidget {
  const NouveauPosterResult({
    super.key,
    required this.title,
    required this.posterUrl,
  });

  final String title;
  final String posterUrl;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: palette.scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: palette.goldStroke, width: .8),
      ),
      child: Row(
        children: [
          NouveauPosterThumbnail(url: posterUrl, size: const Size(34, 46)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium,
            ),
          ),
        ],
      ),
    );
  }
}
