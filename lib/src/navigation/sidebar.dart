import 'package:flutter/widgets.dart';

import '../glyphs/glyphs_barrel.dart';
import '../shapes/shapes_barrel.dart';
import '../theme/theme_barrel.dart';

/// Entry descriptor rendered inside [ShioriSidebar].
@immutable
class ShioriSidebarItem {
  /// Creates a conservatory sidebar item.
  const ShioriSidebarItem({
    required this.label,
    required this.glyph,
    this.section,
    this.badgeText,
    this.onTap,
    this.semanticLabel,
  });

  /// Display title of the destination.
  final String label;

  /// Botanical icon drawn beside the label.
  final ShioriGlyph glyph;

  /// Optional rubric section title grouping consecutive items.
  final String? section;

  /// Optional trailing badge pill copy.
  final String? badgeText;

  /// Optional item-specific activation callback.
  final VoidCallback? onTap;

  /// Optional screen-reader label overriding [label].
  final String? semanticLabel;
}

/// Vertical conservatory navigation rail with an arched brand crest header,
/// sinusoidal section rubrics, gilded active capsule with a sprouting leaf
/// accent, hover blooms, and a pinned footer slot.
class ShioriSidebar extends StatelessWidget {
  /// Creates a vertical Art Nouveau sidebar.
  const ShioriSidebar({
    super.key,
    required this.items,
    this.selectedIndex = 0,
    this.onSelected,
    this.header,
    this.footer,
    this.width = 264.0,
    this.backgroundColor,
  });

  /// Navigation entries shown in the scrollable rail body.
  final List<ShioriSidebarItem> items;

  /// Currently active entry index.
  final int selectedIndex;

  /// Callback invoked when an entry is activated.
  final ValueChanged<int>? onSelected;

  /// Optional brand crest widget framed beneath an arched gilded crown.
  final Widget? header;

  /// Optional footer slot pinned below the scrollable navigation list.
  final Widget? footer;

  /// Fixed horizontal width of the rail.
  final double width;

  /// Optional override for the conservatory rail background surface.
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final ShioriThemeData theme = ShioriTheme.of(context);
    final ShioriColorScheme colors = theme.colorScheme;
    final EdgeInsets safePadding = MediaQuery.paddingOf(context);
    final Color surfaceColor = backgroundColor ?? colors.surface;

    final List<Widget> entries = <Widget>[];
    String? lastSection;
    for (int i = 0; i < items.length; i++) {
      final ShioriSidebarItem item = items[i];
      if (item.section != null && item.section != lastSection) {
        entries.add(
          _ShioriSidebarSectionHeader(
            title: item.section!,
            topSpacing: entries.isEmpty ? ShioriSpacing.xs : ShioriSpacing.lg,
          ),
        );
        lastSection = item.section;
      }
      entries.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 6.0),
          child: _ShioriSidebarTile(
            item: item,
            selected: i == selectedIndex,
            onTap: () {
              item.onTap?.call();
              onSelected?.call(i);
            },
          ),
        ),
      );
    }

    return SizedBox(
      width: width,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: surfaceColor,
          border: BorderDirectional(
            end: BorderSide(color: colors.borderGold, width: 1.0),
          ),
        ),
        child: CustomPaint(
          foregroundPainter: _ShioriSidebarDoubleEdgePainter(
            innerRuleColor: colors.primary.withValues(alpha: 0.06),
            textDirection: Directionality.maybeOf(context) ?? TextDirection.ltr,
          ),
          child: Padding(
            padding: EdgeInsets.only(
              top: safePadding.top,
              bottom: safePadding.bottom,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (header != null) _ShioriSidebarHeaderCrest(child: header!),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: ShioriSpacing.md,
                      vertical: ShioriSpacing.md,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: entries,
                    ),
                  ),
                ),
                if (footer != null) ...<Widget>[
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: ShioriSpacing.md,
                    ),
                    child: SizedBox(
                      height: 10.0,
                      child: CustomPaint(
                        painter: _ShioriTinyWaveRulePainter(
                          color: colors.borderGold,
                          amplitude: 2.2,
                          wavelength: 72.0,
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      ShioriSpacing.md,
                      ShioriSpacing.sm,
                      ShioriSpacing.md,
                      ShioriSpacing.md,
                    ),
                    child: footer!,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ShioriSidebarHeaderCrest extends StatelessWidget {
  const _ShioriSidebarHeaderCrest({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ShioriColorScheme colors = ShioriTheme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        ShioriSpacing.md,
        ShioriSpacing.md,
        ShioriSpacing.md,
        ShioriSpacing.xs,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          DecoratedBox(
            decoration: ShapeDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[
                  colors.primaryContainer.withValues(
                    alpha: colors.isDark ? 0.34 : 0.48,
                  ),
                  colors.surfaceElevated,
                ],
              ),
              shape: ShioriArchBorder(
                side: BorderSide(color: colors.borderGold, width: 1.0),
                archHeightRatio: 0.34,
                bottomRadius: 16.0,
                ruleInset: 3.5,
                showSpandrels: false,
                showCornerBuds: true,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                ShioriSpacing.md,
                ShioriSpacing.lg,
                ShioriSpacing.md,
                ShioriSpacing.md,
              ),
              child: child,
            ),
          ),
          const SizedBox(height: ShioriSpacing.sm),
          SizedBox(
            height: 10.0,
            child: CustomPaint(
              painter: _ShioriTinyWaveRulePainter(
                color: colors.borderGold,
                amplitude: 2.4,
                wavelength: 68.0,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ShioriSidebarSectionHeader extends StatelessWidget {
  const _ShioriSidebarSectionHeader({
    required this.title,
    required this.topSpacing,
  });

  final String title;
  final double topSpacing;

  @override
  Widget build(BuildContext context) {
    final ShioriThemeData theme = ShioriTheme.of(context);
    final ShioriColorScheme colors = theme.colorScheme;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        ShioriSpacing.sm,
        topSpacing,
        ShioriSpacing.sm,
        ShioriSpacing.sm,
      ),
      child: Row(
        children: <Widget>[
          Text(
            title.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.typography.rubric.copyWith(
              color: colors.inkMuted,
              fontSize: 11.0,
              letterSpacing: 1.8,
            ),
          ),
          const SizedBox(width: ShioriSpacing.sm),
          Expanded(
            child: SizedBox(
              height: 8.0,
              child: CustomPaint(
                painter: _ShioriTinyWaveRulePainter(
                  color: colors.borderGold,
                  amplitude: 2.0,
                  wavelength: 44.0,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ShioriSidebarTile extends StatefulWidget {
  const _ShioriSidebarTile({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final ShioriSidebarItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_ShioriSidebarTile> createState() => _ShioriSidebarTileState();
}

class _ShioriSidebarTileState extends State<_ShioriSidebarTile> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final ShioriThemeData theme = ShioriTheme.of(context);
    final ShioriColorScheme colors = theme.colorScheme;
    final bool selected = widget.selected;
    final Duration duration = ShioriMotion.resolveDuration(
      context,
      ShioriMotion.unfurlDuration,
    );
    final Duration hoverDuration = ShioriMotion.resolveDuration(
      context,
      const Duration(milliseconds: 240),
    );

    final Color bgColor = selected
        ? colors.primaryContainer
        : (_hovered
              ? colors.primary.withValues(alpha: 0.06)
              : const Color(0x00000000));
    final Color borderColor = selected
        ? colors.primary.withValues(alpha: 0.28)
        : (_focused
              ? colors.primary.withValues(alpha: 0.48)
              : (_hovered ? colors.borderGold : const Color(0x00000000)));
    final Color iconColor = selected
        ? colors.primary
        : (_hovered ? colors.ink : colors.inkMuted);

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
            duration: selected ? duration : hoverDuration,
            curve: ShioriMotion.unfurlCurve,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: ShioriRadius.pillBorder,
              border: Border.all(color: borderColor, width: 1.0),
              boxShadow: selected
                  ? ShioriShadows.goldBloom(
                      colors,
                      intensity: colors.isDark ? 0.24 : 0.16,
                    )
                  : const <BoxShadow>[],
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: 14.0,
              vertical: 11.0,
            ),
            child: Row(
              children: <Widget>[
                AnimatedContainer(
                  duration: duration,
                  curve: ShioriMotion.unfurlCurve,
                  width: selected ? 14.0 : 0.0,
                  height: 14.0,
                  clipBehavior: Clip.none,
                  child: AnimatedOpacity(
                    duration: duration,
                    curve: ShioriMotion.bloomCurve,
                    opacity: selected ? 1.0 : 0.0,
                    child: CustomPaint(
                      painter: _ShioriSproutingLeafPainter(
                        leafColor: colors.primary,
                        veinColor: colors.gold,
                      ),
                    ),
                  ),
                ),
                AnimatedContainer(
                  duration: duration,
                  curve: ShioriMotion.unfurlCurve,
                  width: selected ? 6.0 : 0.0,
                ),
                ShioriGlyphIcon(
                  widget.item.glyph,
                  size: 19.0,
                  color: iconColor,
                  accentColor: selected
                      ? colors.primary.withValues(alpha: 0.68)
                      : iconColor.withValues(alpha: 0.65),
                  stamenColor: colors.gold,
                ),
                const SizedBox(width: 12.0),
                Expanded(
                  child: Text(
                    widget.item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.typography.bodySm.copyWith(
                      fontSize: 14.5,
                      height: 1.25,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected
                          ? colors.onPrimaryContainer
                          : (_hovered ? colors.ink : colors.inkMuted),
                    ),
                  ),
                ),
                if (widget.item.badgeText != null &&
                    widget.item.badgeText!.isNotEmpty) ...<Widget>[
                  const SizedBox(width: ShioriSpacing.sm),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.wisteriaContainer,
                      borderRadius: ShioriRadius.pillBorder,
                      border: Border.all(
                        color: colors.wisteria.withValues(alpha: 0.24),
                        width: 0.8,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8.0,
                        vertical: 2.0,
                      ),
                      child: Text(
                        widget.item.badgeText!,
                        maxLines: 1,
                        style: theme.typography.label.copyWith(
                          fontSize: 10.5,
                          height: 1.15,
                          letterSpacing: 0.4,
                          color: shioriEnsureContrast(
                            colors.isDark ? colors.wisteria : colors.ink,
                            colors.wisteriaContainer,
                            minContrast: 4.5,
                            preferLighter: colors.isDark,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ShioriSproutingLeafPainter extends CustomPainter {
  const _ShioriSproutingLeafPainter({
    required this.leafColor,
    required this.veinColor,
  });

  final Color leafColor;
  final Color veinColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < 2.0 || size.height < 2.0) return;
    final Offset base = Offset(1.0, size.height - 2.0);
    final Offset tip = Offset(size.width - 1.0, 2.0);
    final Path leaf = buildNouveauLeafPath(
      base: base,
      tip: tip,
      widthFactor: 0.56,
      curveOffset: 0.16,
    );

    canvas.drawPath(leaf, Paint()..color = leafColor);
    canvas.drawLine(
      base,
      Offset.lerp(base, tip, 0.72)!,
      Paint()
        ..color = veinColor.withValues(alpha: 0.85)
        ..strokeWidth = 0.9
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _ShioriSproutingLeafPainter oldDelegate) {
    return oldDelegate.leafColor != leafColor ||
        oldDelegate.veinColor != veinColor;
  }
}

class _ShioriTinyWaveRulePainter extends CustomPainter {
  const _ShioriTinyWaveRulePainter({
    required this.color,
    required this.amplitude,
    required this.wavelength,
  });

  final Color color;
  final double amplitude;
  final double wavelength;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final Path wave = buildSinusoidalVinePath(
      width: size.width,
      centerY: size.height * 0.5,
      amplitude: amplitude,
      wavelength: wavelength,
    );
    canvas.drawPath(
      wave,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.95
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant _ShioriTinyWaveRulePainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.amplitude != amplitude ||
        oldDelegate.wavelength != wavelength;
  }
}

class _ShioriSidebarDoubleEdgePainter extends CustomPainter {
  const _ShioriSidebarDoubleEdgePainter({
    required this.innerRuleColor,
    required this.textDirection,
  });

  final Color innerRuleColor;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final double x = textDirection == TextDirection.rtl
        ? 4.0
        : size.width - 4.0;
    canvas.drawLine(
      Offset(x, 0.0),
      Offset(x, size.height),
      Paint()
        ..color = innerRuleColor
        ..strokeWidth = 0.65,
    );
  }

  @override
  bool shouldRepaint(covariant _ShioriSidebarDoubleEdgePainter oldDelegate) {
    return oldDelegate.innerRuleColor != innerRuleColor ||
        oldDelegate.textDirection != textDirection;
  }
}
