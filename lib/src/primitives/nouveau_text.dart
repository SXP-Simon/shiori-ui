import 'package:flutter/material.dart';

/// Typography for user-selectable content. A link is styled for recognition
/// but stays selectable. The host decides whether to offer a separate action.
enum NouveauTextRole { body, detail, title, link, path, code }

/// Allows one continuous selection across text, links and paragraph widgets.
///
/// Use a single region for a whole document. For an individual string with
/// opinionated typography, use [NouveauSelectableText]. When [enabled] is
/// false the child keeps its own gestures, but ancestors cannot select its
/// contents. This is useful for controls or previews within a longer article.
///
/// [focusNode] belongs to the caller. [onSelectionChanged] receives the
/// selected plain text, or null after clearing. The component never copies
/// text without the platform's usual copy action.
class NouveauSelectionArea extends StatelessWidget {
  const NouveauSelectionArea({
    super.key,
    required this.child,
    this.enabled = true,
    this.focusNode,
    this.onSelectionChanged,
  });

  final Widget child;
  final bool enabled;
  final FocusNode? focusNode;
  final ValueChanged<String?>? onSelectionChanged;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return SelectionContainer.disabled(child: child);
    final changed = onSelectionChanged;
    return SelectionArea(
      focusNode: focusNode,
      onSelectionChanged: changed == null
          ? null
          : (content) {
              final text = content?.plainText;
              changed(text == null || text.isEmpty ? null : text);
            },
      child: child,
    );
  }
}

/// Native selection handles, copying and text scaling with Shiori typography.
///
/// Use [NouveauTextRole.path] for left-to-right file paths in any locale.
/// No text is transformed, truncated or placed on the clipboard automatically.
class NouveauSelectableText extends StatelessWidget {
  const NouveauSelectableText(
    this.text, {
    super.key,
    this.role = NouveauTextRole.body,
    this.textDirection,
    this.semanticsLabel,
  });

  final String text;
  final NouveauTextRole role;
  final TextDirection? textDirection;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final type = theme.textTheme;
    final scheme = theme.colorScheme;
    return SelectableText(
      text,
      semanticsLabel: semanticsLabel,
      textDirection:
          textDirection ??
          (role == NouveauTextRole.path ? TextDirection.ltr : null),
      style: switch (role) {
        NouveauTextRole.body => type.bodyMedium,
        NouveauTextRole.detail => type.bodySmall,
        NouveauTextRole.title => type.titleMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
        NouveauTextRole.link => type.labelSmall?.copyWith(
          color: scheme.primary,
        ),
        NouveauTextRole.path => type.bodySmall?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
        NouveauTextRole.code => type.bodySmall?.copyWith(
          fontFamily: 'monospace',
        ),
      },
    );
  }
}

/// Persistent, wrapping form feedback. Use a live region for validation that
/// follows a user action. Avoid announcing the same error via a toast as well.
class NouveauFormMessage extends StatelessWidget {
  const NouveauFormMessage(
    this.text, {
    super.key,
    this.error = false,
    this.announce = false,
  });

  const NouveauFormMessage.error(this.text, {super.key, this.announce = true})
    : error = true;

  final String text;
  final bool error;
  final bool announce;

  @override
  Widget build(BuildContext context) {
    if (text.trim().isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Semantics(
      liveRegion: announce,
      child: Text(
        text,
        style: theme.textTheme.bodySmall?.copyWith(
          color: error
              ? theme.colorScheme.error
              : theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
