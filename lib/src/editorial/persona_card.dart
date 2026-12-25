import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../art/icons.dart';
import '../surfaces/surface.dart';
import '../theme/shapes.dart';
import '../theme/theme.dart';

/// Signature AstrBot `群友画像` character-sketch card pairing a geometric
/// halo monogram ring, awarded title badge, 24-hour speaking rhythm sparkline,
/// trait chips, and literary summary prose.
class ShioriPersonaCard extends StatelessWidget {
  const ShioriPersonaCard({
    super.key,
    required this.name,
    this.title,
    this.summary,
    this.traits = const <String>[],
    this.activityBars = const <double>[],
    this.messageCount,
    this.accentColor,
    this.avatarText,
    this.rank,
    this.onTap,
  });

  /// Display nickname of the persona.
  final String name;

  /// Awarded editorial epithet (e.g. `'深夜架构师'`).
  final String? title;

  /// Literary character sketch prose.
  final String? summary;

  /// Compact personality or habit tags displayed as pills.
  final List<String> traits;

  /// Normalized `0.0..1.0` bars illustrating a 24-hour activity rhythm.
  final List<double> activityBars;

  /// Optional total message count rendered as a tabular stat.
  final int? messageCount;

  /// Accent color driving the halo ring, title pill, and sparkline peaks.
  /// Defaults to `colors.primary` (or `colors.secondary` when `rank == 1`).
  final Color? accentColor;

  /// Optional explicit monogram text inside the halo ring. Defaults to the
  /// first character of [name].
  final String? avatarText;

  /// Optional leaderboard or issue rank rendered as a small badge on the halo.
  final int? rank;

  /// Optional tap callback making the card interactively pressable.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.shioriText;
    final accent = accentColor ??
        (rank == 1 ? colors.secondary : colors.primary);
    final monogram = (avatarText != null && avatarText!.trim().isNotEmpty)
        ? avatarText!.trim()
        : _firstGlyph(name.trim());
    final hasTitle = title != null && title!.trim().isNotEmpty;
    final hasSummary = summary != null && summary!.trim().isNotEmpty;
    final hasTraits = traits.isNotEmpty;
    final hasBars = activityBars.isNotEmpty;

    return ShioriCard(
      onTap: onTap,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              _HaloMonogram(
                text: monogram,
                accent: accent,
                rank: rank,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            name,
                            style: text.headlineSmall.copyWith(
                              color: colors.foreground,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (messageCount != null) ...<Widget>[
                          const SizedBox(width: 8),
                          Text(
                            '${_formatCount(messageCount!)} 条',
                            style: text.monoSmall.copyWith(
                              color: colors.faintForeground,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (hasTitle) ...<Widget>[
                      const SizedBox(height: 6),
                      DecoratedBox(
                        decoration: ShapeDecoration(
                          color: accent.withValues(
                            alpha: colors.isDark ? 0.2 : 0.1,
                          ),
                          shape: ShioriShape.pill(
                            side: BorderSide(
                              color: accent.withValues(
                                alpha: colors.isDark ? 0.42 : 0.28,
                              ),
                              width: 0.8,
                            ),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 3.5,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              ShioriIcon(
                                ShioriIcons.sparkle,
                                size: 11,
                                color: accent,
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  title!.trim(),
                                  style: text.labelSmall.copyWith(
                                    color: accent,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.3,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (hasSummary) ...<Widget>[
            const SizedBox(height: 16),
            Text(
              summary!.trim(),
              style: text.bodyMedium.copyWith(
                color: colors.foreground.withValues(alpha: 0.86),
                height: 1.68,
              ),
            ),
          ],
          if (hasBars) ...<Widget>[
            const SizedBox(height: 16),
            _ActivitySparkline(
              bars: activityBars,
              accent: accent,
            ),
          ],
          if (hasTraits) ...<Widget>[
            const SizedBox(height: 14),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: <Widget>[
                for (final trait in traits)
                  if (trait.trim().isNotEmpty)
                    DecoratedBox(
                      decoration: ShapeDecoration(
                        color: colors.muted,
                        shape: ShioriShape.pill(
                          side: BorderSide(
                            color: colors.border.withValues(alpha: 0.85),
                            width: 0.8,
                          ),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9.5,
                          vertical: 4,
                        ),
                        child: Text(
                          '# ${trait.trim()}',
                          style: text.labelSmall.copyWith(
                            color: colors.mutedForeground,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _HaloMonogram extends StatelessWidget {
  const _HaloMonogram({
    required this.text,
    required this.accent,
    this.rank,
  });

  final String text;
  final Color accent;
  final int? rank;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final typography = context.shioriText;
    final display = text.length > 2 ? text.substring(0, 2) : text;

    return SizedBox(
      width: 58,
      height: 58,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: <Widget>[
          CustomPaint(
            size: const Size(58, 58),
            painter: _HaloRingPainter(
              accent: accent,
              isDark: colors.isDark,
            ),
          ),
          Text(
            display,
            style: typography.headlineSmall.copyWith(
              color: accent,
              fontSize: display.length > 1 ? 15 : 20,
              fontWeight: FontWeight.w700,
              height: 1.0,
            ),
          ),
          if (rank != null)
            Positioned(
              right: -2,
              bottom: -2,
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  color: colors.card,
                  shape: ShioriShape.pill(
                    side: BorderSide(
                      color: accent.withValues(alpha: 0.55),
                      width: 1.0,
                    ),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 1.5,
                  ),
                  child: Text(
                    '#$rank',
                    style: typography.monoSmall.copyWith(
                      color: accent,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      height: 1.1,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _HaloRingPainter extends CustomPainter {
  const _HaloRingPainter({
    required this.accent,
    required this.isDark,
  });

  final Color accent;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = size.shortestSide / 2 - 2;
    final innerRadius = outerRadius - 6;

    // Soft tinted interior medallion.
    canvas.drawCircle(
      center,
      innerRadius,
      Paint()..color = accent.withValues(alpha: isDark ? 0.16 : 0.09),
    );

    // Crisp inner hairline circle.
    canvas.drawCircle(
      center,
      innerRadius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..color = accent.withValues(alpha: isDark ? 0.45 : 0.34),
    );

    // Geometric partial orbital arcs.
    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.15
      ..strokeCap = StrokeCap.round
      ..color = accent.withValues(alpha: isDark ? 0.55 : 0.42);
    final outerRect = Rect.fromCircle(center: center, radius: outerRadius);
    canvas.drawArc(outerRect, -math.pi * 0.72, math.pi * 1.12, false, arcPaint);
    canvas.drawArc(
      outerRect,
      math.pi * 0.56,
      math.pi * 0.48,
      false,
      arcPaint..color = accent.withValues(alpha: isDark ? 0.28 : 0.2),
    );

    // Tiny orbital dot near top-right.
    const dotAngle = -math.pi * 0.28;
    final dotCenter = Offset(
      center.dx + math.cos(dotAngle) * outerRadius,
      center.dy + math.sin(dotAngle) * outerRadius,
    );
    canvas.drawCircle(
      dotCenter,
      2.2,
      Paint()..color = accent.withValues(alpha: 0.85),
    );
  }

  @override
  bool shouldRepaint(_HaloRingPainter oldDelegate) =>
      oldDelegate.accent != accent || oldDelegate.isDark != isDark;
}

class _ActivitySparkline extends StatelessWidget {
  const _ActivitySparkline({
    required this.bars,
    required this.accent,
  });

  final List<double> bars;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.shioriText;

    return Semantics(
      label: '24-hour activity rhythm chart',
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: colors.muted.withValues(alpha: colors.isDark ? 0.65 : 0.6),
          shape: ShioriShape.sm(
            side: BorderSide(
              color: colors.border.withValues(alpha: 0.6),
              width: 0.7,
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 9, 12, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Row(
                children: <Widget>[
                  ShioriIcon(
                    ShioriIcons.chart,
                    size: 12,
                    color: colors.mutedForeground,
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      '24h 发言节律',
                      style: text.labelSmall.copyWith(
                        color: colors.mutedForeground,
                        fontSize: 10.5,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    '00 · 12 · 24',
                    style: text.monoSmall.copyWith(
                      color: colors.faintForeground,
                      fontSize: 9.5,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 26,
                width: double.infinity,
                child: CustomPaint(
                  painter: _SparklinePainter(
                    bars: bars,
                    accent: accent,
                    baselineColor: colors.border,
                    isDark: colors.isDark,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  const _SparklinePainter({
    required this.bars,
    required this.accent,
    required this.baselineColor,
    required this.isDark,
  });

  final List<double> bars;
  final Color accent;
  final Color baselineColor;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    if (bars.isEmpty) return;

    final baselineY = size.height - 1.0;
    canvas.drawLine(
      Offset(0, baselineY),
      Offset(size.width, baselineY),
      Paint()
        ..color = baselineColor.withValues(alpha: 0.7)
        ..strokeWidth = 0.8,
    );

    final count = bars.length;
    final slotWidth = size.width / count;
    final barWidth = (slotWidth * 0.58).clamp(2.0, 10.0);
    final usableHeight = size.height - 3.5;

    for (var i = 0; i < count; i++) {
      final value = bars[i].isFinite ? bars[i].clamp(0.0, 1.0) : 0.0;
      final barHeight = value <= 0.02
          ? 2.0
          : (usableHeight * value).clamp(3.0, usableHeight);
      final left = i * slotWidth + (slotWidth - barWidth) / 2;
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(left, baselineY - barHeight - 0.5, barWidth, barHeight),
        const Radius.circular(2),
      );
      final alpha = value <= 0.02
          ? (isDark ? 0.2 : 0.16)
          : (0.28 + value * 0.66).clamp(0.28, 0.94);
      canvas.drawRRect(
        rect,
        Paint()..color = accent.withValues(alpha: alpha),
      );
    }
  }

  @override
  bool shouldRepaint(_SparklinePainter oldDelegate) =>
      oldDelegate.accent != accent ||
      oldDelegate.baselineColor != baselineColor ||
      oldDelegate.isDark != isDark ||
      !_doubleListsEqual(oldDelegate.bars, bars);
}

bool _doubleListsEqual(List<double> a, List<double> b) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

String _firstGlyph(String input) {
  if (input.isEmpty) return '?';
  return String.fromCharCode(input.runes.first).toUpperCase();
}

String _formatCount(int value) {
  final raw = value.abs().toString();
  final buffer = StringBuffer();
  if (value < 0) buffer.write('-');
  for (var i = 0; i < raw.length; i++) {
    if (i > 0 && (raw.length - i) % 3 == 0) {
      buffer.write(',');
    }
    buffer.write(raw[i]);
  }
  return buffer.toString();
}
