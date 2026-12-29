import 'package:flutter/material.dart';

import '../theme/nouveau_labels.dart';
import '../theme/nouveau_theme.dart';

/// Insets a code sample. Enable [scrollable] for long, unwrapped lines.
class NouveauCodeBlock extends StatelessWidget {
  const NouveauCodeBlock({
    super.key,
    required this.child,
    this.scrollable = false,
  });

  final Widget child;
  final bool scrollable;

  /// Horizontal space consumed by the default wrapping variant.
  static const double horizontalPadding = 20;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(horizontalPadding / 2),
      decoration: BoxDecoration(
        color: palette.scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(12),
        border: scrollable
            ? Border.all(color: palette.hairline, width: .8)
            : null,
      ),
      child: scrollable
          ? SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: child,
            )
          : child,
    );
  }
}

/// A quotation with capped nesting so deep replies retain readable line lengths.
class NouveauQuoteBlock extends StatelessWidget {
  const NouveauQuoteBlock({
    super.key,
    required this.child,
    this.depth = 1,
    this.author,
  }) : _attributed = false;

  /// A rounded, inset quote with room for an optional attribution.
  const NouveauQuoteBlock.attributed({
    super.key,
    required this.child,
    this.depth = 1,
    this.author,
  }) : _attributed = true;

  final Widget child;
  final int depth;
  final String? author;
  final bool _attributed;

  /// Horizontal space consumed by the regular quote, including its border.
  static double horizontalInset(int depth) =>
      depth <= 0 ? 0 : depth.clamp(1, 3) * 10.0 + 2;

  @override
  Widget build(BuildContext context) {
    if (depth <= 0) return child;
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final byline = author;
    return Container(
      margin: _attributed
          ? EdgeInsetsDirectional.only(start: (depth.clamp(1, 3) - 1) * 8.0)
          : null,
      padding: _attributed
          ? const EdgeInsets.symmetric(horizontal: 10, vertical: 6)
          : EdgeInsetsDirectional.fromSTEB(horizontalInset(depth) - 2, 4, 0, 4),
      decoration: BoxDecoration(
        color: primary.withValues(alpha: _attributed ? .055 : .05),
        borderRadius: _attributed
            ? const BorderRadiusDirectional.horizontal(end: Radius.circular(10))
            : null,
        border: BorderDirectional(
          start: BorderSide(
            color: primary.withValues(alpha: .52),
            width: _attributed ? 2.5 : 2,
          ),
        ),
      ),
      child: byline == null || byline.isEmpty
          ? child
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  byline,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                child,
              ],
            ),
    );
  }
}

/// A leading rule for a group of nested replies. Deeper branches share the
/// current indentation once [maxDepth] is reached.
class NouveauReplyBranch extends StatelessWidget {
  const NouveauReplyBranch({
    super.key,
    required this.depth,
    required this.child,
    this.maxDepth = 3,
  }) : _inline = false;

  const NouveauReplyBranch.inline({
    super.key,
    required this.depth,
    required this.child,
    this.maxDepth = 2,
  }) : _inline = true;

  final int depth;
  final int maxDepth;
  final Widget child;
  final bool _inline;

  @override
  Widget build(BuildContext context) {
    final indented = depth < maxDepth;
    return Container(
      margin: EdgeInsetsDirectional.only(
        start: indented ? (_inline ? 8 : 7) : 0,
        top: _inline ? 6 : 4,
      ),
      padding: EdgeInsetsDirectional.only(
        start: indented ? (_inline ? 10 : 9) : 0,
      ),
      decoration: indented
          ? BoxDecoration(
              border: BorderDirectional(
                start: BorderSide(
                  color: Theme.of(
                    context,
                  ).colorScheme.primary.withValues(alpha: .22),
                  width: 1.5,
                ),
              ),
            )
          : null,
      child: child,
    );
  }
}

/// A request to permit an external image. The host supplies the full origin
/// and owns consent. No URL is fetched or stored by this control.
class NouveauImageConsent extends StatelessWidget {
  const NouveauImageConsent({
    super.key,
    required this.origin,
    required this.onPressed,
    this.label,
  });

  final String origin;
  final VoidCallback onPressed;
  final String? label;

  @override
  Widget build(BuildContext context) => OutlinedButton(
    onPressed: onPressed,
    style: OutlinedButton.styleFrom(
      alignment: AlignmentDirectional.centerStart,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.image_outlined, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label ?? context.nouveauText('加载外部图片', 'Load external image'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          origin,
          textDirection: TextDirection.ltr,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    ),
  );
}
