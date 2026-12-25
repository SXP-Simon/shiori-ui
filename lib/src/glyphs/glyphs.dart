import 'dart:math' as math;

import 'glyph.dart';

/// Handcrafted catalog of 44 Art Nouveau botanical and atelier glyphs designed
/// on a `24x24` coordinate grid with balanced margins (`2..22`).
abstract final class ShioriGlyphs {
  // ---------------------------------------------------------------------------
  // 1–4. Tendril Arrows
  // ---------------------------------------------------------------------------

  /// Sweeping S-curved right arrow terminating in a curled tendril and leaf
  /// arrowhead.
  static const ShioriGlyph tendrilArrowRight = ShioriGlyph(
    name: 'tendrilArrowRight',
    category: 'navigation',
    matchTextDirection: true,
    segments: <ShioriGlyphSegment>[
      ShioriGlyphCubic(3.4, 13.2, 7.6, 9.8, 12.8, 14.0, 18.4, 12.0),
      ShioriGlyphCubic(
        8.0,
        11.6,
        5.8,
        13.8,
        5.4,
        16.8,
        7.8,
        16.6,
        strokeWidthScale: 0.78,
      ),
      ShioriGlyphLeaf(
        13.8,
        12.0,
        21.0,
        12.0,
        6.4,
        fillAlpha: 0.28,
        strokeWidthScale: 0.96,
      ),
      ShioriGlyphCircle(
        8.4,
        16.4,
        0.9,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
      ShioriGlyphCircle(
        17.6,
        12.0,
        0.68,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
    ],
  );

  /// Sweeping S-curved left arrow terminating in a curled tendril and leaf
  /// arrowhead.
  static const ShioriGlyph tendrilArrowLeft = ShioriGlyph(
    name: 'tendrilArrowLeft',
    category: 'navigation',
    matchTextDirection: true,
    segments: <ShioriGlyphSegment>[
      ShioriGlyphCubic(20.6, 13.2, 16.4, 9.8, 11.2, 14.0, 5.6, 12.0),
      ShioriGlyphCubic(
        16.0,
        11.6,
        18.2,
        13.8,
        18.6,
        16.8,
        16.2,
        16.6,
        strokeWidthScale: 0.78,
      ),
      ShioriGlyphLeaf(
        10.2,
        12.0,
        3.0,
        12.0,
        6.4,
        fillAlpha: 0.28,
        strokeWidthScale: 0.96,
      ),
      ShioriGlyphCircle(
        15.6,
        16.4,
        0.9,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
      ShioriGlyphCircle(
        6.4,
        12.0,
        0.68,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
    ],
  );

  /// Sweeping S-curved upward arrow with a curling stem tendril and leaf tip.
  static const ShioriGlyph tendrilArrowUp = ShioriGlyph(
    name: 'tendrilArrowUp',
    category: 'navigation',
    segments: <ShioriGlyphSegment>[
      ShioriGlyphCubic(13.2, 20.6, 9.8, 16.4, 14.0, 11.2, 12.0, 5.6),
      ShioriGlyphCubic(
        11.6,
        16.0,
        13.8,
        18.2,
        16.8,
        18.6,
        16.6,
        16.2,
        strokeWidthScale: 0.78,
      ),
      ShioriGlyphLeaf(
        12.0,
        10.2,
        12.0,
        3.0,
        6.4,
        fillAlpha: 0.28,
        strokeWidthScale: 0.96,
      ),
      ShioriGlyphCircle(
        16.4,
        15.6,
        0.9,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
      ShioriGlyphCircle(
        12.0,
        6.4,
        0.68,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
    ],
  );

  /// Sweeping S-curved downward arrow with a curling stem tendril and leaf tip.
  static const ShioriGlyph tendrilArrowDown = ShioriGlyph(
    name: 'tendrilArrowDown',
    category: 'navigation',
    segments: <ShioriGlyphSegment>[
      ShioriGlyphCubic(10.8, 3.4, 14.2, 7.6, 10.0, 12.8, 12.0, 18.4),
      ShioriGlyphCubic(
        12.4,
        8.0,
        10.2,
        5.8,
        7.2,
        5.4,
        7.4,
        7.8,
        strokeWidthScale: 0.78,
      ),
      ShioriGlyphLeaf(
        12.0,
        13.8,
        12.0,
        21.0,
        6.4,
        fillAlpha: 0.28,
        strokeWidthScale: 0.96,
      ),
      ShioriGlyphCircle(
        7.6,
        8.4,
        0.9,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
      ShioriGlyphCircle(
        12.0,
        17.6,
        0.68,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
    ],
  );

  // ---------------------------------------------------------------------------
  // 5–8. Petal Chevrons
  // ---------------------------------------------------------------------------

  /// Curved petal-arc chevron pointing left.
  static const ShioriGlyph chevronLeft = ShioriGlyph(
    name: 'chevronLeft',
    category: 'navigation',
    matchTextDirection: true,
    segments: <ShioriGlyphSegment>[
      ShioriGlyphCurvePath(
        <ShioriGlyphCmd>[
          ShioriMoveTo(15.6, 4.8),
          ShioriQuadTo(12.2, 8.6, 7.4, 12.0),
          ShioriQuadTo(12.2, 15.4, 15.6, 19.2),
          ShioriQuadTo(12.8, 14.0, 10.8, 12.0),
          ShioriQuadTo(12.8, 10.0, 15.6, 4.8),
          ShioriClosePath(),
        ],
        role: ShioriGlyphLayerRole.petal,
        filled: true,
        fillAlpha: 0.22,
        strokeWidthScale: 0.72,
      ),
      ShioriGlyphQuad(15.6, 4.8, 12.0, 8.8, 7.4, 12.0, strokeWidthScale: 1.05),
      ShioriGlyphQuad(7.4, 12.0, 12.0, 15.2, 15.6, 19.2, strokeWidthScale: 1.05),
      ShioriGlyphCircle(
        11.2,
        12.0,
        0.85,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
    ],
  );

  /// Curved petal-arc chevron pointing right.
  static const ShioriGlyph chevronRight = ShioriGlyph(
    name: 'chevronRight',
    category: 'navigation',
    matchTextDirection: true,
    segments: <ShioriGlyphSegment>[
      ShioriGlyphCurvePath(
        <ShioriGlyphCmd>[
          ShioriMoveTo(8.4, 4.8),
          ShioriQuadTo(11.8, 8.6, 16.6, 12.0),
          ShioriQuadTo(11.8, 15.4, 8.4, 19.2),
          ShioriQuadTo(11.2, 14.0, 13.2, 12.0),
          ShioriQuadTo(11.2, 10.0, 8.4, 4.8),
          ShioriClosePath(),
        ],
        role: ShioriGlyphLayerRole.petal,
        filled: true,
        fillAlpha: 0.22,
        strokeWidthScale: 0.72,
      ),
      ShioriGlyphQuad(8.4, 4.8, 12.0, 8.8, 16.6, 12.0, strokeWidthScale: 1.05),
      ShioriGlyphQuad(16.6, 12.0, 12.0, 15.2, 8.4, 19.2, strokeWidthScale: 1.05),
      ShioriGlyphCircle(
        12.8,
        12.0,
        0.85,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
    ],
  );

  /// Curved petal-arc chevron pointing down.
  static const ShioriGlyph chevronDown = ShioriGlyph(
    name: 'chevronDown',
    category: 'navigation',
    segments: <ShioriGlyphSegment>[
      ShioriGlyphCurvePath(
        <ShioriGlyphCmd>[
          ShioriMoveTo(4.8, 8.4),
          ShioriQuadTo(8.6, 11.8, 12.0, 16.6),
          ShioriQuadTo(15.4, 11.8, 19.2, 8.4),
          ShioriQuadTo(14.0, 11.2, 12.0, 13.2),
          ShioriQuadTo(10.0, 11.2, 4.8, 8.4),
          ShioriClosePath(),
        ],
        role: ShioriGlyphLayerRole.petal,
        filled: true,
        fillAlpha: 0.22,
        strokeWidthScale: 0.72,
      ),
      ShioriGlyphQuad(4.8, 8.4, 8.8, 12.0, 12.0, 16.6, strokeWidthScale: 1.05),
      ShioriGlyphQuad(12.0, 16.6, 15.2, 12.0, 19.2, 8.4, strokeWidthScale: 1.05),
      ShioriGlyphCircle(
        12.0,
        12.8,
        0.85,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
    ],
  );

  /// Curved petal-arc chevron pointing up.
  static const ShioriGlyph chevronUp = ShioriGlyph(
    name: 'chevronUp',
    category: 'navigation',
    segments: <ShioriGlyphSegment>[
      ShioriGlyphCurvePath(
        <ShioriGlyphCmd>[
          ShioriMoveTo(4.8, 15.6),
          ShioriQuadTo(8.6, 12.2, 12.0, 7.4),
          ShioriQuadTo(15.4, 12.2, 19.2, 15.6),
          ShioriQuadTo(14.0, 12.8, 12.0, 10.8),
          ShioriQuadTo(10.0, 12.8, 4.8, 15.6),
          ShioriClosePath(),
        ],
        role: ShioriGlyphLayerRole.petal,
        filled: true,
        fillAlpha: 0.22,
        strokeWidthScale: 0.72,
      ),
      ShioriGlyphQuad(4.8, 15.6, 8.8, 12.0, 12.0, 7.4, strokeWidthScale: 1.05),
      ShioriGlyphQuad(12.0, 7.4, 15.2, 12.0, 19.2, 15.6, strokeWidthScale: 1.05),
      ShioriGlyphCircle(
        12.0,
        11.2,
        0.85,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
    ],
  );

  // ---------------------------------------------------------------------------
  // 9–15. Flora & Botanical Motifs
  // ---------------------------------------------------------------------------

  /// Classic Art Nouveau iris lily / fleur-de-lis with arching lateral petals
  /// and gilded stamens.
  static const ShioriGlyph lily = ShioriGlyph(
    name: 'lily',
    segments: <ShioriGlyphSegment>[
      ShioriGlyphCubic(12.0, 15.4, 12.2, 17.8, 11.6, 19.6, 12.0, 21.2),
      ShioriGlyphPetal(
        12.0,
        15.6,
        12.6,
        4.8,
        -math.pi / 2,
        pointedness: 0.80,
        fillAlpha: 0.28,
        strokeWidthScale: 0.94,
      ),
      ShioriGlyphCurvePath(
        <ShioriGlyphCmd>[
          ShioriMoveTo(11.4, 15.4),
          ShioriCubicTo(8.8, 11.6, 5.4, 9.2, 4.4, 11.4),
          ShioriCubicTo(3.6, 13.0, 5.2, 14.4, 6.2, 13.4),
          ShioriCubicTo(6.6, 12.6, 8.2, 13.2, 10.6, 15.8),
          ShioriClosePath(),
        ],
        role: ShioriGlyphLayerRole.petal,
        filled: true,
        fillAlpha: 0.24,
        strokeWidthScale: 0.90,
      ),
      ShioriGlyphCurvePath(
        <ShioriGlyphCmd>[
          ShioriMoveTo(12.6, 15.4),
          ShioriCubicTo(15.2, 11.6, 18.6, 9.2, 19.6, 11.4),
          ShioriCubicTo(20.4, 13.0, 18.8, 14.4, 17.8, 13.4),
          ShioriCubicTo(17.4, 12.6, 15.8, 13.2, 13.4, 15.8),
          ShioriClosePath(),
        ],
        role: ShioriGlyphLayerRole.petal,
        filled: true,
        fillAlpha: 0.24,
        strokeWidthScale: 0.90,
      ),
      ShioriGlyphQuad(7.8, 16.0, 12.0, 14.8, 16.2, 16.0),
      ShioriGlyphCubic(
        10.2,
        15.6,
        9.4,
        17.4,
        8.6,
        18.2,
        7.6,
        18.4,
        strokeWidthScale: 0.80,
      ),
      ShioriGlyphCubic(
        13.8,
        15.6,
        14.6,
        17.4,
        15.4,
        18.2,
        16.4,
        18.4,
        strokeWidthScale: 0.80,
      ),
      ShioriGlyphCircle(
        9.4,
        8.4,
        0.78,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
      ShioriGlyphCircle(
        14.6,
        8.4,
        0.78,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
      ShioriGlyphCircle(
        12.0,
        15.6,
        0.85,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
    ],
  );

  /// Cascading hanging clusters of wisteria blossoms beneath an arched vine.
  static const ShioriGlyph wisteria = ShioriGlyph(
    name: 'wisteria',
    segments: <ShioriGlyphSegment>[
      ShioriGlyphCubic(3.2, 6.4, 8.2, 3.6, 15.2, 3.4, 20.8, 6.0),
      ShioriGlyphLeaf(
        5.8,
        5.2,
        3.2,
        9.0,
        3.2,
        curvature: 0.16,
        fillAlpha: 0.28,
        strokeWidthScale: 0.72,
      ),
      ShioriGlyphLine(8.2, 4.8, 8.2, 13.6, strokeWidthScale: 0.72),
      ShioriGlyphLine(12.2, 4.0, 12.2, 18.2, strokeWidthScale: 0.76),
      ShioriGlyphLine(16.6, 4.6, 16.6, 14.8, strokeWidthScale: 0.72),
      // Left cluster
      ShioriGlyphOval(
        7.3,
        8.0,
        1.5,
        1.9,
        rotation: 0.25,
        role: ShioriGlyphLayerRole.petal,
        filled: true,
        fillAlpha: 0.28,
        strokeWidthScale: 0.76,
      ),
      ShioriGlyphOval(
        9.0,
        9.8,
        1.4,
        1.75,
        rotation: -0.25,
        role: ShioriGlyphLayerRole.petal,
        filled: true,
        fillAlpha: 0.28,
        strokeWidthScale: 0.76,
      ),
      ShioriGlyphOval(
        7.6,
        12.0,
        1.2,
        1.5,
        rotation: 0.2,
        role: ShioriGlyphLayerRole.petal,
        filled: true,
        fillAlpha: 0.26,
        strokeWidthScale: 0.72,
      ),
      // Center cluster
      ShioriGlyphOval(
        11.2,
        7.4,
        1.65,
        2.05,
        rotation: 0.24,
        role: ShioriGlyphLayerRole.petal,
        filled: true,
        fillAlpha: 0.30,
        strokeWidthScale: 0.76,
      ),
      ShioriGlyphOval(
        13.2,
        9.4,
        1.6,
        2.0,
        rotation: -0.22,
        role: ShioriGlyphLayerRole.petal,
        filled: true,
        fillAlpha: 0.30,
        strokeWidthScale: 0.76,
      ),
      ShioriGlyphOval(
        11.4,
        12.0,
        1.45,
        1.8,
        rotation: 0.2,
        role: ShioriGlyphLayerRole.petal,
        filled: true,
        fillAlpha: 0.28,
        strokeWidthScale: 0.74,
      ),
      ShioriGlyphOval(
        13.0,
        14.6,
        1.25,
        1.6,
        rotation: -0.18,
        role: ShioriGlyphLayerRole.petal,
        filled: true,
        fillAlpha: 0.26,
        strokeWidthScale: 0.72,
      ),
      ShioriGlyphOval(
        12.1,
        17.4,
        1.05,
        1.35,
        role: ShioriGlyphLayerRole.petal,
        filled: true,
        fillAlpha: 0.24,
        strokeWidthScale: 0.70,
      ),
      // Right cluster
      ShioriGlyphOval(
        15.6,
        8.2,
        1.5,
        1.9,
        rotation: 0.22,
        role: ShioriGlyphLayerRole.petal,
        filled: true,
        fillAlpha: 0.28,
        strokeWidthScale: 0.76,
      ),
      ShioriGlyphOval(
        17.4,
        10.6,
        1.35,
        1.75,
        rotation: -0.22,
        role: ShioriGlyphLayerRole.petal,
        filled: true,
        fillAlpha: 0.26,
        strokeWidthScale: 0.74,
      ),
      ShioriGlyphOval(
        16.1,
        13.2,
        1.15,
        1.45,
        rotation: 0.18,
        role: ShioriGlyphLayerRole.petal,
        filled: true,
        fillAlpha: 0.24,
        strokeWidthScale: 0.70,
      ),
      // Gilded tip buds
      ShioriGlyphCircle(
        8.2,
        14.8,
        0.72,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
      ShioriGlyphCircle(
        12.2,
        20.2,
        0.86,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
      ShioriGlyphCircle(
        16.6,
        16.0,
        0.72,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
    ],
  );

  /// Heart-lobed trailing ivy leaf with branching botanical veins.
  static const ShioriGlyph ivyLeaf = ShioriGlyph(
    name: 'ivyLeaf',
    segments: <ShioriGlyphSegment>[
      ShioriGlyphCurvePath(
        <ShioriGlyphCmd>[
          ShioriMoveTo(12.0, 3.0),
          ShioriCubicTo(13.6, 6.2, 16.0, 7.6, 19.6, 8.8),
          ShioriCubicTo(17.6, 11.4, 17.6, 13.4, 18.8, 15.6),
          ShioriCubicTo(15.6, 17.2, 13.6, 16.6, 12.0, 15.2),
          ShioriCubicTo(10.4, 16.6, 8.4, 17.2, 5.2, 15.6),
          ShioriCubicTo(6.4, 13.4, 6.4, 11.4, 4.4, 8.8),
          ShioriCubicTo(8.0, 7.6, 10.4, 6.2, 12.0, 3.0),
          ShioriClosePath(),
        ],
        role: ShioriGlyphLayerRole.petal,
        filled: true,
        fillAlpha: 0.25,
        strokeWidthScale: 0.96,
      ),
      ShioriGlyphCubic(12.0, 15.2, 11.4, 17.8, 12.6, 19.6, 11.2, 21.4),
      ShioriGlyphLine(12.0, 15.2, 12.0, 6.8, strokeWidthScale: 0.72),
      ShioriGlyphQuad(12.0, 14.0, 14.6, 11.8, 17.2, 10.0, strokeWidthScale: 0.66),
      ShioriGlyphQuad(12.0, 14.0, 9.4, 11.8, 6.8, 10.0, strokeWidthScale: 0.66),
      ShioriGlyphCircle(
        12.0,
        15.0,
        0.72,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
    ],
  );

  /// Symmetric six-petal Art Nouveau rosette flower with a gilded center.
  static const ShioriGlyph blossomRosette = ShioriGlyph(
    name: 'blossomRosette',
    segments: <ShioriGlyphSegment>[
      ShioriGlyphPetal(12.0, 12.0, 8.8, 4.2, -math.pi / 2, pointedness: 0.56),
      ShioriGlyphPetal(12.0, 12.0, 8.8, 4.2, -math.pi / 6, pointedness: 0.56),
      ShioriGlyphPetal(12.0, 12.0, 8.8, 4.2, math.pi / 6, pointedness: 0.56),
      ShioriGlyphPetal(12.0, 12.0, 8.8, 4.2, math.pi / 2, pointedness: 0.56),
      ShioriGlyphPetal(
        12.0,
        12.0,
        8.8,
        4.2,
        5 * math.pi / 6,
        pointedness: 0.56,
      ),
      ShioriGlyphPetal(
        12.0,
        12.0,
        8.8,
        4.2,
        -5 * math.pi / 6,
        pointedness: 0.56,
      ),
      ShioriGlyphCircle(
        12.0,
        12.0,
        2.9,
        filled: true,
        fillAlpha: 0.14,
        strokeWidthScale: 0.88,
      ),
      ShioriGlyphCircle(
        12.0,
        12.0,
        1.3,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
      ShioriGlyphCircle(
        14.9,
        7.0,
        0.58,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
      ShioriGlyphCircle(
        17.8,
        12.0,
        0.58,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
      ShioriGlyphCircle(
        14.9,
        17.0,
        0.58,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
      ShioriGlyphCircle(
        9.1,
        17.0,
        0.58,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
      ShioriGlyphCircle(
        6.2,
        12.0,
        0.58,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
      ShioriGlyphCircle(
        9.1,
        7.0,
        0.58,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
    ],
  );

  /// Two tender arching cotyledon leaves rising from a gentle soil mound.
  static const ShioriGlyph sprout = ShioriGlyph(
    name: 'sprout',
    segments: <ShioriGlyphSegment>[
      ShioriGlyphQuad(4.2, 20.2, 12.0, 17.6, 19.8, 20.2),
      ShioriGlyphCubic(12.0, 18.8, 12.6, 15.2, 11.4, 12.6, 12.0, 9.6),
      ShioriGlyphLeaf(
        11.8,
        13.2,
        4.0,
        8.6,
        5.2,
        curvature: 0.14,
        includeVein: true,
        fillAlpha: 0.28,
        strokeWidthScale: 0.90,
      ),
      ShioriGlyphLeaf(
        12.2,
        11.6,
        20.2,
        6.8,
        5.4,
        curvature: -0.14,
        includeVein: true,
        fillAlpha: 0.28,
        strokeWidthScale: 0.90,
      ),
      ShioriGlyphCircle(
        12.0,
        5.6,
        1.0,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
    ],
  );

  /// Botanical oak acorn with a cross-hatched dome cap and woody stem.
  static const ShioriGlyph acorn = ShioriGlyph(
    name: 'acorn',
    segments: <ShioriGlyphSegment>[
      ShioriGlyphCubic(12.0, 6.2, 12.0, 4.4, 13.0, 3.2, 14.4, 3.2),
      // Smooth nut body
      ShioriGlyphCurvePath(
        <ShioriGlyphCmd>[
          ShioriMoveTo(7.4, 10.6),
          ShioriCubicTo(6.8, 15.2, 8.8, 18.8, 12.0, 20.8),
          ShioriCubicTo(15.2, 18.8, 17.2, 15.2, 16.6, 10.6),
          ShioriClosePath(),
        ],
        role: ShioriGlyphLayerRole.petal,
        filled: true,
        fillAlpha: 0.24,
        strokeWidthScale: 0.96,
      ),
      // Dome cap
      ShioriGlyphCurvePath(
        <ShioriGlyphCmd>[
          ShioriMoveTo(5.6, 10.6),
          ShioriCubicTo(5.6, 6.2, 8.4, 5.2, 12.0, 5.2),
          ShioriCubicTo(15.6, 5.2, 18.4, 6.2, 18.4, 10.6),
          ShioriQuadTo(12.0, 12.0, 5.6, 10.6),
          ShioriClosePath(),
        ],
        filled: true,
        fillAlpha: 0.16,
        strokeWidthScale: 0.96,
      ),
      // Cross-hatch cap lines
      ShioriGlyphLine(8.2, 6.6, 11.4, 10.8, strokeWidthScale: 0.62),
      ShioriGlyphLine(11.6, 5.8, 15.2, 10.6, strokeWidthScale: 0.62),
      ShioriGlyphLine(15.8, 6.6, 12.6, 10.8, strokeWidthScale: 0.62),
      ShioriGlyphLine(12.4, 5.8, 8.8, 10.6, strokeWidthScale: 0.62),
      // Specular sheen and apex glint
      ShioriGlyphCubic(
        10.2,
        13.2,
        9.8,
        15.0,
        10.4,
        16.4,
        11.2,
        17.4,
        role: ShioriGlyphLayerRole.stamen,
        strokeWidthScale: 0.72,
      ),
      ShioriGlyphCircle(
        12.0,
        20.9,
        0.65,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
    ],
  );

  /// Layered sacred lotus petals rising above delicate water ripples.
  static const ShioriGlyph lotus = ShioriGlyph(
    name: 'lotus',
    segments: <ShioriGlyphSegment>[
      ShioriGlyphWave(
        3.6,
        20.4,
        18.6,
        0.85,
        2.0,
        strokeWidthScale: 0.84,
      ),
      ShioriGlyphWave(
        6.6,
        17.4,
        21.0,
        0.62,
        1.5,
        phase: 0.8,
        strokeWidthScale: 0.72,
      ),
      // Outer reclining petals
      ShioriGlyphPetal(
        12.0,
        16.8,
        9.2,
        4.4,
        -math.pi / 2 - 1.02,
        pointedness: 0.72,
        fillAlpha: 0.18,
        strokeWidthScale: 0.88,
      ),
      ShioriGlyphPetal(
        12.0,
        16.8,
        9.2,
        4.4,
        -math.pi / 2 + 1.02,
        pointedness: 0.72,
        fillAlpha: 0.18,
        strokeWidthScale: 0.88,
      ),
      // Mid petals
      ShioriGlyphPetal(
        12.0,
        16.6,
        10.8,
        4.6,
        -math.pi / 2 - 0.50,
        pointedness: 0.76,
        fillAlpha: 0.24,
        strokeWidthScale: 0.92,
      ),
      ShioriGlyphPetal(
        12.0,
        16.6,
        10.8,
        4.6,
        -math.pi / 2 + 0.50,
        pointedness: 0.76,
        fillAlpha: 0.24,
        strokeWidthScale: 0.92,
      ),
      // Central upright petal
      ShioriGlyphPetal(
        12.0,
        16.6,
        12.6,
        5.0,
        -math.pi / 2,
        pointedness: 0.78,
        fillAlpha: 0.30,
        strokeWidthScale: 0.96,
      ),
      // Gilded stamen beads
      ShioriGlyphCircle(
        12.0,
        14.6,
        0.82,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
      ShioriGlyphCircle(
        9.8,
        15.6,
        0.62,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
      ShioriGlyphCircle(
        14.2,
        15.6,
        0.62,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
    ],
  );

  // ---------------------------------------------------------------------------
  // 16–23. Atelier & Manuscript Implements
  // ---------------------------------------------------------------------------

  /// Graceful S-curved peacock feather crowned by a concentric ocellus eye.
  static const ShioriGlyph peacockFeather = ShioriGlyph(
    name: 'peacockFeather',
    category: 'atelier',
    segments: <ShioriGlyphSegment>[
      ShioriGlyphOval(
        15.2,
        8.6,
        4.8,
        6.0,
        rotation: 0.66,
        role: ShioriGlyphLayerRole.petal,
        filled: true,
        fillAlpha: 0.22,
        strokeWidthScale: 0.88,
      ),
      ShioriGlyphOval(
        15.5,
        8.2,
        2.7,
        3.5,
        rotation: 0.66,
        fillAlpha: 0.14,
        strokeWidthScale: 0.84,
      ),
      ShioriGlyphOval(
        15.8,
        7.9,
        1.25,
        1.65,
        rotation: 0.66,
        role: ShioriGlyphLayerRole.petal,
        filled: true,
        fillAlpha: 0.56,
        strokeWidthScale: 0.70,
      ),
      ShioriGlyphCubic(5.0, 21.4, 8.2, 16.4, 11.4, 14.0, 14.8, 9.6),
      // Delicate fanning barbules
      ShioriGlyphQuad(10.0, 15.2, 7.6, 13.4, 6.2, 11.2, strokeWidthScale: 0.66),
      ShioriGlyphQuad(11.6, 13.8, 9.2, 11.4, 8.0, 9.0, strokeWidthScale: 0.66),
      ShioriGlyphQuad(11.2, 14.6, 13.6, 15.2, 16.2, 14.8, strokeWidthScale: 0.66),
      ShioriGlyphQuad(12.6, 13.2, 15.6, 13.6, 18.0, 12.6, strokeWidthScale: 0.66),
      ShioriGlyphCircle(
        16.6,
        6.8,
        0.72,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
      ShioriGlyphCircle(
        13.8,
        9.4,
        0.52,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
    ],
  );

  /// Sweeping calligraphy feather quill with beveled nib and ink slit.
  static const ShioriGlyph quill = ShioriGlyph(
    name: 'quill',
    category: 'atelier',
    segments: <ShioriGlyphSegment>[
      ShioriGlyphCurvePath(
        <ShioriGlyphCmd>[
          ShioriMoveTo(8.0, 16.0),
          ShioriCubicTo(8.0, 9.2, 12.8, 4.4, 19.8, 3.4),
          ShioriCubicTo(18.8, 9.4, 15.2, 13.8, 9.2, 15.8),
          ShioriLineTo(12.2, 12.2),
          ShioriMoveTo(10.8, 13.2),
          ShioriLineTo(8.0, 16.0),
        ],
        role: ShioriGlyphLayerRole.petal,
        filled: true,
        fillAlpha: 0.24,
        strokeWidthScale: 0.90,
      ),
      ShioriGlyphCubic(
        18.0,
        5.0,
        12.4,
        9.6,
        8.6,
        14.6,
        4.2,
        20.6,
        strokeWidthScale: 1.02,
      ),
      ShioriGlyphQuad(4.2, 20.6, 6.8, 19.6, 8.6, 16.8, strokeWidthScale: 0.84),
      ShioriGlyphQuad(4.2, 20.6, 4.8, 17.6, 7.6, 15.4, strokeWidthScale: 0.84),
      ShioriGlyphLine(13.6, 6.4, 14.0, 9.2, strokeWidthScale: 0.62),
      ShioriGlyphLine(16.0, 5.4, 16.4, 7.6, strokeWidthScale: 0.62),
      ShioriGlyphCircle(
        4.8,
        20.2,
        0.72,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
    ],
  );

  /// Faceted apothecary inkwell bottle with cork stopper and wavy ink level.
  static const ShioriGlyph inkwell = ShioriGlyph(
    name: 'inkwell',
    category: 'atelier',
    segments: <ShioriGlyphSegment>[
      // Lower ink fill
      ShioriGlyphCurvePath(
        <ShioriGlyphCmd>[
          ShioriMoveTo(6.2, 15.0),
          ShioriQuadTo(9.0, 13.8, 12.0, 15.0),
          ShioriQuadTo(15.0, 16.2, 17.8, 15.0),
          ShioriLineTo(17.4, 19.6),
          ShioriLineTo(6.6, 19.6),
          ShioriClosePath(),
        ],
        role: ShioriGlyphLayerRole.petal,
        filled: true,
        fillAlpha: 0.28,
        strokeWidthScale: 0.68,
      ),
      // Bottle silhouette
      ShioriGlyphCurvePath(
        <ShioriGlyphCmd>[
          ShioriMoveTo(9.4, 7.8),
          ShioriLineTo(14.6, 7.8),
          ShioriLineTo(14.4, 10.6),
          ShioriCubicTo(16.6, 11.4, 18.2, 13.0, 18.2, 15.4),
          ShioriLineTo(17.8, 19.2),
          ShioriQuadTo(17.6, 20.4, 16.2, 20.4),
          ShioriLineTo(7.8, 20.4),
          ShioriQuadTo(6.4, 20.4, 6.2, 19.2),
          ShioriLineTo(5.8, 15.4),
          ShioriCubicTo(5.8, 13.0, 7.4, 11.4, 9.6, 10.6),
          ShioriClosePath(),
        ],
        strokeWidthScale: 0.96,
      ),
      // Cork stopper crest
      ShioriGlyphCurvePath(
        <ShioriGlyphCmd>[
          ShioriMoveTo(9.6, 7.6),
          ShioriLineTo(9.8, 4.6),
          ShioriQuadTo(12.0, 3.0, 14.2, 4.6),
          ShioriLineTo(14.4, 7.6),
        ],
        filled: true,
        fillAlpha: 0.14,
        strokeWidthScale: 0.88,
      ),
      ShioriGlyphLine(
        8.6,
        9.4,
        15.4,
        9.4,
        role: ShioriGlyphLayerRole.stamen,
        strokeWidthScale: 0.82,
      ),
      ShioriGlyphCircle(
        10.0,
        16.8,
        0.72,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
    ],
  );

  /// Ornate notched ribbon bookmark featuring an embossed lily and tassel.
  static const ShioriGlyph shioriBookmark = ShioriGlyph(
    name: 'shioriBookmark',
    category: 'atelier',
    segments: <ShioriGlyphSegment>[
      ShioriGlyphCurvePath(
        <ShioriGlyphCmd>[
          ShioriMoveTo(7.0, 4.2),
          ShioriQuadTo(12.0, 2.8, 17.0, 4.2),
          ShioriLineTo(17.0, 18.6),
          ShioriLineTo(12.0, 14.8),
          ShioriLineTo(7.0, 18.6),
          ShioriClosePath(),
        ],
        role: ShioriGlyphLayerRole.petal,
        filled: true,
        fillAlpha: 0.24,
        strokeWidthScale: 0.98,
      ),
      // Tiny lily emblem inside ribbon
      ShioriGlyphPetal(
        12.0,
        12.0,
        4.6,
        2.2,
        -math.pi / 2,
        pointedness: 0.78,
        strokeWidthScale: 0.70,
      ),
      ShioriGlyphQuad(12.0, 12.0, 9.6, 10.6, 9.4, 9.2, strokeWidthScale: 0.68),
      ShioriGlyphQuad(12.0, 12.0, 14.4, 10.6, 14.6, 9.2, strokeWidthScale: 0.68),
      // Tassel cord & gilded bead
      ShioriGlyphLine(12.0, 15.0, 12.0, 19.6, strokeWidthScale: 0.80),
      ShioriGlyphPetal(
        12.0,
        19.0,
        2.6,
        2.0,
        math.pi / 2,
        pointedness: 0.45,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        fillAlpha: 0.92,
        strokeWidthScale: 0.62,
      ),
      ShioriGlyphCircle(
        12.0,
        5.8,
        0.65,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
    ],
  );

  /// Rolled illuminated parchment scroll with delicate calligraphy lines.
  static const ShioriGlyph manuscriptScroll = ShioriGlyph(
    name: 'manuscriptScroll',
    category: 'atelier',
    segments: <ShioriGlyphSegment>[
      ShioriGlyphCurvePath(
        <ShioriGlyphCmd>[
          ShioriMoveTo(5.8, 6.2),
          ShioriLineTo(18.2, 6.2),
          ShioriCubicTo(17.8, 10.6, 18.6, 13.8, 18.2, 17.8),
          ShioriLineTo(5.8, 17.8),
          ShioriCubicTo(6.2, 13.8, 5.4, 10.6, 5.8, 6.2),
          ShioriClosePath(),
        ],
        role: ShioriGlyphLayerRole.petal,
        filled: true,
        fillAlpha: 0.20,
        strokeWidthScale: 0.92,
      ),
      // Top scroll roll
      ShioriGlyphCurvePath(
        <ShioriGlyphCmd>[
          ShioriMoveTo(4.0, 6.2),
          ShioriLineTo(20.0, 6.2),
          ShioriCubicTo(21.0, 6.2, 21.0, 3.6, 19.6, 3.6),
          ShioriLineTo(4.4, 3.6),
          ShioriCubicTo(3.0, 3.6, 3.0, 6.2, 4.0, 6.2),
          ShioriClosePath(),
        ],
        filled: true,
        fillAlpha: 0.12,
        strokeWidthScale: 0.92,
      ),
      // Bottom scroll roll
      ShioriGlyphCurvePath(
        <ShioriGlyphCmd>[
          ShioriMoveTo(4.0, 20.4),
          ShioriLineTo(20.0, 20.4),
          ShioriCubicTo(21.0, 20.4, 21.0, 17.8, 19.6, 17.8),
          ShioriLineTo(4.4, 17.8),
          ShioriCubicTo(3.0, 17.8, 3.0, 20.4, 4.0, 20.4),
          ShioriClosePath(),
        ],
        filled: true,
        fillAlpha: 0.12,
        strokeWidthScale: 0.92,
      ),
      // Undulating manuscript script
      ShioriGlyphWave(
        8.0,
        15.8,
        9.4,
        0.42,
        2.0,
        strokeWidthScale: 0.72,
      ),
      ShioriGlyphWave(
        8.0,
        15.0,
        12.2,
        0.42,
        2.0,
        phase: 0.9,
        strokeWidthScale: 0.72,
      ),
      ShioriGlyphWave(
        8.0,
        12.8,
        15.0,
        0.38,
        1.5,
        strokeWidthScale: 0.72,
      ),
      ShioriGlyphCircle(
        15.0,
        15.2,
        0.92,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
    ],
  );

  /// Scalloped circular wax seal medallion with embossed rosette and ribbon
  /// tails.
  static const ShioriGlyph waxSeal = ShioriGlyph(
    name: 'waxSeal',
    category: 'atelier',
    segments: <ShioriGlyphSegment>[
      ShioriGlyphPolyline(
        <double>[9.2, 14.8, 7.6, 21.0, 10.2, 19.2, 12.0, 21.0],
        role: ShioriGlyphLayerRole.petal,
        filled: true,
        fillAlpha: 0.18,
        strokeWidthScale: 0.84,
      ),
      ShioriGlyphPolyline(
        <double>[14.8, 14.8, 16.4, 21.0, 13.8, 19.2, 12.0, 21.0],
        role: ShioriGlyphLayerRole.petal,
        filled: true,
        fillAlpha: 0.18,
        strokeWidthScale: 0.84,
      ),
      ShioriGlyphCurvePath(
        <ShioriGlyphCmd>[
          ShioriMoveTo(17.6, 10.4),
          ShioriQuadTo(18.8, 13.2, 16.0, 14.4),
          ShioriQuadTo(14.8, 17.2, 12.0, 16.0),
          ShioriQuadTo(9.2, 17.2, 8.0, 14.4),
          ShioriQuadTo(5.2, 13.2, 6.4, 10.4),
          ShioriQuadTo(5.2, 7.6, 8.0, 6.4),
          ShioriQuadTo(9.2, 3.6, 12.0, 4.8),
          ShioriQuadTo(14.8, 3.6, 16.0, 6.4),
          ShioriQuadTo(18.8, 7.6, 17.6, 10.4),
          ShioriClosePath(),
        ],
        role: ShioriGlyphLayerRole.petal,
        filled: true,
        fillAlpha: 0.28,
        strokeWidthScale: 0.96,
      ),
      ShioriGlyphCircle(12.0, 10.4, 3.8, strokeWidthScale: 0.78),
      ShioriGlyphPetal(
        12.0,
        10.4,
        2.9,
        1.5,
        -math.pi / 2,
        pointedness: 0.55,
        strokeWidthScale: 0.62,
      ),
      ShioriGlyphPetal(
        12.0,
        10.4,
        2.9,
        1.5,
        0.0,
        pointedness: 0.55,
        strokeWidthScale: 0.62,
      ),
      ShioriGlyphPetal(
        12.0,
        10.4,
        2.9,
        1.5,
        math.pi / 2,
        pointedness: 0.55,
        strokeWidthScale: 0.62,
      ),
      ShioriGlyphPetal(
        12.0,
        10.4,
        2.9,
        1.5,
        math.pi,
        pointedness: 0.55,
        strokeWidthScale: 0.62,
      ),
      ShioriGlyphCircle(
        12.0,
        10.4,
        0.95,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
    ],
  );

  /// Organic curved artist palette with thumb hole and gilded pigment wells.
  static const ShioriGlyph palette = ShioriGlyph(
    name: 'palette',
    category: 'atelier',
    segments: <ShioriGlyphSegment>[
      ShioriGlyphCurvePath(
        <ShioriGlyphCmd>[
          ShioriMoveTo(12.0, 3.6),
          ShioriCubicTo(6.6, 3.6, 3.0, 7.8, 3.4, 12.8),
          ShioriCubicTo(3.8, 17.8, 8.2, 20.8, 13.0, 20.2),
          ShioriCubicTo(15.2, 19.9, 15.8, 18.0, 14.4, 16.4),
          ShioriCubicTo(13.2, 15.0, 14.6, 13.6, 16.8, 13.8),
          ShioriCubicTo(19.6, 14.0, 21.0, 11.8, 20.4, 9.2),
          ShioriCubicTo(19.6, 5.6, 16.2, 3.6, 12.0, 3.6),
          ShioriClosePath(),
        ],
        role: ShioriGlyphLayerRole.petal,
        filled: true,
        fillAlpha: 0.22,
        strokeWidthScale: 0.96,
      ),
      ShioriGlyphOval(16.8, 10.6, 1.5, 1.2, rotation: -0.35),
      ShioriGlyphCircle(
        8.2,
        9.4,
        1.05,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
      ShioriGlyphCircle(
        11.6,
        7.0,
        1.05,
        role: ShioriGlyphLayerRole.petal,
        filled: true,
        fillAlpha: 0.56,
        strokeWidthScale: 0.56,
      ),
      ShioriGlyphCircle(
        15.6,
        7.4,
        0.95,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
      ShioriGlyphCircle(
        7.2,
        13.2,
        1.0,
        role: ShioriGlyphLayerRole.petal,
        filled: true,
        fillAlpha: 0.56,
        strokeWidthScale: 0.56,
      ),
      ShioriGlyphCircle(
        10.0,
        16.4,
        0.95,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
    ],
  );

  /// Vintage monocle lens with curved vine handle and dew gleam.
  static const ShioriGlyph monocleSearch = ShioriGlyph(
    name: 'monocleSearch',
    category: 'atelier',
    segments: <ShioriGlyphSegment>[
      ShioriGlyphCircle(
        10.2,
        9.8,
        6.0,
        role: ShioriGlyphLayerRole.petal,
        filled: true,
        fillAlpha: 0.16,
        strokeWidthScale: 0.98,
      ),
      ShioriGlyphCircle(10.2, 9.8, 6.0, strokeWidthScale: 0.98),
      ShioriGlyphArc(
        6.2,
        5.8,
        14.2,
        13.8,
        -math.pi * 0.85,
        math.pi * 0.52,
        role: ShioriGlyphLayerRole.stamen,
        strokeWidthScale: 0.72,
      ),
      ShioriGlyphCubic(
        14.5,
        14.1,
        16.2,
        15.6,
        16.6,
        18.6,
        19.8,
        19.6,
        strokeWidthScale: 1.05,
      ),
      ShioriGlyphLeaf(
        15.8,
        15.8,
        19.8,
        14.2,
        2.8,
        curvature: 0.14,
        fillAlpha: 0.30,
        strokeWidthScale: 0.68,
      ),
      ShioriGlyphCircle(
        20.2,
        19.8,
        0.85,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
    ],
  );

  // ---------------------------------------------------------------------------
  // 24–27. Celestial & Sanctuary Motifs
  // ---------------------------------------------------------------------------

  /// Mucha-inspired rising sun disc radiating undulating golden rays.
  static const ShioriGlyph sunburst = ShioriGlyph(
    name: 'sunburst',
    category: 'celestial',
    segments: <ShioriGlyphSegment>[
      ShioriGlyphCircle(
        12.0,
        12.0,
        4.2,
        role: ShioriGlyphLayerRole.petal,
        filled: true,
        fillAlpha: 0.30,
        strokeWidthScale: 0.96,
      ),
      ShioriGlyphCircle(
        12.0,
        12.0,
        1.8,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
      // 4 cardinal flame rays
      ShioriGlyphCubic(12.0, 6.2, 11.2, 5.0, 12.8, 4.0, 12.0, 2.8),
      ShioriGlyphCubic(12.0, 17.8, 12.8, 19.0, 11.2, 20.0, 12.0, 21.2),
      ShioriGlyphCubic(6.2, 12.0, 5.0, 12.8, 4.0, 11.2, 2.8, 12.0),
      ShioriGlyphCubic(17.8, 12.0, 19.0, 11.2, 20.0, 12.8, 21.2, 12.0),
      // 4 diagonal golden rays
      ShioriGlyphLine(
        7.8,
        7.8,
        5.8,
        5.8,
        role: ShioriGlyphLayerRole.stamen,
        strokeWidthScale: 0.86,
      ),
      ShioriGlyphLine(
        16.2,
        7.8,
        18.2,
        5.8,
        role: ShioriGlyphLayerRole.stamen,
        strokeWidthScale: 0.86,
      ),
      ShioriGlyphLine(
        7.8,
        16.2,
        5.8,
        18.2,
        role: ShioriGlyphLayerRole.stamen,
        strokeWidthScale: 0.86,
      ),
      ShioriGlyphLine(
        16.2,
        16.2,
        18.2,
        18.2,
        role: ShioriGlyphLayerRole.stamen,
        strokeWidthScale: 0.86,
      ),
      // Dew points flanking diagonals
      ShioriGlyphCircle(
        4.6,
        4.6,
        0.58,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
      ShioriGlyphCircle(
        19.4,
        4.6,
        0.58,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
      ShioriGlyphCircle(
        4.6,
        19.4,
        0.58,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
      ShioriGlyphCircle(
        19.4,
        19.4,
        0.58,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
    ],
  );

  /// Graceful crescent moon cradling a four-point twinkling star.
  static const ShioriGlyph crescentMoon = ShioriGlyph(
    name: 'crescentMoon',
    category: 'celestial',
    segments: <ShioriGlyphSegment>[
      ShioriGlyphCurvePath(
        <ShioriGlyphCmd>[
          ShioriMoveTo(14.4, 3.4),
          ShioriCubicTo(8.2, 3.4, 4.0, 7.6, 4.4, 12.6),
          ShioriCubicTo(4.8, 17.6, 9.4, 21.0, 14.8, 19.8),
          ShioriCubicTo(16.8, 19.3, 18.4, 18.0, 19.4, 16.2),
          ShioriCubicTo(14.2, 17.8, 9.2, 14.8, 9.2, 10.2),
          ShioriCubicTo(9.2, 6.8, 11.4, 4.4, 14.4, 3.4),
          ShioriClosePath(),
        ],
        role: ShioriGlyphLayerRole.petal,
        filled: true,
        fillAlpha: 0.28,
        strokeWidthScale: 0.96,
      ),
      ShioriGlyphCurvePath(
        <ShioriGlyphCmd>[
          ShioriMoveTo(15.6, 6.6),
          ShioriQuadTo(15.6, 9.4, 18.4, 9.4),
          ShioriQuadTo(15.6, 9.4, 15.6, 12.2),
          ShioriQuadTo(15.6, 9.4, 12.8, 9.4),
          ShioriQuadTo(15.6, 9.4, 15.6, 6.6),
          ShioriClosePath(),
        ],
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        fillAlpha: 0.88,
        strokeWidthScale: 0.62,
      ),
      ShioriGlyphCircle(
        19.0,
        5.8,
        0.70,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
      ShioriGlyphCircle(
        19.4,
        12.4,
        0.52,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
    ],
  );

  /// Curved four-point Art Nouveau twinkle star with companion specks.
  static const ShioriGlyph starlight = ShioriGlyph(
    name: 'starlight',
    category: 'celestial',
    segments: <ShioriGlyphSegment>[
      ShioriGlyphCurvePath(
        <ShioriGlyphCmd>[
          ShioriMoveTo(11.4, 4.2),
          ShioriQuadTo(11.8, 11.2, 18.8, 12.2),
          ShioriQuadTo(11.8, 13.2, 11.4, 20.2),
          ShioriQuadTo(11.0, 13.2, 4.0, 12.2),
          ShioriQuadTo(11.0, 11.2, 11.4, 4.2),
          ShioriClosePath(),
        ],
        role: ShioriGlyphLayerRole.petal,
        filled: true,
        fillAlpha: 0.28,
        strokeWidthScale: 0.96,
      ),
      ShioriGlyphCircle(
        11.4,
        12.2,
        1.25,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
      ShioriGlyphCurvePath(
        <ShioriGlyphCmd>[
          ShioriMoveTo(18.6, 3.8),
          ShioriQuadTo(18.6, 6.2, 21.0, 6.2),
          ShioriQuadTo(18.6, 6.2, 18.6, 8.6),
          ShioriQuadTo(18.6, 6.2, 16.2, 6.2),
          ShioriQuadTo(18.6, 6.2, 18.6, 3.8),
          ShioriClosePath(),
        ],
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        fillAlpha: 0.88,
        strokeWidthScale: 0.56,
      ),
      ShioriGlyphCircle(
        5.6,
        17.8,
        0.72,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
    ],
  );

  /// Arched glasshouse dome conservatory with botanical glazing ribs.
  static const ShioriGlyph conservatoryHome = ShioriGlyph(
    name: 'conservatoryHome',
    category: 'atelier',
    segments: <ShioriGlyphSegment>[
      ShioriGlyphCurvePath(
        <ShioriGlyphCmd>[
          ShioriMoveTo(4.4, 12.0),
          ShioriCubicTo(4.4, 6.8, 8.2, 4.0, 12.0, 3.4),
          ShioriCubicTo(15.8, 4.0, 19.6, 6.8, 19.6, 12.0),
          ShioriLineTo(19.6, 20.2),
          ShioriLineTo(4.4, 20.2),
          ShioriClosePath(),
        ],
        role: ShioriGlyphLayerRole.petal,
        filled: true,
        fillAlpha: 0.18,
        strokeWidthScale: 0.96,
      ),
      // Horizontal transom and base sill
      ShioriGlyphLine(4.4, 12.0, 19.6, 12.0, strokeWidthScale: 0.86),
      ShioriGlyphLine(2.8, 20.2, 21.2, 20.2, strokeWidthScale: 0.96),
      // Glass dome ribs
      ShioriGlyphQuad(12.0, 3.4, 8.6, 7.6, 8.2, 12.0, strokeWidthScale: 0.72),
      ShioriGlyphQuad(12.0, 3.4, 15.4, 7.6, 15.8, 12.0, strokeWidthScale: 0.72),
      // Arched doorway
      ShioriGlyphCurvePath(
        <ShioriGlyphCmd>[
          ShioriMoveTo(9.4, 20.2),
          ShioriLineTo(9.4, 16.0),
          ShioriCubicTo(9.4, 13.4, 14.6, 13.4, 14.6, 16.0),
          ShioriLineTo(14.6, 20.2),
        ],
        filled: true,
        fillAlpha: 0.14,
        strokeWidthScale: 0.88,
      ),
      ShioriGlyphCircle(
        12.0,
        3.2,
        0.92,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
      ShioriGlyphCircle(
        13.2,
        17.6,
        0.52,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
    ],
  );

  /// Nodding campanula bell blossom gracefully suspended from an arched stalk.
  static const ShioriGlyph bellflower = ShioriGlyph(
    name: 'bellflower',
    segments: <ShioriGlyphSegment>[
      ShioriGlyphCubic(5.6, 20.8, 4.2, 11.4, 8.2, 2.8, 14.0, 6.8),
      ShioriGlyphLeaf(
        5.8,
        15.8,
        11.2,
        14.6,
        3.2,
        curvature: -0.14,
        fillAlpha: 0.28,
        strokeWidthScale: 0.76,
      ),
      ShioriGlyphCurvePath(
        <ShioriGlyphCmd>[
          ShioriMoveTo(14.0, 6.8),
          ShioriCubicTo(12.2, 8.2, 10.6, 11.2, 9.8, 13.4),
          ShioriQuadTo(12.2, 14.2, 13.4, 16.4),
          ShioriQuadTo(15.6, 15.2, 18.0, 15.6),
          ShioriQuadTo(17.8, 13.0, 19.6, 11.6),
          ShioriCubicTo(18.0, 9.6, 16.2, 7.6, 14.0, 6.8),
          ShioriClosePath(),
        ],
        role: ShioriGlyphLayerRole.petal,
        filled: true,
        fillAlpha: 0.28,
        strokeWidthScale: 0.96,
      ),
      ShioriGlyphCircle(
        15.4,
        16.8,
        1.05,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
      ShioriGlyphCircle(
        12.4,
        17.6,
        0.65,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
    ],
  );

  // ---------------------------------------------------------------------------
  // 29–36. Status & Action Glyphs
  // ---------------------------------------------------------------------------

  /// Calligraphic checkmark terminating in a tiny unfurling botanical leaf.
  static const ShioriGlyph sproutCheck = ShioriGlyph(
    name: 'sproutCheck',
    category: 'status',
    segments: <ShioriGlyphSegment>[
      ShioriGlyphCubic(
        3.8,
        12.8,
        6.0,
        14.6,
        7.8,
        16.8,
        9.2,
        18.2,
        strokeWidthScale: 1.06,
      ),
      ShioriGlyphCubic(
        9.2,
        18.2,
        11.8,
        14.8,
        14.2,
        11.2,
        17.4,
        7.6,
        strokeWidthScale: 1.06,
      ),
      ShioriGlyphLeaf(
        16.2,
        9.0,
        21.0,
        4.2,
        4.8,
        curvature: -0.10,
        includeVein: true,
        fillAlpha: 0.30,
        strokeWidthScale: 0.86,
      ),
      ShioriGlyphCircle(
        13.2,
        10.2,
        0.78,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
    ],
  );

  /// Graceful X formed by two gently counter-curved crossed stems with buds.
  static const ShioriGlyph crossedStemsClose = ShioriGlyph(
    name: 'crossedStemsClose',
    category: 'action',
    segments: <ShioriGlyphSegment>[
      ShioriGlyphCubic(
        5.6,
        5.6,
        8.6,
        9.4,
        15.4,
        14.6,
        18.4,
        18.4,
        strokeWidthScale: 1.02,
      ),
      ShioriGlyphCubic(
        18.4,
        5.6,
        15.4,
        9.4,
        8.6,
        14.6,
        5.6,
        18.4,
        strokeWidthScale: 1.02,
      ),
      ShioriGlyphLeaf(
        6.6,
        6.6,
        4.0,
        4.0,
        2.6,
        fillAlpha: 0.30,
        strokeWidthScale: 0.68,
      ),
      ShioriGlyphLeaf(
        17.4,
        6.6,
        20.0,
        4.0,
        2.6,
        fillAlpha: 0.30,
        strokeWidthScale: 0.68,
      ),
      ShioriGlyphLeaf(
        6.6,
        17.4,
        4.0,
        20.0,
        2.6,
        fillAlpha: 0.30,
        strokeWidthScale: 0.68,
      ),
      ShioriGlyphLeaf(
        17.4,
        17.4,
        20.0,
        20.0,
        2.6,
        fillAlpha: 0.30,
        strokeWidthScale: 0.68,
      ),
      ShioriGlyphCircle(
        12.0,
        12.0,
        1.15,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
    ],
  );

  /// Curved botanical cross with a tiny blooming gilded center bud.
  static const ShioriGlyph plusBud = ShioriGlyph(
    name: 'plusBud',
    category: 'action',
    segments: <ShioriGlyphSegment>[
      ShioriGlyphPetal(
        12.0,
        12.0,
        8.2,
        3.0,
        -math.pi / 2,
        pointedness: 0.64,
        fillAlpha: 0.28,
        strokeWidthScale: 0.90,
      ),
      ShioriGlyphPetal(
        12.0,
        12.0,
        8.2,
        3.0,
        math.pi / 2,
        pointedness: 0.64,
        fillAlpha: 0.28,
        strokeWidthScale: 0.90,
      ),
      ShioriGlyphPetal(
        12.0,
        12.0,
        8.2,
        3.0,
        math.pi,
        pointedness: 0.64,
        fillAlpha: 0.28,
        strokeWidthScale: 0.90,
      ),
      ShioriGlyphPetal(
        12.0,
        12.0,
        8.2,
        3.0,
        0.0,
        pointedness: 0.64,
        fillAlpha: 0.28,
        strokeWidthScale: 0.90,
      ),
      ShioriGlyphCircle(
        12.0,
        12.0,
        1.65,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
    ],
  );

  /// Graceful sinusoidal vine dash accented with terminal buds.
  static const ShioriGlyph minusStem = ShioriGlyph(
    name: 'minusStem',
    category: 'action',
    segments: <ShioriGlyphSegment>[
      ShioriGlyphWave(
        4.6,
        19.4,
        12.0,
        1.15,
        1.0,
        strokeWidthScale: 1.08,
      ),
      ShioriGlyphLeaf(
        10.2,
        12.0,
        13.8,
        12.0,
        3.6,
        fillAlpha: 0.28,
        strokeWidthScale: 0.72,
      ),
      ShioriGlyphCircle(
        4.2,
        12.0,
        1.05,
        role: ShioriGlyphLayerRole.petal,
        filled: true,
        fillAlpha: 0.34,
        strokeWidthScale: 0.80,
      ),
      ShioriGlyphCircle(
        19.8,
        12.0,
        1.05,
        role: ShioriGlyphLayerRole.petal,
        filled: true,
        fillAlpha: 0.34,
        strokeWidthScale: 0.80,
      ),
      ShioriGlyphCircle(
        12.0,
        12.0,
        0.82,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
    ],
  );

  /// Ornate organic scalloped floral medallion representing settings.
  static const ShioriGlyph rosetteSettings = ShioriGlyph(
    name: 'rosetteSettings',
    category: 'action',
    segments: <ShioriGlyphSegment>[
      ShioriGlyphCurvePath(
        <ShioriGlyphCmd>[
          ShioriMoveTo(18.0, 12.0),
          ShioriQuadTo(22.5, 16.4, 16.2, 16.2),
          ShioriQuadTo(16.4, 22.5, 12.0, 18.0),
          ShioriQuadTo(7.6, 22.5, 7.8, 16.2),
          ShioriQuadTo(1.5, 16.4, 6.0, 12.0),
          ShioriQuadTo(1.5, 7.6, 7.8, 7.8),
          ShioriQuadTo(7.6, 1.5, 12.0, 6.0),
          ShioriQuadTo(16.4, 1.5, 16.2, 7.8),
          ShioriQuadTo(22.5, 7.6, 18.0, 12.0),
          ShioriClosePath(),
        ],
        role: ShioriGlyphLayerRole.petal,
        filled: true,
        fillAlpha: 0.24,
        strokeWidthScale: 0.96,
      ),
      ShioriGlyphCircle(12.0, 12.0, 3.0, strokeWidthScale: 0.96),
      ShioriGlyphCircle(
        12.0,
        12.0,
        0.9,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
      ShioriGlyphCircle(
        12.0,
        6.2,
        0.55,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
      ShioriGlyphCircle(
        17.8,
        12.0,
        0.55,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
      ShioriGlyphCircle(
        12.0,
        17.8,
        0.55,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
      ShioriGlyphCircle(
        6.2,
        12.0,
        0.55,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
    ],
  );

  /// Graceful calla-lily chalice funnel tapering down to a single gilded drop.
  static const ShioriGlyph filterFunnel = ShioriGlyph(
    name: 'filterFunnel',
    category: 'action',
    segments: <ShioriGlyphSegment>[
      ShioriGlyphCurvePath(
        <ShioriGlyphCmd>[
          ShioriMoveTo(3.8, 5.6),
          ShioriCubicTo(7.4, 9.6, 9.6, 11.4, 10.6, 14.0),
          ShioriLineTo(10.6, 17.6),
          ShioriQuadTo(12.0, 18.4, 13.4, 17.6),
          ShioriLineTo(13.4, 14.0),
          ShioriCubicTo(14.4, 11.4, 16.6, 9.6, 20.2, 5.6),
          ShioriClosePath(),
        ],
        role: ShioriGlyphLayerRole.petal,
        filled: true,
        fillAlpha: 0.24,
        strokeWidthScale: 0.96,
      ),
      ShioriGlyphOval(12.0, 5.6, 8.2, 2.0, strokeWidthScale: 0.94),
      ShioriGlyphPetal(
        12.0,
        18.6,
        2.9,
        1.8,
        math.pi / 2,
        pointedness: 0.38,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        fillAlpha: 0.94,
        strokeWidthScale: 0.56,
      ),
    ],
  );

  /// Two overlapping arched parchment folios with a delicate script accent.
  static const ShioriGlyph copyLeaves = ShioriGlyph(
    name: 'copyLeaves',
    category: 'action',
    segments: <ShioriGlyphSegment>[
      // Back folio
      ShioriGlyphCurvePath(
        <ShioriGlyphCmd>[
          ShioriMoveTo(9.0, 6.2),
          ShioriLineTo(9.0, 4.6),
          ShioriQuadTo(14.4, 2.8, 19.8, 4.6),
          ShioriLineTo(19.8, 16.8),
          ShioriLineTo(17.4, 16.8),
        ],
        strokeWidthScale: 0.88,
      ),
      // Front arched folio
      ShioriGlyphCurvePath(
        <ShioriGlyphCmd>[
          ShioriMoveTo(4.2, 8.4),
          ShioriQuadTo(10.0, 6.4, 15.8, 8.4),
          ShioriLineTo(15.8, 19.8),
          ShioriQuadTo(10.0, 21.6, 4.2, 19.8),
          ShioriClosePath(),
        ],
        role: ShioriGlyphLayerRole.petal,
        filled: true,
        fillAlpha: 0.24,
        strokeWidthScale: 0.96,
      ),
      ShioriGlyphWave(
        6.8,
        13.2,
        12.2,
        0.38,
        1.5,
        strokeWidthScale: 0.72,
      ),
      ShioriGlyphWave(
        6.8,
        12.2,
        15.2,
        0.38,
        1.5,
        phase: 0.9,
        strokeWidthScale: 0.72,
      ),
      ShioriGlyphCircle(
        13.4,
        17.6,
        0.72,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
    ],
  );

  /// Branching curved vine stem uniting three gilded blossom nodes.
  static const ShioriGlyph shareTendril = ShioriGlyph(
    name: 'shareTendril',
    category: 'action',
    segments: <ShioriGlyphSegment>[
      ShioriGlyphCubic(
        7.8,
        10.8,
        11.2,
        9.4,
        13.0,
        6.4,
        15.6,
        6.2,
        strokeWidthScale: 0.96,
      ),
      ShioriGlyphCubic(
        7.8,
        13.2,
        11.2,
        14.6,
        13.0,
        17.6,
        15.6,
        17.8,
        strokeWidthScale: 0.96,
      ),
      ShioriGlyphCircle(
        5.8,
        12.0,
        2.4,
        role: ShioriGlyphLayerRole.petal,
        filled: true,
        fillAlpha: 0.28,
        strokeWidthScale: 0.92,
      ),
      ShioriGlyphCircle(
        17.8,
        6.0,
        2.4,
        role: ShioriGlyphLayerRole.petal,
        filled: true,
        fillAlpha: 0.28,
        strokeWidthScale: 0.92,
      ),
      ShioriGlyphCircle(
        17.8,
        18.0,
        2.4,
        role: ShioriGlyphLayerRole.petal,
        filled: true,
        fillAlpha: 0.28,
        strokeWidthScale: 0.92,
      ),
      ShioriGlyphCircle(
        5.8,
        12.0,
        0.85,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
      ShioriGlyphCircle(
        17.8,
        6.0,
        0.85,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
      ShioriGlyphCircle(
        17.8,
        18.0,
        0.85,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
    ],
  );

  // ---------------------------------------------------------------------------
  // 37–44. Emblems, Locks, Guidance & Alerts
  // ---------------------------------------------------------------------------

  /// Organic double-lobed cordate leaf-heart with delicate interior veins.
  static const ShioriGlyph heartLeaf = ShioriGlyph(
    name: 'heartLeaf',
    segments: <ShioriGlyphSegment>[
      ShioriGlyphCurvePath(
        <ShioriGlyphCmd>[
          ShioriMoveTo(12.0, 20.6),
          ShioriCubicTo(6.6, 16.8, 3.0, 12.6, 3.6, 8.6),
          ShioriCubicTo(4.0, 5.2, 8.0, 3.6, 12.0, 7.6),
          ShioriCubicTo(16.0, 3.6, 20.0, 5.2, 20.4, 8.6),
          ShioriCubicTo(21.0, 12.6, 17.4, 16.8, 12.0, 20.6),
          ShioriClosePath(),
        ],
        role: ShioriGlyphLayerRole.petal,
        filled: true,
        fillAlpha: 0.28,
        strokeWidthScale: 0.98,
      ),
      ShioriGlyphCubic(
        12.0,
        7.8,
        12.6,
        12.0,
        11.4,
        15.8,
        12.0,
        20.0,
        strokeWidthScale: 0.76,
      ),
      ShioriGlyphQuad(12.0, 13.8, 9.2, 11.8, 7.4, 10.6, strokeWidthScale: 0.66),
      ShioriGlyphCircle(
        15.8,
        8.6,
        0.82,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
    ],
  );

  /// Almond Art Nouveau eye with iris ring, delicate lashes, and gilded glint.
  static const ShioriGlyph eyeIris = ShioriGlyph(
    name: 'eyeIris',
    category: 'status',
    segments: <ShioriGlyphSegment>[
      ShioriGlyphCurvePath(
        <ShioriGlyphCmd>[
          ShioriMoveTo(2.8, 12.0),
          ShioriCubicTo(6.6, 6.4, 17.4, 6.4, 21.2, 12.0),
          ShioriCubicTo(17.4, 17.6, 6.6, 17.6, 2.8, 12.0),
          ShioriClosePath(),
        ],
        role: ShioriGlyphLayerRole.petal,
        filled: true,
        fillAlpha: 0.16,
        strokeWidthScale: 0.98,
      ),
      ShioriGlyphCircle(
        12.0,
        12.0,
        3.5,
        role: ShioriGlyphLayerRole.petal,
        filled: true,
        fillAlpha: 0.32,
        strokeWidthScale: 0.88,
      ),
      ShioriGlyphCircle(12.0, 12.0, 1.45, filled: true, fillAlpha: 0.85),
      // Delicate corner lashes
      ShioriGlyphQuad(5.2, 9.2, 3.8, 7.8, 3.0, 6.6, strokeWidthScale: 0.68),
      ShioriGlyphQuad(18.8, 9.2, 20.2, 7.8, 21.0, 6.6, strokeWidthScale: 0.68),
      ShioriGlyphCircle(
        13.2,
        10.7,
        0.72,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
    ],
  );

  /// Vintage oval locket padlock with filigree arch shackle and keyhole petal.
  static const ShioriGlyph locketLock = ShioriGlyph(
    name: 'locketLock',
    category: 'status',
    segments: <ShioriGlyphSegment>[
      // Arch shackle
      ShioriGlyphCurvePath(
        <ShioriGlyphCmd>[
          ShioriMoveTo(8.2, 11.4),
          ShioriLineTo(8.2, 7.8),
          ShioriCubicTo(8.2, 2.6, 15.8, 2.6, 15.8, 7.8),
          ShioriLineTo(15.8, 11.4),
        ],
        strokeWidthScale: 1.0,
      ),
      // Cameo oval body
      ShioriGlyphOval(
        12.0,
        15.2,
        6.8,
        5.8,
        role: ShioriGlyphLayerRole.petal,
        filled: true,
        fillAlpha: 0.24,
        strokeWidthScale: 0.98,
      ),
      ShioriGlyphOval(12.0, 15.2, 5.2, 4.3, strokeWidthScale: 0.62),
      // Keyhole petal
      ShioriGlyphCircle(
        12.0,
        14.2,
        1.18,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
      ShioriGlyphLine(
        12.0,
        14.8,
        12.0,
        17.6,
        role: ShioriGlyphLayerRole.stamen,
        strokeWidthScale: 1.05,
      ),
    ],
  );

  /// Four-point botanical star compass framed inside a delicate astrolabe ring.
  static const ShioriGlyph compassRose = ShioriGlyph(
    name: 'compassRose',
    category: 'navigation',
    segments: <ShioriGlyphSegment>[
      ShioriGlyphCircle(12.0, 12.0, 8.6, strokeWidthScale: 0.88),
      // Shorter diagonal star tips
      ShioriGlyphPetal(
        12.0,
        12.0,
        4.4,
        1.8,
        -math.pi / 4,
        pointedness: 0.80,
        fillAlpha: 0.16,
        strokeWidthScale: 0.62,
      ),
      ShioriGlyphPetal(
        12.0,
        12.0,
        4.4,
        1.8,
        math.pi / 4,
        pointedness: 0.80,
        fillAlpha: 0.16,
        strokeWidthScale: 0.62,
      ),
      ShioriGlyphPetal(
        12.0,
        12.0,
        4.4,
        1.8,
        3 * math.pi / 4,
        pointedness: 0.80,
        fillAlpha: 0.16,
        strokeWidthScale: 0.62,
      ),
      ShioriGlyphPetal(
        12.0,
        12.0,
        4.4,
        1.8,
        -3 * math.pi / 4,
        pointedness: 0.80,
        fillAlpha: 0.16,
        strokeWidthScale: 0.62,
      ),
      // Primary cardinal petals
      ShioriGlyphPetal(
        12.0,
        12.0,
        7.8,
        2.8,
        -math.pi / 2,
        pointedness: 0.86,
        fillAlpha: 0.34,
        strokeWidthScale: 0.84,
      ),
      ShioriGlyphPetal(
        12.0,
        12.0,
        7.8,
        2.8,
        math.pi / 2,
        pointedness: 0.86,
        fillAlpha: 0.20,
        strokeWidthScale: 0.80,
      ),
      ShioriGlyphPetal(
        12.0,
        12.0,
        7.8,
        2.8,
        0.0,
        pointedness: 0.86,
        fillAlpha: 0.20,
        strokeWidthScale: 0.80,
      ),
      ShioriGlyphPetal(
        12.0,
        12.0,
        7.8,
        2.8,
        math.pi,
        pointedness: 0.86,
        fillAlpha: 0.20,
        strokeWidthScale: 0.80,
      ),
      ShioriGlyphCircle(
        12.0,
        12.0,
        1.35,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
      ShioriGlyphCircle(
        12.0,
        4.6,
        0.72,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
    ],
  );

  /// Trio of rising Art Nouveau sparkles paired with floating dewdrop beads.
  static const ShioriGlyph sparkleDew = ShioriGlyph(
    name: 'sparkleDew',
    category: 'celestial',
    segments: <ShioriGlyphSegment>[
      ShioriGlyphCurvePath(
        <ShioriGlyphCmd>[
          ShioriMoveTo(9.4, 8.0),
          ShioriQuadTo(9.6, 13.6, 15.2, 13.8),
          ShioriQuadTo(9.6, 14.0, 9.4, 19.6),
          ShioriQuadTo(9.2, 14.0, 3.6, 13.8),
          ShioriQuadTo(9.2, 13.6, 9.4, 8.0),
          ShioriClosePath(),
        ],
        role: ShioriGlyphLayerRole.petal,
        filled: true,
        fillAlpha: 0.28,
        strokeWidthScale: 0.94,
      ),
      ShioriGlyphCurvePath(
        <ShioriGlyphCmd>[
          ShioriMoveTo(17.6, 3.6),
          ShioriQuadTo(17.6, 7.0, 21.0, 7.0),
          ShioriQuadTo(17.6, 7.0, 17.6, 10.4),
          ShioriQuadTo(17.6, 7.0, 14.2, 7.0),
          ShioriQuadTo(17.6, 7.0, 17.6, 3.6),
          ShioriClosePath(),
        ],
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        fillAlpha: 0.86,
        strokeWidthScale: 0.62,
      ),
      ShioriGlyphCurvePath(
        <ShioriGlyphCmd>[
          ShioriMoveTo(17.4, 15.4),
          ShioriQuadTo(17.4, 17.8, 19.8, 17.8),
          ShioriQuadTo(17.4, 17.8, 17.4, 20.2),
          ShioriQuadTo(17.4, 17.8, 15.0, 17.8),
          ShioriQuadTo(17.4, 17.8, 17.4, 15.4),
          ShioriClosePath(),
        ],
        strokeWidthScale: 0.72,
      ),
      ShioriGlyphCircle(
        5.2,
        6.4,
        0.92,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
      ShioriGlyphCircle(
        12.4,
        4.6,
        0.65,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
    ],
  );

  /// Arched sundial plaque with radiating hour ticks and gilded gnomon.
  static const ShioriGlyph calendarSundial = ShioriGlyph(
    name: 'calendarSundial',
    category: 'atelier',
    segments: <ShioriGlyphSegment>[
      // Arched frame
      ShioriGlyphCurvePath(
        <ShioriGlyphCmd>[
          ShioriMoveTo(4.2, 19.4),
          ShioriLineTo(4.2, 11.4),
          ShioriCubicTo(4.2, 5.4, 8.2, 3.6, 12.0, 3.6),
          ShioriCubicTo(15.8, 3.6, 19.8, 5.4, 19.8, 11.4),
          ShioriLineTo(19.8, 19.4),
          ShioriClosePath(),
        ],
        role: ShioriGlyphLayerRole.petal,
        filled: true,
        fillAlpha: 0.18,
        strokeWidthScale: 0.94,
      ),
      ShioriGlyphLine(2.8, 19.4, 21.2, 19.4, strokeWidthScale: 0.98),
      // Semi-circle horizon dial
      ShioriGlyphArc(
        6.6,
        12.2,
        17.4,
        23.0,
        math.pi,
        math.pi,
        strokeWidthScale: 0.80,
      ),
      // Hour ticks
      ShioriGlyphLine(12.0, 10.6, 12.0, 12.6, strokeWidthScale: 0.72),
      ShioriGlyphLine(8.2, 11.8, 9.2, 13.4, strokeWidthScale: 0.72),
      ShioriGlyphLine(15.8, 11.8, 14.8, 13.4, strokeWidthScale: 0.72),
      ShioriGlyphLine(6.2, 14.4, 7.6, 15.4, strokeWidthScale: 0.72),
      ShioriGlyphLine(17.8, 14.4, 16.4, 15.4, strokeWidthScale: 0.72),
      // Gnomon pointer
      ShioriGlyphCubic(
        12.0,
        17.6,
        12.6,
        14.6,
        13.8,
        11.8,
        15.6,
        8.6,
        role: ShioriGlyphLayerRole.stamen,
        strokeWidthScale: 0.98,
      ),
      ShioriGlyphCircle(
        15.6,
        8.4,
        0.78,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
      ShioriGlyphCircle(
        12.0,
        17.8,
        0.92,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
    ],
  );

  /// Upright oval cameo medallion framing a calligraphic serif `'i'`.
  static const ShioriGlyph infoMedallion = ShioriGlyph(
    name: 'infoMedallion',
    category: 'status',
    segments: <ShioriGlyphSegment>[
      ShioriGlyphOval(
        12.0,
        12.0,
        7.6,
        9.0,
        role: ShioriGlyphLayerRole.petal,
        filled: true,
        fillAlpha: 0.18,
        strokeWidthScale: 0.96,
      ),
      ShioriGlyphOval(12.0, 12.0, 5.8, 7.2, strokeWidthScale: 0.60),
      ShioriGlyphCircle(
        12.0,
        7.8,
        1.05,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
      ShioriGlyphLine(10.8, 10.8, 12.0, 10.8, strokeWidthScale: 0.92),
      ShioriGlyphLine(12.0, 10.8, 12.0, 16.0, strokeWidthScale: 1.05),
      ShioriGlyphLine(10.4, 16.2, 13.6, 16.2, strokeWidthScale: 0.92),
    ],
  );

  /// Pointed leaf-arch caution crest containing a tapered thorn exclamation.
  static const ShioriGlyph warningThorn = ShioriGlyph(
    name: 'warningThorn',
    category: 'status',
    segments: <ShioriGlyphSegment>[
      ShioriGlyphCurvePath(
        <ShioriGlyphCmd>[
          ShioriMoveTo(12.0, 3.0),
          ShioriCubicTo(14.8, 7.2, 18.8, 12.0, 20.0, 17.6),
          ShioriQuadTo(20.4, 19.6, 18.4, 19.8),
          ShioriQuadTo(12.0, 20.8, 5.6, 19.8),
          ShioriQuadTo(3.6, 19.6, 4.0, 17.6),
          ShioriCubicTo(5.2, 12.0, 9.2, 7.2, 12.0, 3.0),
          ShioriClosePath(),
        ],
        role: ShioriGlyphLayerRole.petal,
        filled: true,
        fillAlpha: 0.24,
        strokeWidthScale: 0.98,
      ),
      ShioriGlyphPetal(
        12.0,
        14.4,
        5.8,
        2.0,
        -math.pi / 2,
        pointedness: 0.42,
        role: ShioriGlyphLayerRole.stem,
        filled: true,
        fillAlpha: 0.85,
        strokeWidthScale: 0.62,
      ),
      ShioriGlyphCircle(
        12.0,
        17.0,
        1.08,
        role: ShioriGlyphLayerRole.stamen,
        filled: true,
        strokeWidthScale: 0.0,
      ),
    ],
  );

  /// Complete ordered catalog of all 44 handcrafted Art Nouveau glyphs.
  static const List<ShioriGlyph> all = <ShioriGlyph>[
    tendrilArrowRight,
    tendrilArrowLeft,
    tendrilArrowUp,
    tendrilArrowDown,
    chevronLeft,
    chevronRight,
    chevronDown,
    chevronUp,
    lily,
    wisteria,
    ivyLeaf,
    blossomRosette,
    sprout,
    acorn,
    lotus,
    peacockFeather,
    quill,
    inkwell,
    shioriBookmark,
    manuscriptScroll,
    waxSeal,
    palette,
    monocleSearch,
    sunburst,
    crescentMoon,
    starlight,
    conservatoryHome,
    bellflower,
    sproutCheck,
    crossedStemsClose,
    plusBud,
    minusStem,
    rosetteSettings,
    filterFunnel,
    copyLeaves,
    shareTendril,
    heartLeaf,
    eyeIris,
    locketLock,
    compassRose,
    sparkleDew,
    calendarSundial,
    infoMedallion,
    warningThorn,
  ];
}
