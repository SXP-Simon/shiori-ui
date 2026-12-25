import 'package:flutter/widgets.dart';
import 'package:shiori_ui/shiori_ui.dart';

/// Shared scroll padding giving comfortable clearance above the floating mobile
/// dock and generous editorial margins on desktop.
EdgeInsets atelierPagePadding(BuildContext context, double maxWidth) {
  final bool isCompact = maxWidth < 600.0;
  final bool usesDock = MediaQuery.sizeOf(context).width < 840.0;
  return EdgeInsets.fromLTRB(
    isCompact ? ShioriSpacing.md : ShioriSpacing.xl + 8.0,
    isCompact ? ShioriSpacing.lg + 4.0 : ShioriSpacing.xl + 12.0,
    isCompact ? ShioriSpacing.md : ShioriSpacing.xl + 8.0,
    usesDock ? 120.0 : ShioriSpacing.xxl + 8.0,
  );
}

/// Editorial pavilion header pairing a restrained rubric label, display serif
/// title, optional Fangsong/Cormorant subtitle, and quiet hairline rule.
class AtelierPavilionHeader extends StatelessWidget {
  const AtelierPavilionHeader({
    super.key,
    required this.rubric,
    required this.title,
    required this.subtitle,
    this.trailing,
  });

  final String rubric;
  final String title;
  final String subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final ShioriTypography text = context.shioriText;
    final ShioriColorScheme colors = context.shioriColors;

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool compact = constraints.maxWidth < 600.0;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            ShioriRubricLabel(label: rubric),
            const SizedBox(height: ShioriSpacing.sm + 4.0),
            if (compact || trailing == null) ...<Widget>[
              Text(
                title,
                style: compact
                    ? text.headingSm.copyWith(color: colors.ink)
                    : text.heading.copyWith(color: colors.ink),
              ),
              const SizedBox(height: ShioriSpacing.xs + 4.0),
              Text(
                subtitle,
                style: text.subheading.copyWith(
                  fontSize: compact ? 16.0 : 19.0,
                  color: colors.inkMuted,
                ),
              ),
              if (trailing != null) ...<Widget>[
                const SizedBox(height: ShioriSpacing.md),
                trailing!,
              ],
            ] else
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          title,
                          style: text.heading.copyWith(color: colors.ink),
                        ),
                        const SizedBox(height: ShioriSpacing.xs + 4.0),
                        Text(
                          subtitle,
                          style: text.subheading.copyWith(
                            fontSize: 19.0,
                            color: colors.inkMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: ShioriSpacing.lg),
                  trailing!,
                ],
              ),
            const SizedBox(height: ShioriSpacing.lg),
            DecoratedBox(
              decoration: BoxDecoration(color: colors.borderGold),
              child: const SizedBox(height: 1.0, width: double.infinity),
            ),
          ],
        );
      },
    );
  }
}

/// Compact titled sub-section divider inside a pavilion.
class AtelierSubHeading extends StatelessWidget {
  const AtelierSubHeading({
    super.key,
    required this.title,
    this.caption,
  });

  final String title;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final ShioriTypography text = context.shioriText;
    final ShioriColorScheme colors = context.shioriColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          title,
          style: text.title.copyWith(color: colors.ink, fontSize: 18.5),
        ),
        if (caption != null) ...<Widget>[
          const SizedBox(height: 4.0),
          Text(
            caption!,
            style: text.captionItalic.copyWith(
              color: colors.inkMuted,
              fontSize: 13.0,
            ),
          ),
        ],
      ],
    );
  }
}

/// Responsive grid laying out [children] into evenly sized columns with zero
/// `RenderFlex` overflows across desktop and narrow mobile viewports.
class AtelierResponsiveGrid extends StatelessWidget {
  const AtelierResponsiveGrid({
    super.key,
    required this.children,
    this.desktopColumns = 2,
    this.tabletColumns = 2,
    this.mobileColumns = 1,
    this.spacing = ShioriSpacing.lg,
    this.runSpacing = ShioriSpacing.lg,
    this.desktopBreakpoint = 920.0,
    this.tabletBreakpoint = 620.0,
  });

  final List<Widget> children;
  final int desktopColumns;
  final int tabletColumns;
  final int mobileColumns;
  final double spacing;
  final double runSpacing;
  final double desktopBreakpoint;
  final double tabletBreakpoint;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = constraints.maxWidth;
        final int cols = width >= desktopBreakpoint
            ? desktopColumns
            : (width >= tabletBreakpoint ? tabletColumns : mobileColumns);

        if (cols <= 1) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              for (int i = 0; i < children.length; i++) ...<Widget>[
                if (i > 0) SizedBox(height: runSpacing),
                children[i],
              ],
            ],
          );
        }

        final List<Widget> rows = <Widget>[];
        for (int i = 0; i < children.length; i += cols) {
          final List<Widget> rowItems = <Widget>[];
          for (int c = 0; c < cols; c++) {
            if (c > 0) {
              rowItems.add(SizedBox(width: spacing));
            }
            final int index = i + c;
            if (index < children.length) {
              rowItems.add(Expanded(child: children[index]));
            } else {
              rowItems.add(const Expanded(child: SizedBox.shrink()));
            }
          }
          if (rows.isNotEmpty) {
            rows.add(SizedBox(height: runSpacing));
          }
          rows.add(
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: rowItems,
            ),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: rows,
        );
      },
    );
  }
}

/// Compact pill toggle used in the frosted app bar for `中文 / EN`.
class AtelierPillToggle extends StatelessWidget {
  const AtelierPillToggle({
    super.key,
    required this.label,
    required this.onPressed,
    this.tooltip,
  });

  final String label;
  final VoidCallback onPressed;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final ShioriColorScheme colors = context.shioriColors;
    final ShioriTypography text = context.shioriText;

    final Widget pill = ShioriPressable(
      onPressed: onPressed,
      semanticLabel: tooltip ?? label,
      builder: (BuildContext context, ShioriPressableState state) {
        final double t = state.hoverProgress;
        final Color bg = Color.lerp(
          colors.surface.withValues(alpha: 0.72),
          colors.surfaceAlcove,
          t,
        )!;
        final Color border = Color.lerp(
          colors.borderGold,
          colors.borderGoldHover,
          t,
        )!;
        return DecoratedBox(
          decoration: BoxDecoration(
            color: bg,
            borderRadius: ShioriRadius.pillBorder,
            border: Border.all(color: border, width: 1.0),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 7.0),
            child: Text(
              label,
              maxLines: 1,
              softWrap: false,
              style: text.label.copyWith(
                fontSize: 12.5,
                height: 1.1,
                letterSpacing: 0.8,
                color: colors.ink,
              ),
            ),
          ),
        );
      },
    );

    if (tooltip != null && tooltip!.isNotEmpty) {
      return ShioriTooltip(message: tooltip!, preferBelow: true, child: pill);
    }
    return pill;
  }
}

/// Formats a [Color] as an uppercase `#RRGGBB` hex string.
String shioriHex(Color color) {
  final int r = (color.r * 255.0).round().clamp(0, 255);
  final int g = (color.g * 255.0).round().clamp(0, 255);
  final int b = (color.b * 255.0).round().clamp(0, 255);
  return '#'
      '${r.toRadixString(16).padLeft(2, '0')}'
      '${g.toRadixString(16).padLeft(2, '0')}'
      '${b.toRadixString(16).padLeft(2, '0')}'
          .toUpperCase();
}
