import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/widgets.dart';

import '../shapes/shapes_barrel.dart';
import '../theme/theme_barrel.dart';

/// Frosted architectural header with a clean `1px` bottom hairline (or an
/// optional ultra-gentle hairline wave when [showWaveBorder] is `true`).
class ShioriAppBar extends StatelessWidget {
  /// Creates a minimalist frosted header bar.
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
    this.showWaveBorder = false,
  });

  /// Custom title widget; takes precedence over [titleText].
  final Widget? title;

  /// Convenience editorial title string styled with serif typography.
  final String? titleText;

  /// Optional italic caption displayed quietly beneath the title.
  final String? subtitle;

  /// Optional leading widget (e.g. back button or menu trigger).
  final Widget? leading;

  /// Trailing action widgets displayed at the end of the header.
  final List<Widget> actions;

  /// Centers the title horizontally when `true`; otherwise aligns to start.
  final bool centerTitle;

  /// Wraps the title inside a subtle single-hairline translucent pill.
  final bool ornateCartouche;

  /// Preferred content height excluding the top safe area and optional wave.
  final double height;

  /// Optional override for the translucent backdrop color.
  final Color? backgroundColor;

  /// Applies a frosted `BackdropFilter` blur behind the header.
  final bool frosted;

  /// Renders an ultra-gentle bottom sinusoidal hairline wave when `true`;
  /// defaults to `false` for a crisp straight `1px` hairline.
  final bool showWaveBorder;

  static const double _waveAmplitude = 1.2;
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

    Widget surface = showWaveBorder
        ? ColoredBox(color: surfaceColor, child: barRow)
        : DecoratedBox(
            decoration: BoxDecoration(
              color: surfaceColor,
              border: Border(
                bottom: BorderSide(color: colors.borderGold, width: 1.0),
              ),
            ),
            child: barRow,
          );

    if (frosted) {
      surface = BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18.0, sigmaY: 18.0),
        child: surface,
      );
    }

    if (showWaveBorder) {
      surface = CustomPaint(
        foregroundPainter: _ShioriWaveHeaderBorderPainter(
          hairlineColor: colors.borderGold,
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
    } else if (frosted) {
      surface = ClipRect(child: surface);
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
      composed = DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surfaceElevated.withValues(alpha: 0.72),
          borderRadius: ShioriRadius.pillBorder,
          border: Border.all(color: colors.borderGold, width: 1.0),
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
    final double centerY = math.max(0.0, size.height - amplitude - 0.5);
    final double safeWavelength = wavelength > 1e-3 ? wavelength : 136.0;
    final double omega = (2.0 * math.pi) / safeWavelength;

    double sampleY(double x) => centerY + amplitude * math.sin(x * omega);
    double sampleSlope(double x) => amplitude * omega * math.cos(x * omega);

    final Path clip = Path()
      ..moveTo(0.0, 0.0)
      ..lineTo(size.width, 0.0)
      ..lineTo(size.width, sampleY(size.width));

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
    required this.hairlineColor,
    required this.amplitude,
    required this.wavelength,
  });

  final Color hairlineColor;
  final double amplitude;
  final double wavelength;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final double centerY = math.max(0.0, size.height - amplitude - 0.5);
    final Path wave = buildSinusoidalVinePath(
      width: size.width,
      centerY: centerY,
      amplitude: amplitude,
      wavelength: wavelength,
    );

    canvas.drawPath(
      wave,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..strokeCap = StrokeCap.round
        ..color = hairlineColor,
    );
  }

  @override
  bool shouldRepaint(covariant _ShioriWaveHeaderBorderPainter oldDelegate) {
    return oldDelegate.hairlineColor != hairlineColor ||
        oldDelegate.amplitude != amplitude ||
        oldDelegate.wavelength != wavelength;
  }
}
