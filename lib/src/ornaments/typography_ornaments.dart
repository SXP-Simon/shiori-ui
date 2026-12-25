import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../shapes/shapes_barrel.dart';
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

/// Gilded tracked small-caps rubric header with symmetric flanking vine curls
/// and delicate diamond/dewdrop terminals.
class ShioriRubricLabel extends StatelessWidget {
  /// Creates an illuminated rubric header.
  const ShioriRubricLabel({
    super.key,
    required this.label,
    this.color,
    this.showFlourishes = true,
    this.fontSize,
  });

  /// Header text (ASCII lowercase letters are rendered as uppercase).
  final String label;

  /// Override color for the text and flanking flourishes; defaults to gold.
  final Color? color;

  /// Whether to draw the flanking symmetric vine curls.
  final bool showFlourishes;

  /// Optional font size override.
  final double? fontSize;

  @override
  Widget build(BuildContext context) {
    final ShioriThemeData theme = ShioriTheme.of(context);
    final ShioriColorScheme colors = theme.colorScheme;
    final Color effectiveColor = color ?? colors.primary;
    final Color flourishColor =
        color?.withValues(alpha: 0.45) ?? colors.borderGold;
    final Color terminalColor = color ?? colors.gold;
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

    final double flourishHeight = (fontSize ?? style.fontSize ?? 12.0) * 1.1;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        ExcludeSemantics(
          child: SizedBox(
            width: 30.0,
            height: flourishHeight,
            child: CustomPaint(
              painter: _RubricFlourishPainter(
                color: flourishColor,
                terminalColor: terminalColor,
                mirror: false,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10.0),
        Flexible(child: textWidget),
        const SizedBox(width: 10.0),
        ExcludeSemantics(
          child: SizedBox(
            width: 30.0,
            height: flourishHeight,
            child: CustomPaint(
              painter: _RubricFlourishPainter(
                color: flourishColor,
                terminalColor: terminalColor,
                mirror: true,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _RubricFlourishPainter extends CustomPainter {
  const _RubricFlourishPainter({
    required this.color,
    required this.terminalColor,
    required this.mirror,
  });

  final Color color;
  final Color terminalColor;
  final bool mirror;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final double cy = h * 0.5;

    canvas.save();
    if (mirror) {
      canvas
        ..translate(w, 0.0)
        ..scale(-1.0, 1.0);
    }

    final Paint stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..strokeCap = StrokeCap.round;

    // Sweeping horizontal curl leading into the rubric label.
    final Path curl = Path()
      ..moveTo(2.0, cy)
      ..cubicTo(w * 0.34, cy, w * 0.42, cy - h * 0.36, w * 0.62, cy - h * 0.16)
      ..cubicTo(w * 0.72, cy - h * 0.04, w * 0.68, cy + h * 0.18, w * 0.56, cy + h * 0.12)
      ..moveTo(w * 0.58, cy)
      ..lineTo(w - 5.0, cy);
    canvas.drawPath(curl, stroke);

    // Delicate outer dewdrop terminal.
    canvas.drawCircle(
      Offset(2.0, cy),
      1.4,
      Paint()
        ..color = color
        ..style = PaintingStyle.fill,
    );

    // Tiny inner diamond pinpoint closest to the text.
    final double dx = w - 2.5;
    const double r = 2.0;
    final Path diamond = Path()
      ..moveTo(dx - r, cy)
      ..lineTo(dx, cy - r * 0.85)
      ..lineTo(dx + r, cy)
      ..lineTo(dx, cy + r * 0.85)
      ..close();
    canvas.drawPath(
      diamond,
      Paint()
        ..color = terminalColor
        ..style = PaintingStyle.fill,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _RubricFlourishPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.terminalColor != terminalColor ||
        oldDelegate.mirror != mirror;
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

    final Color effectiveStroke =
        borderColor ?? colors.primary.withValues(alpha: 0.38);
    final Color effectiveCap = capColor ?? colors.primary;
    final Color effectiveTile =
        tileColor ?? colors.primaryContainer.withValues(alpha: 0.55);

    final Widget tile = SizedBox.square(
      dimension: dropCapSize,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Positioned.fill(
            child: CustomPaint(
              painter: _DropCapTilePainter(
                tileColor: effectiveTile,
                strokeColor: effectiveStroke,
                pearlColor: colors.gold,
                leafColor: colors.leaf,
                accentColor: colors.wisteria,
                highlightColor: colors.isDark
                    ? colors.ink.withValues(alpha: 0.08)
                    : ShioriGardenTokens.pureWhite.withValues(alpha: 0.65),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(dropCapSize * 0.12),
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
        ],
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

class _DropCapTilePainter extends CustomPainter {
  const _DropCapTilePainter({
    required this.tileColor,
    required this.strokeColor,
    required this.pearlColor,
    required this.leafColor,
    required this.accentColor,
    required this.highlightColor,
  });

  final Color tileColor;
  final Color strokeColor;
  final Color pearlColor;
  final Color leafColor;
  final Color accentColor;
  final Color highlightColor;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    final double dim = math.min(size.width, size.height);
    final RRect outerRRect = RRect.fromRectAndRadius(
      rect,
      Radius.circular(dim * 0.24),
    );

    // Clean frosted tinted tile wash with soft pastel prism corners.
    canvas
      ..save()
      ..clipRRect(outerRRect)
      ..drawRect(
        rect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              Color.lerp(tileColor, highlightColor, 0.38)!,
              tileColor,
            ],
          ).createShader(rect),
      )
      ..drawCircle(
        Offset(dim * 0.14, dim * 0.88),
        dim * 0.50,
        Paint()
          ..shader = RadialGradient(
            colors: <Color>[
              accentColor.withValues(alpha: 0.12),
              accentColor.withValues(alpha: 0.0),
            ],
          ).createShader(
            Rect.fromCircle(
              center: Offset(dim * 0.14, dim * 0.88),
              radius: dim * 0.50,
            ),
          ),
      )
      ..drawCircle(
        Offset(dim * 0.86, dim * 0.14),
        dim * 0.46,
        Paint()
          ..shader = RadialGradient(
            colors: <Color>[
              strokeColor.withValues(alpha: 0.14),
              strokeColor.withValues(alpha: 0.0),
            ],
          ).createShader(
            Rect.fromCircle(
              center: Offset(dim * 0.86, dim * 0.14),
              radius: dim * 0.46,
            ),
          ),
      )
      ..restore();

    // Outer sleek rim.
    canvas.drawRRect(
      outerRRect.deflate(0.6),
      Paint()
        ..color = strokeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );

    // Inner double cathedral arch hairline.
    final Rect archRect = rect.deflate(dim * 0.095);
    final Path innerArch = buildArchClipPath(
      archRect.size,
      archHeightRatio: 0.36,
      bottomRadius: dim * 0.13,
    ).shift(archRect.topLeft);
    canvas.drawPath(
      innerArch,
      Paint()
        ..color = strokeColor.withValues(alpha: strokeColor.a * 0.72)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.85,
    );

    // Tiny climbing ivy tendrils hugging opposite corners.
    final Path topLeftVine = buildCornerVinePath(
      size: dim * 0.42,
      margin: dim * 0.04,
    );
    final Paint vinePaint = Paint()
      ..color = leafColor.withValues(alpha: 0.40)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..strokeCap = StrokeCap.round;
    final Paint leafFill = Paint()
      ..color = leafColor.withValues(alpha: 0.20)
      ..style = PaintingStyle.fill;

    canvas.drawPath(topLeftVine, vinePaint);
    canvas.drawPath(
      buildNouveauLeafPath(
        base: Offset(dim * 0.12, dim * 0.26),
        tip: Offset(dim * 0.22, dim * 0.18),
        widthFactor: 0.44,
        curveOffset: 0.12,
      ),
      leafFill,
    );

    canvas
      ..save()
      ..translate(size.width, size.height)
      ..scale(-1.0, -1.0)
      ..drawPath(topLeftVine, vinePaint)
      ..drawPath(
        buildNouveauLeafPath(
          base: Offset(dim * 0.12, dim * 0.26),
          tip: Offset(dim * 0.22, dim * 0.18),
          widthFactor: 0.44,
          curveOffset: 0.12,
        ),
        leafFill,
      )
      ..restore();

    // Apex and lower pinpoint pearls.
    final Paint pearl = Paint()
      ..color = pearlColor.withValues(alpha: 0.90)
      ..style = PaintingStyle.fill;
    canvas
      ..drawCircle(Offset(dim * 0.5, dim * 0.075), 1.5, pearl)
      ..drawCircle(Offset(dim * 0.13, dim * 0.87), 1.2, pearl)
      ..drawCircle(Offset(dim * 0.87, dim * 0.13), 1.2, pearl);
  }

  @override
  bool shouldRepaint(covariant _DropCapTilePainter oldDelegate) {
    return oldDelegate.tileColor != tileColor ||
        oldDelegate.strokeColor != strokeColor ||
        oldDelegate.pearlColor != pearlColor ||
        oldDelegate.leafColor != leafColor ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.highlightColor != highlightColor;
  }
}
