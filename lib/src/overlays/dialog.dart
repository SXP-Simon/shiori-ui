import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../glyphs/glyphs_barrel.dart';
import '../shapes/shapes_barrel.dart';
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

/// An Art Nouveau vellum modal card crowned by an arched 5-petal botanical
/// crest, flanking gilded vines, four-corner scrollwork, and a sinusoidal
/// wave divider.
class ShioriDialog extends StatelessWidget {
  /// Creates a decorative Art Nouveau dialog surface.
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
    this.padding = const EdgeInsets.fromLTRB(32.0, 32.0, 32.0, 28.0),
    this.showCrest = true,
    this.showWaveDivider = true,
    this.showCornerScrollwork = true,
    this.semanticLabel,
  });

  /// Primary dialog heading rendered in dual-layered display serif.
  final String? title;

  /// Optional supporting subtitle rendered in editorial serif/Fangsong.
  final String? subtitle;

  /// Optional botanical emblem displayed in a gilded cameo medallion.
  final ShioriGlyph? glyph;

  /// Main body widget displayed beneath the header divider.
  final Widget? content;

  /// Footer action widgets laid out right-aligned with generous wrapping.
  final List<Widget> actions;

  /// Whether to show the top-right botanical close button.
  final bool showCloseButton;

  /// Callback invoked when the close button is activated.
  ///
  /// Defaults to calling `Navigator.of(context).maybePop()`.
  final VoidCallback? onClose;

  /// Maximum logical width of the dialog panel.
  final double maxWidth;

  /// Internal padding around the dialog header, body, and actions.
  final EdgeInsetsGeometry padding;

  /// Whether to render the arched 5-petal blossom crest crowning the top edge.
  final bool showCrest;

  /// Whether to draw the sinusoidal wave divider between header and body.
  final bool showWaveDivider;

  /// Whether to ornament all four corners with delicate whiplash scrollwork.
  final bool showCornerScrollwork;

  /// Accessibility label announced for the dialog route.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final ShioriThemeData theme = ShioriTheme.of(context);
    final ShioriColorScheme colors = theme.colorScheme;
    final ShioriTypography typography = theme.typography;
    final ShioriLocalizations l10n = ShioriLocalizations.of(context);
    final ShioriOrnamentDensity density = theme.ornamentDensity;

    final bool hasHeader =
        title != null || subtitle != null || glyph != null || showCloseButton;
    final double ornamentAlpha = switch (density) {
      ShioriOrnamentDensity.subtle => 0.45,
      ShioriOrnamentDensity.balanced => 0.78,
      ShioriOrnamentDensity.opulent => 1.0,
    };

    final Color borderOuter = colors.borderGold;
    final Color borderInner = colors.primary.withValues(alpha: 0.14);

    final List<BoxShadow> shadows = <BoxShadow>[
      ...ShioriShadows.floatingConservatory(colors),
      ...ShioriShadows.goldBloom(
        colors,
        intensity: colors.isDark ? 0.22 : 0.14,
      ),
    ];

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
            _DialogWaveDivider(
              color: colors.primary.withValues(alpha: 0.28 * ornamentAlpha),
              petalColor: colors.primary.withValues(alpha: 0.55),
              pearlColor: colors.gold,
            ),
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

    final Widget surface = Container(
      decoration: ShapeDecoration(
        color: colors.surfaceElevated,
        shape: ShioriWhiplashBorder(
          borderRadius: ShioriRadius.cardBorder,
          side: BorderSide(color: borderOuter, width: 1.0),
          doubleRule: true,
          ruleInset: 4.5,
          innerSide: BorderSide(color: borderInner, width: 0.65),
        ),
        shadows: shadows,
      ),
      child: ClipRRect(
        borderRadius: ShioriRadius.cardBorder,
        child: CustomPaint(
          painter: showCornerScrollwork
              ? _CornerScrollworkPainter(
                  goldColor: colors.primary.withValues(
                    alpha: 0.28 * ornamentAlpha,
                  ),
                  vineColor: colors.wisteria.withValues(
                    alpha: (colors.isDark ? 0.26 : 0.22) * ornamentAlpha,
                  ),
                  pearlColor: colors.gold,
                  opulent: density == ShioriOrnamentDensity.opulent,
                )
              : null,
          child: ShioriSurfaceScope(
            level: ShioriSurfaceLevel.pavilion,
            child: cardBody,
          ),
        ),
      ),
    );

    final Widget framed = Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.topCenter,
      children: <Widget>[
        Padding(
          padding: EdgeInsets.only(top: showCrest ? 18.0 : 0.0),
          child: surface,
        ),
        if (showCrest)
          Positioned(
            top: 0.0,
            child: IgnorePointer(
              child: CustomPaint(
                size: const Size(164.0, 32.0),
                painter: _BotanicalCrestPainter(
                  goldColor: colors.primary.withValues(
                    alpha: math.min(1.0, 0.34 * ornamentAlpha + 0.12),
                  ),
                  petalFill: colors.primaryContainer,
                  leafColor: colors.leaf.withValues(
                    alpha: (colors.isDark ? 0.42 : 0.34) * ornamentAlpha,
                  ),
                  stamenColor: colors.gold,
                  backdropColor: colors.surfaceElevated,
                  opulent: density == ShioriOrnamentDensity.opulent,
                ),
              ),
            ),
          ),
      ],
    );

    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: semanticLabel ?? title ?? l10n.dialogTitle,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: framed,
      ),
    );
  }
}

class _DialogEmblem extends StatelessWidget {
  const _DialogEmblem({required this.glyph, required this.colors});

  final ShioriGlyph glyph;
  final ShioriColorScheme colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44.0,
      height: 44.0,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: colors.primaryContainer,
        border: Border.all(
          color: colors.primary.withValues(alpha: 0.28),
          width: 1.0,
        ),
        boxShadow: ShioriShadows.goldBloom(colors, intensity: 0.16),
      ),
      child: Center(
        child: ShioriAnimatedGlyph(
          glyph,
          size: 22.0,
          color: colors.primary,
          accentColor: colors.wisteria.withValues(alpha: 0.72),
          stamenColor: colors.gold,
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
        ? colors.primaryContainer.withValues(alpha: colors.isDark ? 0.72 : 0.85)
        : colors.surfaceAlcove.withValues(alpha: 0.55);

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
            width: 36.0,
            height: 36.0,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: bg,
              border: Border.all(
                color: active
                    ? colors.primary.withValues(alpha: 0.42)
                    : colors.borderGold,
                width: _focused ? 1.4 : 1.0,
              ),
              boxShadow: active
                  ? ShioriShadows.goldBloom(colors, intensity: 0.16)
                  : const <BoxShadow>[],
            ),
            child: Center(
              child: ShioriGlyphIcon(
                ShioriGlyphs.crossedStemsClose,
                size: 16.0,
                color: active ? colors.primary : colors.inkMuted,
                stamenColor: colors.gold,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DialogWaveDivider extends StatelessWidget {
  const _DialogWaveDivider({
    required this.color,
    required this.petalColor,
    required this.pearlColor,
  });

  final Color color;
  final Color petalColor;
  final Color pearlColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 14.0,
      width: double.infinity,
      child: CustomPaint(
        painter: _WaveDividerPainter(
          color: color,
          petalColor: petalColor,
          pearlColor: pearlColor,
        ),
      ),
    );
  }
}

class _WaveDividerPainter extends CustomPainter {
  const _WaveDividerPainter({
    required this.color,
    required this.petalColor,
    required this.pearlColor,
  });

  final Color color;
  final Color petalColor;
  final Color pearlColor;

  @override
  void paint(Canvas canvas, Size size) {
    final double midY = size.height * 0.5;
    final double midX = size.width * 0.5;
    final double halfGap = math.min(14.0, size.width * 0.08);
    final double wingWidth = math.max(0.0, midX - halfGap);

    final Paint stemPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..strokeCap = StrokeCap.round;

    if (wingWidth > 4.0) {
      final Path leftWave = buildSinusoidalVinePath(
        width: wingWidth,
        centerY: midY,
        amplitude: 2.8,
        wavelength: 64.0,
        phase: math.pi,
      );
      final Path rightWave = buildSinusoidalVinePath(
        width: wingWidth,
        centerY: midY,
        amplitude: 2.8,
        wavelength: 64.0,
        startX: midX + halfGap,
      );
      canvas
        ..drawPath(leftWave, stemPaint)
        ..drawPath(rightWave, stemPaint);
    }

    final Path centerBlossom = buildBlossomPath(
      center: Offset(midX, midY),
      outerRadius: 4.5,
      petals: 5,
      innerRadiusRatio: 0.34,
      petalWidthRatio: 0.56,
      rotation: -math.pi * 0.5,
    );
    canvas
      ..drawPath(
        centerBlossom,
        Paint()
          ..color = petalColor.withValues(alpha: 0.22)
          ..style = PaintingStyle.fill,
      )
      ..drawPath(
        centerBlossom,
        Paint()
          ..color = petalColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.85,
      )
      ..drawCircle(Offset(midX, midY), 1.4, Paint()..color = pearlColor);
  }

  @override
  bool shouldRepaint(covariant _WaveDividerPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.petalColor != petalColor ||
        oldDelegate.pearlColor != pearlColor;
  }
}

class _BotanicalCrestPainter extends CustomPainter {
  const _BotanicalCrestPainter({
    required this.goldColor,
    required this.petalFill,
    required this.leafColor,
    required this.stamenColor,
    required this.backdropColor,
    required this.opulent,
  });

  final Color goldColor;
  final Color petalFill;
  final Color leafColor;
  final Color stamenColor;
  final Color backdropColor;
  final bool opulent;

  @override
  void paint(Canvas canvas, Size size) {
    final double midX = size.width * 0.5;
    final double baseY = size.height * 0.60;

    // Gentle arched canopy backing so the crest sits cleanly over the top rule.
    final Path archHalo = Path()
      ..moveTo(midX - 58.0, baseY + 1.0)
      ..cubicTo(midX - 38.0, baseY + 1.0, midX - 24.0, 2.0, midX, 2.0)
      ..cubicTo(
        midX + 24.0,
        2.0,
        midX + 38.0,
        baseY + 1.0,
        midX + 58.0,
        baseY + 1.0,
      )
      ..close();
    canvas.drawPath(archHalo, Paint()..color = backdropColor);

    final Paint goldStroke = Paint()
      ..color = goldColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.15
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Outer flanking arched primary vines.
    final Path leftVine = Path()
      ..moveTo(midX - 13.0, baseY - 2.0)
      ..cubicTo(
        midX - 30.0,
        baseY - 12.0,
        midX - 50.0,
        baseY - 3.0,
        midX - 72.0,
        baseY + 1.0,
      );
    final Path rightVine = Path()
      ..moveTo(midX + 13.0, baseY - 2.0)
      ..cubicTo(
        midX + 30.0,
        baseY - 12.0,
        midX + 50.0,
        baseY - 3.0,
        midX + 72.0,
        baseY + 1.0,
      );
    canvas
      ..drawPath(leftVine, goldStroke)
      ..drawPath(rightVine, goldStroke);

    // Subtle curled leaf tips flanking the blossom.
    final Paint leafFill = Paint()
      ..color = leafColor.withValues(alpha: leafColor.a * 0.65)
      ..style = PaintingStyle.fill;
    final Paint leafOutline = Paint()
      ..color = goldColor.withValues(alpha: goldColor.a * 0.72)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.85;

    final List<Path> leaves = <Path>[
      buildNouveauLeafPath(
        base: Offset(midX - 16.0, baseY - 3.0),
        tip: Offset(midX - 35.0, baseY - 10.5),
        widthFactor: 0.44,
        curveOffset: -0.14,
      ),
      buildNouveauLeafPath(
        base: Offset(midX + 16.0, baseY - 3.0),
        tip: Offset(midX + 35.0, baseY - 10.5),
        widthFactor: 0.44,
        curveOffset: 0.14,
      ),
      buildNouveauLeafPath(
        base: Offset(midX - 36.0, baseY - 2.0),
        tip: Offset(midX - 53.0, baseY + 5.0),
        widthFactor: 0.36,
        curveOffset: 0.12,
      ),
      buildNouveauLeafPath(
        base: Offset(midX + 36.0, baseY - 2.0),
        tip: Offset(midX + 53.0, baseY + 5.0),
        widthFactor: 0.36,
        curveOffset: -0.12,
      ),
    ];
    for (final Path leaf in leaves) {
      canvas
        ..drawPath(leaf, leafFill)
        ..drawPath(leaf, leafOutline);
    }

    // Center arched crest halo stroke.
    final Path haloRim = Path()
      ..moveTo(midX - 24.0, baseY - 1.0)
      ..cubicTo(midX - 18.0, 4.0, midX - 8.0, 2.0, midX, 2.0)
      ..cubicTo(midX + 8.0, 2.0, midX + 18.0, 4.0, midX + 24.0, baseY - 1.0);
    canvas.drawPath(
      haloRim,
      Paint()
        ..color = goldColor.withValues(alpha: goldColor.a * 0.65)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9
        ..strokeCap = StrokeCap.round,
    );

    // Central 5-petal blossom with tiny sunlit gold stamen.
    final Offset blossomCenter = Offset(midX, baseY - 4.0);
    final Path blossom = buildBlossomPath(
      center: blossomCenter,
      outerRadius: 10.5,
      petals: 5,
      innerRadiusRatio: 0.28,
      petalWidthRatio: 0.62,
      rotation: -math.pi * 0.5,
    );
    canvas
      ..drawPath(blossom, Paint()..color = petalFill)
      ..drawPath(
        blossom,
        Paint()
          ..color = goldColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.05
          ..strokeJoin = StrokeJoin.round,
      )
      ..drawCircle(blossomCenter, 2.4, Paint()..color = stamenColor)
      ..drawCircle(
        blossomCenter,
        4.2,
        Paint()
          ..color = goldColor.withValues(alpha: 0.55)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.75,
      );

    // Delicate flanking dew pearls.
    final Paint pearlPaint = Paint()
      ..color = stamenColor.withValues(alpha: 0.80);
    canvas
      ..drawCircle(Offset(midX - 58.0, baseY - 1.5), 1.45, pearlPaint)
      ..drawCircle(Offset(midX + 58.0, baseY - 1.5), 1.45, pearlPaint);

    if (opulent) {
      canvas
        ..drawCircle(Offset(midX - 72.0, baseY + 1.0), 1.7, pearlPaint)
        ..drawCircle(Offset(midX + 72.0, baseY + 1.0), 1.7, pearlPaint)
        ..drawCircle(Offset(midX, 2.0), 1.45, pearlPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _BotanicalCrestPainter oldDelegate) {
    return oldDelegate.goldColor != goldColor ||
        oldDelegate.petalFill != petalFill ||
        oldDelegate.leafColor != leafColor ||
        oldDelegate.stamenColor != stamenColor ||
        oldDelegate.backdropColor != backdropColor ||
        oldDelegate.opulent != opulent;
  }
}

class _CornerScrollworkPainter extends CustomPainter {
  const _CornerScrollworkPainter({
    required this.goldColor,
    required this.vineColor,
    required this.pearlColor,
    required this.opulent,
  });

  final Color goldColor;
  final Color vineColor;
  final Color pearlColor;
  final bool opulent;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < 120.0 || size.height < 120.0) {
      return;
    }

    final double cornerSize = (math.min(size.width, size.height) * 0.22).clamp(
      28.0,
      48.0,
    );
    final Path primary = buildCornerVinePath(size: cornerSize, margin: 10.0);
    final Path secondary = buildSecondaryCornerStemPath(
      size: cornerSize,
      margin: 10.0,
    );

    final Paint goldPaint = Paint()
      ..color = goldColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.95
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final Paint vinePaint = Paint()
      ..color = vineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.78
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final Paint dotPaint = Paint()..color = pearlColor.withValues(alpha: 0.85);

    final List<(Offset, double, double)> corners = <(Offset, double, double)>[
      (Offset.zero, 1.0, 1.0),
      (Offset(size.width, 0.0), -1.0, 1.0),
      (Offset(0.0, size.height), 1.0, -1.0),
      (Offset(size.width, size.height), -1.0, -1.0),
    ];

    for (final (Offset anchor, double sx, double sy) in corners) {
      canvas
        ..save()
        ..translate(anchor.dx, anchor.dy)
        ..scale(sx, sy)
        ..drawPath(secondary, vinePaint)
        ..drawPath(primary, goldPaint);
      if (opulent) {
        final double span = cornerSize - 20.0;
        canvas.drawCircle(
          Offset(10.0 + span * 0.16, 10.0 + span * 0.34),
          1.35,
          dotPaint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _CornerScrollworkPainter oldDelegate) {
    return oldDelegate.goldColor != goldColor ||
        oldDelegate.vineColor != vineColor ||
        oldDelegate.pearlColor != pearlColor ||
        oldDelegate.opulent != opulent;
  }
}
