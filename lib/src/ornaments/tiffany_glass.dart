import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../shapes/shapes_barrel.dart';
import '../theme/theme_barrel.dart';

/// An iridescent Tiffany *Favrile* stained-glass panel backed by the
/// `tiffany_glass.frag` GLSL shader with a rich procedural Voronoi stained-glass
/// fallback when shaders are disabled or unavailable.
class ShioriTiffanyGlass extends StatefulWidget {
  /// Creates a leaded stained-glass panel.
  const ShioriTiffanyGlass({
    super.key,
    this.child,
    this.width,
    this.height,
    this.padding,
    this.borderRadius = 32.0,
    this.border,
    this.animate = false,
    this.useBlur = false,
    this.blurSigma = 10.0,
    this.alpha = 0.88,
    this.primaryColor,
    this.accentColor,
    this.goldColor,
    this.onTap,
    this.semanticLabel,
  });

  /// Foreground content layered over the stained glass.
  final Widget? child;

  /// Optional explicit width in logical pixels.
  final double? width;

  /// Optional explicit height in logical pixels.
  final double? height;

  /// Optional interior padding around [child].
  final EdgeInsetsGeometry? padding;

  /// Corner radius for the clipped stained-glass pane and default border.
  final double borderRadius;

  /// Custom border shape; defaults to a gilded [ShioriWhiplashBorder].
  final ShapeBorder? border;

  /// Enables continuous slow iridescent phase shimmer when motion is allowed.
  ///
  /// Defaults to `false` so widget tests and `pumpAndSettle` settle cleanly.
  final bool animate;

  /// Whether to blur content behind the panel using a [BackdropFilter].
  final bool useBlur;

  /// Gaussian blur sigma applied when [useBlur] is `true`.
  final double blurSigma;

  /// Overall opacity of the glass surface (`0.0..1.0`).
  final double alpha;

  /// Primary glass tint override (defaults to theme primary).
  final Color? primaryColor;

  /// Secondary glass tint override (defaults to theme wisteria).
  final Color? accentColor;

  /// Brass lead-came tint override (defaults to theme gold).
  final Color? goldColor;

  /// Optional tap callback, turning the panel into an interactive button.
  final VoidCallback? onTap;

  /// Optional screen-reader label for the panel.
  final String? semanticLabel;

  @override
  State<ShioriTiffanyGlass> createState() => _ShioriTiffanyGlassState();
}

class _ShioriTiffanyGlassState extends State<ShioriTiffanyGlass>
    with TickerProviderStateMixin {
  static const double _cycleSeconds = 60.0;

  late final AnimationController _hoverController;
  late final Animation<double> _hoverAnimation;
  late final AnimationController _timeController;
  final ValueNotifier<Offset> _pointer = ValueNotifier<Offset>(
    const Offset(0.5, 0.5),
  );
  final GlobalKey _paintKey = GlobalKey();

  ui.FragmentProgram? _program;
  ui.FragmentShader? _shader;
  bool _loadingShader = false;
  bool _hovered = false;

  @override
  void initState() {
    super.initState();
    _hoverController = AnimationController(
      vsync: this,
      duration: ShioriMotion.unfurlDuration,
    );
    _hoverAnimation = CurvedAnimation(
      parent: _hoverController,
      curve: ShioriMotion.unfurlCurve,
      reverseCurve: ShioriMotion.gentleCurve,
    );
    _timeController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 60),
    );
    _program = ShioriShaders.cachedTiffanyGlass;
    if (_program != null) {
      _shader = _program!.fragmentShader();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncHoverDuration();
    _syncTimeAnimation();
    _maybeLoadShader();
  }

  @override
  void didUpdateWidget(covariant ShioriTiffanyGlass oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animate != widget.animate) {
      _syncTimeAnimation();
    }
    _maybeLoadShader();
  }

  void _syncHoverDuration() {
    final Duration resolved = ShioriMotion.resolveDuration(
      context,
      ShioriMotion.unfurlDuration,
    );
    if (_hoverController.duration != resolved) {
      _hoverController.duration = resolved;
    }
    if (_hoverController.reverseDuration != resolved) {
      _hoverController.reverseDuration = resolved;
    }
  }

  void _syncTimeAnimation() {
    final bool shouldRun = ShioriMotion.shouldAnimate(context, widget.animate);
    if (shouldRun) {
      if (!_timeController.isAnimating) {
        _timeController.repeat();
      }
    } else if (_timeController.isAnimating) {
      _timeController.stop();
    }
  }

  void _maybeLoadShader() {
    if (!ShioriTheme.of(context).enableShaders) return;
    if (_shader != null || _loadingShader) return;

    final ui.FragmentProgram? cached = ShioriShaders.cachedTiffanyGlass;
    if (cached != null) {
      _program = cached;
      _shader = cached.fragmentShader();
      return;
    }

    _loadingShader = true;
    ShioriShaders.loadTiffanyGlass().then((ui.FragmentProgram? program) {
      _loadingShader = false;
      if (!mounted || program == null) return;
      setState(() {
        _program = program;
        _shader = program.fragmentShader();
      });
    });
  }

  void _updatePointer(Offset localPosition) {
    final RenderBox? box =
        _paintKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize || box.size.isEmpty) return;
    final double nx = (localPosition.dx / box.size.width).clamp(0.0, 1.0);
    final double ny = (localPosition.dy / box.size.height).clamp(0.0, 1.0);
    final Offset next = Offset(nx, ny);
    if (next != _pointer.value) {
      _pointer.value = next;
    }
  }

  void _setHovered(bool value) {
    if (_hovered == value) return;
    _hovered = value;
    final Duration resolved = ShioriMotion.resolveDuration(
      context,
      ShioriMotion.unfurlDuration,
    );
    if (resolved == Duration.zero) {
      _hoverController.value = value ? 1.0 : 0.0;
    } else if (value) {
      _hoverController.forward();
    } else {
      _hoverController.reverse();
    }
  }

  @override
  void dispose() {
    _hoverController.dispose();
    _timeController.dispose();
    _pointer.dispose();
    _shader?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ShioriThemeData theme = ShioriTheme.of(context);
    final ShioriColorScheme colors = theme.colorScheme;
    final ShioriOrnamentDensity density = theme.ornamentDensity;
    final bool useShader = theme.enableShaders && _shader != null;

    final Color effectivePrimary = widget.primaryColor ?? colors.primary;
    final Color effectiveAccent = widget.accentColor ?? colors.wisteria;
    final Color effectiveGold = widget.goldColor ?? colors.gold;
    final double clampedAlpha = widget.alpha.clamp(0.0, 1.0);
    final BorderRadius radius = BorderRadius.all(
      Radius.circular(widget.borderRadius),
    );

    final Widget glassPaint = CustomPaint(
      key: _paintKey,
      painter: _TiffanyGlassPainter(
        shader: useShader ? _shader : null,
        timeListenable: _timeController,
        hoverAnimation: _hoverAnimation,
        pointerNotifier: _pointer,
        cycleSeconds: _cycleSeconds,
        primaryColor: effectivePrimary,
        accentColor: effectiveAccent,
        leafColor: colors.leaf,
        goldColor: effectiveGold,
        alpha: clampedAlpha,
        isDark: colors.isDark,
      ),
    );

    final Widget clippedGlass = ClipRRect(
      borderRadius: radius,
      child: Stack(
        fit: StackFit.passthrough,
        children: <Widget>[
          Positioned.fill(
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: widget.useBlur && widget.blurSigma > 0.0
                    ? BackdropFilter(
                        filter: ui.ImageFilter.blur(
                          sigmaX: widget.blurSigma,
                          sigmaY: widget.blurSigma,
                        ),
                        child: glassPaint,
                      )
                    : glassPaint,
              ),
            ),
          ),
          if (widget.child != null)
            widget.padding != null
                ? Padding(padding: widget.padding!, child: widget.child!)
                : widget.child!
          else if (widget.padding != null)
            Padding(padding: widget.padding!)
          else
            const SizedBox.shrink(),
        ],
      ),
    );

    final Widget framed = AnimatedBuilder(
      animation: _hoverAnimation,
      builder: (BuildContext context, Widget? child) {
        final double hover = _hoverAnimation.value.clamp(0.0, 1.0);
        final Color rimColor = Color.lerp(
          colors.borderGold,
          colors.borderGoldHover,
          hover,
        )!;
        final ShapeBorder effectiveBorder =
            widget.border ??
            ShioriWhiplashBorder(
              borderRadius: radius,
              side: BorderSide(
                color: widget.goldColor != null
                    ? widget.goldColor!.withValues(alpha: 0.38 + 0.30 * hover)
                    : rimColor,
                width: 1.0,
              ),
              doubleRule: density == ShioriOrnamentDensity.opulent,
              ruleInset: 3.5,
              cornerCurls: density == ShioriOrnamentDensity.opulent,
            );

        final List<BoxShadow> shadows = <BoxShadow>[
          ...ShioriShadows.softForest(colors),
          if (hover > 0.01)
            ...ShioriShadows.goldBloom(colors, intensity: hover * 0.65),
        ];

        return DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: shadows,
          ),
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: ShapeDecoration(shape: effectiveBorder),
            child: child,
          ),
        );
      },
      child: clippedGlass,
    );

    final Widget sized = (widget.width != null || widget.height != null)
        ? SizedBox(
            width: widget.width,
            height: widget.height,
            child: framed,
          )
        : framed;

    final Widget pointerTracked = Listener(
      onPointerHover: (PointerEvent event) => _updatePointer(event.localPosition),
      onPointerMove: (PointerEvent event) => _updatePointer(event.localPosition),
      onPointerDown: (PointerEvent event) {
        _updatePointer(event.localPosition);
        _setHovered(true);
      },
      onPointerUp: (PointerEvent event) {
        if (event.kind != ui.PointerDeviceKind.mouse) {
          _setHovered(false);
        }
      },
      onPointerCancel: (_) => _setHovered(false),
      child: MouseRegion(
        cursor: widget.onTap != null
            ? SystemMouseCursors.click
            : MouseCursor.defer,
        onEnter: (PointerEvent event) {
          _updatePointer(event.localPosition);
          _setHovered(true);
        },
        onHover: (PointerEvent event) => _updatePointer(event.localPosition),
        onExit: (_) => _setHovered(false),
        child: sized,
      ),
    );

    if (widget.onTap != null) {
      return Semantics(
        button: true,
        label: widget.semanticLabel,
        child: GestureDetector(
          onTap: widget.onTap,
          child: pointerTracked,
        ),
      );
    }

    if (widget.semanticLabel != null) {
      return Semantics(
        label: widget.semanticLabel,
        child: pointerTracked,
      );
    }

    return pointerTracked;
  }
}

class _TiffanyGlassPainter extends CustomPainter {
  _TiffanyGlassPainter({
    required this.shader,
    required this.timeListenable,
    required this.hoverAnimation,
    required this.pointerNotifier,
    required this.cycleSeconds,
    required this.primaryColor,
    required this.accentColor,
    required this.leafColor,
    required this.goldColor,
    required this.alpha,
    required this.isDark,
  }) : super(
         repaint: Listenable.merge(<Listenable>[
           timeListenable,
           hoverAnimation,
           pointerNotifier,
         ]),
       );

  final ui.FragmentShader? shader;
  final Animation<double> timeListenable;
  final Animation<double> hoverAnimation;
  final ValueNotifier<Offset> pointerNotifier;
  final double cycleSeconds;
  final Color primaryColor;
  final Color accentColor;
  final Color leafColor;
  final Color goldColor;
  final double alpha;
  final bool isDark;

  // Lightweight cache for procedural Voronoi facet polygons keyed by rounded size.
  Size _cachedSize = Size.zero;
  List<_VoronoiCell> _cachedCells = const <_VoronoiCell>[];

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final double timeSeconds = timeListenable.value * cycleSeconds;
    final double hover = hoverAnimation.value.clamp(0.0, 1.0);
    final Offset pointer = pointerNotifier.value;

    final ui.FragmentShader? activeShader = shader;
    if (activeShader != null) {
      // Exact uniform slots matching shaders/tiffany_glass.frag (0..18).
      activeShader
        ..setFloat(0, size.width)
        ..setFloat(1, size.height)
        ..setFloat(2, timeSeconds)
        ..setFloat(3, pointer.dx.clamp(0.0, 1.0))
        ..setFloat(4, pointer.dy.clamp(0.0, 1.0))
        ..setFloat(5, hover)
        ..setFloat(6, primaryColor.r)
        ..setFloat(7, primaryColor.g)
        ..setFloat(8, primaryColor.b)
        ..setFloat(9, primaryColor.a)
        ..setFloat(10, accentColor.r)
        ..setFloat(11, accentColor.g)
        ..setFloat(12, accentColor.b)
        ..setFloat(13, accentColor.a)
        ..setFloat(14, goldColor.r)
        ..setFloat(15, goldColor.g)
        ..setFloat(16, goldColor.b)
        ..setFloat(17, goldColor.a)
        ..setFloat(18, alpha);

      canvas.drawRect(
        Offset.zero & size,
        Paint()..shader = activeShader,
      );
      return;
    }

    _paintProceduralVoronoi(canvas, size, timeSeconds, hover, pointer);
  }

  void _paintProceduralVoronoi(
    Canvas canvas,
    Size size,
    double timeSeconds,
    double hover,
    Offset pointer,
  ) {
    final Rect bounds = Offset.zero & size;
    final double avgLum =
        (primaryColor.computeLuminance() + accentColor.computeLuminance()) * 0.5;
    // Preserve explicit deep jewel overrides (e.g. dark forest/plum glass tests),
    // while rendering default Light themes as airy pastel pearl prism glass.
    final bool deepJewel = isDark || avgLum <= 0.08;
    final Color pearl = deepJewel
        ? const Color(0xFFEAF6FF)
        : const Color(0xFFFFFFFF);
    const Color jewelSlate = Color(0xFF0C1622);

    Color facetTint(Color raw, double lightMix, double darkMix) {
      if (deepJewel) {
        return Color.lerp(raw, jewelSlate, darkMix)!;
      }
      return Color.lerp(raw, pearl, lightMix)!;
    }

    final Color prismPrimary = facetTint(primaryColor, 0.54, 0.24);
    final Color prismWisteria = facetTint(accentColor, 0.56, 0.22);
    final Color prismLeaf = facetTint(leafColor, 0.58, 0.28);

    // Airy luminous iridescent base wash underneath facets to avoid subpixel seams.
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            prismPrimary.withValues(alpha: alpha * 0.94),
            prismWisteria.withValues(alpha: alpha * 0.90),
            prismLeaf.withValues(alpha: alpha * 0.92),
          ],
        ).createShader(bounds),
    );

    final List<_VoronoiCell> cells = _cellsForSize(size);
    final double shimmer = timeSeconds * 0.35;

    final Color seamTint = deepJewel
        ? Color.lerp(pearl, goldColor, 0.20)!
        : Color.lerp(const Color(0xFFFFFCF7), goldColor, 0.16)!;
    final Paint seamPaint = Paint()
      ..color = seamTint.withValues(alpha: (deepJewel ? 0.38 : 0.44) * alpha)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.85
      ..strokeJoin = StrokeJoin.round;

    final Paint bevelPaint = Paint()
      ..color = pearl.withValues(alpha: (deepJewel ? 0.14 : 0.28) * alpha)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.75;

    final Offset pointerPos = Offset(
      pointer.dx * size.width,
      pointer.dy * size.height,
    );
    final double minDim = math.max(1.0, math.min(size.width, size.height));

    for (final _VoronoiCell cell in cells) {
      final Color baseA = switch (cell.bucket) {
        0 => Color.lerp(prismPrimary, prismWisteria, cell.mixFactor * 0.65)!,
        1 => Color.lerp(prismWisteria, prismLeaf, cell.mixFactor * 0.60)!,
        _ => Color.lerp(prismLeaf, prismPrimary, cell.mixFactor * 0.68)!,
      };
      final double filmWave =
          0.5 + 0.5 * math.sin(shimmer + cell.seed * 6.2831853);
      final Color domeColor = Color.lerp(
        baseA,
        pearl,
        deepJewel ? (0.14 + 0.12 * filmWave) : (0.34 + 0.18 * filmWave),
      )!;
      final Color edgeColor = deepJewel
          ? Color.lerp(baseA, jewelSlate, 0.32)!
          : Color.lerp(baseA, primaryColor, 0.14)!;

      final Rect cellBounds = cell.path.getBounds();
      canvas.drawPath(
        cell.path,
        Paint()
          ..shader = RadialGradient(
            center: Alignment(
              (cell.center.dx - cellBounds.center.dx) /
                  math.max(1.0, cellBounds.width * 0.5),
              (cell.center.dy - cellBounds.center.dy) /
                  math.max(1.0, cellBounds.height * 0.5),
            ),
            radius: 0.94,
            colors: <Color>[
              domeColor.withValues(alpha: alpha * (0.86 + 0.10 * cell.tint)),
              baseA.withValues(alpha: alpha * 0.90),
              edgeColor.withValues(alpha: alpha * 0.94),
            ],
            stops: const <double>[0.0, 0.56, 1.0],
          ).createShader(cellBounds)
          ..style = PaintingStyle.fill,
      );

      // Subtle iridescent crystal micro-bubble glint inside select panes.
      if (cell.seed > 0.38) {
        final Offset bubbleCenter = Offset(
          cell.center.dx + (cell.bubbleDx - 0.5) * cellBounds.width * 0.34,
          cell.center.dy + (cell.bubbleDy - 0.5) * cellBounds.height * 0.34,
        );
        final double bubbleR = 1.4 + cell.seed * 1.6;
        canvas
          ..drawCircle(
            bubbleCenter,
            bubbleR,
            Paint()
              ..color = pearl.withValues(alpha: (deepJewel ? 0.18 : 0.34) * alpha)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 0.65,
          )
          ..drawCircle(
            bubbleCenter + Offset(-bubbleR * 0.3, -bubbleR * 0.3),
            bubbleR * 0.32,
            Paint()
              ..color = pearl.withValues(alpha: (deepJewel ? 0.30 : 0.48) * alpha)
              ..style = PaintingStyle.fill,
          );
      }

      // Soft inner crystal bevel gleam.
      canvas.drawPath(cell.path, bevelPaint);
    }

    // Gentle diagonal opalescent backlight sheen.
    final double sweepOffset =
        ((timeSeconds * 0.055) % 1.0) * (size.width + size.height);
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = LinearGradient(
          begin: const Alignment(-1.0, -0.8),
          end: const Alignment(1.0, 0.8),
          colors: <Color>[
            pearl.withValues(alpha: 0.0),
            pearl.withValues(alpha: (deepJewel ? 0.12 : 0.24) * alpha),
            accentColor.withValues(alpha: (deepJewel ? 0.08 : 0.10) * alpha),
            pearl.withValues(alpha: 0.0),
          ],
          stops: <double>[
            ((sweepOffset / (size.width + size.height)) - 0.30).clamp(0.0, 1.0),
            ((sweepOffset / (size.width + size.height)) - 0.04).clamp(0.0, 1.0),
            ((sweepOffset / (size.width + size.height)) + 0.08).clamp(0.0, 1.0),
            ((sweepOffset / (size.width + size.height)) + 0.32).clamp(0.0, 1.0),
          ],
        ).createShader(bounds),
    );

    // Interactive pointer-following bioluminescent caustic glow.
    if (hover > 0.001) {
      final double causticR = minDim * 0.82;
      canvas.drawCircle(
        pointerPos,
        causticR,
        Paint()
          ..shader = RadialGradient(
            colors: <Color>[
              pearl.withValues(alpha: (deepJewel ? 0.28 : 0.42) * hover * alpha),
              primaryColor.withValues(alpha: 0.16 * hover * alpha),
              accentColor.withValues(alpha: 0.0),
            ],
            stops: const <double>[0.0, 0.48, 1.0],
          ).createShader(Rect.fromCircle(center: pointerPos, radius: causticR)),
      );
    }

    // Ultra-fine translucent champagne-pearl / crystal facet seams.
    for (final _VoronoiCell cell in cells) {
      canvas.drawPath(cell.path, seamPaint);
    }

    // Subtle crystalline glint over seams near the hovered pointer.
    if (hover > 0.001) {
      final double ridgeR = minDim * 0.55;
      final Paint glintPaint = Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            pearl.withValues(alpha: 0.58 * hover),
            goldColor.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: pointerPos, radius: ridgeR))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.05
        ..strokeJoin = StrokeJoin.round;
      for (final _VoronoiCell cell in cells) {
        if (cell.path.getBounds().inflate(ridgeR * 0.5).contains(pointerPos)) {
          canvas.drawPath(cell.path, glintPaint);
        }
      }
    }
  }

  List<_VoronoiCell> _cellsForSize(Size size) {
    final Size quantized = Size(size.width.roundToDouble(), size.height.roundToDouble());
    if (quantized == _cachedSize && _cachedCells.isNotEmpty) {
      return _cachedCells;
    }

    final int cols = (size.width / 82.0).round().clamp(3, 7);
    final int rows = (size.height / 76.0).round().clamp(2, 6);
    final double cellW = size.width / cols;
    final double cellH = size.height / rows;
    final math.Random rng = math.Random(1899);

    final List<Offset> seeds = <Offset>[];
    for (int gy = 0; gy < rows; gy++) {
      for (int gx = 0; gx < cols; gx++) {
        final double jx = 0.18 + rng.nextDouble() * 0.64;
        final double jy = 0.18 + rng.nextDouble() * 0.64;
        seeds.add(Offset((gx + jx) * cellW, (gy + jy) * cellH));
      }
    }

    final List<Offset> initialPoly = <Offset>[
      Offset.zero,
      Offset(size.width, 0.0),
      Offset(size.width, size.height),
      Offset(0.0, size.height),
    ];

    final List<_VoronoiCell> built = <_VoronoiCell>[];
    for (int i = 0; i < seeds.length; i++) {
      final Offset site = seeds[i];
      List<Offset> poly = initialPoly;
      for (int j = 0; j < seeds.length; j++) {
        if (i == j) continue;
        final Offset other = seeds[j];
        final Offset mid = (site + other) * 0.5;
        final Offset normal = other - site;
        poly = _clipHalfPlane(poly, mid, normal);
        if (poly.isEmpty) break;
      }
      if (poly.length < 3) continue;

      final Path path = Path()..moveTo(poly.first.dx, poly.first.dy);
      for (int k = 1; k < poly.length; k++) {
        path.lineTo(poly[k].dx, poly[k].dy);
      }
      path.close();

      final double h = rng.nextDouble();
      final int bucket = h < 0.36 ? 0 : (h < 0.70 ? 1 : 2);
      built.add(
        _VoronoiCell(
          path: path,
          center: site,
          seed: h,
          tint: rng.nextDouble(),
          mixFactor: 0.25 + rng.nextDouble() * 0.55,
          bucket: bucket,
          bubbleDx: rng.nextDouble(),
          bubbleDy: rng.nextDouble(),
        ),
      );
    }

    _cachedSize = quantized;
    _cachedCells = built;
    return built;
  }

  /// Clips convex polygon [poly] to the half-plane `(p - mid) . normal <= 0`.
  static List<Offset> _clipHalfPlane(
    List<Offset> poly,
    Offset mid,
    Offset normal,
  ) {
    final List<Offset> output = <Offset>[];
    final int count = poly.length;
    for (int i = 0; i < count; i++) {
      final Offset curr = poly[i];
      final Offset prev = poly[(i + count - 1) % count];
      final double dCurr =
          (curr.dx - mid.dx) * normal.dx + (curr.dy - mid.dy) * normal.dy;
      final double dPrev =
          (prev.dx - mid.dx) * normal.dx + (prev.dy - mid.dy) * normal.dy;
      final bool currIn = dCurr <= 0.0;
      final bool prevIn = dPrev <= 0.0;

      if (currIn != prevIn) {
        final double denom = dPrev - dCurr;
        final double t = denom.abs() < 1e-6 ? 0.0 : (dPrev / denom).clamp(0.0, 1.0);
        output.add(
          Offset(
            prev.dx + (curr.dx - prev.dx) * t,
            prev.dy + (curr.dy - prev.dy) * t,
          ),
        );
      }
      if (currIn) {
        output.add(curr);
      }
    }
    return output;
  }

  @override
  bool shouldRepaint(covariant _TiffanyGlassPainter oldDelegate) {
    return oldDelegate.shader != shader ||
        oldDelegate.primaryColor != primaryColor ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.leafColor != leafColor ||
        oldDelegate.goldColor != goldColor ||
        oldDelegate.alpha != alpha ||
        oldDelegate.isDark != isDark;
  }
}

class _VoronoiCell {
  const _VoronoiCell({
    required this.path,
    required this.center,
    required this.seed,
    required this.tint,
    required this.mixFactor,
    required this.bucket,
    required this.bubbleDx,
    required this.bubbleDy,
  });

  final Path path;
  final Offset center;
  final double seed;
  final double tint;
  final double mixFactor;
  final int bucket;
  final double bubbleDx;
  final double bubbleDy;
}
