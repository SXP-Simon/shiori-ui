import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme/theme_barrel.dart';

/// Pure `OverlayPortal` hover and long-press tooltip shaped as an organic
/// capsule with a `1px` gilded rim, soft golden aura, and delicate serif copy.
class ShioriTooltip extends StatefulWidget {
  /// Creates a botanical capsule tooltip wrapping [child].
  const ShioriTooltip({
    super.key,
    required this.message,
    required this.child,
    this.preferBelow = false,
    this.waitDuration = const Duration(milliseconds: 350),
    this.gap = 10.0,
    this.maxWidth = 280.0,
    this.excludeFromSemantics = false,
  });

  /// Delicate serif tooltip caption text.
  final String message;

  /// Interactive target subtree that triggers the tooltip.
  final Widget child;

  /// Whether to prefer positioning the capsule below [child].
  final bool preferBelow;

  /// Delay after pointer hover before revealing the tooltip.
  final Duration waitDuration;

  /// Logical pixel gap between [child] and the tooltip capsule.
  final double gap;

  /// Maximum logical width of the tooltip capsule before wrapping.
  final double maxWidth;

  /// Whether to omit the tooltip text from the widget's semantics node.
  final bool excludeFromSemantics;

  @override
  State<ShioriTooltip> createState() => _ShioriTooltipState();
}

class _ShioriTooltipState extends State<ShioriTooltip>
    with SingleTickerProviderStateMixin {
  final OverlayPortalController _portalController = OverlayPortalController();
  final LayerLink _layerLink = LayerLink();
  late final AnimationController _controller;

  Timer? _waitTimer;
  Timer? _hideTimer;
  bool _resolvedBelow = false;
  double _shiftX = 0.0;
  bool _isShowing = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
      reverseDuration: const Duration(milliseconds: 140),
    )..addStatusListener(_handleStatus);
    _resolvedBelow = widget.preferBelow;
  }

  void _handleStatus(AnimationStatus status) {
    if (status == AnimationStatus.dismissed && _isShowing) {
      if (_portalController.isShowing) {
        _portalController.hide();
      }
      _isShowing = false;
    }
  }

  @override
  void dispose() {
    _waitTimer?.cancel();
    _hideTimer?.cancel();
    _controller.removeStatusListener(_handleStatus);
    _controller.dispose();
    super.dispose();
  }

  void _scheduleShow() {
    _hideTimer?.cancel();
    _waitTimer?.cancel();
    if (widget.message.isEmpty) {
      return;
    }
    if (widget.waitDuration <= Duration.zero) {
      _showNow();
      return;
    }
    _waitTimer = Timer(widget.waitDuration, () {
      if (mounted) {
        _showNow();
      }
    });
  }

  void _resolvePlacement() {
    _resolvedBelow = widget.preferBelow;
    _shiftX = 0.0;

    final RenderObject? ro = context.findRenderObject();
    if (ro is! RenderBox || !ro.hasSize) {
      return;
    }
    final Size screen = MediaQuery.sizeOf(context);
    final Offset topLeft = ro.localToGlobal(Offset.zero);
    final double centerX = topLeft.dx + ro.size.width * 0.5;
    final double bottom = topLeft.dy + ro.size.height;

    const double estHeight = 40.0;
    if (!widget.preferBelow && topLeft.dy < estHeight + widget.gap + 8.0) {
      _resolvedBelow = true;
    } else if (widget.preferBelow &&
        bottom + estHeight + widget.gap + 8.0 > screen.height) {
      _resolvedBelow = false;
    }

    final double estHalfW = math.min(
      widget.maxWidth * 0.5,
      math.max(40.0, widget.message.length * 3.8 + 16.0),
    );
    if (centerX - estHalfW < 12.0) {
      _shiftX = 12.0 - (centerX - estHalfW);
    } else if (centerX + estHalfW > screen.width - 12.0) {
      _shiftX = (screen.width - 12.0) - (centerX + estHalfW);
    }
  }

  void _showNow() {
    if (!mounted || widget.message.isEmpty) {
      return;
    }
    _hideTimer?.cancel();
    _resolvePlacement();
    _isShowing = true;
    if (!_portalController.isShowing) {
      _portalController.show();
    }
    final bool reduceMotion =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduceMotion) {
      _controller.value = 1.0;
    } else {
      _controller.forward(from: _controller.value);
    }
  }

  void _hideNow() {
    _waitTimer?.cancel();
    _hideTimer?.cancel();
    if (!_isShowing) {
      return;
    }
    final bool reduceMotion =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduceMotion) {
      _controller.value = 0.0;
      if (_portalController.isShowing) {
        _portalController.hide();
      }
      _isShowing = false;
    } else {
      _controller.reverse();
    }
  }

  void _handleLongPressEnd(LongPressEndDetails details) {
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(milliseconds: 1400), () {
      if (mounted) {
        _hideNow();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final ShioriThemeData theme = ShioriTheme.of(context);
    final ShioriColorScheme colors = theme.colorScheme;
    final ShioriTypography typography = theme.typography;

    final Color bg = colors.isDark ? colors.surfaceElevated : colors.primary;
    final Color fg = colors.isDark ? colors.ink : colors.onPrimary;
    final Color rimColor = colors.gold.withValues(
      alpha: colors.isDark ? 0.78 : 0.90,
    );

    final Alignment targetAnchor = _resolvedBelow
        ? Alignment.bottomCenter
        : Alignment.topCenter;
    final Alignment followerAnchor = _resolvedBelow
        ? Alignment.topCenter
        : Alignment.bottomCenter;
    final Offset followerOffset = Offset(
      _shiftX,
      _resolvedBelow ? widget.gap : -widget.gap,
    );

    final Widget capsule = IgnorePointer(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: widget.maxWidth),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: bg,
            borderRadius: ShioriRadius.pillBorder,
            border: Border.all(color: rimColor, width: 1.0),
            boxShadow: <BoxShadow>[
              ...ShioriShadows.goldBloom(
                colors,
                intensity: colors.isDark ? 0.44 : 0.36,
              ),
              ...ShioriShadows.softForest(colors),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 14.0,
              vertical: 7.0,
            ),
            child: Text(
              widget.message,
              textAlign: TextAlign.center,
              style: typography.captionItalic.copyWith(
                fontSize: 12.5,
                height: 1.35,
                letterSpacing: 0.25,
                color: fg,
              ),
            ),
          ),
        ),
      ),
    );

    return Semantics(
      tooltip: widget.excludeFromSemantics ? null : widget.message,
      child: Actions(
        actions: <Type, Action<Intent>>{
          DismissIntent: CallbackAction<DismissIntent>(
            onInvoke: (DismissIntent intent) {
              _hideNow();
              return null;
            },
          ),
        },
        child: OverlayPortal(
          controller: _portalController,
          overlayChildBuilder: (BuildContext overlayContext) {
            final bool reduceMotion =
                MediaQuery.maybeDisableAnimationsOf(context) ?? false;
            final Widget animated = reduceMotion
                ? capsule
                : AnimatedBuilder(
                    animation: _controller,
                    builder: (BuildContext context, Widget? child) {
                      final double t = ShioriMotion.unfurlCurve.transform(
                        _controller.value.clamp(0.0, 1.0),
                      );
                      final double dy = (_resolvedBelow ? -4.0 : 4.0) * (1.0 - t);
                      return Opacity(
                        opacity: t.clamp(0.0, 1.0),
                        child: Transform.translate(
                          offset: Offset(0.0, dy),
                          child: Transform.scale(
                            scale: 0.94 + 0.06 * t,
                            child: child,
                          ),
                        ),
                      );
                    },
                    child: capsule,
                  );

            return CompositedTransformFollower(
              link: _layerLink,
              showWhenUnlinked: false,
              targetAnchor: targetAnchor,
              followerAnchor: followerAnchor,
              offset: followerOffset,
              child: Align(
                alignment: followerAnchor,
                widthFactor: 1.0,
                heightFactor: 1.0,
                child: animated,
              ),
            );
          },
          child: CompositedTransformTarget(
            link: _layerLink,
            child: MouseRegion(
              onEnter: (_) => _scheduleShow(),
              onExit: (_) => _hideNow(),
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onLongPress: _showNow,
                onLongPressEnd: _handleLongPressEnd,
                onLongPressCancel: _hideNow,
                child: widget.child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
