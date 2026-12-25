import 'package:flutter/widgets.dart';

import 'glyph.dart';
import 'glyph_icon.dart';

/// Displays a [ShioriGlyph] with a graceful one-shot botanical unfurling
/// animation on mount and whenever [glyph] or [triggerKey] changes.
class ShioriAnimatedGlyph extends StatefulWidget {
  /// Creates an animated botanical glyph widget.
  const ShioriAnimatedGlyph(
    this.glyph, {
    super.key,
    this.size = 24.0,
    this.color,
    this.accentColor,
    this.stamenColor,
    this.strokeWidth,
    this.duration = const Duration(milliseconds: 650),
    this.curve = const Cubic(0.42, 0.0, 0.20, 1.0),
    this.triggerKey,
    this.progress,
    this.semanticLabel,
  });

  /// Glyph definition to animate and display.
  final ShioriGlyph glyph;

  /// Square rendered dimension in logical pixels.
  final double size;

  /// Primary stem/ink color.
  final Color? color;

  /// Accent petal wash and outline color.
  final Color? accentColor;

  /// Gilded stamen highlight color.
  final Color? stamenColor;

  /// Optional stroke thickness override in `24x24` viewBox coordinates.
  final double? strokeWidth;

  /// Duration of the one-shot growth animation.
  final Duration duration;

  /// Easing curve driving the growth animation.
  final Curve curve;

  /// Optional value whose change replays the growth animation from `0.0`.
  final Object? triggerKey;

  /// Optional explicit growth override (`0.0..1.0`) bypassing internal timing.
  final double? progress;

  /// Optional accessibility label for screen readers.
  final String? semanticLabel;

  @override
  State<ShioriAnimatedGlyph> createState() => _ShioriAnimatedGlyphState();
}

class _ShioriAnimatedGlyphState extends State<ShioriAnimatedGlyph>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late CurvedAnimation _curvedAnimation;
  bool _hasStarted = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _curvedAnimation = CurvedAnimation(
      parent: _controller,
      curve: widget.curve,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    if (!_hasStarted) {
      _hasStarted = true;
      if (widget.progress == null) {
        if (disableAnimations) {
          _controller.value = 1.0;
        } else {
          _controller.forward(from: 0.0);
        }
      }
    } else if (disableAnimations &&
        widget.progress == null &&
        _controller.isAnimating) {
      _controller.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(covariant ShioriAnimatedGlyph oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.duration != widget.duration) {
      _controller.duration = widget.duration;
    }
    if (oldWidget.curve != widget.curve) {
      _curvedAnimation.dispose();
      _curvedAnimation = CurvedAnimation(
        parent: _controller,
        curve: widget.curve,
      );
    }

    if (widget.progress == null) {
      final shouldReplay =
          oldWidget.glyph != widget.glyph ||
          oldWidget.triggerKey != widget.triggerKey ||
          oldWidget.progress != null;
      if (shouldReplay) {
        final disableAnimations =
            MediaQuery.maybeDisableAnimationsOf(context) ?? false;
        if (disableAnimations) {
          _controller.value = 1.0;
        } else {
          _controller.forward(from: 0.0);
        }
      }
    }
  }

  @override
  void dispose() {
    _curvedAnimation.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final explicitProgress = widget.progress;
    if (explicitProgress != null) {
      return ShioriGlyphIcon(
        widget.glyph,
        size: widget.size,
        color: widget.color,
        accentColor: widget.accentColor,
        stamenColor: widget.stamenColor,
        strokeWidth: widget.strokeWidth,
        growthProgress: explicitProgress.clamp(0.0, 1.0),
        semanticLabel: widget.semanticLabel,
      );
    }

    return AnimatedBuilder(
      animation: _curvedAnimation,
      builder: (context, _) => ShioriGlyphIcon(
        widget.glyph,
        size: widget.size,
        color: widget.color,
        accentColor: widget.accentColor,
        stamenColor: widget.stamenColor,
        strokeWidth: widget.strokeWidth,
        growthProgress: _curvedAnimation.value,
        semanticLabel: widget.semanticLabel,
      ),
    );
  }
}
