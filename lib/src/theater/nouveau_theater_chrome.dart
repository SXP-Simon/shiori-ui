import 'package:flutter/material.dart';

import '../theme/nouveau_labels.dart';
import '../primitives/prism_kits.dart';
import '../primitives/prism_press.dart';
import '../primitives/nouveau_streaming_shimmer.dart';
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
              ColoredBox(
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

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          PrismGlyphBadge(icon: icon),
          const SizedBox(width: 12),
          Text(
            label,
            style: textTheme.bodyLarge?.copyWith(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: palette.scheme.onSurface,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Align(alignment: Alignment.centerRight, child: trailing),
          ),
        ],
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

/// Shared cinema overlay top bar extracted from TheaterScreen.
class NouveauCinemaTopBar extends StatelessWidget {
  const NouveauCinemaTopBar({
    super.key,
    required this.title,
    required this.onBack,
    this.backTooltip,
    this.trailing = const <Widget>[],
  });

  final String title;
  final VoidCallback onBack;
  final String? backTooltip;
  final List<Widget> trailing;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => Row(
        children: [
          IconButton(
            tooltip: backTooltip ?? context.nouveauText('返回', 'Back'),
            icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
            onPressed: onBack,
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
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
          ),
          if (trailing.isNotEmpty)
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: (constraints.maxWidth - 64).clamp(
                  0.0,
                  double.infinity,
                ),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(mainAxisSize: MainAxisSize.min, children: trailing),
              ),
            ),
        ],
      ),
    );
  }
}

/// Skip intro HUD button (`+85s`) extracted from TheaterScreen.
class NouveauCinemaSkipButton extends StatelessWidget {
  const NouveauCinemaSkipButton({
    super.key,
    required this.onTap,
    this.label = '+85s',
    this.tooltip,
  });

  final VoidCallback onTap;
  final String label;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip ?? context.nouveauText('跳过片头 +85s', 'Skip intro (+85s)'),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: SizedBox(
          width: 54,
          height: 44,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.2,
                  fontFamilyFallback: kNouveauCjkFallback,
                  shadows: [Shadow(blurRadius: 4, color: Colors.black87)],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Playback speed popup button extracted from TheaterScreen.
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
    return PopupMenuButton<double>(
      tooltip: tooltip ?? context.nouveauText('倍速播放', 'Playback speed'),
      color: NouveauColors.cinemaPopup,
      elevation: 8,
      position: PopupMenuPosition.over,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0x33FFFFFF), width: 0.8),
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
                    ? const Icon(
                        Icons.check_rounded,
                        size: 16,
                        color: NouveauColors.cinemaGold,
                      )
                    : null,
              ),
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(
                    color: active ? NouveauColors.cinemaGold : Colors.white,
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

/// Subtitle selector popup button extracted from TheaterScreen.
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

    return PopupMenuButton<int>(
      tooltip: tooltip ?? context.nouveauText('字幕轨道', 'Subtitles'),
      color: NouveauColors.cinemaPopup,
      elevation: 8,
      position: PopupMenuPosition.over,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0x33FFFFFF), width: 0.8),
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
                  const Icon(
                    Icons.text_fields_rounded,
                    color: NouveauColors.cinemaGold,
                    size: 18,
                  ),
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
                      ? const Icon(
                          Icons.check_rounded,
                          size: 16,
                          color: NouveauColors.cinemaGold,
                        )
                      : null,
                ),
                Flexible(
                  child: Text(
                    offLabel ?? context.nouveauText('关闭字幕', 'Subtitles off'),
                    style: TextStyle(
                      color: !enabled ? NouveauColors.cinemaGold : Colors.white,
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
                        ? const Icon(
                            Icons.check_rounded,
                            size: 16,
                            color: NouveauColors.cinemaGold,
                          )
                        : null,
                  ),
                  Flexible(
                    child: Text(
                      displayLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: active ? NouveauColors.cinemaGold : Colors.white,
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
          color: enabled ? NouveauColors.cinemaGold : Colors.white,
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

/// Compact stage feedback that stays legible on a dark or bright frame.
class NouveauCinemaLoadingOverlay extends StatelessWidget {
  const NouveauCinemaLoadingOverlay({super.key, this.size = 34, this.label});

  final double size;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final text = label ?? context.nouveauText('正在连接片源', 'Connecting to source');
    return IgnorePointer(
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0xCA101617),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0x35F3D797)),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    text,
                    style: const TextStyle(
                      fontSize: 13,
                      color: NouveauColors.cinemaGold,
                      fontFamily: kNouveauCjkFont,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 6),
                  NouveauStreamingShimmer(
                    width: size * 2.5,
                    height: 4,
                    radius: 2,
                    onDark: true,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Stream resolution retry pill overlay extracted from TheaterScreen.
class NouveauCinemaRetryPill extends StatelessWidget {
  const NouveauCinemaRetryPill({super.key, required this.onTap, this.label});

  final VoidCallback onTap;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        decoration: BoxDecoration(
          color: NouveauColors.cinemaPopup,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: NouveauColors.cinemaGold.withValues(alpha: 0.65),
            width: 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.refresh_rounded,
                size: 20,
                color: NouveauColors.cinemaGold,
              ),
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
    this.actions = const <Widget>[],
    this.padding = const EdgeInsets.fromLTRB(20, 4, 12, 14),
  });

  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: padding,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (title.isNotEmpty)
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleMedium?.copyWith(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurface,
                    ),
                  ),
                if (title.isNotEmpty &&
                    subtitle != null &&
                    subtitle!.isNotEmpty)
                  const SizedBox(height: 2),
                if (subtitle != null && subtitle!.isNotEmpty)
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          if (actions.isNotEmpty) const SizedBox(width: 12),
          for (var i = 0; i < actions.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            actions[i],
          ],
        ],
      ),
    );
  }
}

/// Corner floating exit button for unobstructed WebView fullscreen mode.
class NouveauWebFullscreenExitButton extends StatelessWidget {
  const NouveauWebFullscreenExitButton({
    super.key,
    required this.onTap,
    this.tooltip,
  });

  final VoidCallback onTap;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 10,
      right: 10,
      child: SafeArea(
        child: Tooltip(
          message: tooltip ?? context.nouveauText('退出全屏', 'Exit fullscreen'),
          child: Material(
            color: Colors.black.withValues(alpha: 0.48),
            borderRadius: BorderRadius.circular(999),
            child: InkWell(
              borderRadius: BorderRadius.circular(999),
              onTap: onTap,
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                child: Icon(
                  Icons.fullscreen_exit_rounded,
                  size: 20,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
