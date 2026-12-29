import 'package:flutter/material.dart';

import '../primitives/nouveau_avatar.dart';
import '../theme/nouveau_theme.dart';
import 'nouveau_post_text.dart';

/// A byline with an optional profile link, role badge and post metadata.
///
/// Use [compact] in a reply. On narrow layouts the rating and position move
/// below the author so they cannot push the avatar or timestamp off screen.
class NouveauPostAuthor extends StatelessWidget {
  const NouveauPostAuthor({
    super.key,
    required this.name,
    this.avatarUrl = '',
    this.avatar,
    this.role = '',
    this.timestamp = '',
    this.exactTime = '',
    this.rating = '',
    this.position = '',
    this.compact = false,
    this.onTap,
  });

  final String name;
  final String avatarUrl;

  /// Optional replacement for the default avatar, e.g. a restricted image.
  final Widget? avatar;
  final String role;
  final String timestamp;
  final String exactTime;
  final String rating;
  final String position;
  final bool compact;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final type = Theme.of(context).textTheme;
    final palette = context.nouveau;
    final muted = palette.scheme.onSurfaceVariant;
    final small = type.labelSmall?.copyWith(
      color: muted,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final author = InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Row(
        children: [
          avatar ??
              NouveauAvatar(
                url: avatarUrl,
                name: name,
                size: compact ? 26 : 36,
              ),
          SizedBox(width: compact ? 8 : 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 2,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      name,
                      style: (compact ? type.labelLarge : type.titleSmall)
                          ?.copyWith(fontWeight: FontWeight.w700),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (role.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: palette.accentFill,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: palette.accentStroke,
                            width: .7,
                          ),
                        ),
                        child: Text(
                          role,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: type.labelSmall?.copyWith(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: palette.accentInk,
                            height: 1.2,
                          ),
                        ),
                      ),
                  ],
                ),
                if (timestamp.isNotEmpty)
                  Tooltip(
                    message: exactTime,
                    child: Text(timestamp, style: small),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
    if (rating.isEmpty && position.isEmpty) return author;
    final metadata = Wrap(
      spacing: 6,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (rating.isNotEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: ShapeDecoration(
              color: palette.accentFill,
              shape: const StadiumBorder(),
            ),
            child: Text(
              rating,
              style: small?.copyWith(
                color: palette.accentInk,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        if (position.isNotEmpty)
          Text(position, style: small?.copyWith(fontWeight: FontWeight.w600)),
      ],
    );
    return LayoutBuilder(
      builder: (context, bounds) {
        if (bounds.maxWidth < 200 ||
            MediaQuery.textScalerOf(context).scale(14) > 20) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [author, const SizedBox(height: 5), metadata],
          );
        }
        return Row(
          children: [
            Expanded(child: author),
            const SizedBox(width: 6),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: bounds.maxWidth * .42),
              child: metadata,
            ),
          ],
        );
      },
    );
  }
}

/// A discussion item with a byline, optional preview link and inline replies.
///
/// Only pass visible widgets. The host owns spoiler visibility, the number of
/// expanded replies and all navigation. [onOpen] applies to the preview only,
/// leaving profile links and nested actions independent.
class NouveauPostCard extends StatelessWidget {
  const NouveauPostCard({
    super.key,
    required this.author,
    this.title,
    this.body,
    this.highlighted = false,
    this.onOpen,
    this.openLabel = '',
    this.replyCount = '',
    this.replies = const [],
    this.replyActions = const [],
  });

  final Widget author;
  final Widget? title;
  final Widget? body;
  final bool highlighted;
  final VoidCallback? onOpen;
  final String openLabel;
  final String replyCount;
  final List<Widget> replies;
  final List<NouveauPostAction> replyActions;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final scheme = palette.scheme;
    final type = Theme.of(context).textTheme;
    final preview = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null)
          DefaultTextStyle.merge(
            style: type.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            child: title!,
          ),
        if (body != null) ...[
          if (title != null) const SizedBox(height: 6),
          body!,
        ],
        if (onOpen != null &&
            (replyCount.isNotEmpty || openLabel.isNotEmpty)) ...[
          const SizedBox(height: 10),
          Row(
            children: [
              if (replyCount.isNotEmpty) ...[
                Icon(
                  Icons.chat_bubble_outline_rounded,
                  size: 15,
                  color: palette.accentInk,
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    replyCount,
                    style: type.labelMedium?.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
              if (openLabel.isNotEmpty) ...[
                const SizedBox(width: 6),
                Expanded(
                  flex: 2,
                  child: Text(
                    openLabel,
                    textAlign: TextAlign.end,
                    style: type.labelMedium?.copyWith(color: palette.accentInk),
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: palette.accentInk,
                ),
              ],
            ],
          ),
        ],
      ],
    );
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: highlighted
            ? palette.accentFill.withValues(alpha: .34)
            : scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: highlighted ? scheme.primary : palette.hairline,
          width: highlighted ? 1.3 : .9,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          author,
          if (title != null || body != null || onOpen != null) ...[
            const SizedBox(height: 10),
            if (onOpen == null)
              preview
            else
              InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: onOpen,
                child: preview,
              ),
          ],
          if (replies.isNotEmpty || replyActions.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(top: 10),
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 6),
              decoration: BoxDecoration(
                color: scheme.surfaceContainer.withValues(alpha: .62),
                borderRadius: BorderRadius.circular(12),
                border: BorderDirectional(
                  start: BorderSide(
                    color: scheme.primary.withValues(alpha: .34),
                    width: 2.5,
                  ),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (index, reply) in replies.indexed) ...[
                    if (index > 0) Divider(height: 15, color: palette.hairline),
                    reply,
                  ],
                  if (replyActions.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    NouveauPostActions(actions: replyActions),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// One inline reply. [highlighted] marks the exact target of a deep link.
class NouveauPostReply extends StatelessWidget {
  const NouveauPostReply({
    super.key,
    required this.author,
    this.body,
    this.highlighted = false,
  });

  final Widget author;
  final Widget? body;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        author,
        if (body != null) ...[const SizedBox(height: 5), body!],
      ],
    );
    if (!highlighted) return content;
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: palette.accentFill.withValues(alpha: .34),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: palette.scheme.primary, width: 1.1),
      ),
      child: content,
    );
  }
}
