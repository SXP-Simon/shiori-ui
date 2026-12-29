import 'package:flutter/material.dart';

import '../theme/nouveau_theme.dart';
import 'nouveau_share_card.dart';

/// A readable, text-scaled preview of the public content in a share sheet.
///
/// Optional [thumbnail] art is omitted in compact layouts to leave room for
/// the title. All text, including the full metadata line, remains visible.
class NouveauSharePreview extends StatelessWidget {
  const NouveauSharePreview({super.key, required this.content, this.thumbnail});

  final NouveauShareContent content;

  /// Host-provided image or placeholder. The preview sizes and clips it.
  final Widget? thumbnail;

  @override
  Widget build(BuildContext context) {
    final colors = context.nouveau;
    final theme = Theme.of(context).textTheme;
    final secondary = theme.bodySmall?.copyWith(
      color: colors.scheme.onSurfaceVariant,
      height: 1.42,
    );
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: colors.scheme.surfaceContainerHigh.withValues(alpha: .74),
        border: Border.all(color: colors.glassBorder),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final showCover =
                  thumbnail != null &&
                  constraints.maxWidth >= 234 &&
                  MediaQuery.textScalerOf(context).scale(14) <= 20;
              return Row(
                children: [
                  if (showCover) ...[
                    SizedBox(
                      width: 56,
                      height: 80,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: thumbnail,
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          content.title,
                          style: theme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (content.subtitle.isNotEmpty)
                          Text(content.subtitle, style: secondary),
                        if (content.metadata.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            content.metadata,
                            style: theme.labelMedium?.copyWith(
                              color: colors.accentInk,
                              fontSize: constraints.maxWidth < 284 ? 11 : null,
                              letterSpacing: 0,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
          if (content.credits.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(content.credits, style: secondary),
          ],
          if (content.summary.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              content.summary,
              style: theme.bodyMedium?.copyWith(height: 1.5),
            ),
          ],
          if (content.linkLabel.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              content.linkLabel,
              style: secondary?.copyWith(color: colors.accentInk),
            ),
          ],
        ],
      ),
    );
  }
}

/// One localized command for a [NouveauSharePanel].
@immutable
class NouveauShareAction {
  const NouveauShareAction({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.primary = false,
  });

  final String label;
  final IconData icon;

  /// Null disables this command without removing it from the grid.
  final VoidCallback? onPressed;

  /// Use the active palette's accent independently of the action's position.
  final bool primary;
}

/// Share sheet contents for a vertically scrolling parent.
///
/// Place a [NouveauSharePreview] above common [actions] and add arbitrary
/// destination rows through [children]. The action grid uses one column on
/// narrow screens and at large text scales. An odd final action spans the row.
/// A links-only sheet can omit both [preview] and [actions].
class NouveauSharePanel extends StatelessWidget {
  const NouveauSharePanel({
    super.key,
    this.preview,
    this.actions = const [],
    this.children = const [],
    this.hint,
    this.hintIcon = Icons.content_paste_go_rounded,
  });

  final Widget? preview;
  final List<NouveauShareAction> actions;
  final List<Widget> children;

  /// Optional explanatory text below all destinations.
  final String? hint;
  final IconData hintIcon;

  @override
  Widget build(BuildContext context) {
    final muted = context.nouveau.scheme.onSurfaceVariant;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (preview != null)
          Padding(padding: const EdgeInsets.only(bottom: 8), child: preview),
        if (actions.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: LayoutBuilder(
              builder: (context, bounds) {
                final paired =
                    bounds.maxWidth >= 300 &&
                    MediaQuery.textScalerOf(context).scale(14) <= 16;
                final width = paired
                    ? (bounds.maxWidth - 10) / 2
                    : bounds.maxWidth;
                return Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    for (final (index, action) in actions.indexed)
                      SizedBox(
                        width: index == actions.length - 1 && index.isEven
                            ? bounds.maxWidth
                            : width,
                        child: _ActionButton(action),
                      ),
                  ],
                );
              },
            ),
          ),
        ...children,
        if (hint?.isNotEmpty ?? false)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 2),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 1),
                  child: Icon(hintIcon, size: 14, color: muted),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    hint!,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: muted,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton(this.action);

  final NouveauShareAction action;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    return TextButton(
      onPressed: action.onPressed,
      style: TextButton.styleFrom(
        backgroundColor: action.primary
            ? palette.accentInk.withValues(alpha: .11)
            : palette.scheme.surfaceContainerHigh.withValues(alpha: .65),
        foregroundColor: action.primary
            ? palette.accentInk
            : palette.scheme.onSurface,
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(action.icon, size: 19),
          const SizedBox(width: 8),
          Flexible(child: Text(action.label, textAlign: TextAlign.center)),
        ],
      ),
    );
  }
}
