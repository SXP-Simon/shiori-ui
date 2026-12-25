import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../art/icons.dart';
import '../theme/motion.dart';
import '../theme/shapes.dart';
import '../theme/theme.dart';

/// Positional role of a [ShioriListRow] inside a [ShioriListSection].
enum ShioriListRowPosition {
  only,
  first,
  middle,
  last,
}

class _ShioriListSectionScope extends InheritedWidget {
  const _ShioriListSectionScope({
    required this.position,
    required this.outerRadius,
    required super.child,
  });

  final ShioriListRowPosition position;
  final BorderRadius outerRadius;

  static _ShioriListSectionScope? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<_ShioriListSectionScope>();

  @override
  bool updateShouldNotify(_ShioriListSectionScope oldWidget) =>
      position != oldWidget.position || outerRadius != oldWidget.outerRadius;
}

/// Inset grouped squircle list section automatically flattening inner corners
/// of child [ShioriListRow]s and inserting indented hairline dividers.
class ShioriListSection extends StatelessWidget {
  const ShioriListSection({
    super.key,
    this.header,
    this.footer,
    required this.children,
    this.borderRadius,
    this.margin = EdgeInsets.zero,
    this.insetDividers = true,
  });

  final String? header;
  final String? footer;
  final List<Widget> children;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry margin;
  final bool insetDividers;

  ShioriListRowPosition _positionFor(int index, int count) {
    if (count <= 1) return ShioriListRowPosition.only;
    if (index == 0) return ShioriListRowPosition.first;
    if (index == count - 1) return ShioriListRowPosition.last;
    return ShioriListRowPosition.middle;
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.shiori;
    final colors = theme.colorScheme;
    final text = theme.typography;
    final resolvedRadius = borderRadius ?? ShioriRadius.lg;
    final nextLevel = context.raisedSurfaceLevel;
    final surfaceColor = nextLevel.colorOf(colors);
    final count = children.length;

    return Padding(
      padding: margin,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (header != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                header!,
                style: text.labelSmall.copyWith(
                  color: colors.mutedForeground,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.6,
                ),
              ),
            ),
          if (count > 0)
            ShioriSurfaceScope(
              level: nextLevel,
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  color: surfaceColor,
                  shape: ShioriShape.fromRadius(
                    resolvedRadius,
                    side: BorderSide(
                      color: colors.border.withValues(
                        alpha: colors.isDark ? 0.78 : 0.88,
                      ),
                      width: 0.75,
                    ),
                  ),
                  shadows: ShioriShadows.card(colors),
                ),
                child: ClipRSuperellipse(
                  borderRadius: resolvedRadius,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      for (var i = 0; i < count; i++) ...<Widget>[
                        _ShioriListSectionScope(
                          position: _positionFor(i, count),
                          outerRadius: resolvedRadius,
                          child: children[i],
                        ),
                        if (i < count - 1)
                          _ShioriListDivider(
                            color: colors.border.withValues(
                              alpha: colors.isDark ? 0.65 : 0.78,
                            ),
                            indent: insetDividers
                                ? _indentFor(children[i])
                                : 0.0,
                          ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          if (footer != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Text(
                footer!,
                style: text.bodySmall.copyWith(
                  color: colors.faintForeground,
                  fontSize: 12,
                  height: 1.45,
                ),
              ),
            ),
        ],
      ),
    );
  }

  double _indentFor(Widget row) {
    if (row is ShioriListRow && row.leading != null) {
      return 52.0;
    }
    return 16.0;
  }
}

class _ShioriListDivider extends StatelessWidget {
  const _ShioriListDivider({
    required this.color,
    required this.indent,
  });

  final Color color;
  final double indent;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: indent),
      child: Container(
        height: 0.75,
        color: color,
      ),
    );
  }
}

/// Interactive grouped list row that adapts its corner radius to its enclosing
/// [ShioriListSection].
class ShioriListRow extends StatefulWidget {
  const ShioriListRow({
    super.key,
    this.leading,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.showChevron = false,
    this.destructive = false,
    this.enabled = true,
    this.padding,
    this.selected = false,
  });

  final Widget? leading;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool showChevron;
  final bool destructive;
  final bool enabled;
  final EdgeInsetsGeometry? padding;
  final bool selected;

  @override
  State<ShioriListRow> createState() => _ShioriListRowState();
}

class _ShioriListRowState extends State<ShioriListRow> {
  bool _hovered = false;
  bool _pressed = false;
  bool _focused = false;

  BorderRadius _resolveRadius(_ShioriListSectionScope? scope) {
    if (scope == null) return ShioriRadius.md;
    final outer = scope.outerRadius;
    return switch (scope.position) {
      ShioriListRowPosition.only => outer,
      ShioriListRowPosition.first => BorderRadius.vertical(
        top: outer.topLeft,
      ),
      ShioriListRowPosition.middle => BorderRadius.zero,
      ShioriListRowPosition.last => BorderRadius.vertical(
        bottom: outer.bottomLeft,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.shiori;
    final colors = theme.colorScheme;
    final text = theme.typography;
    final scope = _ShioriListSectionScope.maybeOf(context);
    final radius = _resolveRadius(scope);
    final interactive = widget.enabled && widget.onTap != null;

    final Color bgColor;
    if (widget.selected) {
      bgColor = colors.primarySoft.withValues(
        alpha: colors.isDark ? 0.72 : 0.88,
      );
    } else if (interactive && _pressed) {
      bgColor = colors.inset.withValues(alpha: colors.isDark ? 0.85 : 0.75);
    } else if (interactive && (_hovered || _focused)) {
      bgColor = colors.muted.withValues(alpha: colors.isDark ? 0.55 : 0.65);
    } else if (scope == null) {
      bgColor = colors.card;
    } else {
      bgColor = const Color(0x00000000);
    }

    final titleColor = !widget.enabled
        ? colors.faintForeground
        : (widget.destructive
              ? colors.destructive
              : (widget.selected ? colors.primary : colors.foreground));
    final leadingColor = !widget.enabled
        ? colors.faintForeground
        : (widget.destructive
              ? colors.destructive
              : (widget.selected ? colors.primary : colors.mutedForeground));

    final rowContent = AnimatedContainer(
      duration: context.motionDuration(const Duration(milliseconds: 120)),
      curve: ShioriEasing.standard,
      padding:
          widget.padding ??
          const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      decoration: ShapeDecoration(
        color: bgColor,
        shape: ShioriShape.fromRadius(
          radius,
          side: _focused
              ? BorderSide(color: colors.ring, width: 1.5)
              : (scope == null
                    ? BorderSide(
                        color: colors.border.withValues(
                          alpha: colors.isDark ? 0.75 : 0.85,
                        ),
                        width: 0.75,
                      )
                    : BorderSide.none),
        ),
      ),
      child: Row(
        children: <Widget>[
          if (widget.leading != null) ...<Widget>[
            IconTheme(
              data: IconThemeData(color: leadingColor, size: 18),
              child: SizedBox(
                width: 24,
                child: Center(child: widget.leading!),
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  widget.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodyMedium.copyWith(
                    color: titleColor,
                    fontWeight: widget.selected
                        ? FontWeight.w600
                        : FontWeight.w500,
                    height: 1.38,
                  ),
                ),
                if (widget.subtitle != null) ...<Widget>[
                  const SizedBox(height: 2),
                  Text(
                    widget.subtitle!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall.copyWith(
                      color: widget.enabled
                          ? colors.mutedForeground
                          : colors.faintForeground,
                      fontSize: 12.5,
                      height: 1.4,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (widget.trailing != null) ...<Widget>[
            const SizedBox(width: 12),
            DefaultTextStyle.merge(
              style: text.bodySmall.copyWith(
                color: colors.mutedForeground,
              ),
              child: widget.trailing!,
            ),
          ],
          if (widget.showChevron) ...<Widget>[
            const SizedBox(width: 8),
            ShioriIcon(
              ShioriIcons.chevronRight,
              size: 15,
              color: widget.enabled
                  ? colors.faintForeground
                  : colors.faintForeground.withValues(alpha: 0.5),
            ),
          ],
        ],
      ),
    );

    if (!interactive) {
      return Semantics(
        enabled: widget.enabled,
        selected: widget.selected,
        child: rowContent,
      );
    }

    return Semantics(
      button: true,
      enabled: widget.enabled,
      selected: widget.selected,
      label: widget.title,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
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
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) => setState(() => _pressed = false),
          onTapCancel: () => setState(() => _pressed = false),
          onTap: widget.onTap,
          child: rowContent,
        ),
      ),
    );
  }
}

/// Editorial disclosure accordion card with optional monospace index badge,
/// smooth chevron rotation, and animated height reveal.
class ShioriCollapsible extends StatefulWidget {
  const ShioriCollapsible({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    required this.child,
    this.initiallyExpanded = false,
    this.onExpansionChanged,
    this.index,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget child;
  final bool initiallyExpanded;
  final ValueChanged<bool>? onExpansionChanged;
  final String? index;

  @override
  State<ShioriCollapsible> createState() => _ShioriCollapsibleState();
}

class _ShioriCollapsibleState extends State<ShioriCollapsible>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _heightFactor;
  late final Animation<double> _opacity;
  late bool _expanded;
  bool _hovered = false;
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _expanded = widget.initiallyExpanded;
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
      value: _expanded ? 1.0 : 0.0,
    );
    _heightFactor = CurvedAnimation(
      parent: _controller,
      curve: ShioriEasing.emphasizedDecelerate,
      reverseCurve: ShioriEasing.standardAccelerate,
    );
    _opacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.18, 1.0, curve: ShioriEasing.standard),
      reverseCurve: const Interval(0.0, 0.7, curve: ShioriEasing.standard),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggle() {
    final next = !_expanded;
    setState(() => _expanded = next);
    final duration = context.motionDuration(const Duration(milliseconds: 280));
    if (duration == Duration.zero) {
      _controller.value = next ? 1.0 : 0.0;
    } else if (next) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
    widget.onExpansionChanged?.call(next);
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.shiori;
    final colors = theme.colorScheme;
    final text = theme.typography;
    final nextLevel = context.raisedSurfaceLevel;
    final duration = context.motionDuration(const Duration(milliseconds: 220));

    return ShioriSurfaceScope(
      level: nextLevel,
      child: AnimatedContainer(
        duration: duration,
        curve: ShioriEasing.standard,
        decoration: ShapeDecoration(
          color: nextLevel.colorOf(colors),
          shape: ShioriShape.lg(
            side: BorderSide(
              color: _focused
                  ? colors.ring
                  : (_expanded
                        ? colors.primaryLine.withValues(alpha: 0.7)
                        : colors.border.withValues(
                            alpha: colors.isDark ? 0.78 : 0.88,
                          )),
              width: _focused ? 1.5 : 0.75,
            ),
          ),
          shadows: ShioriShadows.card(colors),
        ),
        child: ClipRSuperellipse(
          borderRadius: ShioriRadius.lg,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Semantics(
                button: true,
                expanded: _expanded,
                label: widget.title,
                child: FocusableActionDetector(
                  mouseCursor: SystemMouseCursors.click,
                  onShowHoverHighlight: (bool value) =>
                      setState(() => _hovered = value),
                  onShowFocusHighlight: (bool value) =>
                      setState(() => _focused = value),
                  shortcuts: const <ShortcutActivator, Intent>{
                    SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
                    SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
                  },
                  actions: <Type, Action<Intent>>{
                    ActivateIntent: CallbackAction<ActivateIntent>(
                      onInvoke: (ActivateIntent intent) {
                        _toggle();
                        return null;
                      },
                    ),
                  },
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _toggle,
                    child: AnimatedContainer(
                      duration: duration,
                      curve: ShioriEasing.standard,
                      color: _hovered
                          ? colors.muted.withValues(
                              alpha: colors.isDark ? 0.38 : 0.45,
                            )
                          : const Color(0x00000000),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 15,
                      ),
                      child: Row(
                        children: <Widget>[
                          if (widget.index != null) ...<Widget>[
                            Text(
                              widget.index!,
                              style: text.monoSmall.copyWith(
                                color: _expanded
                                    ? colors.primary
                                    : colors.faintForeground,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(width: 12),
                          ],
                          if (widget.leading != null) ...<Widget>[
                            widget.leading!,
                            const SizedBox(width: 12),
                          ],
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Text(
                                  widget.title,
                                  style: text.titleSmall.copyWith(
                                    color: colors.foreground,
                                    fontSize: 14.5,
                                  ),
                                ),
                                if (widget.subtitle != null) ...<Widget>[
                                  const SizedBox(height: 2),
                                  Text(
                                    widget.subtitle!,
                                    style: text.bodySmall.copyWith(
                                      color: colors.mutedForeground,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          AnimatedRotation(
                            turns: _expanded ? 0.5 : 0.0,
                            duration: duration,
                            curve: ShioriEasing.emphasizedDecelerate,
                            child: ShioriIcon(
                              ShioriIcons.chevronDown,
                              size: 16,
                              color: _expanded
                                  ? colors.primary
                                  : colors.mutedForeground,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              SizeTransition(
                sizeFactor: _heightFactor,
                alignment: AlignmentDirectional.topStart,
                child: FadeTransition(
                  opacity: _opacity,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Container(
                        height: 0.75,
                        color: colors.border.withValues(alpha: 0.65),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
                        child: DefaultTextStyle.merge(
                          style: text.bodyMedium.copyWith(
                            color: colors.mutedForeground,
                            height: 1.65,
                          ),
                          child: widget.child,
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
    );
  }
}
