import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../glyphs/glyphs_barrel.dart';
import '../shapes/shapes_barrel.dart';
import '../theme/theme_barrel.dart';

/// Physical side edge from which a conservatory side sheet emerges,
/// resolved relative to the ambient [TextDirection].
enum ShioriSideSheetSide {
  /// Leading edge (`left` in LTR, `right` in RTL).
  start,

  /// Trailing edge (`right` in LTR, `left` in RTL).
  end,
}

/// Presents a rounded conservatory bottom sheet supporting interactive
/// vertical swipe-down dismissal, blurred warm scrim, and Escape dismissal.
Future<T?> showShioriSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  double maxHeightFactor = 0.88,
  String barrierLabel = 'Dismiss',
  Color? barrierColor,
  bool useRootNavigator = true,
  bool enableDrag = true,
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
  final Color resolvedScrim =
      barrierColor ?? (capturedTheme ?? ShioriTheme.of(context)).colorScheme.scrim;

  return navigator.push<T>(
    _ShioriSheetRoute<T>(
      builder: builder,
      barrierDismissible: barrierDismissible,
      barrierLabel: barrierLabel,
      scrimColor: resolvedScrim,
      maxHeightFactor: maxHeightFactor.clamp(0.2, 1.0),
      enableDrag: enableDrag && barrierDismissible,
      capturedTheme: capturedTheme,
      capturedL10n: capturedL10n,
      settings: routeSettings,
    ),
  );
}

/// Presents a sliding conservatory side drawer panel edged with a vertical
/// gilded vine border and delicate corner curls.
Future<T?> showShioriSideSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  ShioriSideSheetSide side = ShioriSideSheetSide.end,
  double width = 380.0,
  bool barrierDismissible = true,
  String barrierLabel = 'Dismiss',
  Color? barrierColor,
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
  final Color resolvedScrim =
      barrierColor ?? (capturedTheme ?? ShioriTheme.of(context)).colorScheme.scrim;

  return navigator.push<T>(
    _ShioriSideSheetRoute<T>(
      builder: builder,
      side: side,
      width: width,
      barrierDismissible: barrierDismissible,
      barrierLabel: barrierLabel,
      scrimColor: resolvedScrim,
      capturedTheme: capturedTheme,
      capturedL10n: capturedL10n,
      settings: routeSettings,
    ),
  );
}

Widget _buildBlurredSheetBarrier({
  required Animation<double>? routeAnimation,
  required Color scrimColor,
  required bool barrierDismissible,
  required String barrierLabel,
}) {
  final Widget barrier = ModalBarrier(
    dismissible: barrierDismissible,
    semanticsLabel: barrierDismissible ? barrierLabel : null,
    barrierSemanticsDismissible: barrierDismissible,
  );

  if (routeAnimation == null) {
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        IgnorePointer(
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 4.0, sigmaY: 4.0),
            child: ColoredBox(color: scrimColor),
          ),
        ),
        barrier,
      ],
    );
  }

  return AnimatedBuilder(
    animation: routeAnimation,
    builder: (BuildContext context, Widget? child) {
      final bool reduceMotion =
          MediaQuery.maybeDisableAnimationsOf(context) ?? false;
      final double t = reduceMotion
          ? 1.0
          : ShioriMotion.gentleCurve.transform(
              routeAnimation.value.clamp(0.0, 1.0),
            );
      final double sigma = 4.0 * t;
      final Widget tint = ColoredBox(
        color: scrimColor.withValues(alpha: scrimColor.a * t),
      );
      return Stack(
        fit: StackFit.expand,
        children: <Widget>[
          IgnorePointer(
            child: sigma > 0.05
                ? BackdropFilter(
                    filter: ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
                    child: tint,
                  )
                : tint,
          ),
          ?child,
        ],
      );
    },
    child: barrier,
  );
}

class _ShioriSheetRoute<T> extends PopupRoute<T> {
  _ShioriSheetRoute({
    required this.builder,
    required this.barrierDismissible,
    required this.barrierLabel,
    required this.scrimColor,
    required this.maxHeightFactor,
    required this.enableDrag,
    required this.capturedTheme,
    required this.capturedL10n,
    super.settings,
  });

  final WidgetBuilder builder;
  final Color scrimColor;
  final double maxHeightFactor;
  final bool enableDrag;
  final ShioriThemeData? capturedTheme;
  final ShioriLocalizations? capturedL10n;

  @override
  final bool barrierDismissible;

  @override
  final String barrierLabel;

  @override
  Color? get barrierColor => null;

  @override
  Duration get transitionDuration => ShioriMotion.unfurlDuration;

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 340);

  @override
  Widget buildModalBarrier() {
    return _buildBlurredSheetBarrier(
      routeAnimation: animation,
      scrimColor: scrimColor,
      barrierDismissible: barrierDismissible,
      barrierLabel: barrierLabel,
    );
  }

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    final Size screenSize = MediaQuery.sizeOf(context);
    final EdgeInsets viewInsets = MediaQuery.viewInsetsOf(context);

    Widget content = Builder(builder: builder);
    if (capturedL10n != null) {
      content = ShioriLocalizationsScope(
        localizations: capturedL10n!,
        child: content,
      );
    }
    if (capturedTheme != null) {
      content = ShioriTheme(data: capturedTheme!, child: content);
    }

    content = ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: math.max(120.0, screenSize.height * maxHeightFactor),
        maxWidth: math.min(screenSize.width, 720.0),
      ),
      child: content,
    );

    if (enableDrag) {
      content = _SwipeToDismissSheet(
        axis: Axis.vertical,
        directionSign: 1.0,
        onDismiss: () => navigator?.maybePop(),
        child: content,
      );
    }

    return Padding(
      padding: EdgeInsets.only(bottom: viewInsets.bottom),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: content,
      ),
    );
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      return child;
    }

    return AnimatedBuilder(
      animation: animation,
      builder: (BuildContext context, Widget? inner) {
        final double raw = animation.value.clamp(0.0, 1.0);
        final double t = animation.status == AnimationStatus.reverse
            ? Curves.easeInCubic.transform(raw)
            : ShioriMotion.unfurlCurve.transform(raw);
        return FractionalTranslation(
          translation: Offset(0.0, 1.0 - t),
          child: Opacity(
            opacity: (0.72 + 0.28 * t).clamp(0.0, 1.0),
            child: inner,
          ),
        );
      },
      child: child,
    );
  }
}

class _ShioriSideSheetRoute<T> extends PopupRoute<T> {
  _ShioriSideSheetRoute({
    required this.builder,
    required this.side,
    required this.width,
    required this.barrierDismissible,
    required this.barrierLabel,
    required this.scrimColor,
    required this.capturedTheme,
    required this.capturedL10n,
    super.settings,
  });

  final WidgetBuilder builder;
  final ShioriSideSheetSide side;
  final double width;
  final Color scrimColor;
  final ShioriThemeData? capturedTheme;
  final ShioriLocalizations? capturedL10n;

  @override
  final bool barrierDismissible;

  @override
  final String barrierLabel;

  @override
  Color? get barrierColor => null;

  @override
  Duration get transitionDuration => ShioriMotion.unfurlDuration;

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 320);

  bool _isLeftEdge(BuildContext context) {
    final bool isRtl = Directionality.maybeOf(context) == TextDirection.rtl;
    return switch (side) {
      ShioriSideSheetSide.start => !isRtl,
      ShioriSideSheetSide.end => isRtl,
    };
  }

  @override
  Widget buildModalBarrier() {
    return _buildBlurredSheetBarrier(
      routeAnimation: animation,
      scrimColor: scrimColor,
      barrierDismissible: barrierDismissible,
      barrierLabel: barrierLabel,
    );
  }

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    final bool isLeft = _isLeftEdge(context);
    final Size screenSize = MediaQuery.sizeOf(context);
    final double panelWidth = math.min(width, screenSize.width * 0.92);

    Widget content = Builder(builder: builder);
    if (capturedL10n != null) {
      content = ShioriLocalizationsScope(
        localizations: capturedL10n!,
        child: content,
      );
    }
    if (capturedTheme != null) {
      content = ShioriTheme(data: capturedTheme!, child: content);
    }

    final Widget panel = _SideSheetPanel(
      isLeftEdge: isLeft,
      width: panelWidth,
      child: content,
    );

    final Widget draggable = barrierDismissible
        ? _SwipeToDismissSheet(
            axis: Axis.horizontal,
            directionSign: isLeft ? -1.0 : 1.0,
            onDismiss: () => navigator?.maybePop(),
            child: panel,
          )
        : panel;

    return Align(
      alignment: isLeft ? Alignment.centerLeft : Alignment.centerRight,
      child: draggable,
    );
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      return child;
    }

    final bool isLeft = _isLeftEdge(context);
    return AnimatedBuilder(
      animation: animation,
      builder: (BuildContext context, Widget? inner) {
        final double raw = animation.value.clamp(0.0, 1.0);
        final double t = animation.status == AnimationStatus.reverse
            ? Curves.easeInCubic.transform(raw)
            : ShioriMotion.unfurlCurve.transform(raw);
        return FractionalTranslation(
          translation: Offset((isLeft ? -1.0 : 1.0) * (1.0 - t), 0.0),
          child: inner,
        );
      },
      child: child,
    );
  }
}

class _SwipeToDismissSheet extends StatefulWidget {
  const _SwipeToDismissSheet({
    required this.axis,
    required this.directionSign,
    required this.onDismiss,
    required this.child,
  });

  final Axis axis;
  final double directionSign;
  final VoidCallback onDismiss;
  final Widget child;

  @override
  State<_SwipeToDismissSheet> createState() => _SwipeToDismissSheetState();
}

class _SwipeToDismissSheetState extends State<_SwipeToDismissSheet>
    with SingleTickerProviderStateMixin {
  late final AnimationController _resetController;
  double _dragOffset = 0.0;
  double _resetStart = 0.0;
  bool _dismissTriggered = false;

  @override
  void initState() {
    super.initState();
    _resetController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    )..addListener(_onResetTick);
  }

  void _onResetTick() {
    final double curved = ShioriMotion.petalSpringCurve.transform(
      _resetController.value,
    );
    setState(() {
      _dragOffset = _resetStart * (1.0 - curved);
    });
  }

  @override
  void dispose() {
    _resetController.dispose();
    super.dispose();
  }

  void _handleDragStart(DragStartDetails details) {
    if (_resetController.isAnimating) {
      _resetController.stop();
    }
  }

  void _handleDragUpdate(DragUpdateDetails details) {
    final double delta = widget.axis == Axis.vertical
        ? details.delta.dy
        : details.delta.dx;
    final double next = _dragOffset + delta * widget.directionSign;
    setState(() {
      // Allow a slight damped pull in the opposite direction for tactile feel.
      _dragOffset = next >= 0.0 ? next : next * 0.14;
    });
  }

  void _handleDragEnd(DragEndDetails details) {
    final double velocity = widget.axis == Axis.vertical
        ? details.velocity.pixelsPerSecond.dy
        : details.velocity.pixelsPerSecond.dx;
    final double signedVelocity = velocity * widget.directionSign;
    final double extent = widget.axis == Axis.vertical
        ? (context.size?.height ?? 400.0)
        : (context.size?.width ?? 380.0);
    final double threshold = math.min(120.0, extent * 0.25);

    if (!_dismissTriggered &&
        (_dragOffset > threshold || signedVelocity > 700.0)) {
      _dismissTriggered = true;
      widget.onDismiss();
      return;
    }

    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      setState(() => _dragOffset = 0.0);
      return;
    }

    _resetStart = _dragOffset;
    _resetController.forward(from: 0.0);
  }

  void _handleDragCancel() {
    if (_dragOffset == 0.0) {
      return;
    }
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      setState(() => _dragOffset = 0.0);
      return;
    }
    _resetStart = _dragOffset;
    _resetController.forward(from: 0.0);
  }

  @override
  Widget build(BuildContext context) {
    final Offset translation = widget.axis == Axis.vertical
        ? Offset(0.0, _dragOffset * widget.directionSign)
        : Offset(_dragOffset * widget.directionSign, 0.0);

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onVerticalDragStart: widget.axis == Axis.vertical
          ? _handleDragStart
          : null,
      onVerticalDragUpdate: widget.axis == Axis.vertical
          ? _handleDragUpdate
          : null,
      onVerticalDragEnd: widget.axis == Axis.vertical ? _handleDragEnd : null,
      onVerticalDragCancel: widget.axis == Axis.vertical
          ? _handleDragCancel
          : null,
      onHorizontalDragStart: widget.axis == Axis.horizontal
          ? _handleDragStart
          : null,
      onHorizontalDragUpdate: widget.axis == Axis.horizontal
          ? _handleDragUpdate
          : null,
      onHorizontalDragEnd: widget.axis == Axis.horizontal
          ? _handleDragEnd
          : null,
      onHorizontalDragCancel: widget.axis == Axis.horizontal
          ? _handleDragCancel
          : null,
      child: Transform.translate(offset: translation, child: widget.child),
    );
  }
}

class _SideSheetPanel extends StatelessWidget {
  const _SideSheetPanel({
    required this.isLeftEdge,
    required this.width,
    required this.child,
  });

  final bool isLeftEdge;
  final double width;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ShioriThemeData theme = ShioriTheme.of(context);
    final ShioriColorScheme colors = theme.colorScheme;
    final BorderRadius radius = isLeftEdge
        ? const BorderRadius.horizontal(
            right: Radius.circular(ShioriRadius.alcove),
          )
        : const BorderRadius.horizontal(
            left: Radius.circular(ShioriRadius.alcove),
          );

    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      child: SizedBox(
        width: width,
        height: double.infinity,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surfaceElevated,
            borderRadius: radius,
            boxShadow: <BoxShadow>[
              ...ShioriShadows.floatingConservatory(colors),
              ...ShioriShadows.goldBloom(
                colors,
                intensity: colors.isDark ? 0.34 : 0.22,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: CustomPaint(
              foregroundPainter: _VerticalVineBorderPainter(
                isLeftEdge: isLeftEdge,
                borderRadius: ShioriRadius.alcove,
                goldColor: colors.gold.withValues(
                  alpha: colors.isDark ? 0.56 : 0.62,
                ),
                leafColor: colors.leaf.withValues(
                  alpha: colors.isDark ? 0.42 : 0.34,
                ),
              ),
              child: ShioriSurfaceScope(
                level: ShioriSurfaceLevel.pavilion,
                child: SafeArea(
                  left: isLeftEdge,
                  right: !isLeftEdge,
                  child: DefaultTextStyle.merge(
                    style: theme.typography.body.copyWith(color: colors.ink),
                    child: child,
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

/// Rounded `32px` top-corner conservatory bottom sheet featuring a gilded
/// filigree drag handle, optional header, sinusoidal wave divider, scrollable
/// content area, and pinned footer.
class ShioriSheet extends StatelessWidget {
  /// Creates an Art Nouveau bottom sheet container.
  const ShioriSheet({
    super.key,
    this.title,
    this.subtitle,
    this.glyph,
    required this.child,
    this.footer,
    this.showDragHandle = true,
    this.showCloseButton = false,
    this.onClose,
    this.showWaveDivider = true,
    this.padding = const EdgeInsets.fromLTRB(24.0, 12.0, 24.0, 20.0),
    this.semanticLabel,
  });

  /// Optional heading displayed in the sheet header.
  final String? title;

  /// Optional supporting subtitle beneath [title].
  final String? subtitle;

  /// Optional leading botanical glyph emblem.
  final ShioriGlyph? glyph;

  /// Scrollable body widget inside the sheet.
  final Widget child;

  /// Optional pinned footer anchored beneath a delicate divider rule.
  final Widget? footer;

  /// Whether to render the gilded filigree drag handle at the crown.
  final bool showDragHandle;

  /// Whether to render a close button aligned to the header's trailing edge.
  final bool showCloseButton;

  /// Callback invoked by the close button (defaults to `Navigator.maybePop`).
  final VoidCallback? onClose;

  /// Whether to render the sinusoidal wave divider beneath the header.
  final bool showWaveDivider;

  /// Internal content padding.
  final EdgeInsetsGeometry padding;

  /// Optional screen-reader label for the sheet container.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final ShioriThemeData theme = ShioriTheme.of(context);
    final ShioriColorScheme colors = theme.colorScheme;
    final ShioriTypography typography = theme.typography;
    final ShioriLocalizations l10n = ShioriLocalizations.of(context);

    const BorderRadius topRadius = BorderRadius.vertical(
      top: Radius.circular(ShioriRadius.card),
    );
    final bool hasHeader =
        title != null || subtitle != null || glyph != null || showCloseButton;

    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: semanticLabel ?? title,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surfaceElevated,
          borderRadius: topRadius,
          boxShadow: <BoxShadow>[
            ...ShioriShadows.floatingConservatory(colors),
            ...ShioriShadows.goldBloom(
              colors,
              intensity: colors.isDark ? 0.34 : 0.20,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: topRadius,
          child: CustomPaint(
            painter: _SheetCornerScrollPainter(
              goldColor: colors.gold.withValues(alpha: 0.42),
              vineColor: colors.leaf.withValues(alpha: 0.28),
            ),
            foregroundPainter: _SheetRimPainter(
              radius: ShioriRadius.card,
              topColor: colors.gold.withValues(
                alpha: colors.isDark ? 0.56 : 0.62,
              ),
              sideColor: colors.gold.withValues(alpha: 0.34),
            ),
            child: ShioriSurfaceScope(
              level: ShioriSurfaceLevel.pavilion,
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    if (showDragHandle)
                      Padding(
                        padding: const EdgeInsets.only(top: 12.0, bottom: 4.0),
                        child: Center(
                          child: CustomPaint(
                            size: const Size(124.0, 14.0),
                            painter: _FiligreeDragHandlePainter(
                              goldColor: colors.gold.withValues(alpha: 0.82),
                              fillColor: colors.isDark
                                  ? colors.goldContainer
                                  : colors.surfaceElevated,
                            ),
                          ),
                        ),
                      ),
                    if (hasHeader)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          24.0,
                          10.0,
                          24.0,
                          8.0,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: <Widget>[
                            if (glyph != null) ...<Widget>[
                              ShioriGlyphIcon(
                                glyph!,
                                size: 22.0,
                                color: colors.isDark
                                    ? colors.gold
                                    : colors.primary,
                                stamenColor: colors.gold,
                              ),
                              const SizedBox(width: ShioriSpacing.sm + 2.0),
                            ],
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  if (title != null)
                                    Text(
                                      title!,
                                      style: typography.title.copyWith(
                                        color: colors.ink,
                                        fontSize: 22.0,
                                      ),
                                    ),
                                  if (subtitle != null) ...<Widget>[
                                    const SizedBox(height: 2.0),
                                    Text(
                                      subtitle!,
                                      style: typography.captionItalic.copyWith(
                                        color: colors.inkMuted,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            if (showCloseButton)
                              _SheetCloseButton(
                                label: l10n.close,
                                colors: colors,
                                onPressed:
                                    onClose ??
                                    () => Navigator.of(context).maybePop(),
                              ),
                          ],
                        ),
                      ),
                    if (hasHeader && showWaveDivider)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24.0),
                        child: SizedBox(
                          height: 12.0,
                          child: CustomPaint(
                            painter: _SheetWaveDividerPainter(
                              color: colors.gold.withValues(alpha: 0.48),
                              pearlColor: colors.gold,
                            ),
                          ),
                        ),
                      ),
                    Flexible(
                      child: SingleChildScrollView(
                        padding: padding,
                        child: DefaultTextStyle.merge(
                          style: typography.body.copyWith(color: colors.ink),
                          child: child,
                        ),
                      ),
                    ),
                    if (footer != null) ...<Widget>[
                      DecoratedBox(
                        decoration: BoxDecoration(
                          border: Border(
                            top: BorderSide(
                              color: colors.borderGold.withValues(alpha: 0.55),
                              width: 0.9,
                            ),
                          ),
                          color: colors.surfaceAlcove.withValues(
                            alpha: colors.isDark ? 0.36 : 0.40,
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(
                            24.0,
                            14.0,
                            24.0,
                            16.0,
                          ),
                          child: footer,
                        ),
                      ),
                    ],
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

class _SheetCloseButton extends StatefulWidget {
  const _SheetCloseButton({
    required this.label,
    required this.colors,
    required this.onPressed,
  });

  final String label;
  final ShioriColorScheme colors;
  final VoidCallback onPressed;

  @override
  State<_SheetCloseButton> createState() => _SheetCloseButtonState();
}

class _SheetCloseButtonState extends State<_SheetCloseButton> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final bool active = _hovered || _focused;
    final ShioriColorScheme colors = widget.colors;
    return Semantics(
      button: true,
      label: widget.label,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowHoverHighlight: (bool v) => setState(() => _hovered = v),
        onShowFocusHighlight: (bool v) => setState(() => _focused = v),
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (ActivateIntent intent) {
              widget.onPressed();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onPressed,
          child: Container(
            width: 34.0,
            height: 34.0,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: active
                  ? colors.goldContainer.withValues(alpha: 0.72)
                  : colors.surfaceAlcove.withValues(alpha: 0.50),
              border: Border.all(
                color: active ? colors.borderGoldHover : colors.borderGold,
                width: _focused ? 1.4 : 0.9,
              ),
            ),
            child: Center(
              child: ShioriGlyphIcon(
                ShioriGlyphs.crossedStemsClose,
                size: 15.0,
                color: active ? colors.ink : colors.inkMuted,
                stamenColor: colors.gold,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FiligreeDragHandlePainter extends CustomPainter {
  const _FiligreeDragHandlePainter({
    required this.goldColor,
    required this.fillColor,
  });

  final Color goldColor;
  final Color fillColor;

  @override
  void paint(Canvas canvas, Size size) {
    final double midX = size.width * 0.5;
    final double midY = size.height * 0.5;

    final Paint leftWing = Paint()
      ..shader = ui.Gradient.linear(
        Offset(0.0, midY),
        Offset(midX - 9.0, midY),
        <Color>[
          goldColor.withValues(alpha: 0.0),
          goldColor.withValues(alpha: 0.85),
        ],
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;

    final Paint rightWing = Paint()
      ..shader = ui.Gradient.linear(
        Offset(midX + 9.0, midY),
        Offset(size.width, midY),
        <Color>[
          goldColor.withValues(alpha: 0.85),
          goldColor.withValues(alpha: 0.0),
        ],
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;

    final Path leftCurve = Path()
      ..moveTo(4.0, midY + 0.5)
      ..cubicTo(
        midX * 0.38,
        midY - 2.6,
        midX * 0.66,
        midY + 2.2,
        midX - 9.0,
        midY,
      );
    final Path rightCurve = Path()
      ..moveTo(midX + 9.0, midY)
      ..cubicTo(
        midX + midX * 0.34,
        midY + 2.2,
        midX + midX * 0.62,
        midY - 2.6,
        size.width - 4.0,
        midY + 0.5,
      );

    canvas
      ..drawPath(leftCurve, leftWing)
      ..drawPath(rightCurve, rightWing);

    // Central 5-petal blossom bead.
    final Offset center = Offset(midX, midY);
    final Path blossom = buildBlossomPath(
      center: center,
      outerRadius: 5.5,
      petals: 5,
      innerRadiusRatio: 0.30,
      petalWidthRatio: 0.60,
      rotation: -math.pi * 0.5,
    );
    canvas
      ..drawPath(blossom, Paint()..color = fillColor)
      ..drawPath(
        blossom,
        Paint()
          ..color = goldColor.withValues(alpha: 0.30)
          ..style = PaintingStyle.fill,
      )
      ..drawPath(
        blossom,
        Paint()
          ..color = goldColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0,
      )
      ..drawCircle(center, 1.8, Paint()..color = goldColor)
      ..drawCircle(
        Offset(midX - 18.0, midY),
        1.25,
        Paint()..color = goldColor.withValues(alpha: 0.65),
      )
      ..drawCircle(
        Offset(midX + 18.0, midY),
        1.25,
        Paint()..color = goldColor.withValues(alpha: 0.65),
      );
  }

  @override
  bool shouldRepaint(covariant _FiligreeDragHandlePainter oldDelegate) {
    return oldDelegate.goldColor != goldColor ||
        oldDelegate.fillColor != fillColor;
  }
}

class _SheetWaveDividerPainter extends CustomPainter {
  const _SheetWaveDividerPainter({
    required this.color,
    required this.pearlColor,
  });

  final Color color;
  final Color pearlColor;

  @override
  void paint(Canvas canvas, Size size) {
    final double midY = size.height * 0.5;
    final Path wave = buildSinusoidalVinePath(
      width: size.width,
      centerY: midY,
      amplitude: 2.2,
      wavelength: 72.0,
    );
    canvas
      ..drawPath(
        wave,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.9
          ..strokeCap = StrokeCap.round,
      )
      ..drawCircle(
        Offset(size.width * 0.5, midY),
        2.1,
        Paint()..color = pearlColor.withValues(alpha: 0.85),
      );
  }

  @override
  bool shouldRepaint(covariant _SheetWaveDividerPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.pearlColor != pearlColor;
  }
}

class _SheetCornerScrollPainter extends CustomPainter {
  const _SheetCornerScrollPainter({
    required this.goldColor,
    required this.vineColor,
  });

  final Color goldColor;
  final Color vineColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < 120.0 || size.height < 64.0) {
      return;
    }
    const double cornerSize = 36.0;
    final Path curl = buildCornerVinePath(size: cornerSize, margin: 8.0);
    final Path inner = buildSecondaryCornerStemPath(
      size: cornerSize,
      margin: 8.0,
    );

    final Paint goldPaint = Paint()
      ..color = goldColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9
      ..strokeCap = StrokeCap.round;
    final Paint vinePaint = Paint()
      ..color = vineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7
      ..strokeCap = StrokeCap.round;

    canvas
      ..save()
      ..drawPath(inner, vinePaint)
      ..drawPath(curl, goldPaint)
      ..restore()
      ..save()
      ..translate(size.width, 0.0)
      ..scale(-1.0, 1.0)
      ..drawPath(inner, vinePaint)
      ..drawPath(curl, goldPaint)
      ..restore();
  }

  @override
  bool shouldRepaint(covariant _SheetCornerScrollPainter oldDelegate) {
    return oldDelegate.goldColor != goldColor ||
        oldDelegate.vineColor != vineColor;
  }
}

class _SheetRimPainter extends CustomPainter {
  const _SheetRimPainter({
    required this.radius,
    required this.topColor,
    required this.sideColor,
  });

  final double radius;
  final Color topColor;
  final Color sideColor;

  @override
  void paint(Canvas canvas, Size size) {
    final double r = math.min(radius, math.min(size.width * 0.5, size.height));
    final Path topArc = Path()
      ..moveTo(0.7, size.height)
      ..lineTo(0.7, r)
      ..arcToPoint(
        Offset(r, 0.7),
        radius: Radius.circular(r),
      )
      ..lineTo(size.width - r, 0.7)
      ..arcToPoint(
        Offset(size.width - 0.7, r),
        radius: Radius.circular(r),
      )
      ..lineTo(size.width - 0.7, size.height);

    // Side hairline rim first, then slightly brighter crown stroke along top.
    canvas.drawPath(
      topArc,
      Paint()
        ..color = sideColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );
    final Path crown = Path()
      ..moveTo(0.7, r)
      ..arcToPoint(
        Offset(r, 0.7),
        radius: Radius.circular(r),
      )
      ..lineTo(size.width - r, 0.7)
      ..arcToPoint(
        Offset(size.width - 0.7, r),
        radius: Radius.circular(r),
      );
    canvas.drawPath(
      crown,
      Paint()
        ..color = topColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.35,
    );
  }

  @override
  bool shouldRepaint(covariant _SheetRimPainter oldDelegate) {
    return oldDelegate.radius != radius ||
        oldDelegate.topColor != topColor ||
        oldDelegate.sideColor != sideColor;
  }
}

class _VerticalVineBorderPainter extends CustomPainter {
  const _VerticalVineBorderPainter({
    required this.isLeftEdge,
    required this.borderRadius,
    required this.goldColor,
    required this.leafColor,
  });

  final bool isLeftEdge;
  final double borderRadius;
  final Color goldColor;
  final Color leafColor;

  @override
  void paint(Canvas canvas, Size size) {
    final double r = math.min(
      borderRadius,
      math.min(size.width, size.height * 0.5),
    );
    final Path rim = isLeftEdge
        ? (Path()
            ..moveTo(0.0, 0.7)
            ..lineTo(size.width - r, 0.7)
            ..arcToPoint(
              Offset(size.width - 0.7, r),
              radius: Radius.circular(r),
            )
            ..lineTo(size.width - 0.7, size.height - r)
            ..arcToPoint(
              Offset(size.width - r, size.height - 0.7),
              radius: Radius.circular(r),
            )
            ..lineTo(0.0, size.height - 0.7))
        : (Path()
            ..moveTo(size.width, 0.7)
            ..lineTo(r, 0.7)
            ..arcToPoint(
              Offset(0.7, r),
              radius: Radius.circular(r),
              clockwise: false,
            )
            ..lineTo(0.7, size.height - r)
            ..arcToPoint(
              Offset(r, size.height - 0.7),
              radius: Radius.circular(r),
              clockwise: false,
            )
            ..lineTo(size.width, size.height - 0.7));
    canvas.drawPath(
      rim,
      Paint()
        ..color = goldColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.35,
    );

    if (size.height < 80.0) {
      return;
    }

    final double edgeX = isLeftEdge ? size.width - 7.5 : 7.5;
    final double inward = isLeftEdge ? -1.0 : 1.0;

    final Paint railPaint = Paint()
      ..color = goldColor.withValues(alpha: goldColor.a * 0.52)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.85
      ..strokeCap = StrokeCap.round;

    // Continuous subtle vertical vine stem running down the inner seam.
    final Path verticalStem = Path();
    const double startY = 36.0;
    final double endY = size.height - 36.0;
    if (endY > startY) {
      final double span = endY - startY;
      const double wavelength = 88.0;
      final int steps = math.max(12, (span / 12.0).ceil());
      for (int i = 0; i <= steps; i++) {
        final double t = i / steps;
        final double py = startY + span * t;
        final double px =
            edgeX + inward * 1.9 * math.sin(t * span * 2.0 * math.pi / wavelength);
        if (i == 0) {
          verticalStem.moveTo(px, py);
        } else {
          verticalStem.lineTo(px, py);
        }
      }
      canvas.drawPath(verticalStem, railPaint);

      // Tiny alternating leaves anchored along the vertical vine seam.
      final Paint leafFill = Paint()
        ..color = leafColor.withValues(alpha: leafColor.a * 0.65)
        ..style = PaintingStyle.fill;
      final Paint leafStroke = Paint()
        ..color = goldColor.withValues(alpha: goldColor.a * 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.65;

      int leafIndex = 0;
      for (double y = startY + 28.0; y < endY - 24.0; y += 64.0) {
        final double sideDir = leafIndex.isEven ? inward : -inward * 0.45;
        final Offset base = Offset(edgeX, y);
        final Offset tip = Offset(edgeX + sideDir * 7.0, y - 9.0);
        final Path leaf = buildNouveauLeafPath(
          base: base,
          tip: tip,
          widthFactor: 0.46,
          curveOffset: 0.14 * sideDir,
        );
        canvas
          ..drawPath(leaf, leafFill)
          ..drawPath(leaf, leafStroke);
        leafIndex++;
      }

      // Small gilded blossom bead centered along the edge.
      final Offset midBead = Offset(edgeX, size.height * 0.5);
      canvas.drawCircle(midBead, 2.2, Paint()..color = goldColor);
    }

    // Top and bottom corner curls tucked inside the exposed inner edge.
    const double curlSize = 36.0;
    final Path curl = buildCornerVinePath(size: curlSize, margin: 7.0);
    final Paint curlPaint = Paint()
      ..color = goldColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.95
      ..strokeCap = StrokeCap.round;

    final double anchorX = isLeftEdge ? size.width : 0.0;
    final double sx = isLeftEdge ? -1.0 : 1.0;

    canvas
      ..save()
      ..translate(anchorX, 0.0)
      ..scale(sx, 1.0)
      ..drawPath(curl, curlPaint)
      ..restore()
      ..save()
      ..translate(anchorX, size.height)
      ..scale(sx, -1.0)
      ..drawPath(curl, curlPaint)
      ..restore();
  }

  @override
  bool shouldRepaint(covariant _VerticalVineBorderPainter oldDelegate) {
    return oldDelegate.isLeftEdge != isLeftEdge ||
        oldDelegate.borderRadius != borderRadius ||
        oldDelegate.goldColor != goldColor ||
        oldDelegate.leafColor != leafColor;
  }
}
