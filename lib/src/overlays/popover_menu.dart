import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../glyphs/glyphs_barrel.dart';
import '../shapes/shapes_barrel.dart';
import '../theme/theme_barrel.dart';

/// Descriptor for an entry or ornate divider inside a Shiori popover or
/// context menu.
@immutable
class ShioriMenuItem<T> {
  /// Creates a selectable menu item (or divider when [isDivider] is `true`).
  const ShioriMenuItem({
    this.label = '',
    this.value,
    this.glyph,
    this.subtitle,
    this.destructive = false,
    this.enabled = true,
    this.isDivider = false,
  });

  /// Creates an ornate horizontal botanical divider between menu groups.
  const ShioriMenuItem.divider()
    : label = '',
      value = null,
      glyph = null,
      subtitle = null,
      destructive = false,
      enabled = false,
      isDivider = true;

  /// Primary serif label for the menu item.
  final String label;

  /// Value returned to callers when this item is chosen.
  final T? value;

  /// Optional leading botanical glyph icon.
  final ShioriGlyph? glyph;

  /// Optional secondary Fangsong/editorial description line.
  final String? subtitle;

  /// Whether this action represents a destructive operation.
  final bool destructive;

  /// Whether the item can be hovered, focused, and selected.
  final bool enabled;

  /// Whether this entry renders as a delicate horizontal divider rule.
  final bool isDivider;
}

/// Opens a parchment popup menu positioned safely within viewport bounds near
/// [anchor], backed by a custom [PopupRoute] with Escape-key dismissal.
Future<T?> showShioriPopover<T>({
  required BuildContext context,
  required Offset anchor,
  required List<ShioriMenuItem<T>> items,
  double width = 230.0,
  double maxHeight = 400.0,
  bool barrierDismissible = true,
  String barrierLabel = 'Dismiss menu',
  bool useRootNavigator = true,
  RouteSettings? routeSettings,
}) {
  final NavigatorState navigator = Navigator.of(
    context,
    rootNavigator: useRootNavigator,
  );
  final ShioriThemeData? capturedTheme = ShioriTheme.maybeOf(context);
  final ShioriLocalizations? capturedL10n = context
      .dependOnInheritedWidgetOfExactType<ShioriLocalizationsScope>()
      ?.localizations;

  return navigator.push<T>(
    _ShioriPopoverRoute<T>(
      anchor: anchor,
      items: items,
      width: width,
      maxHeight: maxHeight,
      barrierDismissible: barrierDismissible,
      barrierLabel: barrierLabel,
      capturedTheme: capturedTheme,
      capturedL10n: capturedL10n,
      settings: routeSettings,
    ),
  );
}

class _ShioriPopoverRoute<T> extends PopupRoute<T> {
  _ShioriPopoverRoute({
    required this.anchor,
    required this.items,
    required this.width,
    required this.maxHeight,
    required this.barrierDismissible,
    required this.barrierLabel,
    required this.capturedTheme,
    required this.capturedL10n,
    super.settings,
  });

  final Offset anchor;
  final List<ShioriMenuItem<T>> items;
  final double width;
  final double maxHeight;
  final ShioriThemeData? capturedTheme;
  final ShioriLocalizations? capturedL10n;

  @override
  final bool barrierDismissible;

  @override
  final String barrierLabel;

  @override
  Color? get barrierColor => const Color(0x00000000);

  @override
  Duration get transitionDuration => const Duration(milliseconds: 280);

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 180);

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    final TextDirection textDirection =
        Directionality.maybeOf(context) ?? TextDirection.ltr;
    final EdgeInsets padding = MediaQuery.paddingOf(context);

    Widget menu = _ShioriMenuPanel<T>(
      items: items,
      width: width,
      maxHeight: maxHeight,
      animation: animation,
      onSelected: (T? value) => Navigator.of(context).pop<T>(value),
    );
    if (capturedL10n != null) {
      menu = ShioriLocalizationsScope(
        localizations: capturedL10n!,
        child: menu,
      );
    }
    if (capturedTheme != null) {
      menu = ShioriTheme(data: capturedTheme!, child: menu);
    }

    return CustomSingleChildLayout(
      delegate: _PopoverPositionDelegate(
        anchor: anchor,
        textDirection: textDirection,
        safePadding: padding,
      ),
      child: menu,
    );
  }
}

class _PopoverPositionDelegate extends SingleChildLayoutDelegate {
  _PopoverPositionDelegate({
    required this.anchor,
    required this.textDirection,
    required this.safePadding,
  });

  final Offset anchor;
  final TextDirection textDirection;
  final EdgeInsets safePadding;

  static const double _edgeMargin = 12.0;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final double maxW = math.max(
      0.0,
      constraints.maxWidth - safePadding.horizontal - _edgeMargin * 2.0,
    );
    final double maxH = math.max(
      0.0,
      constraints.maxHeight - safePadding.vertical - _edgeMargin * 2.0,
    );
    return BoxConstraints(maxWidth: maxW, maxHeight: maxH);
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final double minX = safePadding.left + _edgeMargin;
    final double maxX = math.max(
      minX,
      size.width - safePadding.right - _edgeMargin - childSize.width,
    );
    final double minY = safePadding.top + _edgeMargin;
    final double maxY = math.max(
      minY,
      size.height - safePadding.bottom - _edgeMargin - childSize.height,
    );

    double x = textDirection == TextDirection.rtl
        ? anchor.dx - childSize.width
        : anchor.dx;
    if (x > maxX && anchor.dx - childSize.width >= minX) {
      x = anchor.dx - childSize.width;
    }

    double y = anchor.dy;
    if (y > maxY && anchor.dy - childSize.height >= minY) {
      y = anchor.dy - childSize.height;
    }

    return Offset(x.clamp(minX, maxX), y.clamp(minY, maxY));
  }

  @override
  bool shouldRelayout(covariant _PopoverPositionDelegate oldDelegate) {
    return oldDelegate.anchor != anchor ||
        oldDelegate.textDirection != textDirection ||
        oldDelegate.safePadding != safePadding;
  }
}

/// Trigger-wrapping anchor-positioned parchment menu powered by [OverlayPortal]
/// and [CompositedTransformTarget]/[CompositedTransformFollower].
class ShioriPopover<T> extends StatefulWidget {
  /// Creates a popover menu triggered by tapping [child].
  const ShioriPopover({
    super.key,
    required this.child,
    required this.items,
    this.onSelected,
    this.width = 230.0,
    this.maxHeight = 400.0,
    this.targetAnchor = Alignment.bottomLeft,
    this.followerAnchor = Alignment.topLeft,
    this.offset = const Offset(0.0, 8.0),
    this.enabled = true,
    this.onOpen,
    this.onClose,
  });

  /// Trigger widget wrapped by the popover anchor.
  final Widget child;

  /// Ordered menu items and dividers presented inside the parchment panel.
  final List<ShioriMenuItem<T>> items;

  /// Invoked with the selected item's value after closing the popover.
  final ValueChanged<T>? onSelected;

  /// Fixed logical width of the menu panel (clamped safely to viewport).
  final double width;

  /// Maximum logical height before scrolling inside the panel.
  final double maxHeight;

  /// Anchor point on [child] where the popover attaches.
  final Alignment targetAnchor;

  /// Anchor point on the popover panel aligned with [targetAnchor].
  final Alignment followerAnchor;

  /// Fine positional offset added between target and follower anchors.
  final Offset offset;

  /// Whether tapping [child] toggles the popover menu.
  final bool enabled;

  /// Optional callback invoked when the popover opens.
  final VoidCallback? onOpen;

  /// Optional callback invoked when the popover closes.
  final VoidCallback? onClose;

  @override
  State<ShioriPopover<T>> createState() => _ShioriPopoverState<T>();
}

class _ShioriPopoverState<T> extends State<ShioriPopover<T>>
    with SingleTickerProviderStateMixin {
  final OverlayPortalController _portalController = OverlayPortalController();
  final LayerLink _layerLink = LayerLink();
  late final AnimationController _animController;
  bool _isOpen = false;
  Alignment _resolvedTargetAnchor = Alignment.bottomLeft;
  Alignment _resolvedFollowerAnchor = Alignment.topLeft;
  Offset _resolvedOffset = const Offset(0.0, 8.0);

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
      reverseDuration: const Duration(milliseconds: 170),
    )..addStatusListener(_handleStatus);
    _resolvedTargetAnchor = widget.targetAnchor;
    _resolvedFollowerAnchor = widget.followerAnchor;
    _resolvedOffset = widget.offset;
  }

  void _handleStatus(AnimationStatus status) {
    if (status == AnimationStatus.dismissed && _isOpen) {
      if (_portalController.isShowing) {
        _portalController.hide();
      }
      setState(() => _isOpen = false);
      widget.onClose?.call();
    }
  }

  @override
  void dispose() {
    _animController.removeStatusListener(_handleStatus);
    _animController.dispose();
    super.dispose();
  }

  void _computeAnchors() {
    _resolvedTargetAnchor = widget.targetAnchor;
    _resolvedFollowerAnchor = widget.followerAnchor;
    _resolvedOffset = widget.offset;

    final RenderObject? boxObj = context.findRenderObject();
    if (boxObj is! RenderBox || !boxObj.hasSize) {
      return;
    }
    final Size screen = MediaQuery.sizeOf(context);
    final Offset topLeft = boxObj.localToGlobal(Offset.zero);
    final double bottom = topLeft.dy + boxObj.size.height;
    final double estimatedH = math.min(
      widget.maxHeight,
      widget.items.length * 46.0 + 20.0,
    );

    if (bottom + estimatedH + 16.0 > screen.height &&
        topLeft.dy - estimatedH - 16.0 > 0.0) {
      _resolvedTargetAnchor = Alignment(widget.targetAnchor.x, -1.0);
      _resolvedFollowerAnchor = Alignment(widget.followerAnchor.x, 1.0);
      _resolvedOffset = Offset(widget.offset.dx, -widget.offset.dy.abs());
    }

    if (topLeft.dx + widget.width + 12.0 > screen.width &&
        topLeft.dx + boxObj.size.width - widget.width >= 12.0) {
      _resolvedTargetAnchor = Alignment(1.0, _resolvedTargetAnchor.y);
      _resolvedFollowerAnchor = Alignment(1.0, _resolvedFollowerAnchor.y);
    }
  }

  void _open() {
    if (!widget.enabled || _isOpen) {
      return;
    }
    _computeAnchors();
    setState(() => _isOpen = true);
    if (!_portalController.isShowing) {
      _portalController.show();
    }
    final bool reduceMotion =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduceMotion) {
      _animController.value = 1.0;
    } else {
      _animController.forward(from: 0.0);
    }
    widget.onOpen?.call();
  }

  void _close() {
    if (!_isOpen) {
      return;
    }
    final bool reduceMotion =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduceMotion) {
      _animController.value = 0.0;
      if (_portalController.isShowing) {
        _portalController.hide();
      }
      setState(() => _isOpen = false);
      widget.onClose?.call();
    } else {
      _animController.reverse();
    }
  }

  void _toggle() {
    if (_isOpen) {
      _close();
    } else {
      _open();
    }
  }

  @override
  Widget build(BuildContext context) {
    final ShioriThemeData theme = ShioriTheme.of(context);
    final ShioriLocalizations l10n = ShioriLocalizations.of(context);
    final double viewportWidth = MediaQuery.sizeOf(context).width;
    final double clampedWidth = math.min(
      widget.width,
      math.max(120.0, viewportWidth - 24.0),
    );

    return Actions(
      actions: <Type, Action<Intent>>{
        DismissIntent: CallbackAction<DismissIntent>(
          onInvoke: (DismissIntent intent) {
            if (_isOpen) {
              _close();
            }
            return null;
          },
        ),
      },
      child: OverlayPortal(
        controller: _portalController,
        overlayChildBuilder: (BuildContext overlayContext) {
          return Stack(
            children: <Widget>[
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTap: _close,
                ),
              ),
              CompositedTransformFollower(
                link: _layerLink,
                showWhenUnlinked: false,
                targetAnchor: _resolvedTargetAnchor,
                followerAnchor: _resolvedFollowerAnchor,
                offset: _resolvedOffset,
                child: ShioriTheme(
                  data: theme,
                  child: ShioriLocalizationsScope(
                    localizations: l10n,
                    child: _ShioriMenuPanel<T>(
                      items: widget.items,
                      width: clampedWidth,
                      maxHeight: widget.maxHeight,
                      animation: _animController,
                      onSelected: (T? value) {
                        _close();
                        if (value is T) {
                          widget.onSelected?.call(value);
                        }
                      },
                    ),
                  ),
                ),
              ),
            ],
          );
        },
        child: CompositedTransformTarget(
          link: _layerLink,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.enabled ? _toggle : null,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

/// Right-click (`onSecondaryTapUp`) and long-press context menu wrapper that
/// opens an ornate parchment menu at the pointer position.
class ShioriContextMenu<T> extends StatelessWidget {
  /// Creates a context menu trigger wrapper around [child].
  const ShioriContextMenu({
    super.key,
    required this.child,
    required this.items,
    this.onSelected,
    this.width = 230.0,
    this.maxHeight = 400.0,
    this.enabled = true,
    this.behavior = HitTestBehavior.opaque,
  });

  /// Interactive target subtree opening the menu on secondary click or hold.
  final Widget child;

  /// Ordered menu items and dividers shown when invoked.
  final List<ShioriMenuItem<T>> items;

  /// Callback invoked with the selected item's value.
  final ValueChanged<T>? onSelected;

  /// Width of the popup parchment menu.
  final double width;

  /// Maximum height of the popup menu before scrolling.
  final double maxHeight;

  /// Whether secondary taps and long presses open the context menu.
  final bool enabled;

  /// Hit-test behavior for the gesture wrapper.
  final HitTestBehavior behavior;

  Future<void> _openAt(BuildContext context, Offset globalPosition) async {
    if (!enabled || items.isEmpty) {
      return;
    }
    final ValueChanged<T>? callback = onSelected;
    final T? chosen = await showShioriPopover<T>(
      context: context,
      anchor: globalPosition,
      items: items,
      width: width,
      maxHeight: maxHeight,
    );
    if (chosen != null) {
      callback?.call(chosen);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: behavior,
      onSecondaryTapUp: enabled
          ? (TapUpDetails details) => _openAt(context, details.globalPosition)
          : null,
      onLongPressStart: enabled
          ? (LongPressStartDetails details) =>
              _openAt(context, details.globalPosition)
          : null,
      child: child,
    );
  }
}

class _ShioriMenuPanel<T> extends StatelessWidget {
  const _ShioriMenuPanel({
    required this.items,
    required this.width,
    required this.maxHeight,
    required this.animation,
    required this.onSelected,
  });

  final List<ShioriMenuItem<T>> items;
  final double width;
  final double maxHeight;
  final Animation<double> animation;
  final ValueChanged<T?> onSelected;

  @override
  Widget build(BuildContext context) {
    final ShioriThemeData theme = ShioriTheme.of(context);
    final ShioriColorScheme colors = theme.colorScheme;
    final ShioriTypography typography = theme.typography;
    final bool reduceMotion =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    final int total = items.length;
    final Widget list = ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: math.min(width, 160.0),
        maxWidth: width,
        maxHeight: maxHeight,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 8.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            for (int i = 0; i < total; i++)
              _buildEntry(
                context: context,
                item: items[i],
                index: i,
                total: total,
                colors: colors,
                typography: typography,
                reduceMotion: reduceMotion,
              ),
          ],
        ),
      ),
    );

    final Widget decorated = Semantics(
      container: true,
      explicitChildNodes: true,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: colors.surfaceElevated,
          shape: ShioriWhiplashBorder(
            borderRadius: ShioriRadius.alcoveBorder,
            side: BorderSide(
              color: colors.gold.withValues(alpha: colors.isDark ? 0.56 : 0.62),
              width: 1.25,
            ),
            doubleRule: true,
            ruleInset: 3.5,
            innerSide: BorderSide(
              color: colors.gold.withValues(alpha: 0.25),
              width: 0.7,
            ),
            cornerCurls: true,
          ),
          shadows: <BoxShadow>[
            ...ShioriShadows.floatingConservatory(colors),
            ...ShioriShadows.goldBloom(
              colors,
              intensity: colors.isDark ? 0.36 : 0.24,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: ShioriRadius.alcoveBorder,
          child: ShioriSurfaceScope(
            level: ShioriSurfaceLevel.pavilion,
            child: list,
          ),
        ),
      ),
    );

    if (reduceMotion) {
      return decorated;
    }

    return AnimatedBuilder(
      animation: animation,
      builder: (BuildContext context, Widget? child) {
        final double raw = animation.value.clamp(0.0, 1.0);
        final double t = animation.status == AnimationStatus.reverse
            ? Curves.easeInCubic.transform(raw)
            : ShioriMotion.unfurlCurve.transform(raw);
        return Opacity(
          opacity: t.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0.0, 6.0 * (1.0 - t)),
            child: Transform.scale(
              scale: 0.94 + 0.06 * t,
              alignment: Alignment.topCenter,
              child: child,
            ),
          ),
        );
      },
      child: decorated,
    );
  }

  Widget _buildEntry({
    required BuildContext context,
    required ShioriMenuItem<T> item,
    required int index,
    required int total,
    required ShioriColorScheme colors,
    required ShioriTypography typography,
    required bool reduceMotion,
  }) {
    final Widget entry = item.isDivider
        ? _MenuDivider(color: colors.gold)
        : _MenuItemTile<T>(
            item: item,
            colors: colors,
            typography: typography,
            onTap: () => onSelected(item.value),
          );

    if (reduceMotion) {
      return entry;
    }

    final double start = (index * 0.07).clamp(0.0, 0.56);
    final double end = math.min(1.0, start + 0.44);
    final Interval interval = Interval(
      start,
      end,
      curve: ShioriMotion.unfurlCurve,
    );

    return AnimatedBuilder(
      animation: animation,
      builder: (BuildContext context, Widget? child) {
        final double t = interval.transform(animation.value.clamp(0.0, 1.0));
        return Opacity(
          opacity: t.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0.0, 7.0 * (1.0 - t)),
            child: child,
          ),
        );
      },
      child: entry,
    );
  }
}

class _MenuDivider extends StatelessWidget {
  const _MenuDivider({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 6.0),
      child: Row(
        children: <Widget>[
          Expanded(
            child: SizedBox(
              height: 0.85,
              child: ColoredBox(color: color.withValues(alpha: 0.34)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6.0),
            child: Transform.rotate(
              angle: math.pi * 0.25,
              child: SizedBox.square(
                dimension: 4.0,
                child: ColoredBox(color: color.withValues(alpha: 0.72)),
              ),
            ),
          ),
          Expanded(
            child: SizedBox(
              height: 0.85,
              child: ColoredBox(color: color.withValues(alpha: 0.34)),
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuItemTile<T> extends StatefulWidget {
  const _MenuItemTile({
    required this.item,
    required this.colors,
    required this.typography,
    required this.onTap,
  });

  final ShioriMenuItem<T> item;
  final ShioriColorScheme colors;
  final ShioriTypography typography;
  final VoidCallback onTap;

  @override
  State<_MenuItemTile<T>> createState() => _MenuItemTileState<T>();
}

class _MenuItemTileState<T> extends State<_MenuItemTile<T>> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final ShioriMenuItem<T> item = widget.item;
    final ShioriColorScheme colors = widget.colors;
    final ShioriTypography typography = widget.typography;
    final bool enabled = item.enabled;
    final bool active = enabled && (_hovered || _focused);

    final Color fg = !enabled
        ? colors.inkSubtle.withValues(alpha: 0.62)
        : item.destructive
            ? colors.error
            : colors.ink;
    final Color wash = !active
        ? const Color(0x00000000)
        : item.destructive
            ? colors.errorContainer.withValues(alpha: colors.isDark ? 0.82 : 0.78)
            : colors.goldContainer.withValues(alpha: colors.isDark ? 0.72 : 0.66);

    return Semantics(
      button: true,
      enabled: enabled,
      label: item.subtitle != null
          ? '${item.label}, ${item.subtitle}'
          : item.label,
      child: FocusableActionDetector(
        enabled: enabled,
        mouseCursor: enabled
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        onShowHoverHighlight: (bool v) => setState(() => _hovered = v),
        onShowFocusHighlight: (bool v) => setState(() => _focused = v),
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (ActivateIntent intent) {
              if (enabled) {
                widget.onTap();
              }
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: enabled ? widget.onTap : null,
          child: AnimatedContainer(
            duration: ShioriMotion.resolveDuration(
              context,
              const Duration(milliseconds: 140),
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: 14.0,
              vertical: 10.0,
            ),
            decoration: BoxDecoration(
              color: wash,
              borderRadius: const BorderRadius.all(Radius.circular(18.0)),
              border: Border.all(
                color: _focused
                    ? (item.destructive ? colors.error : colors.borderGoldHover)
                    : const Color(0x00000000),
                width: 1.0,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                if (item.glyph != null) ...<Widget>[
                  ShioriGlyphIcon(
                    item.glyph!,
                    size: 18.0,
                    color: item.destructive
                        ? fg
                        : enabled
                            ? (active ? colors.gold : colors.primary)
                            : fg,
                    stamenColor: colors.gold,
                  ),
                  const SizedBox(width: 12.0),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        item.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: typography.bodySm.copyWith(
                          color: fg,
                          fontWeight: FontWeight.w600,
                          height: 1.3,
                        ),
                      ),
                      if (item.subtitle != null) ...<Widget>[
                        const SizedBox(height: 1.5),
                        Text(
                          item.subtitle!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: typography.captionItalic.copyWith(
                            color: enabled
                                ? (item.destructive
                                    ? colors.error.withValues(alpha: 0.85)
                                    : colors.inkMuted)
                                : fg,
                            fontSize: 12.0,
                            fontStyle: FontStyle.normal,
                            height: 1.32,
                          ),
                        ),
                      ],
                    ],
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
