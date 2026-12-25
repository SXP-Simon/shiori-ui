import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../glyphs/glyphs_barrel.dart';
import '../theme/theme_barrel.dart';

/// Opens a botanical vellum modal dialog backed by a custom [PopupRoute] with
/// a warm blurred ink scrim, organic scale-fade-rise entrance, and Escape key
/// dismissal when [barrierDismissible] is `true`.
Future<T?> showShioriDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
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
    _ShioriDialogRoute<T>(
      builder: builder,
      barrierDismissible: barrierDismissible,
      barrierLabel: barrierLabel,
      scrimColor: resolvedScrim,
      capturedTheme: capturedTheme,
      capturedL10n: capturedL10n,
      settings: routeSettings,
    ),
  );
}

class _ShioriDialogRoute<T> extends PopupRoute<T> {
  _ShioriDialogRoute({
    required this.builder,
    required this.barrierDismissible,
    required this.barrierLabel,
    required this.scrimColor,
    required this.capturedTheme,
    required this.capturedL10n,
    super.settings,
  });

  final WidgetBuilder builder;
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
  Duration get reverseTransitionDuration => const Duration(milliseconds: 340);

  @override
  Widget buildModalBarrier() {
    final Widget barrier = ModalBarrier(
      dismissible: barrierDismissible,
      semanticsLabel: barrierDismissible ? barrierLabel : null,
      barrierSemanticsDismissible: barrierDismissible,
    );

    final Animation<double>? routeAnimation = animation;
    if (routeAnimation == null) {
      return Stack(
        fit: StackFit.expand,
        children: <Widget>[
          IgnorePointer(
            child: BackdropFilter(
              filter: ui.ImageFilter.blur(sigmaX: 5.0, sigmaY: 5.0),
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
        final double sigma = 5.0 * t;
        final Color tint = scrimColor.withValues(alpha: scrimColor.a * t);
        final Widget tintLayer = ColoredBox(color: tint);

        return Stack(
          fit: StackFit.expand,
          children: <Widget>[
            IgnorePointer(
              child: sigma > 0.05
                  ? BackdropFilter(
                      filter: ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
                      child: tintLayer,
                    )
                  : tintLayer,
            ),
            ?child,
          ],
        );
      },
      child: barrier,
    );
  }

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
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

    final EdgeInsets viewInsets = MediaQuery.viewInsetsOf(context);
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20.0,
          24.0,
          20.0,
          24.0 + viewInsets.bottom,
        ),
        child: Center(child: content),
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
        final double progress = animation.status == AnimationStatus.reverse
            ? Curves.easeInCubic.transform(raw)
            : ShioriMotion.unfurlCurve.transform(raw);
        final double opacity = progress.clamp(0.0, 1.0);
        final double scale = 0.94 + 0.06 * progress;
        final double dy = 18.0 * (1.0 - progress);
        return Opacity(
          opacity: opacity,
          child: Transform.translate(
            offset: Offset(0.0, dy),
            child: Transform.scale(scale: scale, child: inner),
          ),
        );
      },
      child: child,
    );
  }
}

/// A sculpted minimalist modal panel with a `24px` radius, a clean top-lit
/// `1px` rim hairline, an optional circular glyph emblem, and a crisp `1px`
/// straight header divider.
class ShioriDialog extends StatelessWidget {
  /// Creates a minimalist Shiori dialog surface.
  const ShioriDialog({
    super.key,
    this.title,
    this.subtitle,
    this.glyph,
    this.content,
    this.actions = const <Widget>[],
    this.showCloseButton = true,
    this.onClose,
    this.maxWidth = 520.0,
    this.padding = const EdgeInsets.fromLTRB(32.0, 28.0, 32.0, 24.0),
    this.showCrest = true,
    this.showWaveDivider = true,
    this.showCornerScrollwork = true,
    this.semanticLabel,
  });

  /// Primary dialog heading rendered in serif typography.
  final String? title;

  /// Optional supporting subtitle rendered in editorial serif/Fangsong.
  final String? subtitle;

  /// Optional botanical emblem displayed in a subtle circular cameo.
  final ShioriGlyph? glyph;

  /// Main body widget displayed beneath the header divider.
  final Widget? content;

  /// Footer action widgets laid out right-aligned with generous wrapping.
  final List<Widget> actions;

  /// Whether to show the top-right close button.
  final bool showCloseButton;

  /// Callback invoked when the close button is activated.
  ///
  /// Defaults to calling `Navigator.of(context).maybePop()`.
  final VoidCallback? onClose;

  /// Maximum logical width of the dialog panel.
  final double maxWidth;

  /// Internal padding around the dialog header, body, and actions.
  final EdgeInsetsGeometry padding;

  /// Retained for API compatibility; restrained chrome omits protruding crests.
  final bool showCrest;

  /// Whether to draw the `1px` straight divider between header and body.
  final bool showWaveDivider;

  /// Retained for API compatibility; restrained chrome omits corner curls.
  final bool showCornerScrollwork;

  /// Accessibility label announced for the dialog route.
  final String? semanticLabel;

  static const double _panelRadius = 24.0;
  static const BorderRadius _panelBorderRadius = BorderRadius.all(
    Radius.circular(_panelRadius),
  );

  @override
  Widget build(BuildContext context) {
    final ShioriThemeData theme = ShioriTheme.of(context);
    final ShioriColorScheme colors = theme.colorScheme;
    final ShioriTypography typography = theme.typography;
    final ShioriLocalizations l10n = ShioriLocalizations.of(context);

    final bool hasHeader =
        title != null || subtitle != null || glyph != null || showCloseButton;

    final Widget headerWidget = hasHeader
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (glyph != null) ...<Widget>[
                _DialogEmblem(glyph: glyph!, colors: colors),
                const SizedBox(width: ShioriSpacing.md),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    if (title != null)
                      Text(
                        title!,
                        style: typography.headingSm.copyWith(
                          color: colors.ink,
                          height: 1.24,
                        ),
                      ),
                    if (subtitle != null) ...<Widget>[
                      const SizedBox(height: ShioriSpacing.xs),
                      Text(
                        subtitle!,
                        style: typography.captionItalic.copyWith(
                          color: colors.inkMuted,
                          fontSize: 15.0,
                          height: 1.48,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (showCloseButton) ...<Widget>[
                const SizedBox(width: ShioriSpacing.sm),
                _DialogCloseButton(
                  tooltip: l10n.close,
                  colors: colors,
                  onPressed: onClose ?? () => Navigator.of(context).maybePop(),
                ),
              ],
            ],
          )
        : const SizedBox.shrink();

    final Widget cardBody = Padding(
      padding: padding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (hasHeader) headerWidget,
          if (hasHeader && showWaveDivider && content != null) ...<Widget>[
            const SizedBox(height: ShioriSpacing.md),
            SizedBox(height: 1.0, child: ColoredBox(color: colors.borderGold)),
            const SizedBox(height: ShioriSpacing.md),
          ] else if (hasHeader && content != null)
            const SizedBox(height: ShioriSpacing.md),
          if (content != null)
            Flexible(
              child: SingleChildScrollView(
                child: DefaultTextStyle.merge(
                  style: typography.body.copyWith(color: colors.ink),
                  child: content!,
                ),
              ),
            ),
          if (actions.isNotEmpty) ...<Widget>[
            const SizedBox(height: ShioriSpacing.lg),
            Wrap(
              alignment: WrapAlignment.end,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: ShioriSpacing.sm,
              runSpacing: ShioriSpacing.sm,
              children: actions,
            ),
          ],
        ],
      ),
    );

    final Color topRimColor = Color.lerp(
      colors.borderGold,
      colors.isDark ? const Color(0xFFFFFFFF) : colors.primary,
      colors.isDark ? 0.14 : 0.10,
    )!;

    final Widget surface = DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceElevated,
        borderRadius: _panelBorderRadius,
        boxShadow: ShioriShadows.floatingConservatory(colors),
      ),
      child: ClipRRect(
        borderRadius: _panelBorderRadius,
        child: CustomPaint(
          foregroundPainter: _DialogTopLitRimPainter(
            radius: _panelRadius,
            topColor: topRimColor,
            bottomColor: colors.borderGold,
          ),
          child: ShioriSurfaceScope(
            level: ShioriSurfaceLevel.pavilion,
            child: cardBody,
          ),
        ),
      ),
    );

    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: semanticLabel ?? title ?? l10n.dialogTitle,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: surface,
      ),
    );
  }
}

class _DialogTopLitRimPainter extends CustomPainter {
  const _DialogTopLitRimPainter({
    required this.radius,
    required this.topColor,
    required this.bottomColor,
  });

  final double radius;
  final Color topColor;
  final Color bottomColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final Rect bounds = Offset.zero & size;
    final RRect rim = RRect.fromRectAndRadius(
      bounds,
      Radius.circular(radius),
    ).deflate(0.5);
    canvas.drawRRect(
      rim,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[topColor, bottomColor],
        ).createShader(bounds),
    );
  }

  @override
  bool shouldRepaint(covariant _DialogTopLitRimPainter oldDelegate) {
    return oldDelegate.radius != radius ||
        oldDelegate.topColor != topColor ||
        oldDelegate.bottomColor != bottomColor;
  }
}

class _DialogEmblem extends StatelessWidget {
  const _DialogEmblem({required this.glyph, required this.colors});

  final ShioriGlyph glyph;
  final ShioriColorScheme colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40.0,
      height: 40.0,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: colors.primaryContainer.withValues(
          alpha: colors.isDark ? 0.42 : 0.70,
        ),
        border: Border.all(color: colors.borderGold, width: 1.0),
      ),
      child: Center(
        child: ShioriAnimatedGlyph(
          glyph,
          size: 20.0,
          color: colors.primary,
          accentColor: colors.primary.withValues(alpha: 0.72),
          stamenColor: colors.primary,
          duration: ShioriMotion.bloomDuration,
        ),
      ),
    );
  }
}

class _DialogCloseButton extends StatefulWidget {
  const _DialogCloseButton({
    required this.tooltip,
    required this.colors,
    required this.onPressed,
  });

  final String tooltip;
  final ShioriColorScheme colors;
  final VoidCallback onPressed;

  @override
  State<_DialogCloseButton> createState() => _DialogCloseButtonState();
}

class _DialogCloseButtonState extends State<_DialogCloseButton> {
  bool _hovered = false;
  bool _focused = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final ShioriColorScheme colors = widget.colors;
    final bool active = _hovered || _focused;
    final Color bg = _pressed
        ? colors.primaryContainer
        : active
        ? colors.primaryContainer.withValues(alpha: colors.isDark ? 0.55 : 0.75)
        : colors.surfaceAlcove.withValues(alpha: 0.45);

    return Semantics(
      button: true,
      label: widget.tooltip,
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
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) => setState(() => _pressed = false),
          onTapCancel: () => setState(() => _pressed = false),
          onTap: widget.onPressed,
          child: AnimatedContainer(
            duration: ShioriMotion.resolveDuration(
              context,
              const Duration(milliseconds: 180),
            ),
            width: 34.0,
            height: 34.0,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: bg,
              border: Border.all(
                color: active
                    ? colors.primary.withValues(alpha: 0.42)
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
