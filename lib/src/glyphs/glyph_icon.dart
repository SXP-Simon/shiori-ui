import 'package:flutter/widgets.dart';

import 'glyph.dart';
import 'glyph_painter.dart';

/// Displays a static or externally driven [ShioriGlyph] rendered with pure
/// `flutter/widgets.dart` primitives.
class ShioriGlyphIcon extends StatelessWidget {
  /// Creates a botanical glyph icon.
  const ShioriGlyphIcon(
    this.glyph, {
    super.key,
    this.size = 20.0,
    this.color,
    this.accentColor,
    this.stamenColor,
    this.strokeWidth,
    this.growthProgress = 1.0,
    this.semanticLabel,
  });

  /// Glyph definition to draw.
  final ShioriGlyph glyph;

  /// Square rendered dimension in logical pixels.
  final double size;

  /// Primary stem/ink color.
  ///
  /// Defaults to `DefaultTextStyle.of(context).style.color` or deep conservatory
  /// sage (`#2D5016`).
  final Color? color;

  /// Accent petal wash and outline color.
  ///
  /// Defaults to `color.withValues(alpha: 0.72)`.
  final Color? accentColor;

  /// Gilded stamen highlight color.
  ///
  /// Defaults to antique leaf gold (`#C9A227`).
  final Color? stamenColor;

  /// Optional stroke thickness override in `24x24` viewBox coordinates.
  final double? strokeWidth;

  /// Botanical drawing progress in `0.0..1.0`.
  final double growthProgress;

  /// Optional accessibility label for screen readers.
  final String? semanticLabel;

  static const Color _defaultStemColor = Color(0xFF2D5016);
  static const Color _defaultStamenColor = Color(0xFFC9A227);

  @override
  Widget build(BuildContext context) {
    final effectiveColor =
        color ?? DefaultTextStyle.of(context).style.color ?? _defaultStemColor;
    final effectiveAccent = accentColor ?? effectiveColor.withValues(alpha: 0.72);
    final effectiveStamen = stamenColor ?? _defaultStamenColor;
    final effectiveStrokeWidth = strokeWidth ?? ShioriGlyph.defaultStrokeWidth;
    final textDirection =
        Directionality.maybeOf(context) ?? TextDirection.ltr;

    return Semantics(
      label: semanticLabel,
      image: semanticLabel != null,
      excludeSemantics: semanticLabel == null,
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: ShioriGlyphPainter(
            glyph: glyph,
            stemColor: effectiveColor,
            petalColor: effectiveAccent,
            stamenColor: effectiveStamen,
            strokeWidth: effectiveStrokeWidth,
            growthProgress: growthProgress,
            textDirection: textDirection,
          ),
        ),
      ),
    );
  }
}
