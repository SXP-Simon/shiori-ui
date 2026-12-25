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
    final Color monoStroke = colors.ink.withValues(
      alpha: colors.isDark ? 0.24 : 0.20,
    );
    final Color accentStroke = colors.primary.withValues(
      alpha: colors.isDark ? 0.78 : 0.68,
    );

    // 1. Whisper-thin architectural arch hairline (monochrome).
    final Rect archBounds = Rect.fromLTWH(w * 0.16, h * 0.08, w * 0.68, h * 0.80);
    final Path outerArch = buildArchClipPath(
      archBounds.size,
      archHeightRatio: 0.46,
      bottomRadius: w * 0.08,
    ).shift(archBounds.topLeft);

    canvas.drawPath(
      outerArch,
      Paint()
        ..color = monoStroke
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.85,
    );

    // 2. Single-accent fine-line celestial crescent moon.
    final Offset moonCenter = Offset(w * 0.57, h * 0.32);
    final double moonR = w * 0.12;
    final Path outerMoon = Path()
      ..addOval(Rect.fromCircle(center: moonCenter, radius: moonR));
    final Path innerCut = Path()
      ..addOval(
        Rect.fromCircle(
          center: Offset(
            moonCenter.dx - moonR * 0.38,
            moonCenter.dy - moonR * 0.20,
          ),
          radius: moonR * 0.88,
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
        ..color = accentStroke
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9
        ..strokeJoin = StrokeJoin.round,
    );

    // 3. Single quiet monochrome 4-point starlet.
    _paintStarOutline(
      canvas,
      Offset(w * 0.35, h * 0.30),
      w * 0.036,
      monoStroke,
    );

    // 4. Minimalist fine-line single botanical stem & slender hollow leaf.
    final Path stem = Path()
      ..moveTo(w * 0.50, h * 0.88)
      ..cubicTo(w * 0.46, h * 0.72, w * 0.44, h * 0.58, w * 0.52, h * 0.46);
    canvas.drawPath(
      stem,
      Paint()
        ..color = colors.ink.withValues(alpha: colors.isDark ? 0.36 : 0.30)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9
        ..strokeCap = StrokeCap.round,
    );

    final Path leaf = buildNouveauLeafPath(
      base: Offset(w * 0.47, h * 0.74),
      tip: Offset(w * 0.32, h * 0.56),
      widthFactor: 0.30,
      curveOffset: 0.14,
    );
    canvas
      ..drawPath(
        leaf,
        Paint()
          ..color = monoStroke
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.85
          ..strokeJoin = StrokeJoin.round,
      )
      ..drawCircle(
        Offset(w * 0.52, h * 0.45),
        w * 0.018,
        Paint()
          ..color = accentStroke
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.9,
      );

    // 5. Calm straight grounding baseline hairline.
    canvas.drawLine(
      Offset(w * 0.10, h * 0.88),
      Offset(w * 0.90, h * 0.88),
      Paint()
        ..shader = LinearGradient(
          colors: <Color>[
            colors.borderGold.withValues(alpha: 0.0),
            colors.borderGold,
            colors.borderGold.withValues(alpha: 0.0),
          ],
          stops: const <double>[0.0, 0.5, 1.0],
        ).createShader(Rect.fromLTWH(w * 0.10, h * 0.87, w * 0.80, 2.0))
        ..strokeWidth = 0.85
        ..strokeCap = StrokeCap.round,
    );
  }

  void _paintStarOutline(
    Canvas canvas,
    Offset center,
    double radius,
    Color color,
  ) {
    final double pinch = radius * 0.22;
    final Path star = Path()
      ..moveTo(center.dx, center.dy - radius)
      ..quadraticBezierTo(
        center.dx + pinch,
        center.dy - pinch,
        center.dx + radius,
        center.dy,
      )
      ..quadraticBezierTo(
        center.dx + pinch,
        center.dy + pinch,
        center.dx,
        center.dy + radius,
      )
      ..quadraticBezierTo(
        center.dx - pinch,
        center.dy + pinch,
        center.dx - radius,
        center.dy,
      )
      ..quadraticBezierTo(
        center.dx - pinch,
        center.dy - pinch,
        center.dx,
        center.dy - radius,
      )
      ..close();
    canvas.drawPath(
      star,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8,
    );
  }

  @override
  bool shouldRepaint(covariant _ConservatoryEmptyPainter oldDelegate) {
    return oldDelegate.colors != colors;
  }
}
