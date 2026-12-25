import 'package:flutter/widgets.dart';

import '../theme/theme_barrel.dart';

/// Semantic typography role mapping cleanly to all 12 [ShioriTypography] styles.
enum ShioriTextRole {
  display,
  headingLg,
  heading,
  headingSm,
  subheading,
  title,
  bodyLg,
  body,
  bodySm,
  label,
  rubric,
  captionItalic,
}

/// Convenience editorial text component backed by [ShioriTypography].
class ShioriText extends StatelessWidget {
  /// Creates a themed Shiori UI text widget.
  const ShioriText(
    this.text, {
    super.key,
    this.role = ShioriTextRole.body,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.italic,
  });

  /// String content to display.
  final String text;

  /// Semantic typography scale slot from [ShioriTypography].
  final ShioriTextRole role;

  /// Optional foreground color override.
  final Color? color;

  /// Optional horizontal alignment.
  final TextAlign? textAlign;

  /// Optional line cap.
  final int? maxLines;

  /// Optional overflow strategy.
  final TextOverflow? overflow;

  /// Optional italic override; leaves the role's default when `null`.
  final bool? italic;

  TextStyle _resolveStyle(ShioriTypography t) => switch (role) {
    ShioriTextRole.display => t.display,
    ShioriTextRole.headingLg => t.headingLg,
    ShioriTextRole.heading => t.heading,
    ShioriTextRole.headingSm => t.headingSm,
    ShioriTextRole.subheading => t.subheading,
    ShioriTextRole.title => t.title,
    ShioriTextRole.bodyLg => t.bodyLg,
    ShioriTextRole.body => t.body,
    ShioriTextRole.bodySm => t.bodySm,
    ShioriTextRole.label => t.label,
    ShioriTextRole.rubric => t.rubric,
    ShioriTextRole.captionItalic => t.captionItalic,
  };

  @override
  Widget build(BuildContext context) {
    final ShioriTypography typography = ShioriTheme.of(context).typography;
    final TextStyle base = _resolveStyle(typography);
    final TextStyle resolved = base.copyWith(
      color: color,
      fontStyle: italic == null
          ? null
          : (italic! ? FontStyle.italic : FontStyle.normal),
    );

    return Text(
      text,
      style: resolved,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
    );
  }
}

/// Tracked uppercase rubric header flanked by minimal `14px` straight hairlines.
class ShioriRubricLabel extends StatelessWidget {
  /// Creates a restrained rubric header.
  const ShioriRubricLabel({
    super.key,
    required this.label,
    this.color,
    this.showFlourishes = true,
    this.fontSize,
  });

  /// Header text (ASCII lowercase letters are rendered as uppercase).
  final String label;

  /// Override color for the text; defaults to `colors.primary`.
  final Color? color;

  /// Whether to draw the flanking `14px` straight hairlines.
  final bool showFlourishes;

  /// Optional font size override.
  final double? fontSize;

  @override
  Widget build(BuildContext context) {
    final ShioriThemeData theme = ShioriTheme.of(context);
    final ShioriColorScheme colors = theme.colorScheme;
    final Color effectiveColor = color ?? colors.primary;
    final Color hairlineColor =
        color?.withValues(alpha: 0.35) ?? colors.borderGold;
    final TextStyle style = theme.typography.rubric.copyWith(
      color: effectiveColor,
      fontSize: fontSize,
    );

    final Widget textWidget = Text(
      label.toUpperCase(),
      style: style,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );

    if (!showFlourishes) {
      return textWidget;
    }

    final Widget hairline = ExcludeSemantics(
      child: ColoredBox(
        color: hairlineColor,
        child: const SizedBox(width: 14.0, height: 0.85),
      ),
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        hairline,
        const SizedBox(width: 10.0),
        Flexible(child: textWidget),
        const SizedBox(width: 10.0),
        hairline,
      ],
    );
  }
}

/// An illuminated manuscript botanical initial drop cap seamlessly floated
/// alongside flowing English or CJK body prose.
class ShioriDropCap extends StatelessWidget {
  /// Creates an illuminated botanical drop cap paired with [text].
  const ShioriDropCap({
    super.key,
    required this.initial,
    required this.text,
    this.dropCapSize = 68.0,
    this.style,
    this.capColor,
    this.tileColor,
    this.borderColor,
  });

  /// Leading glyph displayed inside the illuminated tile (e.g. `'A'` or `'新'`).
  final String initial;

  /// Remaining prose flowing seamlessly beside and beneath the tile.
  final String text;

  /// Square dimension of the illuminated initial tile in logical pixels.
  final double dropCapSize;

  /// Body text style override; defaults to [ShioriTypography.bodyLg].
  final TextStyle? style;

  /// Initial glyph color override; defaults to theme primary ink.
  final Color? capColor;

  /// Background wash override for the drop-cap tile.
  final Color? tileColor;

  /// Frame hairline override for the double arch and outer rim.
  final Color? borderColor;

  static const double _gapRight = 14.0;
  static const double _gapBottom = 6.0;

  @override
  Widget build(BuildContext context) {
    final ShioriThemeData theme = ShioriTheme.of(context);
    final ShioriColorScheme colors = theme.colorScheme;
    final TextStyle bodyStyle = style ?? theme.typography.bodyLg;
    final TextDirection textDirection =
        Directionality.maybeOf(context) ?? TextDirection.ltr;
    final TextScaler textScaler = MediaQuery.textScalerOf(context);

    final Color effectiveStroke = borderColor ?? colors.borderGold;
    final Color effectiveCap = capColor ?? colors.primary;
    final Color effectiveTile =
        tileColor ?? colors.primaryContainer.withValues(alpha: 0.42);

    final Widget tile = SizedBox.square(
      dimension: dropCapSize,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: effectiveTile,
          borderRadius: BorderRadius.circular(dropCapSize * 0.22),
          border: Border.all(color: effectiveStroke, width: 0.8),
        ),
        child: Padding(
          padding: EdgeInsets.all(dropCapSize * 0.12),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                initial,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: shioriDisplayFontFamily,
                  fontFamilyFallback: shioriDisplayFallback,
                  fontSize: dropCapSize * 0.58,
                  fontWeight: FontWeight.w700,
                  height: 1.0,
                  color: effectiveCap,
                ),
              ),
            ),
          ),
        ),
      ),
    );

    return Semantics(
      label: '$initial$text',
      child: ExcludeSemantics(
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final double maxWidth = constraints.maxWidth;
            if (!maxWidth.isFinite || maxWidth < dropCapSize + 64.0) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  tile,
                  const SizedBox(height: 10.0),
                  Text(text, style: bodyStyle),
                ],
              );
            }

            final double sideWidth = maxWidth - dropCapSize - _gapRight;
            final double targetSideHeight = dropCapSize + _gapBottom;
            final double estimatedLineHeight =
                textScaler.scale(bodyStyle.fontSize ?? 18.0) *
                (bodyStyle.height ?? 1.6);

            final TextPainter probe = TextPainter(
              text: TextSpan(text: text, style: bodyStyle),
              textDirection: textDirection,
              textScaler: textScaler,
            )..layout(maxWidth: sideWidth);

            final List<LineMetrics> metrics = probe.computeLineMetrics();
            int sideLineCount = 0;
            double accHeight = 0.0;
            for (final LineMetrics line in metrics) {
              if (sideLineCount >= 2 && accHeight >= targetSideHeight) {
                break;
              }
              accHeight += line.height;
              sideLineCount++;
              if (accHeight >= targetSideHeight - estimatedLineHeight * 0.25) {
                break;
              }
            }

            if (sideLineCount <= 0) {
              sideLineCount = 1;
            }

            int splitOffset = text.length;
            if (sideLineCount < metrics.length) {
              final LineMetrics lastSideLine = metrics[sideLineCount - 1];
              // Query just past the right edge of the last side-wrapped line to
              // obtain its exact end UTF-16 offset without slicing glyphs.
              final TextPosition endPos = probe.getPositionForOffset(
                Offset(
                  lastSideLine.left + lastSideLine.width + 2.0,
                  lastSideLine.baseline,
                ),
              );
              splitOffset = endPos.offset.clamp(0, text.length);

              // Guard against a rare offset staying on the start of a line when
              // trailing whitespace precedes a wrap.
              while (splitOffset < text.length &&
                  text.codeUnitAt(splitOffset) == 0x20) {
                splitOffset++;
              }
            }
            probe.dispose();

            final String sideText = text.substring(0, splitOffset).trimRight();
            final String remainderText = splitOffset < text.length
                ? text.substring(splitOffset).replaceFirst(RegExp(r'^[ \t]+'), '')
                : '';

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    tile,
                    const SizedBox(width: _gapRight),
                    Expanded(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: dropCapSize,
                        ),
                        child: Text(
                          sideText,
                          style: bodyStyle,
                        ),
                      ),
                    ),
                  ],
                ),
                if (remainderText.isNotEmpty)
                  Text(
                    remainderText,
                    style: bodyStyle,
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
