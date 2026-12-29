import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../theme/nouveau_labels.dart';
import '../theme/nouveau_palette.dart';
import '../theme/nouveau_theme.dart';

/// Geometry for a bounded video stage. Supply the size from a LayoutBuilder
/// inside the video route and only the insets still covering the video.
///
/// The same measurements drive the timeline, caption bands and gesture
/// surfaces so a change in the controls never leaves a second hit area.
@immutable
class NouveauCinemaLayout {
  const NouveauCinemaLayout({
    required this.size,
    required this.desktop,
    this.inline = false,
    this.safeArea = EdgeInsets.zero,
  });

  final Size size;
  final bool desktop;

  /// A compact embedded player with its title and episode list outside it.
  final bool inline;
  final EdgeInsets safeArea;

  double get width => math.max(0.0, size.width - safeArea.horizontal);
  double get height => math.max(0.0, size.height - safeArea.vertical);
  bool get compact => width < (desktop ? 560 : 424) || height < 260;
  bool get showSeekButtons => desktop && width >= 720;
  bool get iconOnlyEpisodes => width < (desktop ? 560 : 450);
  bool get volumeInTopBar => desktop && width < 490;
  double get barHeight => (height * .23).clamp(0.0, compact ? 40.0 : 44.0);
  double get seekHeight => desktop
      ? math.min(20.0, height * .13)
      : math.min(compact ? 26.0 : 36.0, height * .14);
  double get controlsBottom => safeArea.bottom + barHeight + seekHeight;
  double get captionTop => safeArea.top + barHeight;

  // The inline timeline sits low in its hit area. Let captions use a little
  // of the space above the track without taking taps away from the timeline.
  double get captionBottom =>
      controlsBottom + (inline ? -math.min(4.0, seekHeight * .16) : 2);
  double get previewCaptionTop => size.height * .68;

  EdgeInsets get gestureInsets => EdgeInsets.fromLTRB(
    safeArea.left + 16,
    safeArea.top + 16,
    safeArea.right + 16,
    controlsBottom,
  );

  EdgeInsets get infoInsets => EdgeInsets.fromLTRB(
    safeArea.left + 12,
    captionTop + 6,
    safeArea.right + 12,
    safeArea.bottom + barHeight + 12,
  );

  EdgeInsets get lockNoticeInsets => EdgeInsets.fromLTRB(
    safeArea.left + 16,
    safeArea.top + (compact ? 10 : 18),
    safeArea.right + 16,
    0,
  );

  /// Preferred alignment for transient playback notices such as OP/ED skip prompts.
  AlignmentGeometry get noticeAlignment => Alignment.bottomLeft;

  EdgeInsets noticeInsets({required bool barsVisible}) => EdgeInsets.fromLTRB(
    safeArea.left + (compact ? 10 : 14),
    safeArea.top + (barsVisible ? barHeight + 6 : 10),
    safeArea.right + 10 + (barsVisible && !inline ? sideButtonSize + 12 : 0),
    barsVisible
        ? controlsBottom + (compact ? 6 : 8)
        : safeArea.bottom + (compact ? 14 : 20),
  );

  /// Caption bottom clearance accounting for both the transport bar and an
  /// active bottom-left playback notice.
  double captionBottomFor({
    required bool barsVisible,
    bool noticeVisible = false,
  }) {
    if (!noticeVisible) return barsVisible ? captionBottom : 0;
    return noticeInsets(barsVisible: barsVisible).bottom + 50;
  }

  double get sideButtonSize => height < 190
      ? 30
      : compact
      ? 36
      : 42;
  double get sideIconSize => height < 190
      ? 17
      : compact
      ? 19
      : 21;
  double get sideGap => height < 190
      ? 4
      : compact
      ? 8
      : 10;

  EdgeInsets get railInsets => EdgeInsets.fromLTRB(
    0,
    captionTop,
    safeArea.right +
        (height < 190
            ? 6
            : compact
            ? 10
            : 14),
    controlsBottom,
  );
}

/// Presentation values for host-provided video controls. The host can apply
/// these directly to its native playback SDK without a UI package dependency
/// on any specific player or controller.
@immutable
class NouveauCinemaControlsStyle {
  const NouveauCinemaControlsStyle({required this.accent});

  factory NouveauCinemaControlsStyle.of(BuildContext context) =>
      NouveauCinemaControlsStyle(accent: context.nouveau.cinemaAccent);

  final Color accent;
  Color get buffered => accent.withValues(alpha: .30);
  Color get track => const Color(0x4DFFFFFF);
  double get trackHeight => 2.4;
  double get hoverTrackHeight => 5;
  double get thumbSize => 11;
  Alignment get touchTrackAlignment => const Alignment(0, .58);
  EdgeInsets get touchTrackMargin => const EdgeInsets.symmetric(horizontal: 14);
  double get playIconSize => 27;
  double get fullscreenIconSize => 26;
  TextStyle get timeStyle => const TextStyle(
    fontFamily: kNouveauCjkFont,
    color: NouveauColors.cinemaForeground,
    height: 1.1,
    fontSize: 13,
    fontWeight: FontWeight.w500,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static Duration transitionDuration(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context)
      ? Duration.zero
      : const Duration(milliseconds: 180);
}

/// Top and bottom bars, timeline and scrim above a video. The center passes
/// taps through to the host. Hiding the bars immediately disables hit testing,
/// focus traversal and semantics, including while they fade out.
class NouveauCinemaBars extends StatelessWidget {
  const NouveauCinemaBars({
    super.key,
    required this.layout,
    required this.visible,
    required this.top,
    required this.timeline,
    required this.bottom,
    this.onInteractionStart,
    this.onInteractionEnd,
  });

  final NouveauCinemaLayout layout;
  final bool visible;
  final Widget top;
  final Widget timeline;
  final Widget bottom;
  final VoidCallback? onInteractionStart;
  final VoidCallback? onInteractionEnd;

  @override
  Widget build(BuildContext context) {
    Widget bar(Widget child) => Padding(
      padding: EdgeInsets.symmetric(horizontal: layout.compact ? 4 : 10),
      child: SizedBox(height: layout.barHeight, child: child),
    );

    // The timeline always increases left to right, even in an RTL app.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Material(
        type: MaterialType.transparency,
        child: IgnorePointer(
          ignoring: !visible,
          child: ExcludeFocus(
            excluding: !visible,
            child: ExcludeSemantics(
              excluding: !visible,
              child: AnimatedSwitcher(
                duration: NouveauCinemaControlsStyle.transitionDuration(
                  context,
                ),
                child: !visible
                    ? null
                    : Stack(
                        fit: StackFit.expand,
                        children: [
                          const IgnorePointer(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Color(0x99000000),
                                    Colors.transparent,
                                    Colors.transparent,
                                    Color(0xAC000000),
                                  ],
                                  stops: [0, .32, .56, 1],
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding: layout.safeArea,
                            child: Listener(
                              onPointerDown: (_) => onInteractionStart?.call(),
                              onPointerUp: (_) => onInteractionEnd?.call(),
                              onPointerCancel: (_) => onInteractionEnd?.call(),
                              child: Column(
                                children: [
                                  bar(top),
                                  const Spacer(),
                                  timeline,
                                  bar(bottom),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Bottom transport row. [next] stays immediately to the right of [playPause].
/// The position label gives up space first when volume expands on hover.
class NouveauCinemaTransport extends StatelessWidget {
  const NouveauCinemaTransport({
    super.key,
    required this.playPause,
    required this.position,
    required this.fullscreen,
    this.next,
    this.volume,
    this.afterTime = const [],
    this.episodes,
    this.speed,
    this.subtitles,
    this.iconOnlyEpisodes = false,
    this.minWidth,
  }) : assert(minWidth == null || minWidth > 0);

  final Widget playPause;
  final Widget position;
  final Widget fullscreen;
  final Widget? next;
  final Widget? volume;
  final List<Widget> afterTime;
  final Widget? episodes;
  final Widget? speed;
  final Widget? subtitles;
  final bool iconOnlyEpisodes;

  /// Target width before scaling. Override for nonstandard slot widths.
  final double? minWidth;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final episodeWidth = iconOnlyEpisodes ? 44.0 : 104.0;
      // Allow for the slider at full expansion and the optional seek pair.
      final minimum =
          minWidth ??
          320.0 +
              (episodes == null ? 0 : episodeWidth) +
              (volume == null ? 0 : 134) +
              (afterTime.isEmpty ? 0 : 106);
      return FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: box.hasBoundedWidth
              ? math.max(box.maxWidth, minimum)
              : minimum,
          height: box.hasBoundedHeight ? box.maxHeight : 44,
          child: Row(
            children: [
              SizedBox(width: 44, child: playPause),
              ?next,
              ?volume,
              const SizedBox(width: 4),
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: FittedBox(fit: BoxFit.scaleDown, child: position),
                    ),
                    if (afterTime.isNotEmpty) const SizedBox(width: 10),
                    ...afterTime,
                  ],
                ),
              ),
              if (episodes != null)
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: episodeWidth),
                  child: FittedBox(fit: BoxFit.scaleDown, child: episodes),
                ),
              ?speed,
              ?subtitles,
              SizedBox(width: 44, child: fullscreen),
            ],
          ),
        ),
      );
    },
  );
}

/// A labeled white action icon for a cinema bar or inline action strip.
class NouveauCinemaIconButton extends StatelessWidget {
  const NouveauCinemaIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.iconSize = 22,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final double iconSize;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    color: NouveauColors.cinemaForeground,
    icon: Icon(icon, size: iconSize),
    onPressed: onPressed,
  );
}

/// Play/pause action driven by the player's confirmed [playing] state.
/// Pass a null [onPressed] while unavailable. The default tooltip describes
/// the next action and follows the nearest locale.
class NouveauCinemaPlayPauseButton extends StatelessWidget {
  const NouveauCinemaPlayPauseButton({
    super.key,
    required this.playing,
    required this.onPressed,
    this.tooltip,
    this.style,
  });

  final bool playing;
  final VoidCallback? onPressed;
  final String? tooltip;
  final NouveauCinemaControlsStyle? style;

  @override
  Widget build(BuildContext context) {
    final progress = playing ? 1.0 : 0.0;
    return IconButton(
      tooltip:
          tooltip ??
          (playing
              ? context.nouveauText('暂停', 'Pause')
              : context.nouveauText('播放', 'Play')),
      onPressed: onPressed,
      color: NouveauColors.cinemaForeground,
      iconSize: (style ?? NouveauCinemaControlsStyle.of(context)).playIconSize,
      icon: TweenAnimationBuilder<double>(
        tween: Tween(begin: progress, end: progress),
        duration: NouveauCinemaControlsStyle.transitionDuration(context),
        builder: (_, value, _) => AnimatedIcon(
          icon: AnimatedIcons.play_pause,
          progress: AlwaysStoppedAnimation(value),
          textDirection: TextDirection.ltr,
        ),
      ),
    );
  }
}

/// Fullscreen action for a video surface. The host owns route changes and
/// reports the current [fullscreen] state, including external exits.
class NouveauCinemaFullscreenButton extends StatelessWidget {
  const NouveauCinemaFullscreenButton({
    super.key,
    required this.fullscreen,
    required this.onPressed,
    this.tooltip,
    this.style,
  });

  final bool fullscreen;
  final VoidCallback? onPressed;
  final String? tooltip;
  final NouveauCinemaControlsStyle? style;

  @override
  Widget build(BuildContext context) => NouveauCinemaIconButton(
    icon: fullscreen ? Icons.fullscreen_exit : Icons.fullscreen,
    iconSize:
        (style ?? NouveauCinemaControlsStyle.of(context)).fullscreenIconSize,
    tooltip:
        tooltip ??
        (fullscreen
            ? context.nouveauText('退出全屏', 'Exit fullscreen')
            : context.nouveauText('全屏', 'Fullscreen')),
    onPressed: onPressed,
  );
}

/// Elapsed and total time on one line. Both clocks use the same number of
/// fields so their width stays stable as playback crosses an hour or a day.
/// Supply [semanticLabel] to describe the times in the host's own words.
class NouveauCinemaPositionIndicator extends StatelessWidget {
  const NouveauCinemaPositionIndicator({
    super.key,
    required this.position,
    required this.duration,
    this.semanticLabel,
    this.style,
  });

  final Duration position;
  final Duration duration;
  final String? semanticLabel;
  final NouveauCinemaControlsStyle? style;

  @override
  Widget build(BuildContext context) {
    final longest = position > duration ? position : duration;
    final days = longest > const Duration(days: 1);
    final hours = longest > const Duration(hours: 1);
    String clock(Duration time) {
      final value = time.isNegative ? Duration.zero : time;
      String pair(int n) => n.toString().padLeft(2, '0');
      return [
        if (days) value.inDays.toString().padLeft(3, '0'),
        if (hours) pair(days ? value.inHours % 24 : value.inHours),
        pair(hours ? value.inMinutes % 60 : value.inMinutes),
        pair(value.inSeconds % 60),
      ].join(':');
    }

    return Text(
      '${clock(position)} / ${clock(duration)}',
      semanticsLabel: semanticLabel,
      textDirection: TextDirection.ltr,
      maxLines: 1,
      softWrap: false,
      style: (style ?? NouveauCinemaControlsStyle.of(context)).timeStyle,
    );
  }
}

/// Desktop volume in percent. Focus and hover both reveal the slider.
/// [onScroll] receives +1 for wheel up and -1 for wheel down, so the host
/// can apply its step to the latest volume even between rebuilds.
class NouveauCinemaVolumeControl extends StatefulWidget {
  const NouveauCinemaVolumeControl({
    super.key,
    required this.value,
    required this.tooltip,
    required this.onToggleMute,
    required this.onChanged,
    this.onScroll,
    this.compact = false,
  }) : assert(value >= 0 && value <= 100);

  final double value;
  final String tooltip;
  final VoidCallback onToggleMute;
  final ValueChanged<double> onChanged;
  final ValueChanged<int>? onScroll;
  final bool compact;

  @override
  State<NouveauCinemaVolumeControl> createState() =>
      _NouveauCinemaVolumeControlState();
}

class _NouveauCinemaVolumeControlState
    extends State<NouveauCinemaVolumeControl> {
  bool _hover = false;
  bool _focused = false;

  Widget _slider() => SizedBox(
    width: widget.compact ? 58 : 70,
    child: SliderTheme(
      data: const SliderThemeData(
        trackHeight: 1.2,
        activeTrackColor: NouveauColors.cinemaForeground,
        inactiveTrackColor: Colors.white24,
        thumbColor: NouveauColors.cinemaForeground,
        thumbShape: RoundSliderThumbShape(
          enabledThumbRadius: 6,
          elevation: 0,
          pressedElevation: 0,
        ),
      ),
      child: Slider(
        padding: const EdgeInsets.only(left: 6, right: 18),
        value: widget.value,
        max: 100,
        onChanged: widget.onChanged,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 150);
    final icon = switch (widget.value) {
      0 => Icons.volume_off,
      < 50 => Icons.volume_down,
      _ => Icons.volume_up,
    };
    return Focus(
      canRequestFocus: false,
      onFocusChange: (value) => setState(() => _focused = value),
      child: MouseRegion(
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: Listener(
          onPointerSignal: (event) {
            if (event is PointerScrollEvent && event.scrollDelta.dy != 0) {
              widget.onScroll?.call(-event.scrollDelta.dy.sign.toInt());
            }
          },
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(width: 4),
              IconButton(
                tooltip: widget.tooltip,
                color: NouveauColors.cinemaForeground,
                iconSize: 22,
                icon: AnimatedSwitcher(
                  duration: duration,
                  child: Icon(icon, key: ValueKey(icon)),
                ),
                onPressed: widget.onToggleMute,
              ),
              const SizedBox(width: 12),
              AnimatedSize(
                alignment: Alignment.centerLeft,
                duration: duration,
                child: _hover || _focused ? _slider() : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
