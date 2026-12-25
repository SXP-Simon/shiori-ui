import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../art/icons.dart';
import '../surfaces/press_surface.dart';
import '../surfaces/surface.dart';
import '../theme/motion.dart';
import '../theme/shapes.dart';
import '../theme/theme.dart';

/// Minimalist literary music player card (`所以我回归了天空` homage) featuring a
/// rotating vinyl disc with concentric grooves, track metadata, an interactive
/// 28-bar waveform scrubber, crisp play/pause button, and tabular timestamps.
///
/// Works both controlled (via [isPlaying]/[onPlayPause] and [position]/[onSeek])
/// and standalone (when [onPlayPause] is omitted, manages demo playback state
/// internally).
class ShioriAudioCard extends StatefulWidget {
  const ShioriAudioCard({
    super.key,
    required this.title,
    this.artist,
    this.album,
    this.duration = const Duration(minutes: 3, seconds: 42),
    this.position,
    this.isPlaying,
    this.waveform,
    this.onPlayPause,
    this.onSeek,
    this.accentColor,
  });

  /// Track title.
  final String title;

  /// Optional performer or composer name.
  final String? artist;

  /// Optional album or anthology label.
  final String? album;

  /// Total track length.
  final Duration duration;

  /// Optional playback position for controlled usage.
  final Duration? position;

  /// Optional playback state for controlled usage.
  final bool? isPlaying;

  /// Optional waveform amplitudes normalized to `0.0..1.0`. Resampled to 28
  /// bars or replaced with a quiet default contour when null or empty.
  final List<double>? waveform;

  /// Optional play/pause handler. When null, the card toggles internal demo
  /// playback cleanly.
  final VoidCallback? onPlayPause;

  /// Optional seek callback invoked on waveform tap or horizontal drag.
  final ValueChanged<Duration>? onSeek;

  /// Accent color for played waveform bars, vinyl label, and active control.
  final Color? accentColor;

  @override
  State<ShioriAudioCard> createState() => _ShioriAudioCardState();
}

class _ShioriAudioCardState extends State<ShioriAudioCard>
    with SingleTickerProviderStateMixin {
  static const int _barCount = 28;
  static const Duration _tickInterval = Duration(milliseconds: 250);

  static const List<double> _defaultWaveform = <double>[
    0.18, 0.28, 0.36, 0.24, 0.44, 0.62, 0.48, 0.32, 0.56, 0.78,
    0.92, 0.68, 0.52, 0.40, 0.66, 0.84, 0.74, 0.58, 0.42, 0.72,
    0.96, 0.76, 0.54, 0.38, 0.48, 0.34, 0.26, 0.16,
  ];

  late final AnimationController _spinController;
  late bool _internalPlaying;
  late Duration _internalPosition;
  Timer? _demoTimer;
  double? _dragProgress;

  bool get _effectivePlaying => widget.onPlayPause != null
      ? (widget.isPlaying ?? _internalPlaying)
      : _internalPlaying;

  Duration get _effectivePosition =>
      (widget.onSeek != null && widget.position != null)
          ? _clampDuration(widget.position!, widget.duration)
          : _clampDuration(_internalPosition, widget.duration);

  @override
  void initState() {
    super.initState();
    _internalPlaying = widget.isPlaying ?? false;
    _internalPosition = widget.position ?? Duration.zero;
    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncSpinAndTimer();
  }

  @override
  void didUpdateWidget(ShioriAudioCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.position != oldWidget.position && widget.position != null) {
      _internalPosition = _clampDuration(widget.position!, widget.duration);
    }
    if (widget.onPlayPause == null &&
        widget.isPlaying != oldWidget.isPlaying &&
        widget.isPlaying != null) {
      _internalPlaying = widget.isPlaying!;
    }
    _syncSpinAndTimer();
  }

  @override
  void dispose() {
    _demoTimer?.cancel();
    _spinController.dispose();
    super.dispose();
  }

  void _syncSpinAndTimer() {
    final playing = _effectivePlaying;
    final animationsDisabled = context.animationsDisabled;

    if (playing && !animationsDisabled) {
      if (!_spinController.isAnimating) {
        _spinController.repeat();
      }
    } else {
      if (_spinController.isAnimating) {
        _spinController.stop();
      }
    }

    final shouldRunDemoTimer = playing && widget.onPlayPause == null;
    if (shouldRunDemoTimer) {
      _demoTimer ??= Timer.periodic(_tickInterval, (_) {
        if (!mounted) return;
        final next = _internalPosition + _tickInterval;
        if (widget.duration > Duration.zero && next >= widget.duration) {
          setState(() {
            _internalPosition = widget.duration;
            _internalPlaying = false;
          });
          _demoTimer?.cancel();
          _demoTimer = null;
          _spinController.stop();
        } else {
          setState(() {
            _internalPosition = next;
          });
        }
      });
    } else {
      _demoTimer?.cancel();
      _demoTimer = null;
    }
  }

  void _handlePlayPause() {
    if (widget.onPlayPause != null) {
      widget.onPlayPause!();
      return;
    }
    setState(() {
      if (!_internalPlaying &&
          widget.duration > Duration.zero &&
          _internalPosition >= widget.duration) {
        _internalPosition = Duration.zero;
      }
      _internalPlaying = !_internalPlaying;
    });
    _syncSpinAndTimer();
  }

  void _seekToProgress(double rawProgress, {bool commit = true}) {
    final clamped = rawProgress.clamp(0.0, 1.0);
    final totalMs = widget.duration.inMilliseconds;
    final target = totalMs > 0
        ? Duration(milliseconds: (totalMs * clamped).round())
        : Duration.zero;

    if (commit) {
      setState(() {
        _dragProgress = null;
        if (widget.onSeek == null || widget.position == null) {
          _internalPosition = target;
        }
      });
      widget.onSeek?.call(target);
    } else {
      setState(() {
        _dragProgress = clamped;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.shioriText;
    final accent = widget.accentColor ?? colors.secondary;
    final playing = _effectivePlaying;
    final pos = _effectivePosition;
    final totalMs = widget.duration.inMilliseconds;
    final progress = _dragProgress ??
        (totalMs > 0 ? (pos.inMilliseconds / totalMs).clamp(0.0, 1.0) : 0.0);
    final displayPosition = _dragProgress != null && totalMs > 0
        ? Duration(milliseconds: (totalMs * _dragProgress!).round())
        : pos;
    final bars = _resampleBars(widget.waveform, _barCount, _defaultWaveform);
    final hasArtist = widget.artist != null && widget.artist!.trim().isNotEmpty;
    final hasAlbum = widget.album != null && widget.album!.trim().isNotEmpty;
    final switchDuration = context.motionDuration(
      const Duration(milliseconds: 180),
    );

    final buttonFill = playing ? accent : colors.primary;
    final buttonFg = widget.accentColor != null && playing
        ? (buttonFill.computeLuminance() > 0.46
            ? const Color(0xFF141416)
            : const Color(0xFFFFFFFF))
        : (playing ? colors.onSecondary : colors.onPrimary);

    final playButton = ShioriPressSurface(
      onPressed: _handlePlayPause,
      look: ShioriPressLook.ink,
      fill: buttonFill,
      borderRadius: ShioriRadius.full,
      minimumSize: const Size(42, 42),
      semanticLabel: playing ? '暂停' : '播放',
      child: SizedBox(
        width: 42,
        height: 42,
        child: Center(
          child: AnimatedSwitcher(
            duration: switchDuration,
            transitionBuilder: (child, animation) =>
                FadeTransition(opacity: animation, child: child),
            child: playing
                ? ShioriIcon(
                    ShioriIcons.pause,
                    key: const ValueKey<bool>(true),
                    size: 17,
                    color: buttonFg,
                    filled: true,
                  )
                : Padding(
                    key: const ValueKey<bool>(false),
                    padding: const EdgeInsets.only(left: 2),
                    child: ShioriIcon(
                      ShioriIcons.play,
                      size: 17,
                      color: buttonFg,
                      filled: true,
                    ),
                  ),
          ),
        ),
      ),
    );

    return ShioriSurface(
      borderRadius: ShioriRadius.lg,
      level: context.raisedSurfaceLevel,
      showShadow: true,
      showBorder: true,
      showTopHighlight: true,
      padding: const EdgeInsets.all(18),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isNarrow =
              constraints.hasBoundedWidth && constraints.maxWidth < 310;
          final discSize = isNarrow ? 60.0 : 72.0;

          final vinyl = AnimatedBuilder(
            animation: _spinController,
            builder: (context, child) {
              return Transform.rotate(
                angle: _spinController.value * math.pi * 2,
                child: child,
              );
            },
            child: SizedBox(
              width: discSize,
              height: discSize,
              child: CustomPaint(
                painter: _VinylDiscPainter(
                  accent: accent,
                  isDark: colors.isDark,
                  rimColor: colors.border,
                  playing: playing,
                ),
              ),
            ),
          );

          final metadata = Column(
            crossAxisAlignment: isNarrow
                ? CrossAxisAlignment.center
                : CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  ShioriIcon(
                    ShioriIcons.music,
                    size: 11.5,
                    color: accent.withValues(alpha: 0.85),
                  ),
                  const SizedBox(width: 5),
                  Flexible(
                    child: Text(
                      hasAlbum ? widget.album!.trim() : 'VINYL NOTE',
                      style: text.labelSmall.copyWith(
                        color: accent.withValues(alpha: 0.9),
                        fontSize: 10.5,
                        letterSpacing: hasAlbum ? 0.3 : 1.0,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                widget.title,
                style: text.headlineSmall.copyWith(
                  color: colors.foreground,
                  height: 1.25,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: isNarrow ? TextAlign.center : TextAlign.start,
              ),
              if (hasArtist) ...<Widget>[
                const SizedBox(height: 2),
                Text(
                  widget.artist!.trim(),
                  style: text.bodySmall.copyWith(
                    color: colors.mutedForeground,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: isNarrow ? TextAlign.center : TextAlign.start,
                ),
              ],
            ],
          );

          final header = isNarrow
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    vinyl,
                    const SizedBox(height: 12),
                    metadata,
                    const SizedBox(height: 12),
                    playButton,
                  ],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    vinyl,
                    const SizedBox(width: 16),
                    Expanded(child: metadata),
                    const SizedBox(width: 12),
                    playButton,
                  ],
                );

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              header,
              const SizedBox(height: 16),
              _WaveformScrubber(
                bars: bars,
                progress: progress,
                accent: accent,
                inactiveColor: colors.faintForeground.withValues(
                  alpha: colors.isDark ? 0.34 : 0.32,
                ),
                onScrubUpdate: (value) => _seekToProgress(value, commit: false),
                onTapSeek: (value) => _seekToProgress(value, commit: true),
                onScrubEnd: () =>
                    _seekToProgress(_dragProgress ?? progress, commit: true),
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    _formatDuration(displayPosition),
                    style: text.monoSmall.copyWith(
                      color: colors.foreground.withValues(alpha: 0.8),
                      fontSize: 11,
                    ),
                  ),
                  Text(
                    _formatDuration(widget.duration),
                    style: text.monoSmall.copyWith(
                      color: colors.faintForeground,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _VinylDiscPainter extends CustomPainter {
  const _VinylDiscPainter({
    required this.accent,
    required this.isDark,
    required this.rimColor,
    required this.playing,
  });

  final Color accent;
  final bool isDark;
  final Color rimColor;
  final bool playing;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide / 2 - 1;

    // Outer vinyl base.
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = isDark ? const Color(0xFF131316) : const Color(0xFF232428),
    );

    // Subtle specular sheen so rotation reads clearly.
    final sheenPaint = Paint()
      ..shader = SweepGradient(
        colors: <Color>[
          const Color(0x00FFFFFF),
          Color(playing ? 0x26FFFFFF : 0x16FFFFFF),
          const Color(0x00FFFFFF),
          Color(playing ? 0x20FFFFFF : 0x12FFFFFF),
          const Color(0x00FFFFFF),
        ],
        stops: const <double>[0.0, 0.2, 0.45, 0.72, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius - 1.5, sheenPaint);

    // Concentric micro grooves.
    final groovePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.65
      ..color = const Color(0x20FFFFFF);
    for (var i = 1; i <= 5; i++) {
      final r = radius * (0.44 + i * 0.095);
      canvas.drawCircle(center, r, groovePaint);
    }

    // Center accent paper label.
    final labelRadius = radius * 0.36;
    canvas.drawCircle(center, labelRadius, Paint()..color = accent);

    // Tiny decorative index tick on label so rotation angle is unmistakable.
    canvas.drawCircle(
      Offset(center.dx + labelRadius * 0.56, center.dy),
      1.6,
      Paint()..color = const Color(0xE6FFFFFF),
    );

    // Inner label hairline ring.
    canvas.drawCircle(
      center,
      labelRadius * 0.78,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.6
        ..color = const Color(0x45FFFFFF),
    );

    // Spindle hole.
    canvas.drawCircle(
      center,
      radius * 0.085,
      Paint()
        ..color = isDark ? const Color(0xFF1E1E21) : const Color(0xFFFAFBF7),
    );

    // Subtle outer border rim.
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..color = rimColor.withValues(alpha: isDark ? 0.5 : 0.45),
    );
  }

  @override
  bool shouldRepaint(_VinylDiscPainter oldDelegate) =>
      oldDelegate.accent != accent ||
      oldDelegate.isDark != isDark ||
      oldDelegate.rimColor != rimColor ||
      oldDelegate.playing != playing;
}

class _WaveformScrubber extends StatelessWidget {
  const _WaveformScrubber({
    required this.bars,
    required this.progress,
    required this.accent,
    required this.inactiveColor,
    required this.onScrubUpdate,
    required this.onTapSeek,
    required this.onScrubEnd,
  });

  final List<double> bars;
  final double progress;
  final Color accent;
  final Color inactiveColor;
  final ValueChanged<double> onScrubUpdate;
  final ValueChanged<double> onTapSeek;
  final VoidCallback onScrubEnd;

  double _fractionForDx(double dx, double width) {
    if (width <= 0) return 0.0;
    return (dx / width).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      slider: true,
      label: '播放进度条',
      value: '${(progress * 100).round()}%',
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.hasBoundedWidth
              ? constraints.maxWidth
              : 240.0;
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (details) =>
                onTapSeek(_fractionForDx(details.localPosition.dx, width)),
            onHorizontalDragStart: (details) =>
                onScrubUpdate(_fractionForDx(details.localPosition.dx, width)),
            onHorizontalDragUpdate: (details) =>
                onScrubUpdate(_fractionForDx(details.localPosition.dx, width)),
            onHorizontalDragEnd: (_) => onScrubEnd(),
            child: SizedBox(
              height: 30,
              width: double.infinity,
              child: CustomPaint(
                painter: _WaveformPainter(
                  bars: bars,
                  progress: progress,
                  activeColor: accent,
                  inactiveColor: inactiveColor,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _WaveformPainter extends CustomPainter {
  const _WaveformPainter({
    required this.bars,
    required this.progress,
    required this.activeColor,
    required this.inactiveColor,
  });

  final List<double> bars;
  final double progress;
  final Color activeColor;
  final Color inactiveColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (bars.isEmpty) return;

    final count = bars.length;
    final slotWidth = size.width / count;
    final barWidth = (slotWidth * 0.46).clamp(2.0, 5.0);
    final midY = size.height / 2;
    final activePaint = Paint()..color = activeColor;
    final inactivePaint = Paint()..color = inactiveColor;

    for (var i = 0; i < count; i++) {
      final amp = bars[i].isFinite ? bars[i].clamp(0.12, 1.0) : 0.15;
      final barHeight = (size.height * 0.88 * amp).clamp(4.0, size.height);
      final left = i * slotWidth + (slotWidth - barWidth) / 2;
      final fraction = (i + 0.5) / count;
      final isPlayed = fraction <= progress;
      final rRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(left, midY - barHeight / 2, barWidth, barHeight),
        const Radius.circular(2),
      );
      canvas.drawRRect(rRect, isPlayed ? activePaint : inactivePaint);
    }

    // Fine playhead needle at the exact seek position.
    if (progress > 0.0 && progress < 1.0) {
      final x = (size.width * progress).clamp(1.0, size.width - 1.0);
      canvas.drawLine(
        Offset(x, 1),
        Offset(x, size.height - 1),
        Paint()
          ..color = activeColor.withValues(alpha: 0.55)
          ..strokeWidth = 1.2,
      );
    }
  }

  @override
  bool shouldRepaint(_WaveformPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.activeColor != activeColor ||
      oldDelegate.inactiveColor != inactiveColor ||
      !_listsEqual(oldDelegate.bars, bars);
}

List<double> _resampleBars(
  List<double>? source,
  int targetCount,
  List<double> fallback,
) {
  final input = (source != null && source.isNotEmpty) ? source : fallback;
  if (input.length == targetCount) return input;
  final result = List<double>.filled(targetCount, 0.2);
  for (var i = 0; i < targetCount; i++) {
    final pos = i * (input.length - 1) / math.max(1, targetCount - 1);
    final lower = pos.floor();
    final upper = pos.ceil().clamp(0, input.length - 1);
    final t = pos - lower;
    final value = input[lower] * (1 - t) + input[upper] * t;
    result[i] = value.isFinite ? value.clamp(0.0, 1.0) : 0.2;
  }
  return result;
}

Duration _clampDuration(Duration value, Duration maxDuration) {
  if (value.isNegative) return Duration.zero;
  if (maxDuration > Duration.zero && value > maxDuration) return maxDuration;
  return value;
}

String _formatDuration(Duration duration) {
  final safe = duration.isNegative ? Duration.zero : duration;
  final totalSeconds = safe.inSeconds;
  final minutes = totalSeconds ~/ 60;
  final seconds = totalSeconds % 60;
  return '${minutes.toString().padLeft(2, '0')}:'
      '${seconds.toString().padLeft(2, '0')}';
}

bool _listsEqual(List<double> a, List<double> b) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
