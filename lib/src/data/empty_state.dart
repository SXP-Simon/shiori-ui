import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../shapes/shapes_barrel.dart';
import '../theme/theme_barrel.dart';

/// Editorial empty-state display featuring a procedural Alphonse Mucha
/// crescent-moon, stars, and arched lily conservatory illustration paired with
/// serif and italic/Fangsong copy.
class ShioriEmptyState extends StatelessWidget {
  const ShioriEmptyState({
    super.key,
    this.title,
    this.message,
    this.action,
    this.illustration,
    this.illustrationSize = 140.0,
    this.padding = const EdgeInsets.all(ShioriSpacing.xl),
  });

  /// Primary heading; falls back to `ShioriLocalizations.emptyTitle`.
  final String? title;

  /// Supporting editorial sentence; falls back to
  /// `ShioriLocalizations.emptyMessage`.
  final String? message;

  /// Optional call-to-action widget centered beneath the copy.
  final Widget? action;

  /// Optional widget replacing the default procedural conservatory vignette.
  final Widget? illustration;

  /// Square bounding dimension for the default procedural illustration.
  final double illustrationSize;

  /// Generous breathing room surrounding the centered column.
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final ShioriColorScheme colors = context.shioriColors;
    final ShioriTypography text = context.shioriText;
    final ShioriLocalizations l10n = context.shioriL10n;
    final String resolvedTitle = title ?? l10n.emptyTitle;
    final String resolvedMessage = message ?? l10n.emptyMessage;

    return Padding(
      padding: padding,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              illustration ??
                  SizedBox.square(
                    dimension: illustrationSize,
                    child: CustomPaint(
                      painter: _ConservatoryEmptyPainter(colors: colors),
                    ),
                  ),
              const SizedBox(height: ShioriSpacing.lg),
              Text(
                resolvedTitle,
                textAlign: TextAlign.center,
                style: text.headingSm.copyWith(fontSize: 24.0),
              ),
              const SizedBox(height: ShioriSpacing.sm + 2.0),
              Text(
                resolvedMessage,
                textAlign: TextAlign.center,
                style: text.captionItalic.copyWith(
                  fontSize: 15.0,
                  height: 1.65,
                  color: colors.inkMuted,
                ),
              ),
              if (action != null) ...<Widget>[
                const SizedBox(height: ShioriSpacing.lg),
                action!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ConservatoryEmptyPainter extends CustomPainter {
  const _ConservatoryEmptyPainter({required this.colors});

  final ShioriColorScheme colors;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Offset center = Offset(w * 0.5, h * 0.5);

    // 1. Soft atmospheric radial aura behind the conservatory arch.
    canvas.drawCircle(
      Offset(center.dx, h * 0.48),
      w * 0.48,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            colors.wisteria.withValues(alpha: colors.isDark ? 0.18 : 0.12),
            colors.primary.withValues(alpha: colors.isDark ? 0.12 : 0.08),
            colors.primary.withValues(alpha: 0.0),
          ],
          stops: const <double>[0.0, 0.52, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: w * 0.48)),
    );

    // 2. Cathedral arch silhouette & airy pastel glass wash.
    final Rect archBounds = Rect.fromLTWH(w * 0.14, h * 0.06, w * 0.72, h * 0.84);
    final Path outerArch = buildArchClipPath(
      archBounds.size,
      archHeightRatio: 0.46,
      bottomRadius: w * 0.08,
    ).shift(archBounds.topLeft);

    canvas.drawPath(
      outerArch,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            colors.wisteriaContainer.withValues(alpha: colors.isDark ? 0.68 : 0.72),
            colors.primaryContainer.withValues(alpha: colors.isDark ? 0.42 : 0.48),
            colors.surface.withValues(alpha: 0.92),
          ],
          stops: const <double>[0.0, 0.60, 1.0],
        ).createShader(archBounds),
    );

    // Delicate inner concentric arch hairline.
    final Rect innerBounds = archBounds.deflate(w * 0.038);
    final Path innerArch = buildArchClipPath(
      innerBounds.size,
      archHeightRatio: 0.45,
      bottomRadius: w * 0.06,
    ).shift(innerBounds.topLeft);

    canvas
      ..drawPath(
        outerArch,
        Paint()
          ..color = colors.primary.withValues(alpha: 0.42)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.05,
      )
      ..drawPath(
        innerArch,
        Paint()
          ..color = colors.borderGold
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.85,
      );

    // Clip interior celestial & lily artwork inside the arch window.
    canvas
      ..save()
      ..clipPath(innerArch);

    // 3. Luminous pastel crescent moon nestled in upper-right vault.
    final Offset moonCenter = Offset(w * 0.58, h * 0.30);
    final double moonR = w * 0.135;
    final Path outerMoon = Path()
      ..addOval(Rect.fromCircle(center: moonCenter, radius: moonR));
    final Path innerCut = Path()
      ..addOval(
        Rect.fromCircle(
          center: Offset(moonCenter.dx - moonR * 0.36, moonCenter.dy - moonR * 0.22),
          radius: moonR * 0.86,
        ),
      );
    final Path crescent = Path.combine(
      PathOperation.difference,
      outerMoon,
      innerCut,
    );
    canvas.drawPath(
      crescent,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            colors.wisteria.withValues(alpha: colors.isDark ? 0.90 : 0.78),
            colors.primary.withValues(alpha: colors.isDark ? 0.86 : 0.72),
          ],
        ).createShader(Rect.fromCircle(center: moonCenter, radius: moonR))
        ..style = PaintingStyle.fill,
    );

    // 4. Delicate four-pointed stars & gold pinpoint specks.
    _paintStar(canvas, Offset(w * 0.34, h * 0.26), w * 0.044, colors.gold);
    _paintStar(
      canvas,
      Offset(w * 0.44, h * 0.40),
      w * 0.028,
      colors.wisteria.withValues(alpha: 0.82),
    );
    _paintStar(
      canvas,
      Offset(w * 0.69, h * 0.47),
      w * 0.025,
      colors.gold.withValues(alpha: 0.90),
    );

    final Paint speckPaint = Paint()
      ..color = colors.gold.withValues(alpha: 0.72)
      ..style = PaintingStyle.fill;
    canvas
      ..drawCircle(Offset(w * 0.31, h * 0.42), w * 0.010, speckPaint)
      ..drawCircle(Offset(w * 0.50, h * 0.20), w * 0.0085, speckPaint)
      ..drawCircle(Offset(w * 0.66, h * 0.58), w * 0.009, speckPaint);

    // 5. Poised arched minimalist lily stem, twin leaves, and bloom.
    final Path stem = Path()
      ..moveTo(w * 0.50, h * 0.92)
      ..cubicTo(w * 0.42, h * 0.78, w * 0.40, h * 0.62, w * 0.48, h * 0.52);
    canvas.drawPath(
      stem,
      Paint()
        ..color = colors.primary.withValues(alpha: 0.68)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.25
        ..strokeCap = StrokeCap.round,
    );

    final Path leftLeaf = buildNouveauLeafPath(
      base: Offset(w * 0.47, h * 0.84),
      tip: Offset(w * 0.24, h * 0.62),
      widthFactor: 0.38,
      curveOffset: 0.16,
    );
    final Path rightLeaf = buildNouveauLeafPath(
      base: Offset(w * 0.48, h * 0.82),
      tip: Offset(w * 0.74, h * 0.65),
      widthFactor: 0.34,
      curveOffset: -0.18,
    );
    final Paint leafFill = Paint()
      ..color = colors.primary.withValues(alpha: 0.22)
      ..style = PaintingStyle.fill;
    final Paint leafEdge = Paint()
      ..color = colors.primary.withValues(alpha: 0.48)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;
    canvas
      ..drawPath(leftLeaf, leafFill)
      ..drawPath(rightLeaf, leafFill)
      ..drawPath(leftLeaf, leafEdge)
      ..drawPath(rightLeaf, leafEdge);

    final Offset bloomCenter = Offset(w * 0.50, h * 0.50);
    final Path lily = buildBlossomPath(
      center: bloomCenter,
      outerRadius: w * 0.115,
      petals: 5,
      innerRadiusRatio: 0.28,
      petalWidthRatio: 0.58,
      rotation: -math.pi * 0.42,
    );
    canvas
      ..drawPath(
        lily,
        Paint()
          ..color = colors.surfaceElevated.withValues(alpha: 0.96)
          ..style = PaintingStyle.fill,
      )
      ..drawPath(
        lily,
        Paint()
          ..color = colors.primary.withValues(alpha: 0.62)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.95
          ..strokeJoin = StrokeJoin.round,
      )
      ..drawCircle(
        bloomCenter,
        w * 0.019,
        Paint()
          ..color = colors.gold
          ..style = PaintingStyle.fill,
      );

    canvas.restore();

    // 6. Grounding sinusoidal vine hairline beneath the arch plinth.
    final Path plinthWave = buildSinusoidalVinePath(
      width: w * 0.84,
      startX: w * 0.08,
      centerY: h * 0.94,
      amplitude: 2.0,
      wavelength: w * 0.42,
    );
    canvas
      ..drawPath(
        plinthWave,
        Paint()
          ..shader = LinearGradient(
            colors: <Color>[
              colors.borderGoldHover.withValues(alpha: 0.0),
              colors.borderGoldHover,
              colors.borderGoldHover.withValues(alpha: 0.0),
            ],
            stops: const <double>[0.0, 0.5, 1.0],
          ).createShader(Rect.fromLTWH(w * 0.08, h * 0.90, w * 0.84, h * 0.08))
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.9
          ..strokeCap = StrokeCap.round,
      )
      ..drawCircle(
        Offset(w * 0.50, h * 0.06),
        w * 0.018,
        Paint()
          ..color = colors.gold
          ..style = PaintingStyle.fill,
      );
  }

  void _paintStar(Canvas canvas, Offset center, double radius, Color color) {
    final double pinch = radius * 0.24;
    final Path star = Path()
      ..moveTo(center.dx, center.dy - radius)
      ..quadraticBezierTo(center.dx + pinch, center.dy - pinch, center.dx + radius, center.dy)
      ..quadraticBezierTo(center.dx + pinch, center.dy + pinch, center.dx, center.dy + radius)
      ..quadraticBezierTo(center.dx - pinch, center.dy + pinch, center.dx - radius, center.dy)
      ..quadraticBezierTo(center.dx - pinch, center.dy - pinch, center.dx, center.dy - radius)
      ..close();
    canvas.drawPath(
      star,
      Paint()
        ..color = color
        ..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(covariant _ConservatoryEmptyPainter oldDelegate) {
    return oldDelegate.colors != colors;
  }
}
