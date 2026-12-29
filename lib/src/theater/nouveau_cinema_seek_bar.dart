import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/nouveau_labels.dart';
import '../theme/nouveau_palette.dart';
import 'nouveau_cinema_controls.dart';

/// A controlled video timeline. Rebuild it with the latest [position],
/// [duration] and [buffered] values. While a drag is active the thumb and
/// timestamp follow the pointer, independently of the playback clock.
///
/// [onSeek] runs once per tap, drag release, keyboard step or accessibility
/// adjustment. Cancelled drags leave the player alone. A zero or unknown
/// duration and a null [onSeek] both disable input.
///
/// Set [height] to the stage's [NouveauCinemaLayout.seekHeight]. A desktop
/// timeline expands on hover. Touch timelines retain the full hit area above
/// the low track. Time always runs from left to right.
class NouveauCinemaSeekBar extends StatefulWidget {
  const NouveauCinemaSeekBar({
    super.key,
    required this.position,
    required this.duration,
    required this.onSeek,
    this.buffered = Duration.zero,
    this.step = const Duration(seconds: 10),
    this.desktop = false,
    this.height,
    this.style,
    this.focusNode,
    this.semanticLabel,
    this.semanticFormatter,
    this.onSeekStart,
  }) : assert(height == null || height >= 0);

  final Duration position;
  final Duration duration;
  final Duration buffered;
  final Duration step;
  final bool desktop;
  final double? height;
  final NouveauCinemaControlsStyle? style;
  final FocusNode? focusNode;
  final String? semanticLabel;
  final String Function(Duration position, Duration duration)?
  semanticFormatter;

  /// Called on initial contact, or just before a keyboard or screen reader
  /// action. This lets the host invalidate gestures across source changes.
  final VoidCallback? onSeekStart;
  final ValueChanged<Duration>? onSeek;

  @override
  State<NouveauCinemaSeekBar> createState() => _NouveauCinemaSeekBarState();
}

class _NouveauCinemaSeekBarState extends State<NouveauCinemaSeekBar> {
  double? _preview;
  double? _hover;
  bool _focused = false;
  bool _dragging = false;

  bool get _enabled => widget.duration > Duration.zero && widget.onSeek != null;

  @override
  void didUpdateWidget(NouveauCinemaSeekBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.desktop) _hover = null;
    if (!_enabled) {
      _dragging = false;
      _preview = _hover = null;
    }
  }

  Duration _bound(Duration value) =>
      value.isNegative || widget.duration <= Duration.zero
      ? Duration.zero
      : value > widget.duration
      ? widget.duration
      : value;

  double _fraction(Duration value) => widget.duration <= Duration.zero
      ? 0
      : _bound(value).inMicroseconds / widget.duration.inMicroseconds;

  Duration get _step =>
      widget.step > Duration.zero ? widget.step : const Duration(seconds: 10);

  static String _clock(Duration value) {
    final hours = value.inHours;
    String pair(int n) => n.toString().padLeft(2, '0');
    return '${hours > 0 ? '$hours:' : ''}${pair(value.inMinutes % 60)}:${pair(value.inSeconds % 60)}';
  }

  String _describe(Duration target) =>
      widget.semanticFormatter?.call(target, widget.duration) ??
      '${_clock(target)} / ${_clock(widget.duration)}';

  void _cancel() {
    if (_preview == null && !_dragging) return;
    setState(() {
      _preview = null;
      _dragging = false;
    });
  }

  void _commit(Duration target, {bool pointer = false}) {
    _cancel();
    if (!_enabled) return;
    if (!pointer) widget.onSeekStart?.call();
    widget.onSeek?.call(_bound(target));
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (!_enabled || event is KeyUpEvent || event.synthesized) {
      return KeyEventResult.ignored;
    }
    final keyboard = HardwareKeyboard.instance;
    if (keyboard.isControlPressed ||
        keyboard.isMetaPressed ||
        keyboard.isAltPressed ||
        keyboard.isShiftPressed) {
      return KeyEventResult.ignored;
    }
    if (_dragging && event.logicalKey == LogicalKeyboardKey.escape) {
      _cancel();
      return KeyEventResult.handled;
    }
    final position = _bound(widget.position);
    final target = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowRight ||
      LogicalKeyboardKey.arrowUp => position + _step,
      LogicalKeyboardKey.arrowLeft ||
      LogicalKeyboardKey.arrowDown => position - _step,
      LogicalKeyboardKey.home => Duration.zero,
      LogicalKeyboardKey.end => widget.duration,
      _ => null,
    };
    if (target == null) return KeyEventResult.ignored;
    _commit(target);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final style = widget.style ?? NouveauCinemaControlsStyle.of(context);
    final position = _bound(widget.position);
    final previous = _bound(position - _step);
    final next = _bound(position + _step);
    final canIncrease = _enabled && next > position;
    final canDecrease = _enabled && previous < position;
    return Semantics(
      container: true,
      slider: true,
      enabled: _enabled,
      focusable: _enabled,
      focused: _focused,
      label:
          widget.semanticLabel ??
          context.nouveauText('播放进度', 'Playback position'),
      value: widget.duration > Duration.zero ? _describe(position) : null,
      increasedValue: canIncrease ? _describe(next) : null,
      decreasedValue: canDecrease ? _describe(previous) : null,
      onIncrease: canIncrease ? () => _commit(next) : null,
      onDecrease: canDecrease ? () => _commit(previous) : null,
      child: Focus(
        focusNode: widget.focusNode,
        canRequestFocus: _enabled,
        includeSemantics: false,
        onFocusChange: (focused) => setState(() => _focused = focused),
        onKeyEvent: _key,
        child: SizedBox(
          height: widget.height ?? (widget.desktop ? 20 : 36),
          child: LayoutBuilder(
            builder: (context, bounds) {
              final width = bounds.maxWidth;
              if (!width.isFinite || width <= 0 || bounds.maxHeight <= 0) {
                return const SizedBox.shrink();
              }
              final margin = math.min(
                width / 4,
                widget.desktop ? 16.0 : style.touchTrackMargin.left,
              );
              double at(Offset local) =>
                  ((local.dx - margin) / (width - margin * 2)).clamp(0.0, 1.0);
              final hover = _enabled && widget.desktop;
              final preview = _preview ?? _hover;
              return MouseRegion(
                cursor: _enabled ? SystemMouseCursors.click : MouseCursor.defer,
                onHover: hover
                    ? (e) => setState(() => _hover = at(e.localPosition))
                    : null,
                onExit: (_) {
                  if (_hover != null) setState(() => _hover = null);
                },
                // A cancelled pointer can also dispatch a drag end. Clear the
                // preview before the gesture recognizer has a chance to commit.
                child: Listener(
                  onPointerCancel: (_) => _cancel(),
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    excludeFromSemantics: true,
                    dragStartBehavior: DragStartBehavior.down,
                    onHorizontalDragDown: !_enabled
                        ? null
                        : (e) {
                            widget.onSeekStart?.call();
                            setState(() {
                              _hover = null;
                              _preview = at(e.localPosition);
                            });
                          },
                    onHorizontalDragStart: !_enabled
                        ? null
                        : (e) {
                            setState(() {
                              _dragging = true;
                              _preview = at(e.localPosition);
                            });
                          },
                    onHorizontalDragUpdate: !_enabled
                        ? null
                        : (e) {
                            if (_dragging) {
                              setState(() => _preview = at(e.localPosition));
                            }
                          },
                    onHorizontalDragEnd: !_enabled
                        ? null
                        : (_) {
                            if (_dragging && _preview != null) {
                              _commit(
                                widget.duration * _preview!,
                                pointer: true,
                              );
                            }
                          },
                    onHorizontalDragCancel: _cancel,
                    onTapUp: !_enabled
                        ? null
                        : (e) => _commit(
                            widget.duration * at(e.localPosition),
                            pointer: true,
                          ),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned.fill(
                          child: RepaintBoundary(
                            child: CustomPaint(
                              painter: _TimelinePainter(
                                style: style,
                                margin: margin,
                                desktop: widget.desktop,
                                focused: _focused,
                                active: preview != null,
                                enabled: _enabled,
                                played: _preview ?? _fraction(position),
                                buffered: _fraction(widget.buffered),
                                hover: _hover,
                              ),
                            ),
                          ),
                        ),
                        if (preview != null)
                          Positioned(
                            bottom: bounds.maxHeight,
                            left: margin,
                            right: margin,
                            child: ExcludeSemantics(
                              child: Align(
                                alignment: Alignment(2 * preview - 1, 0),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: NouveauColors.cinemaBackground
                                          .withValues(alpha: .84),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 5,
                                    ),
                                    child: Text(
                                      _clock(widget.duration * preview),
                                      style: style.timeStyle,
                                      textDirection: TextDirection.ltr,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _TimelinePainter extends CustomPainter {
  const _TimelinePainter({
    required this.style,
    required this.margin,
    required this.desktop,
    required this.focused,
    required this.active,
    required this.enabled,
    required this.played,
    required this.buffered,
    required this.hover,
  });

  final NouveauCinemaControlsStyle style;
  final bool desktop, focused, active, enabled;
  final double margin, played, buffered;
  final double? hover;

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width - margin * 2;
    final expanded = focused || desktop && active;
    final thickness = math.min(
      size.height,
      expanded ? style.hoverTrackHeight : style.trackHeight,
    );
    final alignment = desktop ? 0.0 : style.touchTrackAlignment.y;
    final center = size.height / 2 + alignment * (size.height - thickness) / 2;
    void segment(double fraction, Color color) {
      if (fraction <= 0) return;
      final rect = Rect.fromLTWH(
        margin,
        center - thickness / 2,
        width * fraction,
        thickness,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(thickness / 2)),
        Paint()..color = color,
      );
    }

    segment(1, style.track);
    if (hover != null) segment(hover!, style.track);
    segment(buffered, style.buffered);
    segment(played, style.accent);
    if (!enabled || desktop && !expanded) return;
    final thumb = Offset(margin + width * played, center);
    final radius = math.min(
      style.thumbSize / 2,
      math.min(size.height - center, margin),
    );
    if (focused) {
      canvas.drawCircle(
        thumb,
        radius + 2,
        Paint()..color = NouveauColors.cinemaForeground,
      );
    }
    canvas.drawCircle(thumb, radius, Paint()..color = style.accent);
  }

  @override
  bool shouldRepaint(_TimelinePainter old) =>
      style.accent != old.style.accent ||
      margin != old.margin ||
      desktop != old.desktop ||
      focused != old.focused ||
      active != old.active ||
      enabled != old.enabled ||
      played != old.played ||
      buffered != old.buffered ||
      hover != old.hover;
}
