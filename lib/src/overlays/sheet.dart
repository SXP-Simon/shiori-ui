import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../glyphs/glyphs_barrel.dart';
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
      barrierColor ??
      (capturedTheme ?? ShioriTheme.of(context)).colorScheme.scrim;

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
      barrierColor ??
      (capturedTheme ?? ShioriTheme.of(context)).colorScheme.scrim;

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
      child: Align(alignment: Alignment.bottomCenter, child: content),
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
            boxShadow: ShioriShadows.floatingConservatory(colors),
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: CustomPaint(
              foregroundPainter: _VerticalVineBorderPainter(
                isLeftEdge: isLeftEdge,
                borderRadius: ShioriRadius.alcove,
                rimColor: colors.borderGold,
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

/// Rounded `32px` top-corner bottom sheet featuring a clean `36×4px` pill drag
/// handle, optional header, straight `1px` divider hairline, scrollable content
/// area, and pinned footer.
class ShioriSheet extends StatelessWidget {
  /// Creates a minimalist Shiori bottom sheet container.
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

  /// Optional pinned footer anchored beneath a straight `1px` hairline rule.
  final Widget? footer;

  /// Whether to render the rounded `36×4px` pill drag handle at the crown.
  final bool showDragHandle;

  /// Whether to render a close button aligned to the header's trailing edge.
  final bool showCloseButton;

  /// Callback invoked by the close button (defaults to `Navigator.maybePop`).
  final VoidCallback? onClose;

  /// Whether to render the straight `1px` divider beneath the header.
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
          boxShadow: ShioriShadows.floatingConservatory(colors),
        ),
        child: ClipRRect(
          borderRadius: topRadius,
          child: CustomPaint(
            foregroundPainter: _SheetRimPainter(
              radius: ShioriRadius.card,
              rimColor: colors.borderGold,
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
                        padding: const EdgeInsets.only(top: 12.0, bottom: 6.0),
                        child: Center(
                          child: SizedBox(
                            width: 36.0,
                            height: 4.0,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: colors.inkSubtle.withValues(alpha: 0.35),
                                borderRadius: ShioriRadius.pillBorder,
                              ),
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
                          12.0,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: <Widget>[
                            if (glyph != null) ...<Widget>[
                              ShioriGlyphIcon(
                                glyph!,
                                size: 20.0,
                                color: colors.primary,
                                stamenColor: colors.primary,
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
                                        fontSize: 21.0,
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
                          height: 1.0,
                          child: ColoredBox(color: colors.borderGold),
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
                              color: colors.borderGold,
                              width: 1.0,
                            ),
                          ),
                          color: colors.surfaceAlcove.withValues(
                            alpha: colors.isDark ? 0.30 : 0.35,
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
                  ? colors.primaryContainer.withValues(
                      alpha: colors.isDark ? 0.55 : 0.75,
                    )
                  : colors.surfaceAlcove.withValues(alpha: 0.45),
              border: Border.all(
                color: active
                    ? colors.primary.withValues(alpha: 0.40)
                    : colors.borderGold,
                width: _focused ? 1.4 : 1.0,
              ),
            ),
            child: Center(
              child: ShioriGlyphIcon(
                ShioriGlyphs.crossedStemsClose,
                size: 15.0,
                color: active ? colors.primary : colors.inkMuted,
                stamenColor: active ? colors.primary : colors.inkMuted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SheetRimPainter extends CustomPainter {
  const _SheetRimPainter({required this.radius, required this.rimColor});

  final double radius;
  final Color rimColor;

  @override
  void paint(Canvas canvas, Size size) {
    final double r = math.min(radius, math.min(size.width * 0.5, size.height));
    final Path topArc = Path()
      ..moveTo(0.5, size.height)
      ..lineTo(0.5, r)
      ..arcToPoint(Offset(r, 0.5), radius: Radius.circular(r))
      ..lineTo(size.width - r, 0.5)
      ..arcToPoint(Offset(size.width - 0.5, r), radius: Radius.circular(r))
      ..lineTo(size.width - 0.5, size.height);

    canvas.drawPath(
      topArc,
      Paint()
        ..color = rimColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );
  }

  @override
  bool shouldRepaint(covariant _SheetRimPainter oldDelegate) {
    return oldDelegate.radius != radius || oldDelegate.rimColor != rimColor;
  }
}

class _VerticalVineBorderPainter extends CustomPainter {
  const _VerticalVineBorderPainter({
    required this.isLeftEdge,
    required this.borderRadius,
    required this.rimColor,
  });

  final bool isLeftEdge;
  final double borderRadius;
  final Color rimColor;

  @override
  void paint(Canvas canvas, Size size) {
    final double r = math.min(
      borderRadius,
      math.min(size.width, size.height * 0.5),
    );
    final Path rim = isLeftEdge
        ? (Path()
            ..moveTo(0.0, 0.5)
            ..lineTo(size.width - r, 0.5)
            ..arcToPoint(
              Offset(size.width - 0.5, r),
              radius: Radius.circular(r),
            )
            ..lineTo(size.width - 0.5, size.height - r)
            ..arcToPoint(
              Offset(size.width - r, size.height - 0.5),
              radius: Radius.circular(r),
            )
            ..lineTo(0.0, size.height - 0.5))
        : (Path()
            ..moveTo(size.width, 0.5)
            ..lineTo(r, 0.5)
            ..arcToPoint(
              Offset(0.5, r),
              radius: Radius.circular(r),
              clockwise: false,
            )
            ..lineTo(0.5, size.height - r)
            ..arcToPoint(
              Offset(r, size.height - 0.5),
              radius: Radius.circular(r),
              clockwise: false,
            )
            ..lineTo(size.width, size.height - 0.5));
    canvas.drawPath(
      rim,
      Paint()
        ..color = rimColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );
  }

  @override
  bool shouldRepaint(covariant _VerticalVineBorderPainter oldDelegate) {
    return oldDelegate.isLeftEdge != isLeftEdge ||
        oldDelegate.borderRadius != borderRadius ||
        oldDelegate.rimColor != rimColor;
  }
}
