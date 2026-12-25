import 'dart:ui' show ImageFilter;

import 'package:flutter/widgets.dart';

import '../glyphs/glyphs_barrel.dart';
import '../theme/theme_barrel.dart';

/// Destination descriptor rendered inside [ShioriNavigationDock].
@immutable
class ShioriNavItem {
  /// Creates a navigation dock destination.
  const ShioriNavItem({
    required this.label,
    required this.glyph,
    this.selectedGlyph,
    this.badgeCount,
    this.badgeText,
    this.semanticLabel,
  });

  /// Concise serif label shown beneath the glyph in standard mode.
  final String label;

  /// Botanical glyph displayed when unselected.
  final ShioriGlyph glyph;

  /// Optional alternate glyph bloomed when active.
  final ShioriGlyph? selectedGlyph;

  /// Optional numeric badge count (`> 0`).
  final int? badgeCount;

  /// Optional concise badge label taking precedence over [badgeCount].
  final String? badgeText;

  /// Optional accessibility label overriding [label].
  final String? semanticLabel;
}

/// Floating frosted-vellum capsule dock with a double gilded rim and a gliding
/// radial golden aura behind the active blooming botanical glyph.
class ShioriNavigationDock extends StatelessWidget {
  /// Creates a floating capsule navigation dock.
  const ShioriNavigationDock({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onChanged,
    this.compact = false,
    this.maxWidth = 680.0,
  });

  /// Destinations rendered horizontally across the capsule.
  final List<ShioriNavItem> items;

  /// Index of the currently selected destination.
  final int currentIndex;

  /// Callback invoked when the user activates a destination.
  final ValueChanged<int> onChanged;

  /// Renders a streamlined icon-focused capsule without visible text labels.
  final bool compact;

  /// Maximum horizontal width constraint of the floating capsule.
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const SizedBox.shrink();
    }

    final ShioriThemeData theme = ShioriTheme.of(context);
    final ShioriColorScheme colors = theme.colorScheme;
    final int safeIndex = currentIndex.clamp(0, items.length - 1);
    final double dockHeight = compact ? 54.0 : 66.0;
    const double horizontalInset = 6.0;
    final Duration slideDuration = ShioriMotion.resolveDuration(
      context,
      const Duration(milliseconds: 600),
    );

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: ShioriRadius.pillBorder,
          boxShadow: ShioriShadows.floatingConservatory(colors),
        ),
        child: ClipRRect(
          borderRadius: ShioriRadius.pillBorder,
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16.0, sigmaY: 16.0),
            child: CustomPaint(
              foregroundPainter: _ShioriDoubleCapsuleRimPainter(
                outerColor: colors.borderGoldHover,
                innerColor: colors.gold.withValues(alpha: 0.28),
              ),
              child: Container(
                height: dockHeight,
                color: colors.surfaceTranslucent.withValues(
                  alpha: colors.isDark ? 0.84 : 0.82,
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: horizontalInset,
                  vertical: 5.0,
                ),
                child: LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints constraints) {
                    final double slotWidth =
                        constraints.maxWidth / items.length;
                    return Stack(
                      clipBehavior: Clip.none,
                      children: <Widget>[
                        AnimatedPositionedDirectional(
                          duration: slideDuration,
                          curve: ShioriMotion.unfurlCurve,
                          start: slotWidth * safeIndex,
                          top: 0.0,
                          bottom: 0.0,
                          width: slotWidth,
                          child: _ShioriGoldenAuraPill(colors: colors),
                        ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            for (int i = 0; i < items.length; i++)
                              Expanded(
                                child: _ShioriDockTile(
                                  item: items[i],
                                  selected: i == safeIndex,
                                  compact: compact,
                                  onTap: () => onChanged(i),
                                ),
                              ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ShioriGoldenAuraPill extends StatelessWidget {
  const _ShioriGoldenAuraPill({required this.colors});

  final ShioriColorScheme colors;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: ShioriRadius.pillBorder,
        gradient: RadialGradient(
          center: Alignment.center,
          radius: 0.95,
          colors: <Color>[
            colors.auraGold.withValues(alpha: colors.isDark ? 0.42 : 0.46),
            colors.goldContainer.withValues(alpha: colors.isDark ? 0.72 : 0.68),
            colors.goldContainer.withValues(alpha: 0.35),
          ],
        ),
        border: Border.all(
          color: colors.borderGoldHover.withValues(alpha: 0.65),
          width: 1.0,
        ),
        boxShadow: ShioriShadows.goldBloom(colors, intensity: 0.55),
      ),
      child: const SizedBox.expand(),
    );
  }
}

class _ShioriDockTile extends StatefulWidget {
  const _ShioriDockTile({
    required this.item,
    required this.selected,
    required this.compact,
    required this.onTap,
  });

  final ShioriNavItem item;
  final bool selected;
  final bool compact;
  final VoidCallback onTap;

  @override
  State<_ShioriDockTile> createState() => _ShioriDockTileState();
}

class _ShioriDockTileState extends State<_ShioriDockTile> {
  bool _hovered = false;
  bool _focused = false;

  String? get _resolvedBadge {
    final String? text = widget.item.badgeText;
    if (text != null && text.isNotEmpty) {
      return text;
    }
    final int? count = widget.item.badgeCount;
    if (count != null && count > 0) {
      return count > 99 ? '99+' : '$count';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final ShioriThemeData theme = ShioriTheme.of(context);
    final ShioriColorScheme colors = theme.colorScheme;
    final bool selected = widget.selected;
    final Duration colorDuration = ShioriMotion.resolveDuration(
      context,
      ShioriMotion.gentleDuration,
    );
    final ShioriGlyph effectiveGlyph = selected
        ? (widget.item.selectedGlyph ?? widget.item.glyph)
        : widget.item.glyph;
    final Color glyphColor = selected
        ? (colors.isDark ? colors.gold : colors.primary)
        : (_hovered ? colors.ink : colors.inkMuted);
    final String? badge = _resolvedBadge;

    final Widget glyphWidget = Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: <Widget>[
        AnimatedScale(
          scale: selected ? 1.08 : (_hovered ? 1.04 : 1.0),
          duration: ShioriMotion.resolveDuration(
            context,
            const Duration(milliseconds: 280),
          ),
          curve: ShioriMotion.bloomCurve,
          child: selected
              ? ShioriAnimatedGlyph(
                  effectiveGlyph,
                  size: widget.compact ? 22.0 : 20.0,
                  color: glyphColor,
                  accentColor: colors.gold.withValues(alpha: 0.78),
                  stamenColor: colors.gold,
                  duration: ShioriMotion.resolveDuration(
                    context,
                    const Duration(milliseconds: 600),
                  ),
                  curve: ShioriMotion.unfurlCurve,
                  triggerKey: true,
                )
              : ShioriGlyphIcon(
                  effectiveGlyph,
                  size: widget.compact ? 22.0 : 20.0,
                  color: glyphColor,
                  accentColor: glyphColor.withValues(alpha: 0.65),
                  stamenColor: colors.gold.withValues(alpha: 0.8),
                ),
        ),
        if (badge != null)
          PositionedDirectional(
            top: -5.0,
            end: -10.0,
            child: _ShioriNavBadge(text: badge),
          ),
      ],
    );

    final Widget content = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        glyphWidget,
        if (!widget.compact) ...<Widget>[
          const SizedBox(height: 3.0),
          AnimatedDefaultTextStyle(
            duration: colorDuration,
            curve: ShioriMotion.gentleCurve,
            style: theme.typography.label.copyWith(
              fontSize: 11.0,
              height: 1.15,
              letterSpacing: 0.6,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected ? colors.ink : (_hovered ? colors.ink : colors.inkMuted),
            ),
            child: Text(
              widget.item.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ],
    );

    return Semantics(
      button: true,
      selected: selected,
      label: widget.item.semanticLabel ?? widget.item.label,
      excludeSemantics: true,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowHoverHighlight: (bool value) {
          if (_hovered != value) setState(() => _hovered = value);
        },
        onShowFocusHighlight: (bool value) {
          if (_focused != value) setState(() => _focused = value);
        },
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (ActivateIntent intent) {
              widget.onTap();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: colorDuration,
            curve: ShioriMotion.gentleCurve,
            decoration: BoxDecoration(
              borderRadius: ShioriRadius.pillBorder,
              color: !selected && _hovered
                  ? colors.auraGold.withValues(alpha: 0.14)
                  : const Color(0x00000000),
              border: _focused
                  ? Border.all(color: colors.borderGoldHover, width: 1.2)
                  : null,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 6.0),
            child: Center(child: content),
          ),
        ),
      ),
    );
  }
}

class _ShioriNavBadge extends StatelessWidget {
  const _ShioriNavBadge({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final ShioriThemeData theme = ShioriTheme.of(context);
    final ShioriColorScheme colors = theme.colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.error,
        borderRadius: ShioriRadius.pillBorder,
        border: Border.all(color: colors.surfaceElevated, width: 1.0),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5.0, vertical: 1.0),
        child: Text(
          text,
          maxLines: 1,
          style: theme.typography.label.copyWith(
            fontSize: 9.5,
            height: 1.1,
            letterSpacing: 0.2,
            fontWeight: FontWeight.w700,
            color: colors.onError,
          ),
        ),
      ),
    );
  }
}

class _ShioriDoubleCapsuleRimPainter extends CustomPainter {
  const _ShioriDoubleCapsuleRimPainter({
    required this.outerColor,
    required this.innerColor,
  });

  final Color outerColor;
  final Color innerColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final RRect outer = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(size.height * 0.5),
    ).deflate(0.75);
    final RRect inner = outer.deflate(3.0);

    canvas.drawRRect(
      outer,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.25
        ..color = outerColor,
    );
    canvas.drawRRect(
      inner,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.65
        ..color = innerColor,
    );
  }

  @override
  bool shouldRepaint(covariant _ShioriDoubleCapsuleRimPainter oldDelegate) {
    return oldDelegate.outerColor != outerColor ||
        oldDelegate.innerColor != innerColor;
  }
}
