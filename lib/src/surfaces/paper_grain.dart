import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../theme/theme.dart';

const int _kGrainSize = 96;
final Float64List _kIdentityMatrix = Float64List.fromList(<double>[
  1, 0, 0, 0,
  0, 1, 0, 0,
  0, 0, 1, 0,
  0, 0, 0, 1,
]);

ui.Image? _sharedGrainImage;
bool _grainDecoding = false;
final Set<VoidCallback> _grainListeners = <VoidCallback>{};

void _ensureGrainTexture() {
  if (_sharedGrainImage != null || _grainDecoding) return;
  _grainDecoding = true;

  try {
    final pixels = _generateWashiGrainPixels();
    ui.decodeImageFromPixels(
      pixels,
      _kGrainSize,
      _kGrainSize,
      ui.PixelFormat.rgba8888,
      (ui.Image image) {
        _sharedGrainImage = image;
        _grainDecoding = false;
        final listeners = List<VoidCallback>.of(_grainListeners);
        _grainListeners.clear();
        for (final listener in listeners) {
          listener();
        }
      },
    );
  } catch (_) {
    _grainDecoding = false;
    _grainListeners.clear();
  }
}

Uint8List _generateWashiGrainPixels() {
  final alphas = Float32List(_kGrainSize * _kGrainSize);
  final rng = math.Random(20260418);

  // Subtle cotton speckle base.
  for (var i = 0; i < alphas.length; i++) {
    alphas[i] = 0.08 + rng.nextDouble() * 0.42;
  }

  // Seamless wrapping kozo fiber wisps so the 96×96 tile shows zero seams.
  for (var f = 0; f < 46; f++) {
    final startX = rng.nextDouble() * _kGrainSize;
    final startY = rng.nextDouble() * _kGrainSize;
    final length = 4 + rng.nextInt(10);
    final angle = (rng.nextDouble() - 0.5) * 0.85;
    final cosA = math.cos(angle);
    final sinA = math.sin(angle);
    final strength = 0.25 + rng.nextDouble() * 0.45;

    for (var step = 0; step < length; step++) {
      final px = (startX + cosA * step).floor() % _kGrainSize;
      final py = (startY + sinA * step).floor() % _kGrainSize;
      final x = px < 0 ? px + _kGrainSize : px;
      final y = py < 0 ? py + _kGrainSize : py;
      final idx = y * _kGrainSize + x;
      alphas[idx] = math.min(1.0, alphas[idx] + strength);
    }
  }

  final rgba = Uint8List(_kGrainSize * _kGrainSize * 4);
  for (var i = 0; i < alphas.length; i++) {
    final base = i * 4;
    rgba[base] = 255;
    rgba[base + 1] = 255;
    rgba[base + 2] = 255;
    rgba[base + 3] = (alphas[i] * 255).round().clamp(0, 255);
  }
  return rgba;
}

/// Tiles a subtle procedural Washi paper grain texture across its bounds,
/// optionally paired with a delicate editorial dot grid underneath [child].
///
/// The grain texture is generated once into a cached 96×96 [ui.Image] with
/// zero animation tickers and never blocks pointer hit testing.
class ShioriPaperGrain extends StatefulWidget {
  const ShioriPaperGrain({
    super.key,
    this.opacity,
    this.dotGrid = false,
    this.dotSpacing = 24,
    this.child,
  });

  final double? opacity;
  final bool dotGrid;
  final double dotSpacing;
  final Widget? child;

  @override
  State<ShioriPaperGrain> createState() => _ShioriPaperGrainState();
}

class _ShioriPaperGrainState extends State<ShioriPaperGrain> {
  ui.Image? _image;

  void _onGrainReady() {
    if (!mounted) return;
    setState(() => _image = _sharedGrainImage);
  }

  @override
  void initState() {
    super.initState();
    _image = _sharedGrainImage;
    if (_image == null) {
      _grainListeners.add(_onGrainReady);
      _ensureGrainTexture();
    }
  }

  @override
  void dispose() {
    _grainListeners.remove(_onGrainReady);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.shiori;
    final colors = theme.colorScheme;
    final effectiveOpacity =
        widget.opacity ??
        (theme.usePaperGrain ? (colors.isDark ? 0.04 : 0.028) : 0.0);

    final grainOverlay = (effectiveOpacity <= 0 || _image == null)
        ? const SizedBox.shrink()
        : IgnorePointer(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _PaperGrainPainter(
                  image: _image!,
                  tint: colors.isDark
                      ? const Color(0xFFF6F4EE)
                      : const Color(0xFF28241F),
                  opacity: effectiveOpacity.clamp(0.0, 1.0),
                ),
              ),
            ),
          );

    if (widget.child == null) {
      final dotOnly = widget.dotGrid
          ? ShioriDotGrid(spacing: widget.dotSpacing)
          : const SizedBox.shrink();
      return SizedBox.expand(
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            if (widget.dotGrid) Positioned.fill(child: dotOnly),
            Positioned.fill(child: grainOverlay),
          ],
        ),
      );
    }

    final Widget content = widget.dotGrid
        ? ShioriDotGrid(
            spacing: widget.dotSpacing,
            child: widget.child,
          )
        : widget.child!;

    return Stack(
      fit: StackFit.passthrough,
      children: <Widget>[
        content,
        if (effectiveOpacity > 0 && _image != null)
          Positioned.fill(child: grainOverlay),
      ],
    );
  }
}

class _PaperGrainPainter extends CustomPainter {
  const _PaperGrainPainter({
    required this.image,
    required this.tint,
    required this.opacity,
  });

  final ui.Image image;
  final Color tint;
  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || opacity <= 0) return;

    final shader = ui.ImageShader(
      image,
      ui.TileMode.repeated,
      ui.TileMode.repeated,
      _kIdentityMatrix,
    );
    final paint = Paint()
      ..shader = shader
      ..colorFilter = ui.ColorFilter.mode(
        tint.withValues(alpha: opacity),
        ui.BlendMode.modulate,
      );
    canvas.drawRect(Offset.zero & size, paint);
  }

  @override
  bool shouldRepaint(_PaperGrainPainter oldDelegate) =>
      image != oldDelegate.image ||
      tint != oldDelegate.tint ||
      opacity != oldDelegate.opacity;
}

/// Editorial notebook dot-grid backdrop rendered via [CustomPaint].
class ShioriDotGrid extends StatelessWidget {
  const ShioriDotGrid({
    super.key,
    this.spacing = 24,
    this.dotRadius = 1.0,
    this.color,
    this.child,
  });

  final double spacing;
  final double dotRadius;
  final Color? color;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final resolvedColor =
        color ?? colors.border.withValues(alpha: colors.isDark ? 0.45 : 0.65);

    final grid = IgnorePointer(
      child: CustomPaint(
        painter: _DotGridPainter(
          spacing: spacing,
          dotRadius: dotRadius,
          color: resolvedColor,
        ),
      ),
    );

    if (child == null) return grid;

    return Stack(
      fit: StackFit.passthrough,
      children: <Widget>[
        Positioned.fill(child: grid),
        child!,
      ],
    );
  }
}

class _DotGridPainter extends CustomPainter {
  const _DotGridPainter({
    required this.spacing,
    required this.dotRadius,
    required this.color,
  });

  final double spacing;
  final double dotRadius;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || spacing <= 1 || dotRadius <= 0) return;

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final start = spacing * 0.5;
    for (var y = start; y < size.height; y += spacing) {
      for (var x = start; x < size.width; x += spacing) {
        canvas.drawCircle(Offset(x, y), dotRadius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DotGridPainter oldDelegate) =>
      spacing != oldDelegate.spacing ||
      dotRadius != oldDelegate.dotRadius ||
      color != oldDelegate.color;
}
