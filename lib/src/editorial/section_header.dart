import 'package:flutter/widgets.dart';

import '../theme/theme.dart';

/// Literary magazine-style section divider pairing an editorial serif heading
/// with a tabular numeral or Roman index tag, a softly fading hairline ink rule,
/// an optional subtitle, and a trailing action slot.
class ShioriSectionHeader extends StatelessWidget {
  const ShioriSectionHeader({
    super.key,
    this.index,
    required this.title,
    this.subtitle,
    this.trailing,
    this.accentColor,
    this.showRule = true,
    this.compact = false,
  });

  /// Optional index tag displayed before [title] (e.g. `'01'` or `'I'`).
  final String? index;

  /// Primary editorial serif heading.
  final String title;

  /// Optional supporting note rendered underneath the heading row.
  final String? subtitle;

  /// Optional action or metadata widget aligned to the trailing edge.
  final Widget? trailing;

  /// Accent tint for the index marker and the fading hairline rule nib.
  /// Defaults to the active theme's `secondary` color.
  final Color? accentColor;

  /// Whether to render the extending hairline ink rule.
  final bool showRule;

  /// Uses tighter typography and vertical rhythm for dense sub-sections.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.shioriText;
    final accent = accentColor ?? colors.secondary;
    final hasIndex = index != null && index!.trim().isNotEmpty;
    final hasSubtitle = subtitle != null && subtitle!.trim().isNotEmpty;

    final titleStyle = (compact ? text.headlineSmall : text.headlineMedium)
        .copyWith(color: colors.foreground);
    final indexStyle = (compact ? text.monoSmall : text.monoMedium).copyWith(
      color: accent,
      fontWeight: FontWeight.w600,
      letterSpacing: compact ? 0.6 : 1.0,
      height: 1.1,
      fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
    );
    final subtitleStyle = (compact ? text.labelSmall : text.bodySmall).copyWith(
      color: colors.mutedForeground,
      height: 1.5,
    );

    return Semantics(
      header: true,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isTight =
              constraints.hasBoundedWidth && constraints.maxWidth < 320;
          final ruleGap = compact ? 10.0 : 14.0;

          final indexChip = hasIndex
              ? _IndexMarker(
                  label: index!.trim(),
                  style: indexStyle,
                  accent: accent,
                  compact: compact,
                )
              : null;

          final headingRow = Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              if (indexChip != null) ...<Widget>[
                indexChip,
                SizedBox(width: compact ? 8 : 12),
              ],
              Expanded(
                child: _TitleWithRule(
                  title: title,
                  titleStyle: titleStyle,
                  showInlineRule: showRule && !isTight,
                  ruleGap: ruleGap,
                  accent: accent,
                  ruleBaseColor: colors.border,
                  maxWidth: constraints.hasBoundedWidth
                      ? constraints.maxWidth
                      : null,
                ),
              ),
              if (trailing != null && !isTight) ...<Widget>[
                SizedBox(width: compact ? 8 : 12),
                trailing!,
              ],
            ],
          );

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              headingRow,
              if (showRule && isTight) ...<Widget>[
                SizedBox(height: compact ? 6 : 8),
                _FadingHairlineRule(
                  accent: accent,
                  baseColor: colors.border,
                  includeNib: true,
                ),
              ],
              if (hasSubtitle) ...<Widget>[
                SizedBox(height: compact ? 4 : 6),
                Padding(
                  padding: EdgeInsets.only(
                    left: (hasIndex && !compact && !isTight) ? 2 : 0,
                  ),
                  child: Text(subtitle!.trim(), style: subtitleStyle),
                ),
              ],
              if (trailing != null && isTight) ...<Widget>[
                SizedBox(height: compact ? 6 : 8),
                Align(alignment: Alignment.centerLeft, child: trailing!),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _IndexMarker extends StatelessWidget {
  const _IndexMarker({
    required this.label,
    required this.style,
    required this.accent,
    required this.compact,
  });

  final String label;
  final TextStyle style;
  final Color accent;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 2.5,
          height: compact ? 13 : 16,
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.85),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        SizedBox(width: compact ? 5 : 6),
        Text(label, style: style),
      ],
    );
  }
}

class _TitleWithRule extends StatelessWidget {
  const _TitleWithRule({
    required this.title,
    required this.titleStyle,
    required this.showInlineRule,
    required this.ruleGap,
    required this.accent,
    required this.ruleBaseColor,
    required this.maxWidth,
  });

  final String title;
  final TextStyle titleStyle;
  final bool showInlineRule;
  final double ruleGap;
  final Color accent;
  final Color ruleBaseColor;
  final double? maxWidth;

  @override
  Widget build(BuildContext context) {
    if (!showInlineRule) {
      return Text(title, style: titleStyle);
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final available = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : (maxWidth ?? double.infinity);

        final textDirection = Directionality.of(context);
        final textScaler = MediaQuery.textScalerOf(context);
        final painter = TextPainter(
          text: TextSpan(text: title, style: titleStyle),
          textDirection: textDirection,
          textScaler: textScaler,
          maxLines: 1,
        )..layout();
        final titleWidth = painter.width;
        painter.dispose();

        final fitsWithRule =
            available.isFinite && titleWidth + ruleGap + 36 <= available;

        if (!fitsWithRule) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(title, style: titleStyle),
              const SizedBox(height: 8),
              _FadingHairlineRule(
                accent: accent,
                baseColor: ruleBaseColor,
                includeNib: true,
              ),
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            Text(title, style: titleStyle, maxLines: 1),
            SizedBox(width: ruleGap),
            Expanded(
              child: _FadingHairlineRule(
                accent: accent,
                baseColor: ruleBaseColor,
                includeNib: false,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _FadingHairlineRule extends StatelessWidget {
  const _FadingHairlineRule({
    required this.accent,
    required this.baseColor,
    required this.includeNib,
  });

  final Color accent;
  final Color baseColor;
  final bool includeNib;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 1.5,
      width: double.infinity,
      child: Row(
        children: <Widget>[
          if (includeNib)
            Container(
              width: 24,
              height: 1.5,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(1),
              ),
            ),
          Expanded(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: <Color>[
                    includeNib
                        ? baseColor.withValues(alpha: 0.9)
                        : accent.withValues(alpha: 0.42),
                    baseColor.withValues(alpha: 0.65),
                    baseColor.withValues(alpha: 0.0),
                  ],
                  stops: const <double>[0.0, 0.28, 1.0],
                ),
              ),
              child: const SizedBox(height: 1),
            ),
          ),
        ],
      ),
    );
  }
}
