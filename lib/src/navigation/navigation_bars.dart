import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../art/icons.dart';
import '../surfaces/glass.dart';
import '../theme/motion.dart';
import '../theme/palette.dart';
import '../theme/shapes.dart';
import '../theme/theme.dart';

/// Descriptor for an item inside [ShioriAppBar] or [ShioriNavigationDock].
@immutable
class ShioriNavItem {
  const ShioriNavItem({
    required this.label,
    this.icon,
    this.badge,
    this.semanticLabel,
  });

  final String label;
  final ShioriIcons? icon;
  final Widget? badge;
  final String? semanticLabel;
}

/// Descriptor for a single destination row inside [ShioriSidebar].
@immutable
class ShioriSidebarItem {
  const ShioriSidebarItem({
    required this.id,
    required this.label,
    this.icon,
    this.badge,
    this.semanticLabel,
  });

  final String id;
  final String label;
  final ShioriIcons? icon;
  final Widget? badge;
  final String? semanticLabel;
}

/// Grouped section of items inside [ShioriSidebar].
@immutable
class ShioriSidebarSection {
  const ShioriSidebarSection({
    this.title,
    required this.items,
  });

  final String? title;
  final List<ShioriSidebarItem> items;
}

/// Sticky frosted-glass editorial top navigation bar.
///
/// Includes an optional built-in Day/Night (`昼/夜`) toggle that smoothly
/// rotates and cross-fades between sun and moon glyphs and reports the button
/// center's global position for circular iris [ShioriThemeCrossFade] transitions.
class ShioriAppBar extends StatelessWidget implements PreferredSizeWidget {
  const ShioriAppBar({
    super.key,
    this.leading,
    this.brand,
    this.items = const <ShioriNavItem>[],
    this.selectedIndex,
    this.onItemSelected,
    this.actions = const <Widget>[],
    this.showThemeToggle = false,
    this.isDark,
    this.onThemeToggle,
    this.height = 62,
    this.maxWidth = 1280,
    this.showBottomBorder = true,
  });

  final Widget? leading;
  final Widget? brand;
  final List<ShioriNavItem> items;
  final int? selectedIndex;
  final ValueChanged<int>? onItemSelected;
  final List<Widget> actions;
  final bool showThemeToggle;
  final bool? isDark;
  final void Function(Offset globalPosition)? onThemeToggle;
  final double height;
  final double maxWidth;
  final bool showBottomBorder;

  @override
  Size get preferredSize => Size.fromHeight(height);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final topInset = MediaQuery.maybePaddingOf(context)?.top ?? 0;
    final effectiveDark = isDark ?? colors.isDark;
    final glassEnabled = ShioriGlassScope.of(context);
    final surfaceColor = colors.background.withValues(
      alpha: glassEnabled
          ? (effectiveDark ? 0.78 : 0.84)
          : (effectiveDark ? 0.96 : 0.98),
    );
    final borderColor = colors.border.withValues(
      alpha: effectiveDark ? 0.65 : 0.82,
    );

    final barContent = DecoratedBox(
      decoration: BoxDecoration(
        color: surfaceColor,
        border: showBottomBorder
            ? Border(
                bottom: BorderSide(color: borderColor, width: 0.75),
              )
            : null,
      ),
          child: Padding(
            padding: EdgeInsets.only(top: topInset),
            child: SizedBox(
              height: height,
              width: double.infinity,
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: LayoutBuilder(
                    builder: (BuildContext context, BoxConstraints constraints) {
                      final isCompact = constraints.maxWidth < 640;
                      final horizontalPad = isCompact ? 14.0 : 22.0;
                      return Padding(
                        padding: EdgeInsets.symmetric(horizontal: horizontalPad),
                        child: Row(
                          children: <Widget>[
                            ?leading,
                            if (leading != null && brand != null)
                              const SizedBox(width: 10),
                            if (brand != null) Flexible(flex: 0, child: brand!),
                            if (!isCompact && items.isNotEmpty) ...<Widget>[
                              const SizedBox(width: 20),
                              Expanded(
                                child: Align(
                                  alignment: Alignment.center,
                                  child: SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    physics: const BouncingScrollPhysics(),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: <Widget>[
                                        for (var i = 0; i < items.length; i++)
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 2,
                                            ),
                                            child: _ShioriAppBarNavItem(
                                              item: items[i],
                                              selected: selectedIndex == i,
                                              onTap: onItemSelected == null
                                                  ? null
                                                  : () => onItemSelected!(i),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                            ] else
                              const Spacer(),
                            if (actions.isNotEmpty || showThemeToggle)
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  for (var i = 0; i < actions.length; i++) ...<Widget>[
                                    if (i > 0) const SizedBox(width: 8),
                                    actions[i],
                                  ],
                                  if (showThemeToggle) ...<Widget>[
                                    if (actions.isNotEmpty)
                                      const SizedBox(width: 8),
                                    _ShioriThemeToggleButton(
                                      isDark: effectiveDark,
                                      onToggle: onThemeToggle,
                                    ),
                                  ],
                                ],
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        );

    if (!glassEnabled) return barContent;
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: barContent,
      ),
    );
  }
}

class _ShioriAppBarNavItem extends StatefulWidget {
  const _ShioriAppBarNavItem({
    required this.item,
    required this.selected,
    this.onTap,
  });

  final ShioriNavItem item;
  final bool selected;
  final VoidCallback? onTap;

  @override
  State<_ShioriAppBarNavItem> createState() => _ShioriAppBarNavItemState();
}

class _ShioriAppBarNavItemState extends State<_ShioriAppBarNavItem> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final theme = context.shiori;
    final colors = theme.colorScheme;
    final text = theme.typography;
    final selected = widget.selected;

    final Color bgColor;
    if (selected) {
      bgColor = colors.primarySoft.withValues(alpha: colors.isDark ? 0.85 : 0.95);
    } else if (_hovered || _focused) {
      bgColor = colors.muted.withValues(alpha: colors.isDark ? 0.72 : 0.8);
    } else {
      bgColor = const Color(0x00000000);
    }

    final Color fgColor = selected
        ? colors.primary
        : (_hovered ? colors.foreground : colors.mutedForeground);

    final duration = context.motionDuration(const Duration(milliseconds: 180));

    return Semantics(
      button: true,
      selected: selected,
      label: widget.item.semanticLabel ?? widget.item.label,
      child: FocusableActionDetector(
        mouseCursor: widget.onTap != null
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        onShowHoverHighlight: (bool value) => setState(() => _hovered = value),
        onShowFocusHighlight: (bool value) => setState(() => _focused = value),
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (ActivateIntent intent) {
              widget.onTap?.call();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: duration,
            curve: ShioriEasing.standard,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: ShapeDecoration(
              color: bgColor,
              shape: ShioriShape.pill(
                side: _focused
                    ? BorderSide(color: colors.ring, width: 1.5)
                    : (selected
                          ? BorderSide(
                              color: colors.primaryLine.withValues(alpha: 0.45),
                              width: 0.75,
                            )
                          : BorderSide.none),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (widget.item.icon != null) ...<Widget>[
                  ShioriIcon(
                    widget.item.icon!,
                    size: 15,
                    color: fgColor,
                    strokeWidth: selected ? 1.9 : 1.65,
                  ),
                  const SizedBox(width: 6),
                ],
                Text(
                  widget.item.label,
                  maxLines: 1,
                  softWrap: false,
                  style: text.labelLarge.copyWith(
                    color: fgColor,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    fontSize: 13.5,
                  ),
                ),
                if (widget.item.badge != null) ...<Widget>[
                  const SizedBox(width: 6),
                  widget.item.badge!,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ShioriThemeToggleButton extends StatefulWidget {
  const _ShioriThemeToggleButton({
    required this.isDark,
    this.onToggle,
  });

  final bool isDark;
  final void Function(Offset globalPosition)? onToggle;

  @override
  State<_ShioriThemeToggleButton> createState() =>
      _ShioriThemeToggleButtonState();
}

class _ShioriThemeToggleButtonState extends State<_ShioriThemeToggleButton> {
  final GlobalKey _buttonKey = GlobalKey();
  bool _hovered = false;
  bool _focused = false;
  bool _pressed = false;

  void _trigger() {
    final callback = widget.onToggle;
    if (callback == null) return;
    final box = _buttonKey.currentContext?.findRenderObject() as RenderBox?;
    if (box != null && box.hasSize) {
      final center = box.localToGlobal(box.size.center(Offset.zero));
      callback(center);
    } else {
      callback(Offset.zero);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final duration = context.motionDuration(const Duration(milliseconds: 300));
    final label = widget.isDark ? '切换至日间模式（昼）' : '切换至夜间模式（夜）';

    return Semantics(
      button: true,
      label: label,
      child: FocusableActionDetector(
        mouseCursor: widget.onToggle != null
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        onShowHoverHighlight: (bool value) => setState(() => _hovered = value),
        onShowFocusHighlight: (bool value) => setState(() => _focused = value),
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (ActivateIntent intent) {
              _trigger();
              return null;
            },
          ),
        },
        child: GestureDetector(
          key: _buttonKey,
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) => setState(() => _pressed = false),
          onTapCancel: () => setState(() => _pressed = false),
          onTap: _trigger,
          child: AnimatedScale(
            scale: _pressed ? 0.92 : 1.0,
            duration: context.motionDuration(const Duration(milliseconds: 120)),
            curve: ShioriEasing.standard,
            child: AnimatedContainer(
              duration: context.motionDuration(const Duration(milliseconds: 180)),
              curve: ShioriEasing.standard,
              width: 36,
              height: 36,
              decoration: ShapeDecoration(
                color: _hovered || _focused
                    ? colors.muted
                    : colors.card.withValues(alpha: colors.isDark ? 0.5 : 0.72),
                shape: ShioriShape.pill(
                  side: BorderSide(
                    color: _focused
                        ? colors.ring
                        : colors.border.withValues(alpha: 0.78),
                    width: _focused ? 1.5 : 0.75,
                  ),
                ),
              ),
              child: Center(
                child: AnimatedSwitcher(
                  duration: duration,
                  switchInCurve: ShioriEasing.emphasizedDecelerate,
                  switchOutCurve: ShioriEasing.standardAccelerate,
                  transitionBuilder:
                      (Widget child, Animation<double> animation) {
                    final rotation = Tween<double>(
                      begin: -0.22,
                      end: 0.0,
                    ).animate(animation);
                    return FadeTransition(
                      opacity: animation,
                      child: ScaleTransition(
                        scale: Tween<double>(begin: 0.68, end: 1.0)
                            .animate(animation),
                        child: RotationTransition(
                          turns: rotation,
                          child: child,
                        ),
                      ),
                    );
                  },
                  child: ShioriIcon(
                    widget.isDark ? ShioriIcons.moon : ShioriIcons.sun,
                    key: ValueKey<bool>(widget.isDark),
                    size: 16,
                    color: colors.foreground,
                    strokeWidth: 1.8,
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

/// Floating bottom glass pill navigation dock with a spring-sliding active capsule.
class ShioriNavigationDock extends StatefulWidget {
  const ShioriNavigationDock({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    this.margin = const EdgeInsets.fromLTRB(16, 0, 16, 16),
    this.height = 60,
  });

  final List<ShioriNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final EdgeInsetsGeometry margin;
  final double height;

  @override
  State<ShioriNavigationDock> createState() => _ShioriNavigationDockState();
}

class _ShioriNavigationDockState extends State<ShioriNavigationDock>
    with SingleTickerProviderStateMixin {
  late final AnimationController _indicatorController;
  int _lastIndex = 0;

  @override
  void initState() {
    super.initState();
    _lastIndex = widget.items.isEmpty
        ? 0
        : widget.selectedIndex.clamp(0, widget.items.length - 1);
    _indicatorController = AnimationController.unbounded(
      vsync: this,
      value: _lastIndex.toDouble(),
    );
  }

  @override
  void didUpdateWidget(covariant ShioriNavigationDock oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.items.isEmpty) return;
    final clamped = widget.selectedIndex.clamp(0, widget.items.length - 1);
    if (clamped != _lastIndex) {
      _lastIndex = clamped;
      _animateTo(clamped.toDouble());
    }
  }

  void _animateTo(double target) {
    if (mounted && context.animationsDisabled) {
      _indicatorController.value = target;
      return;
    }
    final sim = SpringSimulation(
      ShioriSprings.droplet,
      _indicatorController.value,
      target,
      _indicatorController.velocity,
    );
    _indicatorController.animateWith(sim);
  }

  @override
  void dispose() {
    _indicatorController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) return const SizedBox.shrink();

    final colors = context.colors;
    final bottomInset = MediaQuery.maybePaddingOf(context)?.bottom ?? 0;
    final resolvedMargin = widget.margin.resolve(Directionality.of(context));

    return Padding(
      padding: resolvedMargin.copyWith(
        bottom: resolvedMargin.bottom + bottomInset,
      ),
      child: Center(
        heightFactor: 1.0,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: math.min(520.0, widget.items.length * 108.0 + 12.0),
          ),
          child: ShioriGlassSurface(
            borderRadius: ShioriRadius.full,
            blur: 20,
            opacity: colors.isDark ? 0.80 : 0.86,
            tintColor: colors.card,
            padding: const EdgeInsets.all(5),
            showRim: true,
            showShadow: true,
            child: SizedBox(
              height: widget.height - 10,
              child: LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  final count = widget.items.length;
                  final slotWidth = constraints.maxWidth / count;
                  return Stack(
                    children: <Widget>[
                      AnimatedBuilder(
                        animation: _indicatorController,
                        builder: (BuildContext context, Widget? child) {
                          final rawPos = _indicatorController.value;
                          final clampedPos = rawPos.clamp(-0.18, count - 0.82);
                          return Positioned(
                            top: 0,
                            bottom: 0,
                            left: clampedPos * slotWidth,
                            width: slotWidth,
                            child: child!,
                          );
                        },
                        child: DecoratedBox(
                          decoration: ShapeDecoration(
                            color: colors.isDark
                                ? colors.foreground.withValues(alpha: 0.12)
                                : colors.primarySoft.withValues(alpha: 0.92),
                            shape: ShioriShape.pill(
                              side: BorderSide(
                                color: colors.isDark
                                    ? colors.surfaceHighlight
                                        .withValues(alpha: 0.25)
                                    : colors.primaryLine
                                        .withValues(alpha: 0.35),
                                width: 0.75,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Row(
                        children: <Widget>[
                          for (var i = 0; i < count; i++)
                            Expanded(
                              child: _ShioriDockItem(
                                item: widget.items[i],
                                selected: i == widget.selectedIndex,
                                onTap: () => widget.onSelected(i),
                              ),
                            ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ShioriDockItem extends StatefulWidget {
  const _ShioriDockItem({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final ShioriNavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_ShioriDockItem> createState() => _ShioriDockItemState();
}

class _ShioriDockItemState extends State<_ShioriDockItem> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final theme = context.shiori;
    final colors = theme.colorScheme;
    final text = theme.typography;
    final selected = widget.selected;
    final fgColor = selected
        ? colors.primary
        : (_hovered ? colors.foreground : colors.mutedForeground);

    return Semantics(
      button: true,
      selected: selected,
      label: widget.item.semanticLabel ?? widget.item.label,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowHoverHighlight: (bool value) => setState(() => _hovered = value),
        onShowFocusHighlight: (bool value) => setState(() => _focused = value),
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (ActivateIntent intent) {
              widget.onTap();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: DecoratedBox(
            decoration: _focused
                ? ShapeDecoration(
                    shape: ShioriShape.pill(
                      side: BorderSide(color: colors.ring, width: 1.5),
                    ),
                  )
                : const BoxDecoration(),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                if (widget.item.icon != null)
                  Stack(
                    clipBehavior: Clip.none,
                    children: <Widget>[
                      AnimatedScale(
                        scale: selected ? 1.06 : 1.0,
                        duration: context.motionDuration(
                          const Duration(milliseconds: 180),
                        ),
                        curve: ShioriEasing.standard,
                        child: ShioriIcon(
                          widget.item.icon!,
                          size: 19,
                          color: fgColor,
                          strokeWidth: selected ? 1.95 : 1.65,
                        ),
                      ),
                      if (widget.item.badge != null)
                        Positioned(
                          right: -8,
                          top: -5,
                          child: widget.item.badge!,
                        ),
                    ],
                  ),
                const SizedBox(height: 3),
                Text(
                  widget.item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.labelSmall.copyWith(
                    color: fgColor,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    letterSpacing: 0.1,
                    fontSize: 10.5,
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

/// Clean desktop editorial sidebar rail with left active ink bar.
class ShioriSidebar extends StatelessWidget {
  const ShioriSidebar({
    super.key,
    this.header,
    required this.sections,
    this.selectedId,
    this.onSelected,
    this.footer,
    this.width = 248,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
    this.showRightBorder = true,
  });

  final Widget? header;
  final List<ShioriSidebarSection> sections;
  final String? selectedId;
  final ValueChanged<String>? onSelected;
  final Widget? footer;
  final double width;
  final EdgeInsetsGeometry padding;
  final bool showRightBorder;

  @override
  Widget build(BuildContext context) {
    final theme = context.shiori;
    final colors = theme.colorScheme;
    final text = theme.typography;
    final resolvedPadding = padding.resolve(Directionality.of(context));

    return SizedBox(
      width: width,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.backgroundSecondary.withValues(
            alpha: colors.isDark ? 0.65 : 0.72,
          ),
          border: showRightBorder
              ? Border(
                  right: BorderSide(
                    color: colors.border.withValues(
                      alpha: colors.isDark ? 0.72 : 0.85,
                    ),
                    width: 0.75,
                  ),
                )
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (header != null)
              Padding(
                padding: EdgeInsets.fromLTRB(
                  resolvedPadding.left,
                  resolvedPadding.top,
                  resolvedPadding.right,
                  12,
                ),
                child: header!,
              ),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  resolvedPadding.left,
                  header == null ? resolvedPadding.top : 4,
                  resolvedPadding.right,
                  footer == null ? resolvedPadding.bottom : 12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    for (var s = 0; s < sections.length; s++) ...<Widget>[
                      if (s > 0) const SizedBox(height: 18),
                      if (sections[s].title != null)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
                          child: Text(
                            sections[s].title!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: text.labelSmall.copyWith(
                              color: colors.faintForeground,
                              letterSpacing: 0.8,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      for (final item in sections[s].items)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 2),
                          child: _ShioriSidebarRow(
                            item: item,
                            selected: item.id == selectedId,
                            onTap: onSelected == null
                                ? null
                                : () => onSelected!(item.id),
                          ),
                        ),
                    ],
                  ],
                ),
              ),
            ),
            if (footer != null)
              DecoratedBox(
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: colors.border.withValues(alpha: 0.55),
                      width: 0.75,
                    ),
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    resolvedPadding.left,
                    12,
                    resolvedPadding.right,
                    resolvedPadding.bottom,
                  ),
                  child: footer!,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ShioriSidebarRow extends StatefulWidget {
  const _ShioriSidebarRow({
    required this.item,
    required this.selected,
    this.onTap,
  });

  final ShioriSidebarItem item;
  final bool selected;
  final VoidCallback? onTap;

  @override
  State<_ShioriSidebarRow> createState() => _ShioriSidebarRowState();
}

class _ShioriSidebarRowState extends State<_ShioriSidebarRow> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final theme = context.shiori;
    final colors = theme.colorScheme;
    final text = theme.typography;
    final selected = widget.selected;
    final duration = context.motionDuration(const Duration(milliseconds: 180));

    final Color bgColor;
    if (selected) {
      bgColor = colors.primarySoft.withValues(alpha: colors.isDark ? 0.72 : 0.9);
    } else if (_hovered || _focused) {
      bgColor = colors.muted.withValues(alpha: colors.isDark ? 0.58 : 0.72);
    } else {
      bgColor = const Color(0x00000000);
    }

    final fgColor = selected
        ? colors.primary
        : (_hovered ? colors.foreground : colors.mutedForeground);

    return Semantics(
      button: true,
      selected: selected,
      label: widget.item.semanticLabel ?? widget.item.label,
      child: FocusableActionDetector(
        mouseCursor: widget.onTap != null
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        onShowHoverHighlight: (bool value) => setState(() => _hovered = value),
        onShowFocusHighlight: (bool value) => setState(() => _focused = value),
        shortcuts: const <ShortcutActivator, Intent>{
          SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
          SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
        },
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (ActivateIntent intent) {
              widget.onTap?.call();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: duration,
            curve: ShioriEasing.standard,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: ShapeDecoration(
              color: bgColor,
              shape: ShioriShape.sm(
                side: _focused
                    ? BorderSide(color: colors.ring, width: 1.5)
                    : BorderSide.none,
              ),
            ),
            child: Row(
              children: <Widget>[
                AnimatedContainer(
                  duration: duration,
                  curve: ShioriEasing.emphasizedDecelerate,
                  width: 2.5,
                  height: selected ? 18 : 0,
                  decoration: ShapeDecoration(
                    color: selected
                        ? colors.primary
                        : colors.primary.withValues(alpha: 0.0),
                    shape: ShioriShape.pill(),
                  ),
                ),
                const SizedBox(width: 8),
                if (widget.item.icon != null) ...<Widget>[
                  ShioriIcon(
                    widget.item.icon!,
                    size: 16,
                    color: fgColor,
                    strokeWidth: selected ? 1.9 : 1.65,
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: Text(
                    widget.item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.labelLarge.copyWith(
                      color: fgColor,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                      fontSize: 13.5,
                    ),
                  ),
                ),
                if (widget.item.badge != null) ...<Widget>[
                  const SizedBox(width: 8),
                  widget.item.badge!,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Editorial underline or soft-pill tab bar with a smooth sliding indicator.
class ShioriTabs extends StatefulWidget {
  const ShioriTabs({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onChanged,
    this.pillStyle = false,
    this.expand = false,
  });

  final List<String> tabs;
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final bool pillStyle;
  final bool expand;

  @override
  State<ShioriTabs> createState() => _ShioriTabsState();
}

class _ShioriTabsState extends State<ShioriTabs> {
  final GlobalKey _rowKey = GlobalKey();
  List<GlobalKey> _tabKeys = <GlobalKey>[];
  double _indicatorLeft = 0;
  double _indicatorWidth = 0;
  bool _hasMeasured = false;

  @override
  void initState() {
    super.initState();
    _syncKeys();
    _scheduleMeasure();
  }

  @override
  void didUpdateWidget(covariant ShioriTabs oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tabs.length != widget.tabs.length) {
      _syncKeys();
      _hasMeasured = false;
    }
    if (oldWidget.selectedIndex != widget.selectedIndex ||
        oldWidget.pillStyle != widget.pillStyle ||
        oldWidget.expand != widget.expand ||
        oldWidget.tabs != widget.tabs) {
      _scheduleMeasure();
    }
  }

  void _syncKeys() {
    _tabKeys = List<GlobalKey>.generate(
      widget.tabs.length,
      (int i) => i < _tabKeys.length ? _tabKeys[i] : GlobalKey(),
    );
  }

  void _scheduleMeasure() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _measureIndicator();
    });
  }

  void _measureIndicator() {
    if (widget.tabs.isEmpty) return;
    final index = widget.selectedIndex.clamp(0, widget.tabs.length - 1);
    final rowBox = _rowKey.currentContext?.findRenderObject() as RenderBox?;
    final tabBox =
        _tabKeys[index].currentContext?.findRenderObject() as RenderBox?;
    if (rowBox == null || tabBox == null || !rowBox.hasSize || !tabBox.hasSize) {
      return;
    }

    final offset = tabBox.localToGlobal(Offset.zero, ancestor: rowBox);
    final nextLeft = offset.dx;
    final nextWidth = tabBox.size.width;
    if (!_hasMeasured ||
        (_indicatorLeft - nextLeft).abs() > 0.5 ||
        (_indicatorWidth - nextWidth).abs() > 0.5) {
      setState(() {
        _indicatorLeft = nextLeft;
        _indicatorWidth = nextWidth;
        _hasMeasured = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.tabs.isEmpty) return const SizedBox.shrink();

    final colors = context.colors;
    final duration = context.motionDuration(const Duration(milliseconds: 240));
    final selected = widget.selectedIndex.clamp(0, widget.tabs.length - 1);

    Widget buildTabRow() {
      final children = <Widget>[
        for (var i = 0; i < widget.tabs.length; i++)
          widget.expand
              ? Expanded(
                  child: _ShioriTabLabel(
                    key: _tabKeys[i],
                    label: widget.tabs[i],
                    selected: i == selected,
                    pillStyle: widget.pillStyle,
                    expand: true,
                    onTap: () => widget.onChanged(i),
                  ),
                )
              : _ShioriTabLabel(
                  key: _tabKeys[i],
                  label: widget.tabs[i],
                  selected: i == selected,
                  pillStyle: widget.pillStyle,
                  expand: false,
                  onTap: () => widget.onChanged(i),
                ),
      ];

      final stack = Stack(
        key: _rowKey,
        children: <Widget>[
          if (!widget.pillStyle)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                height: 0.75,
                color: colors.border.withValues(alpha: 0.78),
              ),
            ),
          if (_hasMeasured && widget.pillStyle)
            AnimatedPositioned(
              duration: duration,
              curve: ShioriEasing.emphasizedDecelerate,
              left: _indicatorLeft,
              width: _indicatorWidth,
              top: 0,
              bottom: 0,
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  color: colors.card,
                  shape: ShioriShape.pill(
                    side: BorderSide(
                      color: colors.border.withValues(
                        alpha: colors.isDark ? 0.65 : 0.72,
                      ),
                      width: 0.75,
                    ),
                  ),
                  shadows: ShioriShadows.card(colors),
                ),
              ),
            ),
          Row(
            mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
            children: children,
          ),
          if (_hasMeasured && !widget.pillStyle)
            AnimatedPositioned(
              duration: duration,
              curve: ShioriEasing.emphasizedDecelerate,
              left: _indicatorLeft + 8,
              width: math.max(0.0, _indicatorWidth - 16),
              bottom: 0,
              child: Container(
                height: 2,
                decoration: ShapeDecoration(
                  color: colors.primary,
                  shape: ShioriShape.pill(),
                ),
              ),
            ),
        ],
      );

      if (widget.expand) return stack;
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: stack,
      );
    }

    if (widget.pillStyle) {
      return DecoratedBox(
        decoration: ShapeDecoration(
          color: colors.muted,
          shape: ShioriShape.pill(
            side: BorderSide(
              color: colors.border.withValues(alpha: 0.55),
              width: 0.75,
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: buildTabRow(),
        ),
      );
    }

    return buildTabRow();
  }
}

class _ShioriTabLabel extends StatefulWidget {
  const _ShioriTabLabel({
    super.key,
    required this.label,
    required this.selected,
    required this.pillStyle,
    required this.expand,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool pillStyle;
  final bool expand;
  final VoidCallback onTap;

  @override
  State<_ShioriTabLabel> createState() => _ShioriTabLabelState();
}

class _ShioriTabLabelState extends State<_ShioriTabLabel> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final theme = context.shiori;
    final colors = theme.colorScheme;
    final text = theme.typography;
    final ShioriColorScheme scheme = colors;

    final fgColor = widget.selected
        ? (widget.pillStyle ? scheme.foreground : scheme.primary)
        : (_hovered ? scheme.foreground : scheme.mutedForeground);

    return Semantics(
      button: true,
      selected: widget.selected,
      label: widget.label,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowHoverHighlight: (bool value) => setState(() => _hovered = value),
        onShowFocusHighlight: (bool value) => setState(() => _focused = value),
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (ActivateIntent intent) {
              widget.onTap();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: 14,
              vertical: widget.pillStyle ? 7 : 10,
            ),
            decoration: _focused
                ? ShapeDecoration(
                    shape: widget.pillStyle
                        ? ShioriShape.pill(
                            side: BorderSide(color: colors.ring, width: 1.5),
                          )
                        : ShioriShape.xs(
                            side: BorderSide(color: colors.ring, width: 1.5),
                          ),
                  )
                : null,
            alignment: widget.expand ? Alignment.center : null,
            child: AnimatedDefaultTextStyle(
              duration: context.motionDuration(
                const Duration(milliseconds: 180),
              ),
              curve: ShioriEasing.standard,
              style: text.labelLarge.copyWith(
                color: fgColor,
                fontWeight: widget.selected ? FontWeight.w600 : FontWeight.w500,
                fontSize: 13.5,
              ),
              child: Text(
                widget.label,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
