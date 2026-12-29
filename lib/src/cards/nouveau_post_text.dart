import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/nouveau_theme.dart';

/// Semantic formatting applied to an existing [TextStyle]. It can be nested
/// without removing an outer heading's size or an enclosing emphasis.
enum NouveauTextMark {
  title,
  subtitle,
  heading,
  bold,
  italic,
  underline,
  strike,
  small,
  inlineCode,
  link,
  listMarker,
  spoiler,
}

/// Typography for a post, its preview and its inline annotations.
///
/// Resolve once per build. The host parses markup, omits hidden content,
/// and attaches any link or reveal gestures to its own InlineSpans.
@immutable
class NouveauPostTypography {
  const NouveauPostTypography._(this.body, this._scheme, {bool article = false})
    : _article = article;

  /// Paragraph styles for multi-block articles, biographies and reviews.
  factory NouveauPostTypography.article(
    BuildContext context, {
    bool preview = false,
  }) {
    final scheme = context.nouveau.scheme;
    final type = Theme.of(context).textTheme;
    final base = preview ? type.bodySmall : type.bodyMedium;
    return NouveauPostTypography._(
      (base ?? TextStyle(fontSize: preview ? 12 : 14)).copyWith(
        height: 1.55,
        color: scheme.onSurfaceVariant,
      ),
      scheme,
      article: true,
    );
  }

  factory NouveauPostTypography.of(
    BuildContext context, {
    bool preview = false,
  }) {
    final scheme = context.nouveau.scheme;
    final type = Theme.of(context).textTheme;
    return NouveauPostTypography._(
      (type.bodyMedium ?? TextStyle(fontSize: preview ? 14 : 15)).copyWith(
        height: preview ? 1.48 : 1.55,
        color: preview ? scheme.onSurfaceVariant : scheme.onSurface,
      ),
      scheme,
    );
  }

  final TextStyle body;
  final ColorScheme _scheme;
  final bool _article;

  TextStyle get code => body.copyWith(
    fontFamily: 'monospace',
    fontSize: (body.fontSize ?? 14) * (_article ? .94 : .88),
    height: _article ? 1.5 : 1.45,
  );

  TextStyle get inlineCode => body.copyWith(fontFamily: 'monospace');
  TextStyle get imageLabel =>
      body.copyWith(color: _scheme.primary, fontWeight: FontWeight.w600);
  TextStyle get hidden => body.copyWith(
    color: _scheme.onSurfaceVariant,
    fontWeight: FontWeight.w600,
    fontSize: (body.fontSize ?? 14) * .88,
    backgroundColor: _scheme.surfaceContainerHighest,
  );

  /// Apply a semantic mark to an existing run. Use [body] as the first parent.
  TextStyle mark(TextStyle parent, NouveauTextMark mark) {
    final size = body.fontSize ?? 14;
    return switch (mark) {
      NouveauTextMark.title ||
      NouveauTextMark.subtitle ||
      NouveauTextMark.heading => parent.copyWith(
        fontSize:
            size *
            (mark == NouveauTextMark.title
                ? 1.42
                : mark == NouveauTextMark.subtitle
                ? 1.28
                : 1.14),
        height: 1.35,
        fontWeight: FontWeight.w700,
        color: _scheme.onSurface,
      ),
      NouveauTextMark.bold => parent.copyWith(
        color: _scheme.onSurface,
        fontWeight: FontWeight.w700,
      ),
      NouveauTextMark.italic => parent.copyWith(fontStyle: FontStyle.italic),
      NouveauTextMark.underline || NouveauTextMark.strike => parent.copyWith(
        decoration: TextDecoration.combine([
          ?parent.decoration,
          mark == NouveauTextMark.underline
              ? TextDecoration.underline
              : TextDecoration.lineThrough,
        ]),
      ),
      NouveauTextMark.small => parent.copyWith(fontSize: size * .82),
      NouveauTextMark.inlineCode => parent.copyWith(
        fontFamily: 'monospace',
        backgroundColor: _scheme.surfaceContainerHighest,
      ),
      NouveauTextMark.link => parent.copyWith(
        color: _scheme.primary,
        fontWeight: FontWeight.w600,
      ),
      NouveauTextMark.listMarker => parent.copyWith(color: _scheme.primary),
      NouveauTextMark.spoiler => parent.copyWith(
        color: _scheme.onPrimaryContainer,
        fontWeight: FontWeight.w600,
        backgroundColor: _scheme.primaryContainer,
      ),
    };
  }

  /// The decoration for one visible span. Explicit ink is adjusted only
  /// when it would have insufficient contrast against the reading surface.
  TextStyle span({
    bool bold = false,
    bool italic = false,
    bool underline = false,
    bool strike = false,
    bool link = false,
    bool mention = false,
    bool quote = false,
    bool highlighted = false,
    Color? color,
    double? fontSize,
  }) {
    final background = highlighted
        ? _scheme.surfaceContainerHighest.withValues(alpha: .78)
        : null;
    final ink = link || mention
        ? _scheme.primary
        : color != null
        ? _readable(color, background)
        : quote
        ? _scheme.onSurfaceVariant
        : null;
    return body.copyWith(
      fontWeight: bold || link || mention ? FontWeight.w700 : null,
      fontStyle: italic ? FontStyle.italic : null,
      fontSize: fontSize,
      color: ink,
      backgroundColor: background,
      decoration: underline || link || strike
          ? TextDecoration.combine([
              if (underline || link) TextDecoration.underline,
              if (strike) TextDecoration.lineThrough,
            ])
          : null,
      decorationColor: ink,
    );
  }

  Color _readable(Color color, Color? highlight) {
    final paper = Color.alphaBlend(
      _scheme.surfaceContainerLow,
      _scheme.surface,
    );
    final surface = highlight == null
        ? paper
        : Color.alphaBlend(highlight, paper);
    final background = surface.computeLuminance();
    for (var step = 0; step < 10; step++) {
      final ink = step == 0
          ? color
          : Color.lerp(color, _scheme.onSurface, step / 10)!;
      final text = Color.alphaBlend(ink, surface).computeLuminance();
      if ((math.max(background, text) + .05) /
              (math.min(background, text) + .05) >=
          4.5) {
        return ink;
      }
    }
    return _scheme.onSurface;
  }
}

/// An action below a post or its inline replies.
@immutable
class NouveauPostAction {
  const NouveauPostAction({
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
}

/// Compact post actions that wrap with locale and text scale.
class NouveauPostActions extends StatelessWidget {
  const NouveauPostActions({super.key, required this.actions});
  final List<NouveauPostAction> actions;

  @override
  Widget build(BuildContext context) {
    final style = TextButton.styleFrom(
      visualDensity: VisualDensity.compact,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      minimumSize: const Size(0, 32),
    );
    return Wrap(
      spacing: 6,
      runSpacing: 2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final action in actions)
          if (action.icon == null)
            TextButton(
              style: style,
              onPressed: action.onPressed,
              child: Text(action.label),
            )
          else
            TextButton.icon(
              style: style,
              onPressed: action.onPressed,
              icon: Icon(action.icon, size: 16),
              label: Text(action.label),
            ),
      ],
    );
  }
}
