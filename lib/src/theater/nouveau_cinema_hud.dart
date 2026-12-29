import 'package:flutter/material.dart';

import '../theme/nouveau_palette.dart';
import '../theme/nouveau_theme.dart';
import 'nouveau_cinema_controls.dart';

/// Capture and lock actions for the stage's right edge. Hiding capture leaves
/// the unlock target at exactly the lock button's previous position.
class NouveauCinemaSideRail extends StatelessWidget {
  const NouveauCinemaSideRail({
    super.key,
    required this.layout,
    required this.visible,
    required this.locked,
    required this.captureTooltip,
    required this.lockTooltip,
    required this.onCapture,
    required this.onToggleLock,
    this.onPointerDown,
  });

  final NouveauCinemaLayout layout;
  final bool visible;
  final bool locked;
  final String captureTooltip;
  final String lockTooltip;
  final VoidCallback onCapture;
  final VoidCallback onToggleLock;
  final VoidCallback? onPointerDown;

  @override
  Widget build(BuildContext context) {
    final accent = context.nouveau.cinemaAccent;
    final size = layout.sideButtonSize;
    final iconSize = layout.sideIconSize;
    return Align(
      alignment: Alignment.centerRight,
      child: IgnorePointer(
        ignoring: !visible,
        child: ExcludeFocus(
          excluding: !visible,
          child: ExcludeSemantics(
            excluding: !visible,
            child: AnimatedOpacity(
              opacity: visible ? 1 : 0,
              duration: NouveauCinemaControlsStyle.transitionDuration(context),
              curve: Curves.easeOutCubic,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Listener(
                  onPointerDown: (_) => onPointerDown?.call(),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (locked)
                        SizedBox.square(dimension: size)
                      else
                        _CinemaSideButton(
                          tooltip: captureTooltip,
                          icon: Icons.photo_camera_outlined,
                          size: size,
                          iconSize: iconSize,
                          accent: accent,
                          onPressed: onCapture,
                        ),
                      SizedBox(height: layout.sideGap),
                      _CinemaSideButton(
                        tooltip: lockTooltip,
                        icon: locked
                            ? Icons.lock_rounded
                            : Icons.lock_open_rounded,
                        size: size,
                        iconSize: iconSize,
                        accent: accent,
                        active: locked,
                        onPressed: onToggleLock,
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

class _CinemaSideButton extends StatelessWidget {
  const _CinemaSideButton({
    required this.tooltip,
    required this.icon,
    required this.size,
    required this.iconSize,
    required this.accent,
    required this.onPressed,
    this.active = false,
  });

  final String tooltip;
  final IconData icon;
  final double size;
  final double iconSize;
  final Color accent;
  final VoidCallback onPressed;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(size * 0.34);
    return Tooltip(
      message: tooltip,
      child: Material(
        color: active ? const Color(0xBD0E1116) : const Color(0x7A0E1116),
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: active
                ? accent.withValues(alpha: 0.85)
                : NouveauColors.cinemaForeground.withValues(alpha: 0.18),
            width: active ? 1.1 : 0.8,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          splashColor: Colors.white24,
          highlightColor: Colors.white12,
          child: SizedBox(
            width: size,
            height: size,
            child: Icon(
              icon,
              size: iconSize,
              color: active ? accent : NouveauColors.cinemaForeground,
              shadows: const [Shadow(blurRadius: 4, color: Colors.black54)],
            ),
          ),
        ),
      ),
    );
  }
}

/// A compact prompt over video. Omit [onTap] for status messages that leave
/// the underlying video fully interactive. An optional [actionLabel] is part
/// of the same accessible tap target as the rest of the prompt.
class NouveauCinemaNotice extends StatelessWidget {
  const NouveauCinemaNotice({
    super.key,
    required this.label,
    this.icon,
    this.actionLabel,
    this.onTap,
    this.emphasized = false,
  }) : assert(actionLabel == null || onTap != null);

  final String label;
  final IconData? icon;
  final String? actionLabel;
  final VoidCallback? onTap;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final accent = context.nouveau.cinemaAccent;
    const text = TextStyle(
      fontFamilyFallback: kNouveauCjkFallback,
      fontSize: 12,
      color: NouveauColors.cinemaForeground,
      fontWeight: FontWeight.w600,
      fontFeatures: [FontFeature.tabularFigures()],
    );
    final shape = StadiumBorder(
      side: BorderSide(
        color: emphasized
            ? accent.withValues(alpha: .65)
            : NouveauColors.cinemaForeground.withValues(alpha: .2),
      ),
    );
    final interactive = onTap != null;
    return IgnorePointer(
      ignoring: !interactive,
      child: Semantics(
        container: true,
        button: interactive,
        liveRegion: true,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: onTap,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: interactive ? 44 : 32),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: Ink(
                  decoration: ShapeDecoration(
                    shape: shape,
                    color: emphasized
                        ? const Color(0xCC0E1116)
                        : const Color(0xC511141B),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (icon != null) ...[
                        Icon(icon, color: accent, size: emphasized ? 14 : 16),
                        const SizedBox(width: 5),
                      ],
                      Flexible(
                        child: Text(
                          label,
                          style: text,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (actionLabel != null) ...[
                        const SizedBox(width: 10),
                        Text(actionLabel!, style: text.copyWith(color: accent)),
                      ],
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

/// Non-interactive transient playback feedback. A null [icon] fades out the
/// indicator. Supply [label] for a speed readout instead of a circular glyph.
class NouveauCinemaPlaybackFeedback extends StatelessWidget {
  const NouveauCinemaPlaybackFeedback({
    super.key,
    required this.icon,
    this.label,
    this.alignment = Alignment.center,
    this.padding = EdgeInsets.zero,
  });

  final IconData? icon;
  final String? label;
  final AlignmentGeometry alignment;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Padding(
      padding: padding,
      child: Align(
        alignment: alignment,
        child: AnimatedSwitcher(
          duration: NouveauCinemaControlsStyle.transitionDuration(context),
          child: icon == null
              ? null
              : label == null
              ? CircleAvatar(
                  key: ValueKey(icon),
                  radius: 26,
                  backgroundColor: Colors.black54,
                  child: Icon(
                    icon,
                    size: 34,
                    color: NouveauColors.cinemaForeground,
                  ),
                )
              : FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Chip(
                    backgroundColor: const Color(0xAA121418),
                    shape: const StadiumBorder(),
                    side: BorderSide.none,
                    avatar: Icon(icon, color: NouveauColors.cinemaForeground),
                    label: Text(
                      label!,
                      style: const TextStyle(
                        color: NouveauColors.cinemaForeground,
                      ),
                    ),
                  ),
                ),
        ),
      ),
    ),
  );
}

/// Software display dimming, kept below controls without intercepting input.
class NouveauCinemaDimmer extends StatelessWidget {
  const NouveauCinemaDimmer({super.key, required this.opacity})
    : assert(opacity >= 0 && opacity <= 1);

  final double opacity;

  @override
  Widget build(BuildContext context) => opacity <= .001
      ? const SizedBox.shrink()
      : IgnorePointer(
          child: ColoredBox(
            color: NouveauColors.cinemaBackground.withValues(alpha: opacity),
          ),
        );
}

/// A centered, one-step action for a paused or suspended video stage.
class NouveauCinemaActionButton extends StatelessWidget {
  const NouveauCinemaActionButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = context.nouveau.scheme;
    return Center(
      child: FilledButton.icon(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primaryContainer,
          foregroundColor: scheme.onPrimaryContainer,
        ),
        onPressed: onPressed,
        icon: Icon(icon),
        label: Text(label),
      ),
    );
  }
}

/// Centered status and recovery actions above a video. Actions wrap in
/// reading order. The card scales down only if the stage cannot contain it.
class NouveauCinemaStatusCard extends StatelessWidget {
  const NouveauCinemaStatusCard({
    super.key,
    required this.icon,
    required this.message,
    this.actions = const [],
  });

  final IconData icon;
  final String message;
  final List<(String label, VoidCallback onPressed)> actions;

  @override
  Widget build(BuildContext context) {
    final accent = context.nouveau.cinemaAccent;
    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Container(
          width: 310,
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
          decoration: BoxDecoration(
            color: NouveauColors.cinemaPopup,
            borderRadius: BorderRadius.circular(19),
            border: Border.all(color: accent.withValues(alpha: .4)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: accent, size: 20),
              const SizedBox(height: 5),
              Semantics(
                liveRegion: true,
                child: Text(
                  message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: kNouveauCjkFont,
                    fontSize: 12,
                    color: NouveauColors.cinemaForeground,
                  ),
                ),
              ),
              if (actions.isNotEmpty) ...[
                const SizedBox(height: 4),
                Wrap(
                  alignment: WrapAlignment.center,
                  children: [
                    for (final (label, onPressed) in actions)
                      TextButton(
                        style: TextButton.styleFrom(foregroundColor: accent),
                        onPressed: onPressed,
                        child: Text(label),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
