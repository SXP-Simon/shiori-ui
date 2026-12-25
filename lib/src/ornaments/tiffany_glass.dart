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
        surfaceColor: colors.surface,
        inkColor: colors.ink,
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
                    ? widget.goldColor!.withValues(alpha: 0.30 + 0.25 * hover)
                    : rimColor,
                width: 1.0,
              ),
              doubleRule: false,
              cornerCurls: false,
            );

        final List<BoxShadow> shadows = <BoxShadow>[
          ...ShioriShadows.softForest(colors),
          if (hover > 0.01)
            ...ShioriShadows.goldBloom(colors, intensity: hover * 0.45),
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
    required this.surfaceColor,
    required this.inkColor,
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
  final Color surfaceColor;
  final Color inkColor;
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
    // Calm translucent frosted architectural glass base: mix(surface, primary, 0.14).
    final Color frostedBase = Color.lerp(surfaceColor, primaryColor, 0.14)!;
    final Color liftTint = isDark
        ? Color.lerp(frostedBase, const Color(0xFFFFFFFF), 0.10)!
        : Color.lerp(frostedBase, const Color(0xFFFFFFFF), 0.55)!;
    final Color depthTint = isDark
        ? Color.lerp(frostedBase, const Color(0xFF000000), 0.14)!
        : Color.lerp(frostedBase, inkColor, 0.04)!;
    final Color accentWhisper = Color.lerp(frostedBase, accentColor, 0.08)!;

    // Seamless frosted base wash underneath facets.
    canvas.drawRect(
      bounds,
      Paint()..color = frostedBase.withValues(alpha: alpha),
    );

    final List<_VoronoiCell> cells = _cellsForSize(size);
    final double shimmer = timeSeconds * 0.25;

    final Color seamColor = (isDark ? const Color(0xFFFFFFFF) : inkColor)
        .withValues(alpha: 0.16 * alpha);
    final Paint seamPaint = Paint()
      ..color = seamColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.6
      ..strokeJoin = StrokeJoin.round;

    final Offset pointerPos = Offset(
      pointer.dx * size.width,
      pointer.dy * size.height,
    );
    final double minDim = math.max(1.0, math.min(size.width, size.height));

    // Tight tonal facet variation strictly within ~10%-12% of the frosted base.
    for (final _VoronoiCell cell in cells) {
      final double wave =
          0.5 + 0.5 * math.sin(shimmer + cell.seed * 6.2831853);
      final double toneMix = ((cell.tint * 0.72) + (wave * 0.28)).clamp(0.0, 1.0);
      final Color facetBase = switch (cell.bucket) {
        0 => Color.lerp(frostedBase, liftTint, toneMix * 0.12)!,
        1 => Color.lerp(frostedBase, accentWhisper, 0.35 + toneMix * 0.45)!,
        _ => Color.lerp(frostedBase, depthTint, toneMix * 0.12)!,
      };
      final Color facetEdge = Color.lerp(
        facetBase,
        depthTint,
        0.10,
      )!;

      final Rect cellBounds = cell.path.getBounds();
      canvas.drawPath(
        cell.path,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              facetBase.withValues(alpha: alpha),
              facetEdge.withValues(alpha: alpha),
            ],
          ).createShader(cellBounds)
          ..style = PaintingStyle.fill,
      );
    }

    // Silky understated diagonal sheen.
    final double sweep = ((timeSeconds * 0.04) % 1.0);
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = LinearGradient(
          begin: const Alignment(-1.0, -0.8),
          end: const Alignment(1.0, 0.8),
          colors: <Color>[
            const Color(0xFFFFFFFF).withValues(alpha: 0.0),
            const Color(0xFFFFFFFF).withValues(
              alpha: (isDark ? 0.04 : 0.14) * alpha,
            ),
            const Color(0xFFFFFFFF).withValues(alpha: 0.0),
          ],
          stops: <double>[
            (sweep - 0.28).clamp(0.0, 1.0),
            sweep.clamp(0.0, 1.0),
            (sweep + 0.28).clamp(0.0, 1.0),
          ],
        ).createShader(bounds),
    );

    // Restrained hover light sheen following the pointer.
    if (hover > 0.001) {
      final double sheenR = minDim * 0.78;
      canvas.drawCircle(
        pointerPos,
        sheenR,
        Paint()
          ..shader = RadialGradient(
            colors: <Color>[
              const Color(0xFFFFFFFF).withValues(
                alpha: (isDark ? 0.08 : 0.22) * hover * alpha,
              ),
              primaryColor.withValues(alpha: 0.06 * hover * alpha),
              const Color(0xFFFFFFFF).withValues(alpha: 0.0),
            ],
            stops: const <double>[0.0, 0.45, 1.0],
          ).createShader(Rect.fromCircle(center: pointerPos, radius: sheenR)),
      );
    }

    // Razor-fine 0.6px translucent architectural facet hairlines.
    for (final _VoronoiCell cell in cells) {
      canvas.drawPath(cell.path, seamPaint);
    }
  }

  List<_VoronoiCell> _cellsForSize(Size size) {
    final Size quantized = Size(size.width.roundToDouble(), size.height.roundToDouble());
    if (quantized == _cachedSize && _cachedCells.isNotEmpty) {
      return _cachedCells;
    }

    final int cols = (size.width / 88.0).round().clamp(3, 7);
    final int rows = (size.height / 80.0).round().clamp(2, 6);
    final double cellW = size.width / cols;
    final double cellH = size.height / rows;
    final math.Random rng = math.Random(1899);

    final List<Offset> seeds = <Offset>[];
    for (int gy = 0; gy < rows; gy++) {
      for (int gx = 0; gx < cols; gx++) {
        final double jx = 0.20 + rng.nextDouble() * 0.60;
        final double jy = 0.20 + rng.nextDouble() * 0.60;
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
        oldDelegate.surfaceColor != surfaceColor ||
        oldDelegate.inkColor != inkColor ||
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
