import 'dart:math' as math;
import 'dart:ui' show FragmentProgram, FragmentShader;

import 'package:flutter/widgets.dart';

import '../shapes/shapes_barrel.dart';
import '../theme/theme_barrel.dart';

/// Responsive Art Nouveau application shell with ambient parchment blooms,
/// optional docked conservatory sidebar on wide screens, and a centered
/// floating bottom capsule dock on narrower viewports.
class ShioriScaffold extends StatefulWidget {
  /// Creates a responsive Shiori application scaffold.
  const ShioriScaffold({
    super.key,
    this.appBar,
    required this.body,
    this.sidebar,
    this.bottomDock,
    this.floatingAction,
    this.backgroundColor,
    this.useParchmentBackdrop = true,
    this.sidebarBreakpoint = 840.0,
    this.extendBody = true,
    this.extendBodyBehindAppBar = false,
  });

  /// Optional top conservatory header bar (typically [ShioriAppBar]).
  final Widget? appBar;

  /// Primary screen content placed in [ShioriSurfaceLevel.ground].
  final Widget body;

  /// Optional vertical navigation rail docked on wide viewports.
  final Widget? sidebar;

  /// Optional floating capsule dock shown when no sidebar is docked.
  final Widget? bottomDock;

  /// Optional floating action control anchored at the bottom-end corner.
  final Widget? floatingAction;

  /// Optional override for the base parchment/conservatory background color.
  final Color? backgroundColor;

  /// Paints ambient dual floral blooms and subtle cotton parchment texture
  /// (using `gilded_parchment.frag` when shaders are enabled and loaded).
  final bool useParchmentBackdrop;

  /// Minimum viewport width in logical pixels required to dock [sidebar].
  final double sidebarBreakpoint;

  /// Allows [body] to flow underneath the floating [bottomDock].
  final bool extendBody;

  /// Allows [body] to flow behind the frosted [appBar].
  final bool extendBodyBehindAppBar;

  @override
  State<ShioriScaffold> createState() => _ShioriScaffoldState();
}

class _ShioriScaffoldState extends State<ShioriScaffold> {
  FragmentProgram? _parchmentProgram;
  FragmentShader? _parchmentShader;
  bool _loadingShader = false;

  @override
  void initState() {
    super.initState();
    _parchmentProgram = ShioriShaders.cachedGildedParchment;
    if (_parchmentProgram != null) {
      _parchmentShader = _parchmentProgram!.fragmentShader();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _maybeLoadShader();
  }

  @override
  void didUpdateWidget(covariant ShioriScaffold oldWidget) {
    super.didUpdateWidget(oldWidget);
    _maybeLoadShader();
  }

  void _maybeLoadShader() {
    if (!widget.useParchmentBackdrop || !ShioriTheme.of(context).enableShaders) {
      return;
    }
    if (_parchmentShader != null || _loadingShader) return;

    final FragmentProgram? cached = ShioriShaders.cachedGildedParchment;
    if (cached != null) {
      _parchmentProgram = cached;
      _parchmentShader = cached.fragmentShader();
      return;
    }

    _loadingShader = true;
    ShioriShaders.loadGildedParchment().then((FragmentProgram? program) {
      _loadingShader = false;
      if (!mounted || program == null) return;
      setState(() {
        _parchmentProgram = program;
        _parchmentShader = program.fragmentShader();
      });
    });
  }

  @override
  void dispose() {
    _parchmentShader?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ShioriThemeData theme = ShioriTheme.of(context);
    final ShioriColorScheme colors = theme.colorScheme;
    final Color baseColor = widget.backgroundColor ?? colors.background;
    final EdgeInsets safePadding = MediaQuery.paddingOf(context);
    final FragmentShader? activeShader =
        widget.useParchmentBackdrop && theme.enableShaders
        ? _parchmentShader
        : null;

    final Widget backdrop = widget.useParchmentBackdrop
        ? RepaintBoundary(
            child: CustomPaint(
              painter: _ShioriParchmentBackdropPainter(
                baseColor: baseColor,
                bloomPrimary: colors.primary.withValues(
                  alpha: colors.isDark ? 0.10 : 0.04,
                ),
                bloomGold: colors.wisteria.withValues(
                  alpha: colors.isDark ? 0.04 : 0.02,
                ),
                isDark: colors.isDark,
                shader: activeShader,
              ),
              child: const SizedBox.expand(),
            ),
          )
        : ColoredBox(color: baseColor, child: const SizedBox.expand());

    final Widget groundedBody = ShioriSurfaceScope(
      level: ShioriSurfaceLevel.ground,
      child: widget.body,
    );

    return ColoredBox(
      color: baseColor,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final bool hasDockedSidebar =
              widget.sidebar != null &&
              constraints.maxWidth >= widget.sidebarBreakpoint;
          final bool showBottomDock =
              widget.bottomDock != null && !hasDockedSidebar;

          Widget mainColumn = _buildMainSurface(
            body: groundedBody,
            showBottomDock: showBottomDock,
            safeBottom: safePadding.bottom,
          );

          if (widget.floatingAction != null) {
            final double fabBottom =
                safePadding.bottom +
                ShioriSpacing.lg +
                (showBottomDock ? 78.0 : 0.0);
            mainColumn = Stack(
              fit: StackFit.expand,
              children: <Widget>[
                mainColumn,
                PositionedDirectional(
                  end: ShioriSpacing.lg,
                  bottom: fabBottom,
                  child: widget.floatingAction!,
                ),
              ],
            );
          }

          final Widget shell = hasDockedSidebar
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    widget.sidebar!,
                    Expanded(child: mainColumn),
                  ],
                )
              : mainColumn;

          return Stack(
            fit: StackFit.expand,
            children: <Widget>[
              Positioned.fill(child: backdrop),
              Positioned.fill(child: shell),
            ],
          );
        },
      ),
    );
  }

  Widget _buildMainSurface({
    required Widget body,
    required bool showBottomDock,
    required double safeBottom,
  }) {
    final Widget? appBar = widget.appBar;
    final Widget? bottomDock = showBottomDock ? widget.bottomDock : null;

    Widget contentArea = body;
    if (bottomDock != null) {
      final Widget docked = Padding(
        padding: EdgeInsets.fromLTRB(
          ShioriSpacing.md,
          ShioriSpacing.sm,
          ShioriSpacing.md,
          safeBottom + ShioriSpacing.md,
        ),
        child: Center(heightFactor: 1.0, child: bottomDock),
      );

      if (widget.extendBody) {
        contentArea = Stack(
          fit: StackFit.expand,
          children: <Widget>[
            Positioned.fill(child: contentArea),
            Positioned(left: 0.0, right: 0.0, bottom: 0.0, child: docked),
          ],
        );
      } else {
        contentArea = Column(
          children: <Widget>[
            Expanded(child: contentArea),
            docked,
          ],
        );
      }
    }

    if (appBar == null) {
      return contentArea;
    }

    if (widget.extendBodyBehindAppBar) {
      return Stack(
        fit: StackFit.expand,
        children: <Widget>[
          Positioned.fill(child: contentArea),
          Positioned(top: 0.0, left: 0.0, right: 0.0, child: appBar),
        ],
      );
    }

    return Column(
      children: <Widget>[
        appBar,
        Expanded(child: contentArea),
      ],
    );
  }
}

class _ShioriParchmentBackdropPainter extends CustomPainter {
  const _ShioriParchmentBackdropPainter({
    required this.baseColor,
    required this.bloomPrimary,
    required this.bloomGold,
    required this.isDark,
    required this.shader,
  });

  final Color baseColor;
  final Color bloomPrimary;
  final Color bloomGold;
  final bool isDark;
  final FragmentShader? shader;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final Rect bounds = Offset.zero & size;
    canvas.drawRect(bounds, Paint()..color = baseColor);

    final FragmentShader? activeShader = shader;
    if (activeShader != null) {
      activeShader
        ..setFloat(0, size.width)
        ..setFloat(1, size.height)
        ..setFloat(2, baseColor.r)
        ..setFloat(3, baseColor.g)
        ..setFloat(4, baseColor.b)
        ..setFloat(5, baseColor.a)
        ..setFloat(6, bloomPrimary.r)
        ..setFloat(7, bloomPrimary.g)
        ..setFloat(8, bloomPrimary.b)
        ..setFloat(9, bloomPrimary.a)
        ..setFloat(10, bloomGold.r)
        ..setFloat(11, bloomGold.g)
        ..setFloat(12, bloomGold.b)
        ..setFloat(13, bloomGold.a)
        ..setFloat(14, 0.008)
        ..setFloat(15, 0.025);
      canvas.drawRect(bounds, Paint()..shader = activeShader);
      return;
    }

    // Serene architectural fallback with a single top-center stage spotlight.
    final double spotlightRadius = math.max(size.width, size.height) * 0.78;
    final Offset spotlightCenter = Offset(
      size.width * 0.5,
      size.height * (1.0 - 1.08) * 0.5,
    );
    final Paint spotlightPaint = Paint()
      ..shader =
          RadialGradient(
            center: Alignment.center,
            radius: 1.0,
            colors: <Color>[
              bloomPrimary,
              bloomPrimary.withValues(alpha: bloomPrimary.a * 0.35),
              bloomPrimary.withValues(alpha: 0.0),
            ],
            stops: const <double>[0.0, 0.50, 1.0],
          ).createShader(
            Rect.fromCircle(center: spotlightCenter, radius: spotlightRadius),
          );
    canvas.drawRect(bounds, spotlightPaint);

    // Whisper-subtle edge vignette matching vignetteIntensity = 0.025.
    final Color vignetteEdge = isDark
        ? const Color(0xFF02060C).withValues(alpha: 0.05)
        : bloomPrimary.withValues(alpha: 0.025);
    final Paint vignettePaint = Paint()
      ..shader = RadialGradient(
        radius: 1.05,
        colors: <Color>[vignetteEdge.withValues(alpha: 0.0), vignetteEdge],
        stops: const <double>[0.65, 1.0],
      ).createShader(bounds);
    canvas.drawRect(bounds, vignettePaint);
  }

  @override
  bool shouldRepaint(covariant _ShioriParchmentBackdropPainter oldDelegate) {
    return oldDelegate.baseColor != baseColor ||
        oldDelegate.bloomPrimary != bloomPrimary ||
        oldDelegate.bloomGold != bloomGold ||
        oldDelegate.isDark != isDark ||
        oldDelegate.shader != shader;
  }
}
