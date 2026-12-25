import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../glyphs/glyphs_barrel.dart';
import '../shapes/shapes_barrel.dart';
import '../theme/theme_barrel.dart';

/// Smoothly unfurling botanical collapsible panel with a rotating tendril
/// chevron and delicate golden sinusoidal wave bottom divider.
class ShioriCollapsibleSection extends StatefulWidget {
  const ShioriCollapsibleSection({
    super.key,
    required this.title,
    this.subtitle,
    this.glyph,
    this.leading,
    this.trailing,
    required this.child,
    this.initiallyExpanded = false,
    this.expanded,
    this.onExpansionChanged,
    this.showBottomDivider = true,
    this.enabled = true,
    this.headerPadding,
    this.contentPadding,
    this.duration = const Duration(milliseconds: 600),
  });

  /// Primary heading label displayed in the toggle header.
  final String title;

  /// Optional secondary italic / Fangsong descriptor.
  final String? subtitle;

  /// Optional leading botanical glyph rendered when [leading] is omitted.
  final ShioriGlyph? glyph;

  /// Optional custom leading widget preceding [title].
  final Widget? leading;

  /// Optional widget placed before the rotating chevron tendril.
  final Widget? trailing;

  /// Content revealed when the section unfurls.
  final Widget child;

  /// Initial open state when running uncontrolled ([expanded] is `null`).
  final bool initiallyExpanded;

  /// Optional controlled expansion state overriding internal state.
  final bool? expanded;

  /// Invoked when the user toggles the section open or closed.
  final ValueChanged<bool>? onExpansionChanged;

  /// Whether to paint a delicate golden wave divider beneath the section.
  final bool showBottomDivider;

  /// Whether the header accepts taps and keyboard activation.
  final bool enabled;

  /// Padding around the interactive header row.
  final EdgeInsetsGeometry? headerPadding;

  /// Padding around [child] inside the revealed panel.
  final EdgeInsetsGeometry? contentPadding;

  /// Base unfurling duration (defaults to `600ms`).
  final Duration duration;

  @override
  State<ShioriCollapsibleSection> createState() =>
      _ShioriCollapsibleSectionState();
}

class _ShioriCollapsibleSectionState extends State<ShioriCollapsibleSection>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final CurvedAnimation _expandCurve;
  late final CurvedAnimation _fadeCurve;
  late bool _internalExpanded;
  bool _isHovered = false;
  bool _isFocused = false;

  bool get _isExpanded => widget.expanded ?? _internalExpanded;

  @override
  void initState() {
    super.initState();
    _internalExpanded = widget.expanded ?? widget.initiallyExpanded;
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
      value: _isExpanded ? 1.0 : 0.0,
    );
    _expandCurve = CurvedAnimation(
      parent: _controller,
      curve: ShioriMotion.unfurlCurve,
      reverseCurve: ShioriMotion.gentleCurve,
    );
    _fadeCurve = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.18, 1.0, curve: Curves.easeOutCubic),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _controller.duration = ShioriMotion.resolveDuration(
      context,
      widget.duration,
    );
  }

  @override
  void didUpdateWidget(covariant ShioriCollapsibleSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.duration != widget.duration) {
      _controller.duration = ShioriMotion.resolveDuration(
        context,
        widget.duration,
      );
    }
    if (widget.expanded != null && widget.expanded != oldWidget.expanded) {
      _animateTo(widget.expanded!);
    }
  }

  @override
  void dispose() {
    _fadeCurve.dispose();
    _expandCurve.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _animateTo(bool expand) {
    final Duration resolved = ShioriMotion.resolveDuration(
      context,
      widget.duration,
    );
    _controller.duration = resolved;
    if (resolved == Duration.zero) {
      _controller.value = expand ? 1.0 : 0.0;
    } else if (expand) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  void _toggle() {
    if (!widget.enabled) return;
    final bool next = !_isExpanded;
    if (widget.expanded == null) {
      setState(() => _internalExpanded = next);
      _animateTo(next);
    }
    widget.onExpansionChanged?.call(next);
  }

  @override
  Widget build(BuildContext context) {
    final ShioriColorScheme colors = context.shioriColors;
    final ShioriTypography text = context.shioriText;
    final ShioriLocalizations l10n = context.shioriL10n;
    final EdgeInsetsGeometry resolvedHeaderPadding =
        widget.headerPadding ??
        const EdgeInsets.symmetric(
          horizontal: ShioriSpacing.sm,
          vertical: ShioriSpacing.md,
        );
    final EdgeInsetsGeometry resolvedContentPadding =
        widget.contentPadding ??
        const EdgeInsets.fromLTRB(
          ShioriSpacing.sm,
          0.0,
          ShioriSpacing.sm,
          ShioriSpacing.lg,
        );
    final bool highlight = widget.enabled && (_isHovered || _isFocused);

    final Widget? leadingWidget =
        widget.leading ??
        (widget.glyph != null
            ? ShioriGlyphIcon(
                widget.glyph!,
                size: 20.0,
                color: _isExpanded || highlight
                    ? colors.primary
                    : colors.inkMuted,
                stamenColor: colors.gold,
              )
            : null);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Semantics(
          container: true,
          button: true,
          enabled: widget.enabled,
          expanded: _isExpanded,
          label: widget.title,
          hint: _isExpanded ? l10n.collapse : l10n.expand,
          onTap: widget.enabled ? _toggle : null,
          child: FocusableActionDetector(
            enabled: widget.enabled,
            mouseCursor: widget.enabled
                ? SystemMouseCursors.click
                : SystemMouseCursors.basic,
            onShowHoverHighlight: (bool value) {
              if (_isHovered != value) setState(() => _isHovered = value);
            },
            onShowFocusHighlight: (bool value) {
              if (_isFocused != value) setState(() => _isFocused = value);
            },
            actions: <Type, Action<Intent>>{
              ActivateIntent: CallbackAction<ActivateIntent>(
                onInvoke: (ActivateIntent _) {
                  _toggle();
                  return null;
                },
              ),
            },
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: widget.enabled ? _toggle : null,
              child: AnimatedContainer(
                duration: ShioriMotion.resolveDuration(
                  context,
                  const Duration(milliseconds: 240),
                ),
                curve: ShioriMotion.gentleCurve,
                padding: resolvedHeaderPadding,
                decoration: BoxDecoration(
                  color: highlight
                      ? colors.primary.withValues(
                          alpha: colors.isDark ? 0.08 : 0.05,
                        )
                      : const Color(0x00000000),
                  borderRadius: ShioriRadius.petalBorder,
                ),
                child: Opacity(
                  opacity: widget.enabled ? 1.0 : 0.5,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: <Widget>[
                      if (leadingWidget != null) ...<Widget>[
                        leadingWidget,
                        const SizedBox(width: ShioriSpacing.md),
                      ],
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              widget.title,
                              style: text.title.copyWith(
                                fontSize: 18.0,
                                color: highlight ? colors.primary : colors.ink,
                              ),
                            ),
                            if (widget.subtitle != null &&
                                widget.subtitle!.trim().isNotEmpty) ...<Widget>[
                              const SizedBox(height: 2.0),
                              Text(
                                widget.subtitle!,
                                style: text.captionItalic,
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (widget.trailing != null) ...<Widget>[
                        const SizedBox(width: ShioriSpacing.sm),
                        widget.trailing!,
                      ],
                      const SizedBox(width: ShioriSpacing.sm),
                      AnimatedBuilder(
                        animation: _expandCurve,
                        builder: (BuildContext context, Widget? icon) {
                          return Transform.rotate(
                            angle: _expandCurve.value * math.pi,
                            child: icon,
                          );
                        },
                        child: ShioriGlyphIcon(
                          ShioriGlyphs.chevronDown,
                          size: 18.0,
                          color: _isExpanded || highlight
                              ? colors.primary
                              : colors.inkMuted,
                          stamenColor: colors.gold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        AnimatedBuilder(
          animation: _controller,
          builder: (BuildContext context, Widget? panelChild) {
            final double factor = _expandCurve.value;
            final bool hidden = factor <= 0.001;
            return ClipRect(
              child: Align(
                alignment: Alignment.topCenter,
                heightFactor: factor.clamp(0.0, 1.0),
                child: Offstage(
                  offstage: hidden,
                  child: FadeTransition(
                    opacity: _fadeCurve,
                    child: panelChild,
                  ),
                ),
              ),
            );
          },
          child: Padding(
            padding: resolvedContentPadding,
            child: DefaultTextStyle.merge(
              style: text.bodySm.copyWith(color: colors.ink),
              child: widget.child,
            ),
          ),
        ),
        if (widget.showBottomDivider)
          SizedBox(
            height: 10.0,
            width: double.infinity,
            child: CustomPaint(
              painter: _AccordionWaveDividerPainter(color: colors.borderGold),
            ),
          ),
      ],
    );
  }
}

/// Configuration descriptor for a single section inside a [ShioriAccordion].
@immutable
class ShioriAccordionItem {
  const ShioriAccordionItem({
    this.id,
    required this.title,
    this.subtitle,
    this.glyph,
    this.leading,
    this.trailing,
    required this.child,
    this.initiallyExpanded = false,
    this.enabled = true,
  });

  /// Optional stable identifier for this item.
  final Object? id;

  /// Primary heading label.
  final String title;

  /// Optional italic / Fangsong descriptor.
  final String? subtitle;

  /// Optional leading botanical glyph.
  final ShioriGlyph? glyph;

  /// Optional custom leading widget overriding [glyph].
  final Widget? leading;

  /// Optional widget rendered before the rotating tendril chevron.
  final Widget? trailing;

  /// Body revealed when this section is expanded.
  final Widget child;

  /// Whether this item starts expanded.
  final bool initiallyExpanded;

  /// Whether this item can be toggled.
  final bool enabled;
}

/// Container wrapping multiple [ShioriAccordionItem] panels inside a `32px`
/// vellum surface with optional single-open or multi-open behavior.
class ShioriAccordion extends StatefulWidget {
  const ShioriAccordion({
    super.key,
    required this.items,
    this.allowMultiple = false,
    this.onExpansionChanged,
    this.padding = const EdgeInsets.symmetric(
      horizontal: ShioriSpacing.lg,
      vertical: ShioriSpacing.sm,
    ),
    this.borderRadius = ShioriRadius.card,
    this.backgroundColor,
    this.borderColor,
    this.cornerOrnaments = false,
  });

  /// Ordered sections displayed inside the accordion container.
  final List<ShioriAccordionItem> items;

  /// When `false` (default), expanding one section closes the others.
  final bool allowMultiple;

  /// Optional callback fired whenever an item's expanded state changes.
  final void Function(int index, bool expanded)? onExpansionChanged;

  /// Inner padding surrounding the stacked sections.
  final EdgeInsetsGeometry padding;

  /// Outer corner rounding radius in logical pixels (defaults to `32.0`).
  final double borderRadius;

  /// Explicit vellum surface override.
  final Color? backgroundColor;

  /// Explicit border color override.
  final Color? borderColor;

  /// Whether to render delicate gilded corner vine curls.
  final bool cornerOrnaments;

  @override
  State<ShioriAccordion> createState() => _ShioriAccordionState();
}

class _ShioriAccordionState extends State<ShioriAccordion> {
  late Set<int> _expandedIndices;

  @override
  void initState() {
    super.initState();
    _expandedIndices = _seedExpanded(widget.items, widget.allowMultiple);
  }

  @override
  void didUpdateWidget(covariant ShioriAccordion oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.items.length != widget.items.length) {
      _expandedIndices = _expandedIndices
          .where((int index) => index < widget.items.length)
          .toSet();
    }
    if (!widget.allowMultiple && _expandedIndices.length > 1) {
      _expandedIndices = <int>{_expandedIndices.first};
    }
  }

  Set<int> _seedExpanded(List<ShioriAccordionItem> items, bool allowMultiple) {
    final Set<int> seeded = <int>{};
    for (int i = 0; i < items.length; i++) {
      if (items[i].initiallyExpanded) {
        seeded.add(i);
        if (!allowMultiple) break;
      }
    }
    return seeded;
  }

  void _handleToggle(int index, bool expanded) {
    setState(() {
      if (expanded) {
        if (!widget.allowMultiple) {
          _expandedIndices = <int>{index};
        } else {
          _expandedIndices = <int>{..._expandedIndices, index};
        }
      } else {
        _expandedIndices = Set<int>.from(_expandedIndices)..remove(index);
      }
    });
    widget.onExpansionChanged?.call(index, expanded);
  }

  @override
  Widget build(BuildContext context) {
    final ShioriColorScheme colors = context.shioriColors;
    final ShioriSurfaceLevel nextLevel = ShioriSurfaceScope.of(context).next;
    final Color surfaceColor =
        widget.backgroundColor ?? nextLevel.resolveColor(colors);
    final Color strokeColor = widget.borderColor ?? colors.borderGold;
    final BorderRadius radius = BorderRadius.circular(widget.borderRadius);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: radius,
        border: Border.all(color: strokeColor, width: 1.0),
        boxShadow: ShioriShadows.softForest(colors),
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          fit: StackFit.passthrough,
          children: <Widget>[
            if (widget.cornerOrnaments)
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _AccordionCornerPainter(
                      color: colors.borderGold,
                      borderRadius: widget.borderRadius,
                    ),
                  ),
                ),
              ),
            ShioriSurfaceScope(
              level: nextLevel,
              child: Padding(
                padding: widget.padding,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    for (int i = 0; i < widget.items.length; i++)
                      ShioriCollapsibleSection(
                        key: widget.items[i].id != null
                            ? ValueKey<Object>(widget.items[i].id!)
                            : ValueKey<int>(i),
                        title: widget.items[i].title,
                        subtitle: widget.items[i].subtitle,
                        glyph: widget.items[i].glyph,
                        leading: widget.items[i].leading,
                        trailing: widget.items[i].trailing,
                        enabled: widget.items[i].enabled,
                        expanded: _expandedIndices.contains(i),
                        showBottomDivider: i < widget.items.length - 1,
                        onExpansionChanged: (bool open) =>
                            _handleToggle(i, open),
                        child: widget.items[i].child,
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AccordionWaveDividerPainter extends CustomPainter {
  const _AccordionWaveDividerPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 4.0) return;
    final Path wave = buildSinusoidalVinePath(
      width: size.width,
      centerY: size.height * 0.5,
      amplitude: 2.0,
      wavelength: 88.0,
    );
    final Paint paint = Paint()
      ..shader = LinearGradient(
        colors: <Color>[
          color.withValues(alpha: color.a * 0.15),
          color,
          color.withValues(alpha: color.a * 0.15),
        ],
        stops: const <double>[0.0, 0.5, 1.0],
      ).createShader(Offset.zero & size)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.85
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(wave, paint);
  }

  @override
  bool shouldRepaint(covariant _AccordionWaveDividerPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

class _AccordionCornerPainter extends CustomPainter {
  const _AccordionCornerPainter({
    required this.color,
    required this.borderRadius,
  });

  final Color color;
  final double borderRadius;

  @override
  void paint(Canvas canvas, Size size) {
    final double minDim = math.min(size.width, size.height);
    if (minDim < 56.0) return;
    final double curlSize = (minDim * 0.22).clamp(20.0, 38.0);
    final Path curl = buildCornerVinePath(size: curlSize, margin: 6.0);
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.85
      ..strokeCap = StrokeCap.round;
    final double inset = (borderRadius * 0.2).clamp(2.0, 8.0);

    for (final corner in <({Offset o, double sx, double sy})>[
      (o: Offset(inset, inset), sx: 1.0, sy: 1.0),
      (o: Offset(size.width - inset, inset), sx: -1.0, sy: 1.0),
      (o: Offset(inset, size.height - inset), sx: 1.0, sy: -1.0),
      (o: Offset(size.width - inset, size.height - inset), sx: -1.0, sy: -1.0),
    ]) {
      canvas
        ..save()
        ..translate(corner.o.dx, corner.o.dy)
        ..scale(corner.sx, corner.sy)
        ..drawPath(curl, paint)
        ..restore();
    }
  }

  @override
  bool shouldRepaint(covariant _AccordionCornerPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.borderRadius != borderRadius;
  }
}
