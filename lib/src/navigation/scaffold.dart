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
  bool _shaderAttempted = false;

  @override
  void initState() {
    super.initState();
    _parchmentProgram = ShioriShaders.cachedGildedParchment;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bool wantsShader =
        widget.useParchmentBackdrop && ShioriTheme.of(context).enableShaders;
    if (wantsShader && _parchmentProgram == null && !_shaderAttempted) {
      _shaderAttempted = true;
      ShioriShaders.loadGildedParchment().then((FragmentProgram? program) {
        if (!mounted || program == null) return;
        setState(() {
          _parchmentProgram = program;
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final ShioriThemeData theme = ShioriTheme.of(context);
    final ShioriColorScheme colors = theme.colorScheme;
    final Color baseColor = widget.backgroundColor ?? colors.background;
    final EdgeInsets safePadding = MediaQuery.paddingOf(context);
    final FragmentProgram? activeProgram =
        widget.useParchmentBackdrop && theme.enableShaders
        ? (_parchmentProgram ?? ShioriShaders.cachedGildedParchment)
        : null;

    final Widget backdrop = widget.useParchmentBackdrop
        ? RepaintBoundary(
            child: CustomPaint(
              painter: _ShioriParchmentBackdropPainter(
                baseColor: baseColor,
                bloomPrimary: colors.wisteria.withValues(
                  alpha: colors.isDark ? 0.22 : 0.16,
                ),
                bloomGold: colors.gold.withValues(
                  alpha: colors.isDark ? 0.18 : 0.15,
                ),
                isDark: colors.isDark,
                program: activeProgram,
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
            Positioned(
              left: 0.0,
              right: 0.0,
              bottom: 0.0,
              child: docked,
            ),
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
          Positioned(
            top: 0.0,
            left: 0.0,
            right: 0.0,
            child: appBar,
          ),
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
    required this.program,
  });

  final Color baseColor;
  final Color bloomPrimary;
  final Color bloomGold;
  final bool isDark;
  final FragmentProgram? program;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final Rect bounds = Offset.zero & size;
    final FragmentProgram? shaderProgram = program;
    if (shaderProgram != null) {
      final FragmentShader shader = shaderProgram.fragmentShader()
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
        ..setFloat(14, isDark ? 0.024 : 0.035)
        ..setFloat(15, isDark ? 0.22 : 0.14);
      canvas.drawRect(bounds, Paint()..shader = shader);
      return;
    }

    // Procedural cotton-rag fallback with dual diagonal floral radial blooms.
    canvas.drawRect(bounds, Paint()..color = baseColor);

    final double maxDim = math.max(size.width, size.height);

    // Bottom-left wisteria bloom.
    final Offset blCenter = Offset(size.width * 0.06, size.height * 0.94);
    final Paint blPaint = Paint()
      ..shader = RadialGradient(
        colors: <Color>[
          bloomPrimary,
          bloomPrimary.withValues(alpha: bloomPrimary.a * 0.35),
          bloomPrimary.withValues(alpha: 0.0),
        ],
        stops: const <double>[0.0, 0.52, 1.0],
      ).createShader(Rect.fromCircle(center: blCenter, radius: maxDim * 0.72));
    canvas.drawRect(bounds, blPaint);

    // Top-right antique gold bloom.
    final Offset trCenter = Offset(size.width * 0.94, size.height * 0.06);
    final Paint trPaint = Paint()
      ..shader = RadialGradient(
        colors: <Color>[
          bloomGold,
          bloomGold.withValues(alpha: bloomGold.a * 0.35),
          bloomGold.withValues(alpha: 0.0),
        ],
        stops: const <double>[0.0, 0.54, 1.0],
      ).createShader(Rect.fromCircle(center: trCenter, radius: maxDim * 0.70));
    canvas.drawRect(bounds, trPaint);

    // Subtle botanical sweeping vine watermarks across the parchment.
    final Color watermarkColor = isDark
        ? bloomGold.withValues(alpha: 0.045)
        : const Color(0xFF9E8A5C).withValues(alpha: 0.05);
    final Paint watermarkPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = watermarkColor;

    final Path lowerVine = buildSinusoidalVinePath(
      width: size.width,
      centerY: size.height * 0.76,
      amplitude: math.min(48.0, size.height * 0.08),
      wavelength: math.max(320.0, size.width * 0.65),
      phase: 0.45,
    );
    canvas.drawPath(lowerVine, watermarkPaint);

    final Path upperVine = buildSinusoidalVinePath(
      width: size.width,
      centerY: size.height * 0.24,
      amplitude: math.min(42.0, size.height * 0.07),
      wavelength: math.max(360.0, size.width * 0.72),
      phase: 2.35,
    );
    canvas.drawPath(upperVine, watermarkPaint);

    // Soft laid-paper edge warmth vignette.
    final Color vignetteEdge = isDark
        ? const Color(0xFF060907).withValues(alpha: 0.26)
        : const Color(0xFFCBBBA0).withValues(alpha: 0.14);
    final Paint vignettePaint = Paint()
      ..shader = RadialGradient(
        radius: 1.05,
        colors: <Color>[
          vignetteEdge.withValues(alpha: 0.0),
          vignetteEdge,
        ],
        stops: const <double>[0.58, 1.0],
      ).createShader(bounds);
    canvas.drawRect(bounds, vignettePaint);
  }

  @override
  bool shouldRepaint(covariant _ShioriParchmentBackdropPainter oldDelegate) {
    return oldDelegate.baseColor != baseColor ||
        oldDelegate.bloomPrimary != bloomPrimary ||
        oldDelegate.bloomGold != bloomGold ||
        oldDelegate.isDark != isDark ||
        oldDelegate.program != program;
  }
}
