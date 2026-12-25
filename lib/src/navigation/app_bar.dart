import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/widgets.dart';

import '../shapes/shapes_barrel.dart';
import '../theme/theme_barrel.dart';

/// Frosted vellum/conservatory header terminating in a golden sinusoidal wave
/// border rather than a rigid horizontal line.
class ShioriAppBar extends StatelessWidget {
  /// Creates an Art Nouveau frosted header bar.
  const ShioriAppBar({
    super.key,
    this.title,
    this.titleText,
    this.subtitle,
    this.leading,
    this.actions = const <Widget>[],
    this.centerTitle = true,
    this.ornateCartouche = false,
    this.height = 68.0,
    this.backgroundColor,
    this.frosted = true,
    this.showWaveBorder = true,
  });

  /// Custom title widget; takes precedence over [titleText].
  final Widget? title;

  /// Convenience editorial title string styled with dual-layered serif type.
  final String? titleText;

  /// Optional italic caption displayed quietly beneath the title.
  final String? subtitle;

  /// Optional leading widget (e.g. back button or menu trigger).
  final Widget? leading;

  /// Trailing action widgets displayed at the end of the header.
  final List<Widget> actions;

  /// Centers the title horizontally when `true`; otherwise aligns to start.
  final bool centerTitle;

  /// Wraps the title inside a delicate gilded elliptical ribbon cartouche.
  final bool ornateCartouche;

  /// Preferred content height excluding the top safe area and wave crest.
  final double height;

  /// Optional override for the translucent vellum backdrop color.
  final Color? backgroundColor;

  /// Applies a frosted `BackdropFilter` blur (`sigma 12`) behind the header.
  final bool frosted;

  /// Renders the bottom golden sinusoidal vine border.
  final bool showWaveBorder;

  static const double _waveAmplitude = 4.0;
  static const double _waveWavelength = 136.0;

  @override
  Widget build(BuildContext context) {
    final ShioriThemeData theme = ShioriTheme.of(context);
    final ShioriColorScheme colors = theme.colorScheme;
    final double topInset = MediaQuery.paddingOf(context).top;
    final double totalHeight =
        topInset + height + (showWaveBorder ? _waveAmplitude : 0.0);
    final Color surfaceColor =
        backgroundColor ??
        (frosted ? colors.surfaceTranslucent : colors.surface);

    final Widget? titleContent = _buildTitleContent(theme);
    final Widget barRow = Padding(
      padding: EdgeInsets.only(
        top: topInset,
        bottom: showWaveBorder ? _waveAmplitude : 0.0,
        left: ShioriSpacing.md,
        right: ShioriSpacing.md,
      ),
      child: SizedBox(height: height, child: _buildTitleLayout(titleContent)),
    );

    Widget surface = ColoredBox(color: surfaceColor, child: barRow);

    if (frosted) {
      surface = BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18.0, sigmaY: 18.0),
        child: surface,
      );
    }

    if (showWaveBorder) {
      surface = CustomPaint(
        foregroundPainter: _ShioriWaveHeaderBorderPainter(
          goldColor: colors.borderGold,
          highlightColor: colors.primary.withValues(alpha: 0.24),
          shadowColor: colors.auraForest.withValues(
            alpha: colors.auraForest.a * 0.45,
          ),
          amplitude: _waveAmplitude,
          wavelength: _waveWavelength,
        ),
        child: ClipPath(
          clipper: const _ShioriWaveHeaderClipper(
            amplitude: _waveAmplitude,
            wavelength: _waveWavelength,
          ),
          child: surface,
        ),
      );
    }

    return SizedBox(
      width: double.infinity,
      height: totalHeight,
      child: surface,
    );
  }

  Widget? _buildTitleContent(ShioriThemeData theme) {
    final ShioriColorScheme colors = theme.colorScheme;
    Widget? primary;

    if (title != null) {
      primary = DefaultTextStyle.merge(
        style: theme.typography.title.copyWith(
          color: colors.ink,
          fontSize: 19.0,
          height: 1.2,
        ),
        child: title!,
      );
    } else if (titleText != null) {
      primary = Text(
        titleText!,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.typography.title.copyWith(
          color: colors.ink,
          fontSize: 19.0,
          height: 1.2,
        ),
      );
    }

    if (primary == null) {
      return null;
    }

    Widget composed = subtitle == null
        ? primary
        : Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: centerTitle
                ? CrossAxisAlignment.center
                : CrossAxisAlignment.start,
            children: <Widget>[
              primary,
              const SizedBox(height: 1.0),
              Text(
                subtitle!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.typography.captionItalic.copyWith(
                  color: colors.inkMuted,
                  fontSize: 12.5,
                  height: 1.2,
                ),
              ),
            ],
          );

    if (ornateCartouche) {
      composed = CustomPaint(
        painter: _ShioriCartouchePainter(
          goldColor: colors.gold.withValues(alpha: 0.85),
          fillColor: colors.surfaceElevated.withValues(
            alpha: colors.isDark ? 0.78 : 0.88,
          ),
          borderColor: colors.borderGold,
          innerRuleColor: colors.primary.withValues(alpha: 0.14),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: ShioriSpacing.lg,
            vertical: 6.0,
          ),
          child: composed,
        ),
      );
    }

    return Semantics(header: true, child: composed);
  }

  Widget _buildTitleLayout(Widget? titleContent) {
    final Widget? leadingSlot = leading;
    final Widget? trailingSlot = actions.isEmpty
        ? null
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              for (int i = 0; i < actions.length; i++) ...<Widget>[
                if (i > 0) const SizedBox(width: ShioriSpacing.sm),
                actions[i],
              ],
            ],
          );

    if (!centerTitle) {
      return Row(
        children: <Widget>[
          if (leadingSlot != null) ...<Widget>[
            leadingSlot,
            const SizedBox(width: ShioriSpacing.sm),
          ],
          if (titleContent != null) Expanded(child: titleContent),
          if (titleContent == null) const Spacer(),
          if (trailingSlot != null) ...<Widget>[
            const SizedBox(width: ShioriSpacing.sm),
            trailingSlot,
          ],
        ],
      );
    }

    final double leadingReserve = leadingSlot == null ? 0.0 : 52.0;
    final double trailingReserve = actions.isEmpty
        ? 0.0
        : actions.length * 44.0 + 12.0;
    final double sidePad = math.max(leadingReserve, trailingReserve);

    return Stack(
      alignment: Alignment.center,
      children: <Widget>[
        if (titleContent != null)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: sidePad),
            child: titleContent,
          ),
        Row(children: <Widget>[?leadingSlot, const Spacer(), ?trailingSlot]),
      ],
    );
  }
}

class _ShioriWaveHeaderClipper extends CustomClipper<Path> {
  const _ShioriWaveHeaderClipper({
    required this.amplitude,
    required this.wavelength,
  });

  final double amplitude;
  final double wavelength;

  @override
  Path getClip(Size size) {
    if (size.isEmpty) return Path();
    final double centerY = math.max(0.0, size.height - amplitude - 1.0);
    final double safeWavelength = wavelength > 1e-3 ? wavelength : 136.0;
    final double omega = (2.0 * math.pi) / safeWavelength;

    double sampleY(double x) => centerY + amplitude * math.sin(x * omega);
    double sampleSlope(double x) => amplitude * omega * math.cos(x * omega);

    final Path clip = Path()
      ..moveTo(0.0, 0.0)
      ..lineTo(size.width, 0.0)
      ..lineTo(size.width, sampleY(size.width));

    // Exact reverse quarter-wave Hermite-to-Bezier spans matching buildSinusoidalVinePath.
    final double step = math.min(safeWavelength / 4.0, size.width);
    double x1 = size.width;
    while (x1 > 1e-6) {
      final double x0 = math.max(0.0, x1 - step);
      final double dx = x1 - x0;
      final double y1 = sampleY(x1);
      final double y0 = sampleY(x0);
      final double d1 = sampleSlope(x1);
      final double d0 = sampleSlope(x0);
      final double handle = dx / 3.0;
      clip.cubicTo(
        x1 - handle,
        y1 - d1 * handle,
        x0 + handle,
        y0 + d0 * handle,
        x0,
        y0,
      );
      x1 = x0;
    }

    clip.close();
    return clip;
  }

  @override
  bool shouldReclip(covariant _ShioriWaveHeaderClipper oldClipper) {
    return oldClipper.amplitude != amplitude ||
        oldClipper.wavelength != wavelength;
  }
}

class _ShioriWaveHeaderBorderPainter extends CustomPainter {
  const _ShioriWaveHeaderBorderPainter({
    required this.goldColor,
    required this.highlightColor,
    required this.shadowColor,
    required this.amplitude,
    required this.wavelength,
  });

  final Color goldColor;
  final Color highlightColor;
  final Color shadowColor;
  final double amplitude;
  final double wavelength;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final double centerY = math.max(0.0, size.height - amplitude - 1.0);
    final Path wave = buildSinusoidalVinePath(
      width: size.width,
      centerY: centerY,
      amplitude: amplitude,
      wavelength: wavelength,
    );

    // Whisper-soft underside aura grounding the frosted glass wave.
    canvas.drawPath(
      wave.shift(const Offset(0.0, 1.5)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0
        ..color = shadowColor
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.0),
    );

    // Delicate inner shimmer hairline tucked just above the primary wave.
    canvas.drawPath(
      wave.shift(const Offset(0.0, -3.0)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.5
        ..color = goldColor.withValues(alpha: goldColor.a * 0.45),
    );

    // Ultra-refined 1px micro-wave bottom hairline.
    canvas.drawPath(
      wave,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..strokeCap = StrokeCap.round
        ..shader =
            LinearGradient(
              colors: <Color>[goldColor, highlightColor, goldColor],
              stops: const <double>[0.0, 0.5, 1.0],
            ).createShader(
              Rect.fromLTWH(
                0.0,
                centerY - amplitude,
                size.width,
                amplitude * 2.0,
              ),
            ),
    );
  }

  @override
  bool shouldRepaint(covariant _ShioriWaveHeaderBorderPainter oldDelegate) {
    return oldDelegate.goldColor != goldColor ||
        oldDelegate.highlightColor != highlightColor ||
        oldDelegate.shadowColor != shadowColor ||
        oldDelegate.amplitude != amplitude ||
        oldDelegate.wavelength != wavelength;
  }
}

class _ShioriCartouchePainter extends CustomPainter {
  const _ShioriCartouchePainter({
    required this.goldColor,
    required this.fillColor,
    required this.borderColor,
    required this.innerRuleColor,
  });

  final Color goldColor;
  final Color fillColor;
  final Color borderColor;
  final Color innerRuleColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final Rect outerRect = Offset.zero & size;
    final RRect outer = RRect.fromRectAndRadius(
      outerRect,
      Radius.circular(size.height * 0.5),
    );
    final RRect inner = outer.deflate(3.0);

    canvas.drawRRect(outer, Paint()..color = fillColor);

    canvas.drawRRect(
      outer,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..color = borderColor,
    );

    canvas.drawRRect(
      inner,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.6
        ..color = innerRuleColor,
    );

    // Tiny sunlit gold pinpoint pearls at the left and right ribbon apexes.
    final Paint pearlPaint = Paint()..color = goldColor;
    final double midY = size.height * 0.5;
    canvas.drawCircle(Offset(3.0, midY), 1.6, pearlPaint);
    canvas.drawCircle(Offset(size.width - 3.0, midY), 1.6, pearlPaint);
  }

  @override
  bool shouldRepaint(covariant _ShioriCartouchePainter oldDelegate) {
    return oldDelegate.goldColor != goldColor ||
        oldDelegate.fillColor != fillColor ||
        oldDelegate.borderColor != borderColor ||
        oldDelegate.innerRuleColor != innerRuleColor;
  }
}
