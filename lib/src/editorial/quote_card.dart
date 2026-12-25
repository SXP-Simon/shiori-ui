import 'package:flutter/widgets.dart';

import '../art/editorial_art.dart';
import '../art/icons.dart';
import '../surfaces/surface.dart';
import '../theme/theme.dart';

/// Signature literary pull-quote and `每日金句` card framed by oversized
/// Mincho corner brackets (`「` `」`), an optional tilted vermilion seal badge,
/// attribution metadata, and an indented critic commentary note.
class ShioriQuoteCard extends StatelessWidget {
  const ShioriQuoteCard({
    super.key,
    required this.quote,
    this.author,
    this.role,
    this.timestamp,
    this.commentary,
    this.commentaryLabel = '群聊锐评',
    this.stampLabel = '金句',
    this.showBookmark = false,
    this.bookmarked = false,
    this.onBookmarkToggle,
    this.accentColor,
  });

  /// Featured quote text displayed in expressive serif typography.
  final String quote;

  /// Optional speaker or writer attribution.
  final String? author;

  /// Optional subtitle or title displayed beside [author].
  final String? role;

  /// Optional timestamp or issue reference.
  final String? timestamp;

  /// Optional critic commentary appended beneath a dotted hairline rule.
  final String? commentary;

  /// Label heading the commentary section.
  final String commentaryLabel;

  /// Label printed inside the tilted [ShioriStampBadge]. Set to `null` or empty
  /// to omit the seal.
  final String? stampLabel;

  /// Displays a decorative/interactive bookmark ribbon in the card corner.
  final bool showBookmark;

  /// Whether the bookmark ribbon is currently marked.
  final bool bookmarked;

  /// Callback invoked when the bookmark ribbon is toggled.
  final VoidCallback? onBookmarkToggle;

  /// Accent color used for corner brackets, seal stamp, monogram dot, and
  /// commentary rail. Defaults to `colors.secondary`.
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.shioriText;
    final accent = accentColor ?? colors.secondary;
    final hasAuthor = author != null && author!.trim().isNotEmpty;
    final hasRole = role != null && role!.trim().isNotEmpty;
    final hasTimestamp = timestamp != null && timestamp!.trim().isNotEmpty;
    final hasStamp = stampLabel != null && stampLabel!.trim().isNotEmpty;
    final hasCommentary = commentary != null && commentary!.trim().isNotEmpty;
    final hasAttribution = hasAuthor || hasRole || hasTimestamp || hasStamp;

    final bracketStyle = TextStyle(
      fontFamily: text.serifFontFamily ?? 'Noto Serif SC',
      fontFamilyFallback: text.quote.fontFamilyFallback,
      fontSize: 64,
      height: 1.0,
      fontWeight: FontWeight.w400,
      color: accent.withValues(alpha: colors.isDark ? 0.22 : 0.14),
    );

    final monogram = hasAuthor ? _firstGlyph(author!.trim()) : '';

    return ShioriCard(
      showBookmark: showBookmark,
      bookmarked: bookmarked,
      onBookmarkToggle: onBookmarkToggle,
      bookmarkColor: accent,
      padding: EdgeInsets.fromLTRB(22, showBookmark ? 26 : 22, 22, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              Positioned(
                top: -8,
                left: -8,
                child: IgnorePointer(
                  child: ExcludeSemantics(
                    child: Text('「', style: bracketStyle),
                  ),
                ),
              ),
              Positioned(
                bottom: -10,
                right: -8,
                child: IgnorePointer(
                  child: ExcludeSemantics(
                    child: Text('」', style: bracketStyle),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  22,
                  12,
                  showBookmark ? 28 : 22,
                  16,
                ),
                child: Text(
                  quote,
                  style: text.quote.copyWith(
                    color: colors.foreground,
                    height: 1.82,
                  ),
                ),
              ),
            ],
          ),
          if (hasAttribution) ...<Widget>[
            const SizedBox(height: 10),
            LayoutBuilder(
              builder: (context, constraints) {
                final metaGroup = Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    if (hasAuthor)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Container(
                            width: 24,
                            height: 24,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: accent.withValues(
                                alpha: colors.isDark ? 0.22 : 0.12,
                              ),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: accent.withValues(alpha: 0.35),
                                width: 0.8,
                              ),
                            ),
                            child: Text(
                              monogram,
                              style: text.labelSmall.copyWith(
                                fontFamily:
                                    text.serifFontFamily ?? 'Noto Serif SC',
                                fontFamilyFallback:
                                    text.quote.fontFamilyFallback,
                                color: accent,
                                fontWeight: FontWeight.w700,
                                height: 1.0,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              author!.trim(),
                              style: text.titleSmall.copyWith(
                                fontFamily:
                                    text.serifFontFamily ?? 'Noto Serif SC',
                                fontFamilyFallback:
                                    text.quote.fontFamilyFallback,
                                color: colors.foreground,
                              ),
                            ),
                          ),
                        ],
                      ),
                    if (!hasAuthor)
                      ShioriIcon(
                        ShioriIcons.quote,
                        size: 14,
                        color: accent.withValues(alpha: 0.7),
                      ),
                    if (hasRole)
                      Text(
                        hasAuthor ? '· ${role!.trim()}' : role!.trim(),
                        style: text.labelSmall.copyWith(
                          color: colors.mutedForeground,
                        ),
                      ),
                    if (hasTimestamp)
                      Text(
                        timestamp!.trim(),
                        style: text.monoSmall.copyWith(
                          color: colors.faintForeground,
                          fontSize: 11,
                        ),
                      ),
                  ],
                );

                final stamp = hasStamp
                    ? Padding(
                        padding: const EdgeInsets.only(right: 4),
                        child: ShioriStampBadge(
                          label: stampLabel!.trim(),
                          color: accent,
                          compact: true,
                          angle: -0.09,
                        ),
                      )
                    : null;

                if (stamp == null) {
                  return metaGroup;
                }

                if (constraints.maxWidth < 290) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      metaGroup,
                      const SizedBox(height: 10),
                      stamp,
                    ],
                  );
                }

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    Expanded(child: metaGroup),
                    const SizedBox(width: 12),
                    stamp,
                  ],
                );
              },
            ),
          ],
          if (hasCommentary) ...<Widget>[
            const SizedBox(height: 16),
            _DottedDivider(color: colors.border),
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.only(left: 4),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Container(
                      width: 2,
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.36),
                        borderRadius: BorderRadius.circular(1),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          if (commentaryLabel.trim().isNotEmpty) ...<Widget>[
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                ShioriIcon(
                                  ShioriIcons.sparkle,
                                  size: 12,
                                  color: accent.withValues(alpha: 0.85),
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  commentaryLabel.trim(),
                                  style: text.labelSmall.copyWith(
                                    color: accent.withValues(alpha: 0.9),
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 5),
                          ],
                          Text(
                            commentary!.trim(),
                            style: text.bodySmall.copyWith(
                              color: colors.mutedForeground,
                              height: 1.65,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DottedDivider extends StatelessWidget {
  const _DottedDivider({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 1,
      width: double.infinity,
      child: CustomPaint(painter: _DottedLinePainter(color)),
    );
  }
}

class _DottedLinePainter extends CustomPainter {
  const _DottedLinePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.0
      ..strokeCap = StrokeCap.round;

    const dash = 3.0;
    const gap = 4.0;
    var x = 0.0;
    final y = size.height / 2;
    while (x < size.width) {
      final endX = (x + dash).clamp(0.0, size.width);
      canvas.drawLine(Offset(x, y), Offset(endX, y), paint);
      x += dash + gap;
    }
  }

  @override
  bool shouldRepaint(_DottedLinePainter oldDelegate) =>
      oldDelegate.color != color;
}

String _firstGlyph(String input) {
  if (input.isEmpty) return '?';
  return String.fromCharCode(input.runes.first).toUpperCase();
}
