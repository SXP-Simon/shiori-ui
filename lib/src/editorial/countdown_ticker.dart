import 'dart:async';

import 'package:flutter/widgets.dart';

import '../surfaces/surface.dart';
import '../theme/motion.dart';
import '../theme/shapes.dart';
import '../theme/theme.dart';

/// Poetic countdown ticker inspired by `heliannuits.me`, featuring a softly
/// pulsing status indicator, crisp registration corner ticks, live tabular
/// pixel numerals (`211日 06时 59分 54秒`), and a quiet italic footnote.
class ShioriCountdownBanner extends StatefulWidget {
  const ShioriCountdownBanner({
    super.key,
    this.label = '世界の終わりまで',
    this.targetDate,
    this.footnote = '※ 预言是假的。明天也会到来。',
    this.accentColor,
    this.compact = false,
    this.tick = true,
  });

  /// Heading label displayed beside the pulsing status dot.
  final String label;

  /// Optional target timestamp. When omitted, defaults to 211 days, 6 hours,
  /// 59 minutes, and 54 seconds after first mount.
  final DateTime? targetDate;

  /// Optional poetic footnote displayed underneath the countdown.
  final String? footnote;

  /// Accent color for the status dot, corner ticks, and unit markers.
  final Color? accentColor;

  /// Renders a tighter vertical and typographic layout.
  final bool compact;

  /// Enables the live 1-second timer and gentle status-dot pulse. Set to
  /// `false` in static previews or deterministic widget tests.
  final bool tick;

  @override
  State<ShioriCountdownBanner> createState() => _ShioriCountdownBannerState();
}

class _ShioriCountdownBannerState extends State<ShioriCountdownBanner>
    with SingleTickerProviderStateMixin {
  late DateTime _effectiveTarget;
  late Duration _remaining;
  late final AnimationController _pulseController;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _effectiveTarget = widget.targetDate ??
        DateTime.now().add(
          const Duration(days: 211, hours: 6, minutes: 59, seconds: 54),
        );
    _remaining = _computeRemaining();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
      value: 0.75,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncTickerAndPulse();
  }

  @override
  void didUpdateWidget(ShioriCountdownBanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.targetDate != oldWidget.targetDate &&
        widget.targetDate != null) {
      _effectiveTarget = widget.targetDate!;
      _remaining = _computeRemaining();
    }
    _syncTickerAndPulse();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  Duration _computeRemaining() {
    final diff = _effectiveTarget.difference(DateTime.now());
    return diff.isNegative ? Duration.zero : diff;
  }

  void _syncTickerAndPulse() {
    if (widget.tick) {
      _timer ??= Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;
        final next = _computeRemaining();
        if (next != _remaining) {
          setState(() {
            _remaining = next;
          });
        }
        if (next == Duration.zero) {
          _timer?.cancel();
          _timer = null;
        }
      });
    } else {
      _timer?.cancel();
      _timer = null;
    }

    final shouldPulse = widget.tick && !context.animationsDisabled;
    if (shouldPulse) {
      if (!_pulseController.isAnimating) {
        _pulseController.repeat(reverse: true);
      }
    } else {
      _pulseController.stop();
      _pulseController.value = 0.85;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.shioriText;
    final accent = widget.accentColor ?? colors.secondary;
    final hasFootnote = widget.footnote != null &&
        widget.footnote!.trim().isNotEmpty;

    final days = _remaining.inDays;
    final hours = _remaining.inHours % 24;
    final minutes = _remaining.inMinutes % 60;
    final seconds = _remaining.inSeconds % 60;

    final numStyle = text.pixelDisplay.copyWith(
      color: colors.foreground,
      fontSize: widget.compact ? 19 : 25,
      letterSpacing: widget.compact ? 0.6 : 1.0,
      height: 1.2,
      fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
    );
    final unitStyle = text.pixelLabel.copyWith(
      color: accent.withValues(alpha: 0.85),
      fontSize: widget.compact ? 11.5 : 13,
      letterSpacing: 0.3,
      height: 1.2,
    );

    final countdownRow = Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.end,
      spacing: widget.compact ? 7 : 10,
      runSpacing: 4,
      children: <Widget>[
        _TimeUnit(
          value: '$days',
          unit: '日',
          valueStyle: numStyle,
          unitStyle: unitStyle,
        ),
        _TimeUnit(
          value: hours.toString().padLeft(2, '0'),
          unit: '时',
          valueStyle: numStyle,
          unitStyle: unitStyle,
        ),
        _TimeUnit(
          value: minutes.toString().padLeft(2, '0'),
          unit: '分',
          valueStyle: numStyle,
          unitStyle: unitStyle,
        ),
        _TimeUnit(
          value: seconds.toString().padLeft(2, '0'),
          unit: '秒',
          valueStyle: numStyle,
          unitStyle: unitStyle,
        ),
      ],
    );

    return ShioriSurface(
      borderRadius: ShioriRadius.sm,
      level: context.raisedSurfaceLevel,
      borderColor: colors.border.withValues(alpha: 0.85),
      showBorder: true,
      showTopHighlight: true,
      showShadow: false,
      clip: true,
      child: Stack(
        children: <Widget>[
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _CornerTickPainter(
                  color: accent.withValues(alpha: colors.isDark ? 0.65 : 0.52),
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: widget.compact ? 16 : 22,
              vertical: widget.compact ? 14 : 20,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    AnimatedBuilder(
                      animation: _pulseController,
                      builder: (context, _) {
                        final t = _pulseController.value;
                        return SizedBox(
                          width: 14,
                          height: 14,
                          child: Center(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: accent.withValues(
                                  alpha: 0.45 + 0.55 * t,
                                ),
                                boxShadow: <BoxShadow>[
                                  BoxShadow(
                                    color: accent.withValues(alpha: 0.35 * t),
                                    blurRadius: 4 + 4 * t,
                                    spreadRadius: 0.5 * t,
                                  ),
                                ],
                              ),
                              child: const SizedBox(width: 6.5, height: 6.5),
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        widget.label,
                        style: text.pixelLabel.copyWith(
                          color: colors.mutedForeground,
                          fontSize: widget.compact ? 11.5 : 12.5,
                          letterSpacing: 1.0,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: widget.compact ? 8 : 12),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: countdownRow,
                ),
                if (hasFootnote) ...<Widget>[
                  SizedBox(height: widget.compact ? 8 : 12),
                  Text(
                    widget.footnote!.trim(),
                    textAlign: TextAlign.center,
                    style: text.labelSmall.copyWith(
                      fontFamily: text.serifFontFamily ?? 'Noto Serif SC',
                      fontFamilyFallback: text.quote.fontFamilyFallback,
                      fontStyle: FontStyle.italic,
                      color: colors.faintForeground,
                      height: 1.45,
                      letterSpacing: 0.2,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TimeUnit extends StatelessWidget {
  const _TimeUnit({
    required this.value,
    required this.unit,
    required this.valueStyle,
    required this.unitStyle,
  });

  final String value;
  final String unit;
  final TextStyle valueStyle;
  final TextStyle unitStyle;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: <Widget>[
        Text(value, style: valueStyle),
        const SizedBox(width: 2),
        Text(unit, style: unitStyle),
      ],
    );
  }
}

class _CornerTickPainter extends CustomPainter {
  const _CornerTickPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const inset = 6.0;
    const len = 9.0;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.25
      ..strokeCap = StrokeCap.round;

    const left = inset;
    const top = inset;
    final right = size.width - inset;
    final bottom = size.height - inset;

    // Top-left.
    canvas.drawLine(
      const Offset(left, top),
      const Offset(left + len, top),
      paint,
    );
    canvas.drawLine(
      const Offset(left, top),
      const Offset(left, top + len),
      paint,
    );
    // Top-right.
    canvas.drawLine(Offset(right - len, top), Offset(right, top), paint);
    canvas.drawLine(Offset(right, top), Offset(right, top + len), paint);
    // Bottom-left.
    canvas.drawLine(Offset(left, bottom), Offset(left + len, bottom), paint);
    canvas.drawLine(Offset(left, bottom - len), Offset(left, bottom), paint);
    // Bottom-right.
    canvas.drawLine(
      Offset(right - len, bottom),
      Offset(right, bottom),
      paint,
    );
    canvas.drawLine(
      Offset(right, bottom - len),
      Offset(right, bottom),
      paint,
    );
  }

  @override
  bool shouldRepaint(_CornerTickPainter oldDelegate) =>
      oldDelegate.color != color;
}
