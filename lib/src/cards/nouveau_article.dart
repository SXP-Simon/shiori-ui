import 'package:flutter/material.dart';

import '../primitives/nouveau_content_blocks.dart';
import '../primitives/nouveau_text.dart';
import '../primitives/prism_press.dart';
import '../theme/nouveau_labels.dart';
import '../theme/nouveau_theme.dart';

/// One piece of a [NouveauArticle]. Supply resolved inline styles and keep
/// ownership of inline gesture recognizers in the calling widget.
@immutable
class NouveauArticleBlock {
  const NouveauArticleBlock.text(
    TextSpan this.text, {
    this.centered = false,
    this.code = false,
    this.quoteDepth = 0,
  }) : child = null;

  /// A media widget, an image-consent prompt or another atomic element.
  /// Embedded elements never count against a text line budget.
  const NouveauArticleBlock.embed(Widget this.child, {this.quoteDepth = 0})
    : text = null,
      centered = false,
      code = false;

  const NouveauArticleBlock.divider({this.quoteDepth = 0})
    : text = null,
      child = null,
      centered = false,
      code = false;

  final TextSpan? text;
  final Widget? child;
  final bool centered;
  final bool code;
  final int quoteDepth;
  bool get isDivider => text == null && child == null;
}

/// Selectable rich content with a single line budget across paragraphs,
/// quotes and code blocks. Wraps at the current text scale and direction.
///
/// The caller controls [expanded] and decides which media, links and spoilers
/// may be built. To withhold extra media until expanded, omit those blocks
/// and set [hasMoreContent] while additional content exists. Never include
/// restricted text or media in the supplied blocks.
class NouveauArticle extends StatelessWidget {
  const NouveauArticle({
    super.key,
    required this.blocks,
    this.preview = false,
    this.collapsedMaxLines,
    this.expanded = false,
    this.hasMoreContent = false,
    this.onExpansionChanged,
    this.expandLabel,
    this.collapseLabel,
  }) : assert(collapsedMaxLines == null || collapsedMaxLines > 0);

  final List<NouveauArticleBlock> blocks;

  /// Tighter spacing and no selection region for a tappable preview.
  final bool preview;

  /// Omit to show all text, even when the article contains additional media.
  final int? collapsedMaxLines;
  final bool expanded;
  final bool hasMoreContent;
  final ValueChanged<bool>? onExpansionChanged;
  final String? expandLabel;
  final String? collapseLabel;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final children = <Widget>[];
      var remaining = collapsedMaxLines;
      var exceeds = hasMoreContent;
      for (final block in blocks) {
        final text = block.text;
        final embedded = block.child;
        Widget child;
        if (embedded != null) {
          child = embedded;
        } else if (text == null) {
          if (!expanded && remaining == 0) continue;
          child = Divider(height: 10, color: context.nouveau.hairline);
        } else {
          int? limit;
          if (remaining != null) {
            if (remaining <= 0) {
              exceeds = true;
              if (!expanded) continue;
            } else {
              final indent = NouveauQuoteBlock.horizontalInset(
                block.quoteDepth,
              );
              final padding = block.code
                  ? NouveauCodeBlock.horizontalPadding
                  : 0;
              final painter =
                  TextPainter(
                    text: TextSpan(
                      style: DefaultTextStyle.of(context).style,
                      children: [text],
                    ),
                    textDirection: Directionality.of(context),
                    textScaler: MediaQuery.textScalerOf(context),
                    locale: Localizations.maybeLocaleOf(context),
                    maxLines: remaining,
                  )..layout(
                    maxWidth: (box.maxWidth - indent - padding).clamp(
                      1.0,
                      double.infinity,
                    ),
                  );
              if (painter.didExceedMaxLines) {
                exceeds = true;
                if (!expanded) limit = remaining;
                remaining = 0;
              } else {
                remaining -= painter.computeLineMetrics().length;
              }
              painter.dispose();
            }
          }
          child = Text.rich(
            text,
            textAlign: block.centered ? TextAlign.center : TextAlign.start,
            maxLines: limit,
            overflow: limit == null ? TextOverflow.clip : TextOverflow.ellipsis,
          );
          if (block.code) child = NouveauCodeBlock(child: child);
        }
        if (block.quoteDepth > 0) {
          child = NouveauQuoteBlock(depth: block.quoteDepth, child: child);
        }
        children.add(
          Padding(
            padding: EdgeInsets.only(
              top: children.isEmpty
                  ? 0
                  : block.quoteDepth > 0
                  ? 4
                  : preview
                  ? 7
                  : 10,
            ),
            child: child,
          ),
        );
      }
      if (exceeds && onExpansionChanged != null) children.add(_toggle(context));
      final body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: children,
      );
      return NouveauSelectionArea(enabled: !preview, child: body);
    },
  );

  Widget _toggle(BuildContext context) {
    final color = context.nouveau.scheme.primary;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Semantics(
        expanded: expanded,
        child: PrismPress(
          onTap: () => onExpansionChanged!(!expanded),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    expanded
                        ? collapseLabel ??
                              context.nouveauText('收起', 'Show less')
                        : expandLabel ??
                              context.nouveauText('展开全文', 'Read more'),
                    style: Theme.of(
                      context,
                    ).textTheme.labelMedium?.copyWith(color: color),
                  ),
                ),
                Icon(
                  expanded
                      ? Icons.expand_less_rounded
                      : Icons.expand_more_rounded,
                  color: color,
                  size: 18,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
