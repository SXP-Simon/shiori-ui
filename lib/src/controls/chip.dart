import 'package:flutter/widgets.dart';

import '../art/icons.dart';
import '../surfaces/press_surface.dart';
import '../theme/motion.dart';
import '../theme/palette.dart';
import '../theme/shapes.dart';
import '../theme/theme.dart';

const Color _kTransparent = Color(0x00000000);

/// Semantic color tones for [ShioriBadge].
enum ShioriBadgeTone {
  neutral,
  primary,
  secondary,
  info,
  success,
  warning,
  destructive,
}

/// Interactive pill chip supporting selection checkmarks, avatars, leading
/// icons, and optional delete affordance.
class ShioriChip extends StatelessWidget {
  const ShioriChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onSelected,
    this.onDeleted,
    this.leadingIcon,
    this.avatar,
    this.enabled = true,
    this.showCheckmark = true,
    this.borderRadius,
    this.semanticLabel,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool>? onSelected;
  final VoidCallback? onDeleted;
  final ShioriIcons? leadingIcon;
  final Widget? avatar;
  final bool enabled;
  final bool showCheckmark;
  final BorderRadius? borderRadius;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final typography = context.shioriText;
    final radius = borderRadius ?? ShioriRadius.full;
    final interactive = enabled && onSelected != null;

    final idleFill = context.surfaceLevel == ShioriSurfaceLevel.card
        ? colors.muted
        : colors.card;
    final fill = selected ? colors.primarySoft : idleFill;
    final borderColor = selected ? colors.primaryLine : colors.border;
    final fg = selected ? colors.primary : colors.foreground;

    final Widget? leading = avatar != null
        ? SizedBox.square(dimension: 18, child: avatar)
        : (selected && showCheckmark)
        ? ShioriIcon(
            ShioriIcons.check,
            size: 13.5,
            color: fg,
            strokeWidth: 2.1,
          )
        : (leadingIcon != null
              ? ShioriIcon(leadingIcon!, size: 13.5, color: fg)
              : null);

    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (leading != null) ...<Widget>[
          AnimatedSwitcher(
            duration: context.motionDuration(const Duration(milliseconds: 160)),
            child: KeyedSubtree(
              key: ValueKey<String>(
                selected && showCheckmark && avatar == null
                    ? 'check'
                    : leadingIcon?.name ?? 'avatar',
              ),
              child: leading,
            ),
          ),
          const SizedBox(width: 6),
        ],
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: typography.labelMedium.copyWith(
              fontSize: 12.5,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              color: fg,
              height: 1.1,
            ),
          ),
        ),
        if (onDeleted != null) ...<Widget>[
          const SizedBox(width: 4),
          _ChipDeleteButton(
            color: fg.withValues(alpha: 0.72),
            hoverColor: fg,
            hoverFill: fg.withValues(alpha: 0.12),
            enabled: enabled,
            onPressed: onDeleted!,
          ),
        ],
      ],
    );

    final padding = EdgeInsets.only(
      left: avatar != null ? 7 : 12,
      right: onDeleted != null ? 5 : 12,
    );

    final chip = AnimatedContainer(
      duration: context.motionDuration(const Duration(milliseconds: 180)),
      curve: ShioriEasing.standard,
      constraints: const BoxConstraints(minHeight: 32),
      decoration: ShapeDecoration(
        color: fill,
        shape: ShioriShape.fromRadius(
          radius,
          side: BorderSide(color: borderColor, width: 1),
        ),
      ),
      child: ShioriPressSurface(
        onPressed: interactive ? () => onSelected!(!selected) : null,
        enabled: interactive,
        selected: selected,
        fill: _kTransparent,
        hoverFill: selected
            ? colors.primary.withValues(alpha: 0.08)
            : colors.foreground.withValues(alpha: 0.045),
        inkColor: fg.withValues(alpha: 0.14),
        borderRadius: radius,
        padding: padding,
        focusRingColor: colors.ring,
        look: interactive ? ShioriPressLook.ink : ShioriPressLook.none,
        scaleOnPress: interactive,
        semanticLabel: semanticLabel ?? label,
        child: Center(widthFactor: 1, child: row),
      ),
    );

    return enabled ? chip : Opacity(opacity: 0.48, child: chip);
  }
}

class _ChipDeleteButton extends StatefulWidget {
  const _ChipDeleteButton({
    required this.color,
    required this.hoverColor,
    required this.hoverFill,
    required this.enabled,
    required this.onPressed,
  });

  final Color color;
  final Color hoverColor;
  final Color hoverFill;
  final bool enabled;
  final VoidCallback onPressed;

  @override
  State<_ChipDeleteButton> createState() => _ChipDeleteButtonState();
}

class _ChipDeleteButtonState extends State<_ChipDeleteButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: widget.enabled
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.enabled ? widget.onPressed : null,
        child: Semantics(
          button: true,
          label: 'Remove',
          child: AnimatedContainer(
            duration: context.motionDuration(const Duration(milliseconds: 120)),
            width: 20,
            height: 20,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _hovered && widget.enabled
                  ? widget.hoverFill
                  : _kTransparent,
            ),
            child: ShioriIcon(
              ShioriIcons.close,
              size: 12,
              color: _hovered && widget.enabled
                  ? widget.hoverColor
                  : widget.color,
              strokeWidth: 2.0,
            ),
          ),
        ),
      ),
    );
  }
}

/// Editorial status pill or indicator dot colored by [ShioriBadgeTone].
class ShioriBadge extends StatelessWidget {
  const ShioriBadge({
    super.key,
    this.label,
    this.tone = ShioriBadgeTone.neutral,
    this.icon,
    this.dot = false,
    this.outlined = false,
    this.compact = false,
    this.borderRadius,
  }) : assert(
         label != null || icon != null || dot,
         'ShioriBadge requires a label, icon, or dot.',
       );

  final String? label;
  final ShioriBadgeTone tone;
  final ShioriIcons? icon;
  final bool dot;
  final bool outlined;
  final bool compact;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final typography = context.shioriText;
    final (bg, fg, line) = _badgeTonePalette(colors, tone);

    if (dot && label == null && icon == null) {
      return DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: fg,
          boxShadow: <BoxShadow>[
            BoxShadow(color: fg.withValues(alpha: 0.25), spreadRadius: 2),
          ],
        ),
        child: SizedBox.square(dimension: compact ? 6.5 : 8),
      );
    }

    final radius = borderRadius ?? ShioriRadius.full;
    final fillColor = outlined ? _kTransparent : bg;
    final borderColor = outlined
        ? line
        : line.withValues(alpha: colors.isDark ? 0.42 : 0.36);

    return DecoratedBox(
      decoration: ShapeDecoration(
        color: fillColor,
        shape: ShioriShape.fromRadius(
          radius,
          side: BorderSide(color: borderColor, width: outlined ? 1.0 : 0.8),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 7 : 9,
          vertical: compact ? 2.5 : 4,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (dot) ...<Widget>[
              DecoratedBox(
                decoration: BoxDecoration(shape: BoxShape.circle, color: fg),
                child: SizedBox.square(dimension: compact ? 5 : 6),
              ),
              if (label != null || icon != null)
                SizedBox(width: compact ? 4.5 : 5.5),
            ],
            if (icon != null) ...<Widget>[
              ShioriIcon(icon!, size: compact ? 11 : 12.5, color: fg),
              if (label != null) SizedBox(width: compact ? 3.5 : 4.5),
            ],
            if (label != null)
              Text(
                label!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: typography.labelSmall.copyWith(
                  fontSize: compact ? 10.5 : 11.5,
                  fontWeight: FontWeight.w600,
                  color: fg,
                  letterSpacing: 0.15,
                  height: 1.05,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

(Color bg, Color fg, Color line) _badgeTonePalette(
  ShioriColorScheme colors,
  ShioriBadgeTone tone,
) => switch (tone) {
  ShioriBadgeTone.neutral => (colors.muted, colors.mutedForeground, colors.border),
  ShioriBadgeTone.primary => (
    colors.primarySoft,
    colors.primary,
    colors.primaryLine,
  ),
  ShioriBadgeTone.secondary => (
    colors.secondarySoft,
    colors.secondary,
    colors.secondary.withValues(alpha: 0.45),
  ),
  ShioriBadgeTone.info => (
    colors.infoSoft,
    colors.info,
    colors.info.withValues(alpha: 0.38),
  ),
  ShioriBadgeTone.success => (
    colors.successSoft,
    colors.success,
    colors.success.withValues(alpha: 0.38),
  ),
  ShioriBadgeTone.warning => (
    colors.warningSoft,
    colors.warning,
    colors.warning.withValues(alpha: 0.40),
  ),
  ShioriBadgeTone.destructive => (
    colors.destructiveSoft,
    colors.destructive,
    colors.destructive.withValues(alpha: 0.40),
  ),
};

/// Tactile keyboard shortcut cap with a crisp `1.5px` bottom keycap bevel.
class ShioriKbd extends StatelessWidget {
  const ShioriKbd({
    super.key,
    this.keys,
    this.label,
    this.compact = false,
  }) : assert(
         (keys != null && keys.length > 0) || label != null,
         'ShioriKbd requires either non-empty keys or a label.',
       );

  final List<String>? keys;
  final String? label;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final resolvedKeys = keys ?? <String>[label!];
    if (resolvedKeys.length == 1) {
      return _Keycap(text: resolvedKeys.first, compact: compact);
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (var i = 0; i < resolvedKeys.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(width: 3),
          _Keycap(text: resolvedKeys[i], compact: compact),
        ],
      ],
    );
  }
}

class _Keycap extends StatelessWidget {
  const _Keycap({required this.text, required this.compact});

  final String text;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final typography = context.shioriText;
    final outerRadius = compact ? 5.0 : 6.0;
    final innerRadius = compact ? 4.2 : 5.0;

    final faceColor = colors.isDark
        ? Color.lerp(colors.card, colors.foreground, 0.06)!
        : colors.card;
    final ledgeColor = colors.isDark
        ? Color.lerp(colors.background, colors.border, 0.45)!
        : Color.lerp(colors.border, colors.foreground, 0.14)!;
    final borderColor = colors.isDark
        ? colors.border.withValues(alpha: 0.95)
        : Color.lerp(colors.border, colors.foreground, 0.08)!;

    return DecoratedBox(
      decoration: ShapeDecoration(
        color: ledgeColor,
        shape: ShioriShape.squircle(
          outerRadius,
          side: BorderSide(color: borderColor, width: 0.9),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 1.5),
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: faceColor,
            shape: ShioriShape.squircle(innerRadius),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: compact ? 18 : 22,
              minHeight: compact ? 17 : 20,
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 4.5 : 6,
                vertical: compact ? 2 : 2.5,
              ),
              child: Center(
                widthFactor: 1.0,
                heightFactor: 1.0,
                child: Text(
                  text,
                  maxLines: 1,
                  style: typography.monoSmall.copyWith(
                    fontSize: compact ? 10 : 11,
                    fontWeight: FontWeight.w500,
                    height: 1.0,
                    color: colors.mutedForeground,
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
