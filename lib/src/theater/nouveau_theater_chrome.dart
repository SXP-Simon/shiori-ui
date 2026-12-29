import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/nouveau_labels.dart';
import '../primitives/prism_kits.dart';
import '../primitives/prism_press.dart';
import '../theme/nouveau_palette.dart';
import '../theme/nouveau_theme.dart';

/// Responsive video theater workbench layout extracted from TheaterScreen.
///
/// On landscape viewports (`>= 860px` and wider than `height * 0.95`), places
/// a rounded black 16:9 stage + desktop bottom bar on the left and a `350px`
/// console sidebar on the right. On portrait/narrow viewports,
/// docks the 16:9 stage at the top (max `46%` viewport height) above the
/// scrollable console sidebar.
class NouveauTheaterWorkbench extends StatelessWidget {
  const NouveauTheaterWorkbench({
    super.key,
    required this.stage,
    required this.consoleSidebar,
    this.portraitConsole,
    this.desktopBottomBar,
    this.sidebarOpen = true,
    this.sidebarWidth = 350,
    this.landscapeBreakpoint = 860,
  });

  final Widget stage;
  final Widget consoleSidebar;
  final Widget? portraitConsole;
  final Widget? desktopBottomBar;
  final bool sidebarOpen;
  final double sidebarWidth;
  final double landscapeBreakpoint;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final scheme = palette.scheme;

    return Scaffold(
      backgroundColor: scheme.surface,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isLandscapeWorkbench =
              constraints.maxWidth >= landscapeBreakpoint &&
              constraints.maxWidth > constraints.maxHeight * 0.95;

          if (isLandscapeWorkbench) {
            return SafeArea(
              bottom: false,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        Expanded(
                          child: Container(
                            margin: const EdgeInsets.fromLTRB(16, 12, 8, 8),
                            decoration: BoxDecoration(
                              color: Colors.black,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Center(
                              child: AspectRatio(
                                aspectRatio: 16 / 9,
                                child: stage,
                              ),
                            ),
                          ),
                        ),
                        ?desktopBottomBar,
                      ],
                    ),
                  ),
                  if (sidebarOpen)
                    Container(
                      width: sidebarWidth,
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerLowest,
                        border: Border(
                          left: BorderSide(color: palette.hairline, width: 1),
                        ),
                      ),
                      child: consoleSidebar,
                    ),
                ],
              ),
            );
          }

          return Column(
            children: [
              // The stage extends into the status bar. The console below
              // keeps the application's navigation bar colors.
              AnnotatedRegion<SystemUiOverlayStyle>(
                value: nouveauSystemBars(Brightness.dark),
                child: ColoredBox(
                  color: Colors.black,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: constraints.maxHeight * 0.46,
                    ),
                    child: SafeArea(
                      bottom: false,
                      child: Center(
                        heightFactor: 1.0,
                        child: AspectRatio(aspectRatio: 16 / 9, child: stage),
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(child: portraitConsole ?? consoleSidebar),
            ],
          );
        },
      ),
    );
  }
}

/// Grouped console card for theater controls (audio, source route, next episode).
class NouveauTheaterConsoleCard extends StatelessWidget {
  const NouveauTheaterConsoleCard({
    super.key,
    required this.children,
    this.radius = 24,
  });

  final List<Widget> children;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return PrismGroupedCard(radius: radius, children: children);
  }
}

/// Single control row matching TheaterScreen's console card styling.
class NouveauTheaterConsoleRow extends StatelessWidget {
  const NouveauTheaterConsoleRow({
    super.key,
    required this.icon,
    required this.label,
    required this.trailing,
  });

  final IconData icon;
  final String label;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final textTheme = Theme.of(context).textTheme;

    final title = Text(
      label,
      style: textTheme.bodyLarge?.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: palette.scheme.onSurface,
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: LayoutBuilder(
        builder: (context, box) {
          final stacked =
              box.maxWidth < 250 ||
              MediaQuery.textScalerOf(context).scale(15) > 18;
          final heading = Row(
            children: [
              PrismGlyphBadge(icon: icon),
              const SizedBox(width: 12),
              if (stacked)
                Expanded(child: title)
              else ...[
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: box.maxWidth * .35),
                  child: title,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: trailing,
                  ),
                ),
              ],
            ],
          );
          if (!stacked) return heading;
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [heading, const SizedBox(height: 8), trailing],
          );
        },
      ),
    );
  }
}

/// Secondary pill button used in TheaterScreen's source route selector row and desktop bar.
class NouveauTheaterRoutePill extends StatelessWidget {
  const NouveauTheaterRoutePill({
    super.key,
    required this.label,
    this.onTap,
    this.icon,
    this.iconColor,
    this.highlighted = false,
    this.goldAccent = false,
  });

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final Color? iconColor;
  final bool highlighted;
  final bool goldAccent;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final scheme = palette.scheme;
    final textTheme = Theme.of(context).textTheme;

    final (fillColor, borderColor, foreground) = goldAccent
        ? (
            NouveauColors.gold.withValues(alpha: palette.accentFill.a),
            NouveauColors.gold.withValues(alpha: palette.accentStroke.a),
            palette.brassInk,
          )
        : highlighted
        ? (palette.accentFill, palette.accentStroke, palette.accentInk)
        : (scheme.surfaceContainer, palette.hairline, scheme.onSurface);
    final labelText = Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: textTheme.labelSmall?.copyWith(
        color: foreground,
        fontWeight: goldAccent ? FontWeight.w700 : FontWeight.w600,
      ),
    );

    return PrismPress(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: icon != null ? 11 : 12,
          vertical: 7,
        ),
        decoration: BoxDecoration(
          color: fillColor,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: borderColor, width: 1),
        ),
        child: icon == null
            ? labelText
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 15, color: iconColor ?? foreground),
                  const SizedBox(width: 4),
                  Flexible(child: labelText),
                ],
              ),
      ),
    );
  }
}

/// Primary quick-action pill used for TheaterScreen's "下一集" button.
class NouveauTheaterPrimaryPill extends StatelessWidget {
  const NouveauTheaterPrimaryPill({
    super.key,
    required this.label,
    required this.onTap,
    this.trailingIcon = Icons.skip_next_rounded,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? trailingIcon;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final textTheme = Theme.of(context).textTheme;

    return PrismPress(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: palette.accentFill,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: palette.accentStroke),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.labelSmall?.copyWith(
                  color: palette.accentInk,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (trailingIcon != null) ...[
              const SizedBox(width: 2),
              Icon(trailingIcon, size: 15, color: palette.accentInk),
            ],
          ],
        ),
      ),
    );
  }
}

/// Shared cinema overlay top bar with optional episode subtitle and ambient clock.
class NouveauCinemaTopBar extends StatelessWidget {
  const NouveauCinemaTopBar({
    super.key,
    required this.title,
    this.subtitle,
    required this.onBack,
    this.backTooltip,
    this.showAmbientClock = false,
    this.clockText,
    this.trailing = const <Widget>[],
  });

  final String title;
  final String? subtitle;
  final VoidCallback onBack;
  final String? backTooltip;
  final bool showAmbientClock;
  final String? clockText;
  final List<Widget> trailing;

  @override
  Widget build(BuildContext context) {
    final hasSubtitle = subtitle != null && subtitle!.trim().isNotEmpty;
    return LayoutBuilder(
      builder: (context, constraints) {
        final showClock =
            (showAmbientClock || clockText != null) &&
            constraints.maxWidth >= 460;
        return Row(
          children: [
            IconButton(
              tooltip: backTooltip ?? context.nouveauText('返回', 'Back'),
              icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
              onPressed: onBack,
            ),
            const SizedBox(width: 4),
            Expanded(
              child: LayoutBuilder(
                builder: (context, titleBox) => FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: SizedBox(
                    width: titleBox.maxWidth.isFinite && titleBox.maxWidth > 0
                        ? titleBox.maxWidth
                        : null,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            height: 1.2,
                            fontFamilyFallback: kNouveauCjkFallback,
                            shadows: [
                              Shadow(
                                blurRadius: 6,
                                color: Colors.black87,
                                offset: Offset(0, 1),
                              ),
                            ],
                          ),
                        ),
                        if (hasSubtitle)
                          Text(
                            subtitle!.trim(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.76),
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                              height: 1.15,
                              fontFamilyFallback: kNouveauCjkFallback,
                              shadows: const [
                                Shadow(
                                  blurRadius: 5,
                                  color: Colors.black87,
                                  offset: Offset(0, 1),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (showClock)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: _CinemaAmbientClock(clockText: clockText),
              ),
            if (trailing.isNotEmpty)
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: (constraints.maxWidth * 0.60).clamp(
                    44.0,
                    double.infinity,
                  ),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: trailing,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _CinemaAmbientClock extends StatefulWidget {
  const _CinemaAmbientClock({this.clockText});
  final String? clockText;

  @override
  State<_CinemaAmbientClock> createState() => _CinemaAmbientClockState();
}

class _CinemaAmbientClockState extends State<_CinemaAmbientClock> {
  Timer? _timer;
  late String _formatted = _nowText();

  static String _nowText() {
    final now = DateTime.now();
    final hh = now.hour.toString().padLeft(2, '0');
    final mm = now.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  @override
  void initState() {
    super.initState();
    if (widget.clockText == null) _scheduleNextTick();
  }

  @override
  void didUpdateWidget(covariant _CinemaAmbientClock oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.clockText != null) {
      _timer?.cancel();
      _timer = null;
    } else if (oldWidget.clockText != null) {
      _formatted = _nowText();
      _scheduleNextTick();
    }
  }

  void _scheduleNextTick() {
    _timer?.cancel();
    final now = DateTime.now();
    final secondsUntilNextMinute = (60 - now.second).clamp(1, 60);
    _timer = Timer(Duration(seconds: secondsUntilNextMinute), () {
      if (!mounted || widget.clockText != null) return;
      setState(() => _formatted = _nowText());
      _scheduleNextTick();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      widget.clockText ?? _formatted,
      style: TextStyle(
        color: Colors.white.withValues(alpha: 0.90),
        fontSize: 13,
        fontWeight: FontWeight.w600,
        fontFeatures: const [FontFeature.tabularFigures()],
        fontFamilyFallback: kNouveauCjkFallback,
        shadows: const [
          Shadow(blurRadius: 6, color: Colors.black87, offset: Offset(0, 1)),
        ],
      ),
    );
  }
}

/// Circular forward-skip intro icon button (default `85` seconds).
class NouveauCinemaSkipButton extends StatelessWidget {
  const NouveauCinemaSkipButton({
    super.key,
    required this.onTap,
    this.onLongPress,
    this.seconds = 85,
    this.label,
    this.tooltip,
  });

  final VoidCallback onTap;

  /// Optional alternate action, e.g. editing the forward interval.
  /// When present the tooltip leaves touch-and-hold to the action.
  final VoidCallback? onLongPress;
  final int seconds;
  final String? label;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final text = label ?? '$seconds';
    return Tooltip(
      triggerMode: onLongPress == null ? null : TooltipTriggerMode.manual,
      message:
          tooltip ??
          context.nouveauText('跳过片头 +${seconds}s', 'Skip intro (+${seconds}s)'),
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(999),
        child: SizedBox(
          width: 44,
          height: 44,
          child: Center(
            child: CustomPaint(
              size: const Size.square(24),
              painter: const _SkipForwardRingPainter(color: Colors.white),
              child: SizedBox.square(
                dimension: 24,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        text,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9.5,
                          height: 1.0,
                          fontWeight: FontWeight.w800,
                          fontFeatures: [FontFeature.tabularFigures()],
                          fontFamilyFallback: kNouveauCjkFallback,
                          shadows: [
                            Shadow(blurRadius: 4, color: Colors.black87),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SkipForwardRingPainter extends CustomPainter {
  const _SkipForwardRingPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2 + 1.0);
    final radius = size.shortestSide * 0.41;
    const startAngle = -math.pi * 0.16;
    const sweepAngle = math.pi * 1.62;
    final rect = Rect.fromCircle(center: center, radius: radius);

    void strokeArc(Paint paint) {
      canvas.drawArc(rect, startAngle, sweepAngle, false, paint);
      // Arrowhead near top-center pointing clockwise.
      final tip = Offset(
        center.dx + radius * math.cos(-math.pi * 0.54),
        center.dy + radius * math.sin(-math.pi * 0.54),
      );
      final arrow = Path()
        ..moveTo(tip.dx - 3.6, tip.dy - 2.6)
        ..lineTo(tip.dx + 0.6, tip.dy + 0.2)
        ..lineTo(tip.dx - 3.1, tip.dy + 3.4);
      canvas.drawPath(arrow, paint);
    }

    final shadowPaint = Paint()
      ..color = Colors.black54
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fgPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.75
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    strokeArc(shadowPaint);
    strokeArc(fgPaint);
  }

  @override
  bool shouldRepaint(covariant _SkipForwardRingPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Playback speed popup button following the active palette's [NouveauPalette.cinemaAccent].
class NouveauCinemaSpeedPopupButton extends StatelessWidget {
  const NouveauCinemaSpeedPopupButton({
    super.key,
    required this.currentRate,
    required this.onSelected,
    this.steps = const <double>[0.5, 0.75, 1.0, 1.25, 1.5, 1.75, 2.0],
    this.tooltip,
    this.normalLabel,
  });

  final double currentRate;
  final ValueChanged<double> onSelected;
  final List<double> steps;
  final String? tooltip;
  final String? normalLabel;

  String _formatRate(double value) {
    if (value == value.roundToDouble()) return value.toStringAsFixed(1);
    return value.toString();
  }

  @override
  Widget build(BuildContext context) {
    final accent = context.nouveau.cinemaAccent;
    return PopupMenuButton<double>(
      tooltip: tooltip ?? context.nouveauText('倍速播放', 'Playback speed'),
      color: NouveauColors.cinemaPopup,
      elevation: 8,
      position: PopupMenuPosition.over,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: accent.withValues(alpha: 0.24), width: 0.8),
      ),
      itemBuilder: (_) => steps.map((step) {
        final active = (step - currentRate).abs() < 0.001;
        final label = step == 1.0
            ? normalLabel ?? context.nouveauText('1.0× 正常', '1.0× Normal')
            : '${_formatRate(step)}×';
        return PopupMenuItem<double>(
          value: step,
          // The player can hide its controls while this menu is open.
          // Complete the action from the menu route even if its button is gone.
          onTap: () => onSelected(step),
          height: 44,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 22,
                child: active
                    ? Icon(Icons.check_rounded, size: 16, color: accent)
                    : null,
              ),
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(
                    color: active ? accent : Colors.white,
                    fontSize: 13,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                    fontFamilyFallback: kNouveauCjkFallback,
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
      child: SizedBox(
        width: 56,
        height: 44,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Text(
              '${_formatRate(currentRate)}×',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                fontFeatures: [FontFeature.tabularFigures()],
                fontFamilyFallback: kNouveauCjkFallback,
                shadows: [Shadow(blurRadius: 4, color: Colors.black87)],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Subtitle track option for [NouveauCinemaSubtitlePopupButton].
@immutable
class NouveauCinemaSubtitleTrack {
  const NouveauCinemaSubtitleTrack({required this.label, this.lang = ''});

  final String label;
  final String lang;
}

/// Subtitle selector popup button following the active palette's [NouveauPalette.cinemaAccent].
class NouveauCinemaSubtitlePopupButton extends StatelessWidget {
  const NouveauCinemaSubtitlePopupButton({
    super.key,
    required this.tracks,
    required this.activeIndex,
    required this.onSelected,
    this.tooltip,
    this.offLabel,
    this.onStyle,
  });

  final List<NouveauCinemaSubtitleTrack> tracks;
  final int activeIndex;
  final ValueChanged<int> onSelected;
  final String? tooltip;
  final String? offLabel;
  final VoidCallback? onStyle;

  @override
  Widget build(BuildContext context) {
    final enabled = activeIndex >= 0 && activeIndex < tracks.length;
    final accent = context.nouveau.cinemaAccent;

    return PopupMenuButton<int>(
      tooltip: tooltip ?? context.nouveauText('字幕轨道', 'Subtitles'),
      color: NouveauColors.cinemaPopup,
      elevation: 8,
      position: PopupMenuPosition.over,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: accent.withValues(alpha: 0.24), width: 0.8),
      ),
      itemBuilder: (_) {
        final items = <PopupMenuEntry<int>>[
          if (onStyle != null) ...[
            PopupMenuItem<int>(
              value: -2,
              onTap: onStyle,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.text_fields_rounded, color: accent, size: 18),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      context.nouveauText('字幕样式', 'Caption style'),
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                    ),
                  ),
                ],
              ),
            ),
            const PopupMenuDivider(),
          ],
          PopupMenuItem<int>(
            value: -1,
            onTap: () => onSelected(-1),
            height: 44,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 22,
                  child: !enabled
                      ? Icon(Icons.check_rounded, size: 16, color: accent)
                      : null,
                ),
                Flexible(
                  child: Text(
                    offLabel ?? context.nouveauText('关闭字幕', 'Subtitles off'),
                    style: TextStyle(
                      color: !enabled ? accent : Colors.white,
                      fontSize: 13,
                      fontWeight: !enabled ? FontWeight.w700 : FontWeight.w500,
                      fontFamilyFallback: kNouveauCjkFallback,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ];

        for (var i = 0; i < tracks.length; i++) {
          final track = tracks[i];
          final active = i == activeIndex;
          final displayLabel = track.label.trim().isNotEmpty
              ? track.label.trim()
              : (track.lang.trim().isNotEmpty
                    ? track.lang.trim()
                    : context.nouveauText('字幕 ${i + 1}', 'Subtitle ${i + 1}'));
          items.add(
            PopupMenuItem<int>(
              value: i,
              onTap: () => onSelected(i),
              height: 44,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 22,
                    child: active
                        ? Icon(Icons.check_rounded, size: 16, color: accent)
                        : null,
                  ),
                  Flexible(
                    child: Text(
                      displayLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: active ? accent : Colors.white,
                        fontSize: 13,
                        fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                        fontFamilyFallback: kNouveauCjkFallback,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return items;
      },
      child: SizedBox(
        width: 44,
        height: 44,
        child: Icon(
          enabled
              ? Icons.closed_caption_rounded
              : Icons.closed_caption_off_rounded,
          color: enabled ? accent : Colors.white,
          size: 21,
          shadows: const [Shadow(blurRadius: 4, color: Colors.black87)],
        ),
      ),
    );
  }
}

/// Next-episode icon button for cinema HUD bars extracted from TheaterScreen.
class NouveauCinemaNextButton extends StatelessWidget {
  const NouveauCinemaNextButton({
    super.key,
    required this.onPressed,
    this.tooltip,
  });

  final VoidCallback onPressed;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip ?? context.nouveauText('下一集', 'Next episode'),
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
      icon: const Icon(Icons.skip_next_rounded, color: Colors.white, size: 22),
      onPressed: onPressed,
    );
  }
}

/// Bottom-bar episode selector trigger button matching the cinema HUD style.
class NouveauCinemaEpisodesButton extends StatelessWidget {
  const NouveauCinemaEpisodesButton({
    super.key,
    required this.onTap,
    this.label,
    this.tooltip,
  });

  final VoidCallback onTap;
  final String? label;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final text = label ?? context.nouveauText('选集', 'Episodes');
    return Tooltip(
      message: tooltip ?? text,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.playlist_play_rounded,
                  color: Colors.white,
                  size: 19,
                  shadows: [Shadow(blurRadius: 4, color: Colors.black87)],
                ),
                const SizedBox(width: 2),
                Text(
                  text,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    fontFamilyFallback: kNouveauCjkFallback,
                    shadows: [Shadow(blurRadius: 4, color: Colors.black87)],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Top-right overflow menu button (`⋮`) with an optional accent dot when
/// background features such as sleep timer or stats overlay are active.
class NouveauCinemaMoreButton extends StatelessWidget {
  const NouveauCinemaMoreButton({
    super.key,
    required this.onTap,
    this.active = false,
    this.tooltip,
  });

  final VoidCallback onTap;
  final bool active;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final accent = context.nouveau.cinemaAccent;
    return IconButton(
      tooltip: tooltip ?? context.nouveauText('更多设置', 'More options'),
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
      onPressed: onTap,
      icon: Stack(
        clipBehavior: Clip.none,
        children: [
          const Icon(
            Icons.more_vert_rounded,
            color: Colors.white,
            size: 22,
            shadows: [Shadow(blurRadius: 4, color: Colors.black87)],
          ),
          if (active)
            Positioned(
              right: -1,
              top: -1,
              child: Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: accent,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.black87, width: 1),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Animated circular arc spinner orbiting a cinema icon, honoring reduced motion.
class NouveauCinemaSpinner extends StatefulWidget {
  const NouveauCinemaSpinner({
    super.key,
    this.size = 36,
    this.icon = Icons.movie_filter_rounded,
    this.color,
  });

  final double size;
  final IconData icon;
  final Color? color;

  @override
  State<NouveauCinemaSpinner> createState() => _NouveauCinemaSpinnerState();
}

class _NouveauCinemaSpinnerState extends State<NouveauCinemaSpinner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1350),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncTicker();
  }

  void _syncTicker() {
    final animate =
        !(MediaQuery.maybeDisableAnimationsOf(context) ?? false) &&
        TickerMode.of(context);
    if (animate) {
      if (!_controller.isAnimating) _controller.repeat();
    } else {
      if (_controller.isAnimating) _controller.stop();
      _controller.value = 0.25;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = widget.color ?? context.nouveau.cinemaAccent;
    return RepaintBoundary(
      child: SizedBox.square(
        dimension: widget.size,
        child: CustomPaint(
          painter: _CinemaSpinnerPainter(progress: _controller, color: accent),
          child: Center(
            child: Icon(widget.icon, size: widget.size * 0.53, color: accent),
          ),
        ),
      ),
    );
  }
}

class _CinemaSpinnerPainter extends CustomPainter {
  _CinemaSpinnerPainter({required this.progress, required this.color})
    : super(repaint: progress);

  final Animation<double> progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = (size.shortestSide / 16).clamp(1.4, 2.4);
    final rect = (Offset.zero & size).deflate(stroke / 2);
    final paint = Paint()
      ..color = color.withValues(alpha: 0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawOval(rect, paint);
    final angle = progress.value * math.pi * 2 - math.pi / 2;
    paint.color = color;
    canvas.drawArc(rect, angle, math.pi * 0.93, false, paint);
    canvas.drawArc(rect, angle + math.pi * 1.09, math.pi * 0.075, false, paint);
  }

  @override
  bool shouldRepaint(covariant _CinemaSpinnerPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}

/// A non-interactive status on top of video. Keep the action legible even if
/// the optional source name is too long to fit the available stage.
class NouveauCinemaLoadingOverlay extends StatelessWidget {
  const NouveauCinemaLoadingOverlay({
    super.key,
    this.size = 30,
    this.label,
    this.detail,
    this.icon = Icons.movie_filter_rounded,
  });

  final double size;
  final String? label;
  final String? detail;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final accent = context.nouveau.cinemaAccent;
    final text = label ?? context.nouveauText('正在连接片源', 'Connecting to source');
    final secondary = detail?.trim() ?? '';
    const style = TextStyle(
      fontFamily: kNouveauCjkFont,
      fontWeight: FontWeight.w500,
      fontSize: 11.5,
      height: 1.3,
      color: Colors.white,
    );
    return IgnorePointer(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: LayoutBuilder(
            builder: (_, bounds) => FittedBox(
              fit: BoxFit.scaleDown,
              child: Semantics(
                container: true,
                liveRegion: true,
                label: secondary.isEmpty ? text : '$text, $secondary',
                excludeSemantics: true,
                child: Container(
                  constraints: BoxConstraints(
                    maxWidth: bounds.maxWidth.clamp(150.0, 238.0),
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xD3121419),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: accent.withValues(alpha: 0.20)),
                  ),
                  padding: const EdgeInsetsDirectional.fromSTEB(10, 8, 15, 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      NouveauCinemaSpinner(
                        size: size,
                        icon: icon,
                        color: accent,
                      ),
                      const SizedBox(width: 9),
                      Flexible(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              text,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: style,
                            ),
                            if (secondary.isNotEmpty)
                              Text(
                                secondary,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: style.copyWith(
                                  color: Colors.white70,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w400,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Theme-tinted pill HUD shown while adjusting volume or brightness via swipe.
class NouveauCinemaGestureHud extends StatelessWidget {
  const NouveauCinemaGestureHud({
    super.key,
    required this.icon,
    required this.value,
    this.label,
  });

  final IconData icon;
  final double value;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final accent = context.nouveau.cinemaAccent;
    final clamped = value.clamp(0.0, 1.0);
    return IgnorePointer(
      child: Center(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xDC121418),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: accent.withValues(alpha: 0.30)),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: accent, size: 20),
                if (label != null && label!.isNotEmpty) ...[
                  const SizedBox(width: 6),
                  Text(
                    label!,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      fontFamilyFallback: kNouveauCjkFallback,
                    ),
                  ),
                ],
                const SizedBox(width: 10),
                SizedBox(
                  width: 84,
                  height: 4,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: ColoredBox(
                      color: Colors.white.withValues(alpha: 0.18),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: FractionallySizedBox(
                          widthFactor: clamped,
                          heightFactor: 1,
                          child: ColoredBox(color: accent),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  width: 38,
                  child: Text(
                    '${(clamped * 100).round()}%',
                    textAlign: TextAlign.end,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Translucent playback statistics card rendered at the top-left of the stage.
class NouveauCinemaInfoOverlay extends StatelessWidget {
  const NouveauCinemaInfoOverlay({
    super.key,
    required this.title,
    required this.rows,
    required this.onClose,
    this.hint,
  });

  final String title;
  final List<(String, String)> rows;
  final VoidCallback onClose;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final accent = context.nouveau.cinemaAccent;
    return Material(
      type: MaterialType.transparency,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xDF101216),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: accent.withValues(alpha: 0.28)),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 8, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            title,
                            style: TextStyle(
                              color: accent,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              fontFamilyFallback: kNouveauCjkFallback,
                            ),
                          ),
                          if (hint != null && hint!.isNotEmpty)
                            Text(
                              hint!,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.56),
                                fontSize: 11,
                                fontFamilyFallback: kNouveauCjkFallback,
                              ),
                            ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: context.nouveauText('关闭', 'Close'),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 30,
                        minHeight: 30,
                      ),
                      icon: const Icon(
                        Icons.close_rounded,
                        color: Colors.white70,
                        size: 16,
                      ),
                      onPressed: onClose,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final (label, value) in rows)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(
                                  width: 68,
                                  child: Text(
                                    label,
                                    style: TextStyle(
                                      color: Colors.white.withValues(
                                        alpha: 0.62,
                                      ),
                                      fontSize: 11.5,
                                      fontFamilyFallback: kNouveauCjkFallback,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    value,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w500,
                                      fontFeatures: [
                                        FontFeature.tabularFigures(),
                                      ],
                                      fontFamilyFallback: kNouveauCjkFallback,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Stream resolution retry pill overlay following the active palette accent.
class NouveauCinemaRetryPill extends StatelessWidget {
  const NouveauCinemaRetryPill({super.key, required this.onTap, this.label});

  final VoidCallback onTap;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final accent = context.nouveau.cinemaAccent;
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        decoration: BoxDecoration(
          color: NouveauColors.cinemaPopup,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: accent.withValues(alpha: 0.65), width: 1),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.refresh_rounded, size: 20, color: accent),
              const SizedBox(width: 8),
              Text(
                label ?? context.nouveauText('重试加载', 'Retry'),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  fontFamilyFallback: kNouveauCjkFallback,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Desktop bottom bar rendered below the stage in landscape [NouveauTheaterWorkbench].
class NouveauTheaterDesktopBar extends StatelessWidget {
  const NouveauTheaterDesktopBar({
    super.key,
    required this.title,
    this.subtitle,
    this.onTitleTap,
    this.actions = const <Widget>[],
    this.padding = const EdgeInsets.fromLTRB(20, 4, 12, 14),
  });

  final String title;
  final String? subtitle;

  /// Enables a details link and displays a disclosure icon by the title.
  final VoidCallback? onTitleTap;
  final List<Widget> actions;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final heading = InkWell(
      onTap: onTitleTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (title.isNotEmpty)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (onTitleTap != null) ...[
                    const SizedBox(width: 4),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: scheme.onSurfaceVariant,
                    ),
                  ],
                ],
              ),
            if (title.isNotEmpty && subtitle?.isNotEmpty == true)
              const SizedBox(height: 2),
            if (subtitle?.isNotEmpty == true)
              Text(
                subtitle!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ),
    );
    final controls = Wrap(
      spacing: 8,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: actions,
    );
    return Padding(
      padding: padding,
      child: LayoutBuilder(
        builder: (context, box) {
          // A visible sidebar can leave less room than the window width
          // suggests. Bound the Wrap itself so controls move to another line.
          if (box.maxWidth < 350) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [heading, if (actions.isNotEmpty) controls],
            );
          }
          return Row(
            children: [
              Expanded(child: heading),
              if (actions.isNotEmpty) ...[
                const SizedBox(width: 12),
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: box.maxWidth - 124),
                  child: controls,
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
