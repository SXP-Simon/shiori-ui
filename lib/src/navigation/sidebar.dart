import 'package:flutter/widgets.dart';

import '../glyphs/glyphs_barrel.dart';
import '../theme/theme_barrel.dart';

/// Entry descriptor rendered inside [ShioriSidebar].
@immutable
class ShioriSidebarItem {
  /// Creates a sidebar navigation item.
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

/// Vertical navigation rail with calm `1px` architectural hairlines, tracked
/// section rubrics, a sleek `12px`-radius active tile with a luminous leading
/// indicator bar, and a pinned footer slot.
class ShioriSidebar extends StatelessWidget {
  /// Creates a vertical Shiori sidebar.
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

  /// Optional header widget rendered above a straight `1px` hairline.
  final Widget? header;

  /// Optional footer slot pinned beneath a straight `1px` hairline.
  final Widget? footer;

  /// Fixed horizontal width of the rail.
  final double width;

  /// Optional override for the rail background surface.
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
          padding: const EdgeInsets.only(bottom: 4.0),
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
        child: Padding(
          padding: EdgeInsets.only(
            top: safePadding.top,
            bottom: safePadding.bottom,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (header != null) ...<Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    ShioriSpacing.lg,
                    ShioriSpacing.lg,
                    ShioriSpacing.lg,
                    ShioriSpacing.md,
                  ),
                  child: header!,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: ShioriSpacing.md,
                  ),
                  child: SizedBox(
                    height: 1.0,
                    child: ColoredBox(color: colors.borderGold),
                  ),
                ),
              ],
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
                    height: 1.0,
                    child: ColoredBox(color: colors.borderGold),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    ShioriSpacing.md,
                    ShioriSpacing.md,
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
        12.0,
        topSpacing,
        12.0,
        ShioriSpacing.sm,
      ),
      child: Text(
        title.toUpperCase(),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.typography.rubric.copyWith(
          color: colors.inkMuted,
          fontSize: 11.0,
          letterSpacing: 1.8,
        ),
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

  static const BorderRadius _tileRadius = BorderRadius.all(
    Radius.circular(12.0),
  );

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
      const Duration(milliseconds: 220),
    );

    final Color activeBg = colors.isDark
        ? colors.primary.withValues(alpha: 0.11)
        : colors.primaryContainer.withValues(alpha: 0.65);
    final Color bgColor = selected
        ? activeBg
        : (_hovered
              ? colors.primary.withValues(alpha: 0.05)
              : const Color(0x00000000));
    final Color iconColor = selected
        ? colors.primary
        : (_hovered ? colors.ink : colors.inkMuted);
    final Color textColor = selected
        ? (colors.isDark ? colors.ink : colors.onPrimaryContainer)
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
              borderRadius: _tileRadius,
              border: _focused
                  ? Border.all(
                      color: colors.primary.withValues(alpha: 0.45),
                      width: 1.0,
                    )
                  : null,
            ),
            child: Stack(
              alignment: AlignmentDirectional.centerStart,
              children: <Widget>[
                PositionedDirectional(
                  start: 0.0,
                  child: AnimatedOpacity(
                    duration: duration,
                    curve: ShioriMotion.bloomCurve,
                    opacity: selected ? 1.0 : 0.0,
                    child: AnimatedContainer(
                      duration: duration,
                      curve: ShioriMotion.unfurlCurve,
                      width: 3.0,
                      height: selected ? 16.0 : 0.0,
                      decoration: BoxDecoration(
                        color: colors.primary,
                        borderRadius: const BorderRadius.all(
                          Radius.circular(1.5),
                        ),
                        boxShadow: selected && colors.isDark
                            ? <BoxShadow>[
                                BoxShadow(
                                  color: colors.primary.withValues(alpha: 0.36),
                                  blurRadius: 8.0,
                                ),
                              ]
                            : const <BoxShadow>[],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14.0,
                    vertical: 11.0,
                  ),
                  child: Row(
                    children: <Widget>[
                      ShioriGlyphIcon(
                        widget.item.glyph,
                        size: 19.0,
                        color: iconColor,
                        accentColor: selected
                            ? colors.primary.withValues(alpha: 0.72)
                            : iconColor.withValues(alpha: 0.65),
                        stamenColor: selected
                            ? colors.primary
                            : iconColor.withValues(alpha: 0.72),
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
                            fontWeight: selected
                                ? FontWeight.w600
                                : FontWeight.w500,
                            color: textColor,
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}
