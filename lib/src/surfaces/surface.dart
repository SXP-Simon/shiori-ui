import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';

import '../theme/motion.dart';
import '../theme/shapes.dart';
import '../theme/theme.dart';
import 'press_surface.dart';

/// Hanging 栞 bookmark ribbon tab with a notched swallowtail end, subtle satin
/// fold highlight, and spring drop when toggled active.
class ShioriBookmarkRibbon extends StatefulWidget {
  const ShioriBookmarkRibbon({
    super.key,
    this.active = false,
    this.color,
    this.onToggle,
    this.width = 16,
    this.height = 28,
  });

  final bool active;
  final Color? color;
  final VoidCallback? onToggle;
  final double width;
  final double height;

  @override
  State<ShioriBookmarkRibbon> createState() => _ShioriBookmarkRibbonState();
}

class _ShioriBookmarkRibbonState extends State<ShioriBookmarkRibbon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _drop = AnimationController.unbounded(
    vsync: this,
    value: widget.active ? 1.0 : 0.78,
  );

  void _animateToTarget() {
    final target = widget.active ? 1.0 : 0.78;
    if (context.animationsDisabled) {
      _drop
        ..stop()
        ..value = target;
      return;
    }
    final sim = SpringSimulation(
      ShioriSprings.bouncy,
      _drop.value,
      target,
      0.0,
    );
    _drop.animateWith(sim);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.animationsDisabled) {
      _drop
        ..stop()
        ..value = widget.active ? 1.0 : 0.78;
    }
  }

  @override
  void didUpdateWidget(ShioriBookmarkRibbon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active != widget.active) {
      _animateToTarget();
    }
  }

  @override
  void dispose() {
    _drop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final accent = widget.color ?? colors.secondary;
    final ribbonColor = widget.active
        ? accent
        : Color.lerp(colors.border, accent, colors.isDark ? 0.24 : 0.16) ??
              colors.border;

    final ribbon = AnimatedBuilder(
      animation: _drop,
      builder: (BuildContext context, Widget? child) {
        final ratio = math.max(0.45, _drop.value);
        final currentHeight = widget.height * ratio;
        return SizedBox(
          width: widget.width,
          height: math.max(widget.height, currentHeight),
          child: Align(
            alignment: Alignment.topCenter,
            child: CustomPaint(
              size: Size(widget.width, currentHeight),
              painter: _BookmarkRibbonPainter(
                color: ribbonColor,
                active: widget.active,
                isDark: colors.isDark,
                shadowColor: colors.surfaceShadow,
              ),
            ),
          ),
        );
      },
    );

    if (widget.onToggle == null) return ribbon;

    return Semantics(
      button: true,
      toggled: widget.active,
      label: 'Bookmark',
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onToggle,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: ribbon,
          ),
        ),
      ),
    );
  }
}

class _BookmarkRibbonPainter extends CustomPainter {
  const _BookmarkRibbonPainter({
    required this.color,
    required this.active,
    required this.isDark,
    required this.shadowColor,
  });

  final Color color;
  final bool active;
  final bool isDark;
  final Color shadowColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final notchDepth = math.min(size.width * 0.42, size.height * 0.28);
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(size.width * 0.5, size.height - notchDepth)
      ..lineTo(0, size.height)
      ..close();

    // Soft cast shadow underneath hanging ribbon.
    canvas.drawPath(
      path.shift(const Offset(0, 1.4)),
      Paint()
        ..color = shadowColor.withValues(alpha: active ? 0.36 : 0.16)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.2),
    );

    // Satin vertical sheen across the ribbon body.
    final rect = Offset.zero & size;
    final topColor = Color.lerp(color, const Color(0xFFFFFFFF), 0.10) ?? color;
    final bottomColor =
        Color.lerp(color, const Color(0xFF000000), isDark ? 0.20 : 0.12) ??
        color;
    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[topColor, color, bottomColor],
          stops: const <double>[0.0, 0.45, 1.0],
        ).createShader(rect),
    );

    // Subtle left edge catch-light & center crease highlight.
    final highlightPaint = Paint()
      ..color = const Color(0xFFFFFFFF).withValues(
        alpha: active ? 0.26 : (isDark ? 0.12 : 0.32),
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;
    canvas.drawLine(
      Offset(size.width * 0.18, 0),
      Offset(size.width * 0.18, size.height - notchDepth * 0.35),
      highlightPaint,
    );

    // Fine top-edge seam stitch detail.
    canvas.drawLine(
      const Offset(2.0, 2.4),
      Offset(size.width - 2.0, 2.4),
      Paint()
        ..color = const Color(0xFFFFFFFF).withValues(alpha: active ? 0.22 : 0.14)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.7,
    );

    if (!active) {
      canvas.drawPath(
        path,
        Paint()
          ..color = const Color(0xFF000000).withValues(alpha: isDark ? 0.18 : 0.08)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.7,
      );
    }
  }

  @override
  bool shouldRepaint(_BookmarkRibbonPainter oldDelegate) =>
      color != oldDelegate.color ||
      active != oldDelegate.active ||
      isDark != oldDelegate.isDark ||
      shadowColor != oldDelegate.shadowColor;
}

/// Core continuous-curvature paper surface that propagates its resolved
/// [ShioriSurfaceLevel] to descendants, paints a hairline border, and adds a
/// soft top specular rim highlight.
class ShioriSurface extends StatelessWidget {
  const ShioriSurface({
    super.key,
    this.level,
    this.borderRadius,
    this.padding = EdgeInsets.zero,
    this.margin,
    this.width,
    this.height,
    this.constraints,
    this.showBorder = true,
    this.showTopHighlight = true,
    this.showShadow = false,
    this.clip = true,
    this.color,
    this.borderColor,
    this.shadows,
    this.child,
  });

  final ShioriSurfaceLevel? level;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double? width;
  final double? height;
  final BoxConstraints? constraints;
  final bool showBorder;
  final bool showTopHighlight;
  final bool showShadow;
  final bool clip;
  final Color? color;
  final Color? borderColor;
  final List<BoxShadow>? shadows;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final resolvedLevel = level ?? context.raisedSurfaceLevel;
    final resolvedRadius = borderRadius ?? ShioriRadius.lg;
    final resolvedColor = color ?? resolvedLevel.colorOf(colors);
    final resolvedShadows =
        shadows ?? (showShadow ? ShioriShadows.card(colors) : null);

    Widget inner = Padding(
      padding: padding,
      child: child ?? const SizedBox.shrink(),
    );

    if (clip) {
      inner = ClipRSuperellipse(
        borderRadius: resolvedRadius,
        child: inner,
      );
    }

    final painted = CustomPaint(
      foregroundPainter: (showBorder || showTopHighlight)
          ? _SurfaceRimPainter(
              borderRadius: resolvedRadius,
              borderColor: showBorder ? (borderColor ?? colors.border) : null,
              highlightColor: showTopHighlight
                  ? colors.surfaceHighlight.withValues(
                      alpha: colors.isDark ? 0.22 : 0.72,
                    )
                  : null,
            )
          : null,
      child: inner,
    );

    Widget box = DecoratedBox(
      decoration: ShapeDecoration(
        color: resolvedColor,
        shape: ShioriShape.fromRadius(resolvedRadius),
        shadows: resolvedShadows,
      ),
      child: painted,
    );

    if (width != null || height != null || constraints != null) {
      box = ConstrainedBox(
        constraints: (constraints ?? const BoxConstraints()).tighten(
          width: width,
          height: height,
        ),
        child: box,
      );
    }

    if (margin != null) {
      box = Padding(padding: margin!, child: box);
    }

    return ShioriSurfaceScope(
      level: resolvedLevel,
      child: box,
    );
  }
}

class _SurfaceRimPainter extends CustomPainter {
  const _SurfaceRimPainter({
    required this.borderRadius,
    this.borderColor,
    this.highlightColor,
  });

  final BorderRadius borderRadius;
  final Color? borderColor;
  final Color? highlightColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rect = Offset.zero & size;

    if (highlightColor != null && highlightColor!.a > 0) {
      final innerRect = rect.deflate(1.0);
      final innerRadius = BorderRadius.only(
        topLeft: Radius.circular(math.max(0, borderRadius.topLeft.x - 1.0)),
        topRight: Radius.circular(math.max(0, borderRadius.topRight.x - 1.0)),
        bottomLeft:
            Radius.circular(math.max(0, borderRadius.bottomLeft.x - 1.0)),
        bottomRight:
            Radius.circular(math.max(0, borderRadius.bottomRight.x - 1.0)),
      );
      final rimPath = ShioriShape.fromRadius(innerRadius).getOuterPath(innerRect);
      canvas
        ..save()
        ..clipRect(
          Rect.fromLTWH(
            0,
            0,
            size.width,
            math.min(size.height * 0.45, math.max(12.0, borderRadius.topLeft.x + 2)),
          ),
        );
      canvas.drawPath(
        rimPath,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0
          ..shader = LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: <Color>[
              highlightColor!.withValues(alpha: 0.0),
              highlightColor!,
              highlightColor!,
              highlightColor!.withValues(alpha: 0.0),
            ],
            stops: const <double>[0.0, 0.16, 0.84, 1.0],
          ).createShader(rect),
      );
      canvas.restore();
    }

    if (borderColor != null && borderColor!.a > 0) {
      final outerPath = ShioriShape.fromRadius(borderRadius).getOuterPath(
        rect.deflate(0.5),
      );
      canvas.drawPath(
        outerPath,
        Paint()
          ..color = borderColor!
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0
          ..isAntiAlias = true,
      );
    }
  }

  @override
  bool shouldRepaint(_SurfaceRimPainter oldDelegate) =>
      borderRadius != oldDelegate.borderRadius ||
      borderColor != oldDelegate.borderColor ||
      highlightColor != oldDelegate.highlightColor;
}

/// Editorial paper card with optional hairline-separated [header] and [footer],
/// hanging [ShioriBookmarkRibbon], and tactile press feedback when [onTap] is
/// provided.
class ShioriCard extends StatelessWidget {
  const ShioriCard({
    super.key,
    this.child,
    this.header,
    this.footer,
    this.padding = const EdgeInsets.all(20),
    this.borderRadius,
    this.level,
    this.showShadow = true,
    this.showBorder = true,
    this.showBookmark = false,
    this.bookmarked = false,
    this.onBookmarkToggle,
    this.bookmarkColor,
    this.onTap,
    this.color,
    this.borderColor,
    this.margin,
  });

  final Widget? child;
  final Widget? header;
  final Widget? footer;
  final EdgeInsetsGeometry padding;
  final BorderRadius? borderRadius;
  final ShioriSurfaceLevel? level;
  final bool showShadow;
  final bool showBorder;
  final bool showBookmark;
  final bool bookmarked;
  final VoidCallback? onBookmarkToggle;
  final Color? bookmarkColor;
  final VoidCallback? onTap;
  final Color? color;
  final Color? borderColor;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final resolvedRadius = borderRadius ?? ShioriRadius.lg;
    final dividerColor = colors.border.withValues(
      alpha: colors.isDark ? 0.72 : 0.85,
    );

    final resolvedPad = padding.resolve(Directionality.of(context));
    final sectionPad = EdgeInsets.symmetric(
      horizontal: resolvedPad.left > 0 ? resolvedPad.left : 20,
      vertical: 14,
    );

    final Widget body = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (header != null) ...<Widget>[
          Padding(
            padding: showBookmark
                ? sectionPad.copyWith(right: sectionPad.right + 28)
                : sectionPad,
            child: header!,
          ),
          ColoredBox(
            color: dividerColor,
            child: const SizedBox(height: 1),
          ),
        ],
        if (child != null)
          Padding(
            padding: padding,
            child: child!,
          ),
        if (footer != null) ...<Widget>[
          ColoredBox(
            color: dividerColor,
            child: const SizedBox(height: 1),
          ),
          Padding(
            padding: sectionPad,
            child: footer!,
          ),
        ],
      ],
    );

    final Widget content = showBookmark
        ? Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              body,
              Positioned(
                top: 0,
                right: 18,
                child: ShioriBookmarkRibbon(
                  active: bookmarked,
                  color: bookmarkColor,
                  onToggle: onBookmarkToggle,
                ),
              ),
            ],
          )
        : body;

    Widget card = ShioriSurface(
      level: level,
      borderRadius: resolvedRadius,
      showShadow: showShadow,
      showBorder: showBorder,
      color: color,
      borderColor: borderColor,
      child: content,
    );

    if (onTap != null) {
      card = ShioriPressSurface(
        onPressed: onTap,
        borderRadius: resolvedRadius,
        look: ShioriPressLook.ink,
        child: card,
      );
    }

    if (margin != null) {
      card = Padding(padding: margin!, child: card);
    }

    return card;
  }
}
