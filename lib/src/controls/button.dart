import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../art/icons.dart';
import '../surfaces/glass.dart';
import '../surfaces/press_surface.dart';
import '../theme/motion.dart';
import '../theme/palette.dart';
import '../theme/shapes.dart';
import '../theme/theme.dart';

const Color _kTransparent = Color(0x00000000);

/// Visual style variants for [ShioriButton] and [ShioriIconButton].
enum ShioriButtonVariant {
  primary,
  secondary,
  editorial,
  outline,
  ghost,
  destructive,
  glass,
}

/// Size presets for [ShioriButton], [ShioriIconButton], and
/// [ShioriConnectedButtonGroup].
enum ShioriButtonSize { sm, md, lg }

/// Resolved layout metrics for a [ShioriButtonSize].
class _ButtonMetrics {
  const _ButtonMetrics({
    required this.height,
    required this.horizontalPadding,
    required this.iconSize,
    required this.gap,
    required this.fontSize,
    required this.radius,
  });

  final double height;
  final double horizontalPadding;
  final double iconSize;
  final double gap;
  final double fontSize;
  final double radius;

  static _ButtonMetrics of(ShioriButtonSize size) => switch (size) {
    ShioriButtonSize.sm => const _ButtonMetrics(
      height: 32,
      horizontalPadding: 12,
      iconSize: 14,
      gap: 6,
      fontSize: 12.5,
      radius: ShioriCorner.sm,
    ),
    ShioriButtonSize.md => const _ButtonMetrics(
      height: 40,
      horizontalPadding: 16,
      iconSize: 16,
      gap: 8,
      fontSize: 14,
      radius: 12,
    ),
    ShioriButtonSize.lg => const _ButtonMetrics(
      height: 48,
      horizontalPadding: 22,
      iconSize: 18,
      gap: 9,
      fontSize: 15,
      radius: ShioriCorner.md,
    ),
  };
}

/// Tactile spring-scaled button crafted for editorial Washi & Ink interfaces.
class ShioriButton extends StatefulWidget {
  const ShioriButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = ShioriButtonVariant.primary,
    this.size = ShioriButtonSize.md,
    this.leadingIcon,
    this.leading,
    this.trailingIcon,
    this.trailing,
    this.loading = false,
    this.enabled = true,
    this.expanded = false,
    this.borderRadius,
    this.semanticLabel,
  });

  final String label;
  final VoidCallback? onPressed;
  final ShioriButtonVariant variant;
  final ShioriButtonSize size;
  final ShioriIcons? leadingIcon;
  final Widget? leading;
  final ShioriIcons? trailingIcon;
  final Widget? trailing;
  final bool loading;
  final bool enabled;
  final bool expanded;
  final BorderRadius? borderRadius;
  final String? semanticLabel;

  @override
  State<ShioriButton> createState() => _ShioriButtonState();
}

class _ShioriButtonState extends State<ShioriButton> {
  bool _hovered = false;

  bool get _interactive =>
      widget.enabled && !widget.loading && widget.onPressed != null;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final typography = context.shioriText;
    final metrics = _ButtonMetrics.of(widget.size);
    final isEditorial = widget.variant == ShioriButtonVariant.editorial;
    final isGlass = widget.variant == ShioriButtonVariant.glass;

    final resolvedRadius =
        widget.borderRadius ??
        (isEditorial
            ? ShioriRadius.full
            : ShioriRadius.all(metrics.radius));

    final palette = _resolvePalette(colors, widget.variant);
    final labelStyle = typography.labelLarge.copyWith(
      fontSize: metrics.fontSize,
      fontWeight: isEditorial ? FontWeight.w500 : FontWeight.w600,
      color: palette.foreground,
      height: 1.1,
    );

    final Widget? leadingWidget = widget.loading
        ? _ShioriArcSpinner(size: metrics.iconSize, color: palette.foreground)
        : widget.leading ??
              (widget.leadingIcon != null
                  ? ShioriIcon(
                      widget.leadingIcon!,
                      size: metrics.iconSize,
                      color: palette.foreground,
                    )
                  : null);

    final Widget? rawTrailing =
        widget.trailing ??
        (widget.trailingIcon != null
            ? ShioriIcon(
                widget.trailingIcon!,
                size: metrics.iconSize,
                color: palette.foreground,
              )
            : null);

    final nudgeTarget = (_hovered && _interactive) ? 2.5 : 0.0;
    final Widget? trailingWidget = rawTrailing == null
        ? null
        : TweenAnimationBuilder<double>(
            tween: Tween<double>(end: nudgeTarget),
            duration: context.motionDuration(const Duration(milliseconds: 180)),
            curve: ShioriEasing.emphasizedDecelerate,
            builder: (context, dx, child) => Transform.translate(
              offset: Offset(dx, 0),
              child: child,
            ),
            child: rawTrailing,
          );

    final content = Row(
      mainAxisSize: widget.expanded ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        if (leadingWidget != null) ...<Widget>[
          leadingWidget,
          SizedBox(width: metrics.gap),
        ],
        Flexible(
          child: Text(
            widget.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: labelStyle,
          ),
        ),
        if (trailingWidget != null) ...<Widget>[
          SizedBox(width: metrics.gap),
          trailingWidget,
        ],
      ],
    );

    final padding = EdgeInsets.symmetric(
      horizontal: metrics.horizontalPadding + (isEditorial ? 4 : 0),
    );

    Widget buttonBody;
    if (isEditorial) {
      buttonBody = _EditorialShell(
        borderRadius: resolvedRadius,
        hovered: _hovered && _interactive,
        height: metrics.height,
        padding: padding,
        expanded: widget.expanded,
        child: content,
      );
    } else if (isGlass) {
      buttonBody = ShioriGlassSurface(
        borderRadius: resolvedRadius,
        blur: 16,
        padding: padding,
        showRim: true,
        showShadow: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: metrics.height),
          child: Center(
            widthFactor: widget.expanded ? null : 1.0,
            heightFactor: 1.0,
            child: content,
          ),
        ),
      );
    } else {
      buttonBody = ConstrainedBox(
        constraints: BoxConstraints(minHeight: metrics.height),
        child: Padding(
          padding: padding,
          child: Center(
            widthFactor: widget.expanded ? null : 1.0,
            heightFactor: 1.0,
            child: content,
          ),
        ),
      );
    }

    Widget pressSurface = ShioriPressSurface(
      onPressed: _interactive ? widget.onPressed : null,
      enabled: widget.enabled && !widget.loading,
      fill: (isEditorial || isGlass) ? _kTransparent : palette.fill,
      hoverFill: (isEditorial || isGlass) ? _kTransparent : palette.hoverFill,
      inkColor: palette.inkColor,
      borderRadius: resolvedRadius,
      borderSide: (isEditorial || isGlass) ? BorderSide.none : palette.border,
      focusRingColor: palette.focusRing,
      look: isEditorial
          ? ShioriPressLook.subtle
          : isGlass
          ? ShioriPressLook.tint
          : ShioriPressLook.ink,
      enableHaptics: true,
      onHoverChanged: (hovering) {
        if (_hovered != hovering) {
          setState(() => _hovered = hovering);
        }
      },
      semanticLabel: widget.semanticLabel ?? widget.label,
      child: buttonBody,
    );

    if (isEditorial || isGlass) {
      final shadows = isGlass
          ? ShioriShadows.floating(colors)
          : (_hovered && _interactive
                ? ShioriShadows.panel(colors)
                : ShioriShadows.card(colors));
      pressSurface = AnimatedContainer(
        duration: context.motionDuration(const Duration(milliseconds: 180)),
        curve: ShioriEasing.standard,
        decoration: ShapeDecoration(
          shape: ShioriShape.fromRadius(resolvedRadius),
          shadows: shadows,
        ),
        child: pressSurface,
      );
    }

    Widget result = widget.expanded
        ? SizedBox(width: double.infinity, child: pressSurface)
        : pressSurface;

    if (!widget.enabled) {
      result = Opacity(opacity: 0.48, child: result);
    } else if (widget.loading) {
      result = Opacity(opacity: 0.88, child: result);
    }

    return result;
  }
}

class _EditorialShell extends StatelessWidget {
  const _EditorialShell({
    required this.borderRadius,
    required this.hovered,
    required this.height,
    required this.padding,
    required this.expanded,
    required this.child,
  });

  final BorderRadius borderRadius;
  final bool hovered;
  final double height;
  final EdgeInsets padding;
  final bool expanded;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final topColor = colors.isDark
        ? Color.lerp(colors.card, colors.foreground, hovered ? 0.08 : 0.04)!
        : Color.lerp(colors.background, colors.card, hovered ? 0.92 : 0.65)!;
    final bottomColor = colors.isDark
        ? colors.card
        : Color.lerp(colors.backgroundSecondary, colors.card, hovered ? 0.96 : 0.84)!;
    final rimColor = colors.surfaceHighlight.withValues(
      alpha: colors.isDark ? 0.20 : 0.90,
    );
    final borderColor = hovered
        ? Color.lerp(colors.border, colors.foreground, 0.16)!
        : colors.border;

    return AnimatedContainer(
      duration: context.motionDuration(const Duration(milliseconds: 180)),
      curve: ShioriEasing.standard,
      constraints: BoxConstraints(minHeight: height),
      decoration: ShapeDecoration(
        shape: ShioriShape.fromRadius(
          borderRadius,
          side: BorderSide(color: borderColor, width: 1),
        ),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[topColor, bottomColor],
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Positioned(
            top: 1,
            left: 14,
            right: 14,
            height: 1,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: <Color>[
                      rimColor.withValues(alpha: 0),
                      rimColor,
                      rimColor.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: padding,
            child: Center(
              widthFactor: expanded ? null : 1.0,
              heightFactor: 1.0,
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}

class _ButtonPalette {
  const _ButtonPalette({
    required this.fill,
    required this.hoverFill,
    required this.foreground,
    required this.inkColor,
    required this.border,
    required this.focusRing,
  });

  final Color fill;
  final Color hoverFill;
  final Color foreground;
  final Color inkColor;
  final BorderSide border;
  final Color focusRing;
}

_ButtonPalette _resolvePalette(
  ShioriColorScheme colors,
  ShioriButtonVariant variant,
) => switch (variant) {
  ShioriButtonVariant.primary => _ButtonPalette(
    fill: colors.primary,
    hoverFill: Color.lerp(colors.primary, colors.onPrimary, 0.10)!,
    foreground: colors.onPrimary,
    inkColor: colors.onPrimary.withValues(alpha: 0.22),
    border: BorderSide.none,
    focusRing: colors.ring,
  ),
  ShioriButtonVariant.secondary => _ButtonPalette(
    fill: colors.secondary,
    hoverFill: Color.lerp(colors.secondary, colors.onSecondary, 0.10)!,
    foreground: colors.onSecondary,
    inkColor: colors.onSecondary.withValues(alpha: 0.22),
    border: BorderSide.none,
    focusRing: colors.secondary,
  ),
  ShioriButtonVariant.editorial => _ButtonPalette(
    fill: colors.card,
    hoverFill: colors.card,
    foreground: colors.foreground,
    inkColor: colors.foreground.withValues(alpha: 0.08),
    border: BorderSide(color: colors.border, width: 1),
    focusRing: colors.ring,
  ),
  ShioriButtonVariant.outline => _ButtonPalette(
    fill: _kTransparent,
    hoverFill: colors.muted.withValues(alpha: colors.isDark ? 0.65 : 0.72),
    foreground: colors.foreground,
    inkColor: colors.foreground.withValues(alpha: 0.10),
    border: BorderSide(color: colors.border, width: 1),
    focusRing: colors.ring,
  ),
  ShioriButtonVariant.ghost => _ButtonPalette(
    fill: _kTransparent,
    hoverFill: colors.muted.withValues(alpha: colors.isDark ? 0.58 : 0.74),
    foreground: colors.foreground,
    inkColor: colors.foreground.withValues(alpha: 0.10),
    border: BorderSide.none,
    focusRing: colors.ring,
  ),
  ShioriButtonVariant.destructive => _ButtonPalette(
    fill: colors.destructive,
    hoverFill: Color.lerp(colors.destructive, colors.onDestructive, 0.10)!,
    foreground: colors.onDestructive,
    inkColor: colors.onDestructive.withValues(alpha: 0.22),
    border: BorderSide.none,
    focusRing: colors.destructive,
  ),
  ShioriButtonVariant.glass => _ButtonPalette(
    fill: _kTransparent,
    hoverFill: _kTransparent,
    foreground: colors.foreground,
    inkColor: colors.foreground.withValues(alpha: 0.09),
    border: BorderSide.none,
    focusRing: colors.ring,
  ),
};

/// Crisp custom arc spinner drawn in foreground ink without Material deps.
class _ShioriArcSpinner extends StatefulWidget {
  const _ShioriArcSpinner({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  State<_ShioriArcSpinner> createState() => _ShioriArcSpinnerState();
}

class _ShioriArcSpinnerState extends State<_ShioriArcSpinner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => CustomPaint(
          size: Size.square(widget.size),
          painter: _ArcSpinnerPainter(
            progress: _controller.value,
            color: widget.color,
            strokeWidth: math.max(1.8, widget.size * 0.125),
          ),
        ),
      ),
    );
  }
}

class _ArcSpinnerPainter extends CustomPainter {
  const _ArcSpinnerPainter({
    required this.progress,
    required this.color,
    required this.strokeWidth,
  });

  final double progress;
  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(strokeWidth / 2);
    final trackPaint = Paint()
      ..color = color.withValues(alpha: 0.20)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawOval(rect, trackPaint);

    final sweep = (0.28 + 0.42 * math.sin(progress * math.pi)) * 2 * math.pi;
    final start = progress * 2 * math.pi - math.pi / 2;
    final arcPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, start, sweep, false, arcPaint);
  }

  @override
  bool shouldRepaint(_ArcSpinnerPainter oldDelegate) =>
      progress != oldDelegate.progress ||
      color != oldDelegate.color ||
      strokeWidth != oldDelegate.strokeWidth;
}

/// Square icon-only tactile button with optional selection state, notification
/// badge, and lightweight hover tooltip.
class ShioriIconButton extends StatelessWidget {
  const ShioriIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.variant = ShioriButtonVariant.ghost,
    this.size = ShioriButtonSize.md,
    this.tooltip,
    this.selected = false,
    this.badgeCount,
    this.enabled = true,
    this.borderRadius,
    this.semanticLabel,
  });

  final ShioriIcons icon;
  final VoidCallback? onPressed;
  final ShioriButtonVariant variant;
  final ShioriButtonSize size;
  final String? tooltip;
  final bool selected;
  final int? badgeCount;
  final bool enabled;
  final BorderRadius? borderRadius;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isEditorial = variant == ShioriButtonVariant.editorial;
    final isGlass = variant == ShioriButtonVariant.glass;

    final double dim = switch (size) {
      ShioriButtonSize.sm => 32,
      ShioriButtonSize.md => 40,
      ShioriButtonSize.lg => 48,
    };
    final double iconSize = switch (size) {
      ShioriButtonSize.sm => 16,
      ShioriButtonSize.md => 18,
      ShioriButtonSize.lg => 20,
    };
    final resolvedRadius =
        borderRadius ??
        (isEditorial ? ShioriRadius.full : ShioriRadius.all(ShioriCorner.sm));

    final basePalette = _resolvePalette(colors, variant);
    final useSelectedTint =
        selected &&
        (variant == ShioriButtonVariant.ghost ||
            variant == ShioriButtonVariant.outline);
    final fill = useSelectedTint ? colors.primarySoft : basePalette.fill;
    final hoverFill = useSelectedTint
        ? Color.lerp(colors.primarySoft, colors.primary, 0.10)!
        : basePalette.hoverFill;
    final border = useSelectedTint
        ? BorderSide(color: colors.primaryLine, width: 1)
        : basePalette.border;
    final fg = useSelectedTint ? colors.primary : basePalette.foreground;

    final iconWidget = ShioriIcon(icon, size: iconSize, color: fg);

    final Widget core = isGlass
        ? ShioriGlassSurface(
            borderRadius: resolvedRadius,
            blur: 14,
            showRim: true,
            showShadow: false,
            child: SizedBox.square(
              dimension: dim,
              child: Center(child: iconWidget),
            ),
          )
        : SizedBox.square(
            dimension: dim,
            child: Center(child: iconWidget),
          );

    Widget button = ShioriPressSurface(
      onPressed: enabled ? onPressed : null,
      enabled: enabled,
      selected: selected,
      fill: isGlass
          ? _kTransparent
          : isEditorial
          ? colors.card
          : fill,
      hoverFill: isGlass
          ? _kTransparent
          : isEditorial
          ? Color.lerp(colors.card, colors.foreground, 0.045)
          : hoverFill,
      inkColor: basePalette.inkColor,
      borderRadius: resolvedRadius,
      borderSide: isGlass
          ? BorderSide.none
          : isEditorial
          ? BorderSide(color: colors.border, width: 1)
          : border,
      focusRingColor: basePalette.focusRing,
      look: isEditorial
          ? ShioriPressLook.ink
          : isGlass
          ? ShioriPressLook.tint
          : ShioriPressLook.ink,
      enableHaptics: true,
      semanticLabel: semanticLabel ?? tooltip,
      child: core,
    );

    if (isEditorial || isGlass) {
      button = DecoratedBox(
        decoration: ShapeDecoration(
          shape: ShioriShape.fromRadius(resolvedRadius),
          shadows: isGlass
              ? ShioriShadows.floating(colors)
              : ShioriShadows.card(colors),
        ),
        child: button,
      );
    }

    if (badgeCount != null && badgeCount! > 0) {
      final badgeText = badgeCount! > 99 ? '99+' : '$badgeCount';
      button = Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          button,
          Positioned(
            top: -3,
            right: -3,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  color: colors.secondary,
                  shape: ShioriShape.pill(
                    side: BorderSide(color: colors.card, width: 1.5),
                  ),
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 17, minHeight: 17),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4.5),
                    child: Center(
                      widthFactor: 1.0,
                      heightFactor: 1.0,
                      child: Text(
                        badgeText,
                        style: context.shioriText.monoSmall.copyWith(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          height: 1.0,
                          color: colors.onSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    }

    if (!enabled) {
      button = Opacity(opacity: 0.45, child: button);
    }

    if (tooltip != null && tooltip!.isNotEmpty) {
      button = _ShioriMiniTooltip(message: tooltip!, child: button);
    }

    return button;
  }
}

/// Lightweight Material-free hover tooltip rendered inside the nearest [Overlay].
class _ShioriMiniTooltip extends StatefulWidget {
  const _ShioriMiniTooltip({required this.message, required this.child});

  final String message;
  final Widget child;

  @override
  State<_ShioriMiniTooltip> createState() => _ShioriMiniTooltipState();
}

class _ShioriMiniTooltipState extends State<_ShioriMiniTooltip> {
  final LayerLink _link = LayerLink();
  Timer? _timer;
  OverlayEntry? _entry;

  void _scheduleShow() {
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 420), _show);
  }

  void _show() {
    if (!mounted || _entry != null) return;
    final overlay = Overlay.maybeOf(context);
    if (overlay == null) return;
    final theme = ShioriTheme.of(context);
    _entry = OverlayEntry(
      builder: (context) => Positioned(
        width: 240,
        child: CompositedTransformFollower(
          link: _link,
          showWhenUnlinked: false,
          targetAnchor: Alignment.bottomCenter,
          followerAnchor: Alignment.topCenter,
          offset: const Offset(0, 6),
          child: IgnorePointer(
            child: Align(
              alignment: Alignment.topCenter,
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  color: theme.colorScheme.foreground,
                  shape: ShioriShape.xs(),
                  shadows: ShioriShadows.panel(theme.colorScheme),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4.5,
                  ),
                  child: Text(
                    widget.message,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.typography.labelSmall.copyWith(
                      color: theme.colorScheme.background,
                      letterSpacing: 0.1,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    overlay.insert(_entry!);
  }

  void _hide() {
    _timer?.cancel();
    _timer = null;
    _entry?.remove();
    _entry = null;
  }

  @override
  void dispose() {
    _hide();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => _scheduleShow(),
      onExit: (_) => _hide(),
      child: CompositedTransformTarget(link: _link, child: widget.child),
    );
  }
}

/// Option descriptor for [ShioriConnectedButtonGroup].
@immutable
class ShioriConnectedButtonItem<T> {
  const ShioriConnectedButtonItem({
    required this.value,
    this.label,
    this.icon,
    this.semanticLabel,
  }) : assert(
         label != null || icon != null,
         'ShioriConnectedButtonItem requires either label or icon.',
       );

  final T value;
  final String? label;
  final ShioriIcons? icon;
  final String? semanticLabel;
}

/// Connected squircle button strip where shared inner corners sharpen to
/// [ShioriCorner.xs] (6px) and outer edges remain [ShioriCorner.md] (14px),
/// with smooth active fill morphing.
class ShioriConnectedButtonGroup<T> extends StatelessWidget {
  const ShioriConnectedButtonGroup({
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
    this.size = ShioriButtonSize.md,
    this.expand = false,
    this.enabled = true,
  });

  final List<ShioriConnectedButtonItem<T>> items;
  final T value;
  final ValueChanged<T>? onChanged;
  final ShioriButtonSize size;
  final bool expand;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    final colors = context.colors;
    final typography = context.shioriText;
    final metrics = _ButtonMetrics.of(size);
    final interactive = enabled && onChanged != null;
    final duration = context.motionDuration(const Duration(milliseconds: 220));

    final children = <Widget>[];
    for (var i = 0; i < items.length; i++) {
      final item = items[i];
      final isFirst = i == 0;
      final isLast = i == items.length - 1;
      final isSelected = item.value == value;

      final borderRadius = BorderRadius.only(
        topLeft: Radius.circular(isFirst ? ShioriCorner.md : ShioriCorner.xs),
        bottomLeft: Radius.circular(isFirst ? ShioriCorner.md : ShioriCorner.xs),
        topRight: Radius.circular(isLast ? ShioriCorner.md : ShioriCorner.xs),
        bottomRight: Radius.circular(isLast ? ShioriCorner.md : ShioriCorner.xs),
      );

      final idleFill = context.surfaceLevel == ShioriSurfaceLevel.card
          ? colors.muted
          : colors.card;
      final fill = isSelected ? colors.primary : idleFill;
      final borderColor = isSelected ? colors.primary : colors.border;
      final fg = isSelected ? colors.onPrimary : colors.foreground;

      Widget button = AnimatedContainer(
        duration: duration,
        curve: ShioriEasing.standard,
        constraints: BoxConstraints(minHeight: metrics.height),
        decoration: ShapeDecoration(
          color: fill,
          shape: ShioriShape.fromRadius(
            borderRadius,
            side: BorderSide(color: borderColor, width: 1),
          ),
        ),
        child: ShioriPressSurface(
          onPressed: interactive ? () => onChanged!(item.value) : null,
          enabled: interactive,
          selected: isSelected,
          fill: _kTransparent,
          hoverFill: isSelected
              ? colors.onPrimary.withValues(alpha: 0.08)
              : colors.foreground.withValues(alpha: 0.05),
          inkColor: isSelected
              ? colors.onPrimary.withValues(alpha: 0.22)
              : colors.foreground.withValues(alpha: 0.10),
          borderRadius: borderRadius,
          padding: EdgeInsets.symmetric(horizontal: metrics.horizontalPadding),
          focusRingColor: colors.ring,
          enableHaptics: true,
          semanticLabel: item.semanticLabel ?? item.label,
          child: Center(
            widthFactor: expand ? null : 1,
            child: TweenAnimationBuilder<Color?>(
              tween: ColorTween(end: fg),
              duration: duration,
              curve: ShioriEasing.standard,
              builder: (context, animatedFg, _) {
                final color = animatedFg ?? fg;
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    if (item.icon != null) ...<Widget>[
                      ShioriIcon(
                        item.icon!,
                        size: metrics.iconSize,
                        color: color,
                      ),
                      if (item.label != null) SizedBox(width: metrics.gap * 0.8),
                    ],
                    if (item.label != null)
                      Flexible(
                        child: Text(
                          item.label!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: typography.labelLarge.copyWith(
                            fontSize: metrics.fontSize,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.w500,
                            color: color,
                            height: 1.1,
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      );

      if (expand) {
        button = Expanded(child: button);
      }

      if (i > 0) {
        children.add(const SizedBox(width: 2));
      }
      children.add(button);
    }

    final row = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      children: children,
    );

    return enabled ? row : Opacity(opacity: 0.48, child: row);
  }
}
