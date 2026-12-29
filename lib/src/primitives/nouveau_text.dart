import 'package:flutter/material.dart';

/// Typography for user-selectable content. A link is styled for recognition
/// but stays selectable. The host decides whether to offer a separate action.
enum NouveauTextRole { body, detail, title, link, path, code }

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
