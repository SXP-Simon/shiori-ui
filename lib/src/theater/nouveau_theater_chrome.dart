import 'package:flutter/material.dart';

import '../primitives/prism_kits.dart';
import '../primitives/prism_press.dart';
import '../theme/nouveau_palette.dart';
import '../theme/nouveau_theme.dart';

/// Responsive video theater workbench layout extracted from TheaterScreen.
///
/// On landscape viewports (`>= 860px` and wider than `height * 0.95`), places
/// a rounded black 16:9 stage + desktop bottom bar on the left and a `350px`
/// gold-bordered console sidebar on the right. On portrait/narrow viewports,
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
                          left: BorderSide(
                            color: palette.goldStroke,
                            width: 1,
                          ),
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
                      child: AspectRatio(
                        aspectRatio: 16 / 9,
                        child: stage,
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
    return PrismGroupedCard(
      radius: radius,
      children: children,
    );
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
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          PrismGlyphBadge(
            icon: icon,
            color: scheme.primary,
            size: 32,
            iconSize: 17,
          ),
          const SizedBox(width: 12),
          Text(
            label,
            style: textTheme.bodyLarge?.copyWith(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: scheme.onSurface,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: trailing,
            ),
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

    final fillColor = goldAccent
        ? NouveauColors.gold.withValues(alpha: 0.20)
        : highlighted
            ? scheme.primary.withValues(alpha: 0.14)
            : scheme.surfaceContainerHigh;
    final borderColor = (goldAccent || highlighted)
        ? NouveauColors.gold.withValues(alpha: 0.72)
        : palette.goldStroke;
    final labelText = Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: textTheme.labelSmall?.copyWith(
        color: scheme.onSurface,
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
          border: Border.all(
            color: borderColor,
            width: 1,
          ),
        ),
        child: icon == null
            ? labelText
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    icon,
                    size: 15,
                    color: iconColor ?? scheme.onSurface,
                  ),
                  const SizedBox(width: 4),
                  Flexible(child: labelText),
                ],
              ),
      ),
    );
  }
}

/// Primary gold-rimmed quick-action pill used for TheaterScreen's "下一集" button.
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
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return PrismPress(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: scheme.primary,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: NouveauColors.gold.withValues(alpha: 0.65),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: textTheme.labelSmall?.copyWith(
                color: scheme.onPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (trailingIcon != null) ...[
              const SizedBox(width: 2),
              Icon(trailingIcon, size: 15, color: scheme.onPrimary),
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
    this.backTooltip = '返回',
    this.trailing = const <Widget>[],
  });

  final String title;
  final VoidCallback onBack;
  final String backTooltip;
  final List<Widget> trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          tooltip: backTooltip,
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
        ...trailing,
      ],
    );
  }
}

/// Skip intro HUD button (`+85s`) extracted from TheaterScreen.
class NouveauCinemaSkipButton extends StatelessWidget {
  const NouveauCinemaSkipButton({
    super.key,
    required this.onTap,
    this.label = '+85s',
    this.tooltip = '跳过片头 +85s',
  });

  final VoidCallback onTap;
  final String label;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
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
              shadows: [
                Shadow(blurRadius: 4, color: Colors.black87),
              ],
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
    this.tooltip = '倍速播放',
    this.normalLabel = '1.0× 正常',
  });

  final double currentRate;
  final ValueChanged<double> onSelected;
  final List<double> steps;
  final String tooltip;
  final String normalLabel;

  String _formatRate(double value) {
    if (value == value.roundToDouble()) return value.toStringAsFixed(1);
    return value.toString();
  }

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<double>(
      tooltip: tooltip,
      color: NouveauColors.cinemaPopup,
      elevation: 8,
      position: PopupMenuPosition.over,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0x33FFFFFF), width: 0.8),
      ),
      onSelected: onSelected,
      itemBuilder: (_) => steps.map((step) {
        final active = (step - currentRate).abs() < 0.001;
        final label = step == 1.0 ? normalLabel : '${_formatRate(step)}×';
        return PopupMenuItem<double>(
          value: step,
          height: 38,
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
              Text(
                label,
                style: TextStyle(
                  color: active ? NouveauColors.cinemaGold : Colors.white,
                  fontSize: 13,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                  fontFamilyFallback: kNouveauCjkFallback,
                ),
              ),
            ],
          ),
        );
      }).toList(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Text(
          '${_formatRate(currentRate)}×',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            fontFamilyFallback: kNouveauCjkFallback,
            shadows: [
              Shadow(blurRadius: 4, color: Colors.black87),
            ],
          ),
        ),
      ),
    );
  }
}

/// Subtitle track option for [NouveauCinemaSubtitlePopupButton].
@immutable
class NouveauCinemaSubtitleTrack {
  const NouveauCinemaSubtitleTrack({
    required this.label,
    this.lang = '',
  });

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
    this.tooltip = '字幕轨道',
    this.offLabel = '关闭字幕',
  });

  final List<NouveauCinemaSubtitleTrack> tracks;
  final int activeIndex;
  final ValueChanged<int> onSelected;
  final String tooltip;
  final String offLabel;

  @override
  Widget build(BuildContext context) {
    final enabled = activeIndex >= 0 && activeIndex < tracks.length;

    return PopupMenuButton<int>(
      tooltip: tooltip,
      color: NouveauColors.cinemaPopup,
      elevation: 8,
      position: PopupMenuPosition.over,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0x33FFFFFF), width: 0.8),
      ),
      onSelected: onSelected,
      itemBuilder: (_) {
        final items = <PopupMenuEntry<int>>[
          PopupMenuItem<int>(
            value: -1,
            height: 38,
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
                Text(
                  offLabel,
                  style: TextStyle(
                    color: !enabled ? NouveauColors.cinemaGold : Colors.white,
                    fontSize: 13,
                    fontWeight: !enabled ? FontWeight.w700 : FontWeight.w500,
                    fontFamilyFallback: kNouveauCjkFallback,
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
                  : '字幕 ${i + 1}');
          items.add(
            PopupMenuItem<int>(
              value: i,
              height: 38,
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
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        child: Icon(
          enabled
              ? Icons.closed_caption_rounded
              : Icons.closed_caption_off_rounded,
          color: enabled ? NouveauColors.cinemaGold : Colors.white,
          size: 21,
          shadows: const [
            Shadow(blurRadius: 4, color: Colors.black87),
          ],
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
    this.tooltip = '下一集',
  });

  final VoidCallback onPressed;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
      icon: const Icon(
        Icons.skip_next_rounded,
        color: Colors.white,
        size: 22,
      ),
      onPressed: onPressed,
    );
  }
}

/// Golden stream resolution loading spinner extracted from TheaterScreen.
class NouveauCinemaLoadingOverlay extends StatelessWidget {
  const NouveauCinemaLoadingOverlay({super.key, this.size = 34});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: size,
        height: size,
        child: const CircularProgressIndicator(
          strokeWidth: 2.6,
          color: NouveauColors.cinemaGold,
        ),
      ),
    );
  }
}

/// Stream resolution retry pill overlay extracted from TheaterScreen.
class NouveauCinemaRetryPill extends StatelessWidget {
  const NouveauCinemaRetryPill({
    super.key,
    required this.onTap,
    this.label = '重试加载',
  });

  final VoidCallback onTap;
  final String label;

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
                label,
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
    this.tooltip = '退出全屏',
  });

  final VoidCallback onTap;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 10,
      right: 10,
      child: SafeArea(
        child: Tooltip(
          message: tooltip,
          child: Material(
            color: Colors.black.withValues(alpha: 0.48),
            borderRadius: BorderRadius.circular(999),
            child: InkWell(
              borderRadius: BorderRadius.circular(999),
              onTap: onTap,
              child: const Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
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

