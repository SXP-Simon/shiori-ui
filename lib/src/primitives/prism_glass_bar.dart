import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/nouveau_theme.dart';
import 'prism_press.dart';
import 'prism_selection.dart';

class PrismGlassSurface extends StatelessWidget {
  static const _borderExtent = 1.0;

  const PrismGlassSurface({
    super.key,
    required this.child,
    this.borderRadius,
    this.padding,
    this.blur = 22,
  });

  final Widget child;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry? padding;
  final double blur;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final radius = borderRadius ?? BorderRadius.circular(28);

    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: palette.shadowColor,
            blurStyle: BlurStyle.outer,
            blurRadius: 18,
            spreadRadius: -3,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              color: palette.glassFill,
              borderRadius: radius,
              border: Border.all(
                color: palette.glassBorder,
                width: _borderExtent,
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Floating mobile and tablet navigation, or a labelled rail inside a sidebar.
class PrismGlassDock extends StatelessWidget {
  static const _inset = 5.0;
  static const _rowHeight = 54.0;

  /// Total height of the horizontal dock, including the glass border.
  /// For a page in the adaptive shell, use the shell's `bottomInsetOf`
  /// instead to also account for placement and the system safe area.
  static const horizontalExtent =
      _rowHeight + 2 * (_inset + PrismGlassSurface._borderExtent);

  const PrismGlassDock({
    super.key,
    required this.selectedIndex,
    required this.onSelect,
    required this.icons,
    this.labels = const <String>[],
    this.vertical = false,
    this.expanded = false,
    this.onReselect,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelect;

  /// Optional callback invoked when the user taps the already-active tab.
  final ValueChanged<int>? onReselect;

  final List<IconData> icons;
  final List<String> labels;
  final bool vertical;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    if (icons.isEmpty) return const SizedBox.shrink();
    final palette = context.nouveau;
    final scheme = palette.scheme;
    final count = icons.length;
    final current = selectedIndex.clamp(0, count - 1);
    final rail = vertical && expanded;
    final radius = BorderRadius.circular(rail ? 16 : 24);

    Widget item(int i) {
      final active = i == current;
      final label = i < labels.length ? labels[i] : '';
      final color = active ? palette.accentInk : scheme.onSurfaceVariant;
      final tooltip = label.isNotEmpty
          ? label
          : MaterialLocalizations.of(
              context,
            ).tabLabel(tabIndex: i + 1, tabCount: count);
      final icon = Icon(
        icons[i],
        size: rail ? 21 : 22,
        color: color,
        semanticLabel: label.isEmpty ? tooltip : null,
      );
      final text = Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: color,
          fontSize: rail ? 16 : 11.5,
          height: 1.15,
          fontWeight: active ? FontWeight.w700 : FontWeight.w500,
        ),
      );
      return Tooltip(
        message: tooltip,
        excludeFromSemantics: true,
        child: PrismPress(
          onTap: () {
            if (active) {
              if (onReselect != null) {
                HapticFeedback.selectionClick();
                onReselect!(i);
              }
              return;
            }
            HapticFeedback.selectionClick();
            onSelect(i);
          },
          selected: active,
          scaleDown: 0.95,
          borderRadius: radius,
          child: rail
              ? Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Row(
                    children: [
                      icon,
                      const SizedBox(width: 14),
                      Expanded(child: text),
                    ],
                  ),
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    icon,
                    if (label.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Flexible(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: FittedBox(fit: BoxFit.scaleDown, child: text),
                        ),
                      ),
                    ],
                  ],
                ),
        ),
      );
    }

    final strip = PrismSelectionStrip(
      index: current,
      radius: radius,
      vertical: vertical,
      inset: EdgeInsets.symmetric(vertical: rail ? 4 : 0),
      children: List.generate(count, item),
    );
    if (rail) return SizedBox(width: 160, height: count * 56.0, child: strip);
    return PrismGlassSurface(
      borderRadius: BorderRadius.circular(32),
      padding: const EdgeInsets.all(_inset),
      blur: 20,
      child: SizedBox(
        width: vertical ? 60 : count * 72.0,
        height: vertical ? count * 60.0 : _rowHeight,
        child: strip,
      ),
    );
  }
}

/// Frosted circular icon button extracted from AnimeDetailScreen.
class NouveauGlassCircleButton extends StatelessWidget {
  const NouveauGlassCircleButton({
    super.key,
    required this.icon,
    required this.onTap,
    required this.tooltip,
    this.iconColor,
    this.size = 20,
    this.padding = const EdgeInsets.all(9),
  });

  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;
  final Color? iconColor;
  final double size;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final scheme = context.nouveau.scheme;
    return Tooltip(
      message: tooltip,
      child: PrismPress(
        onTap: onTap,
        scaleDown: 0.92,
        borderRadius: BorderRadius.circular(999),
        child: PrismGlassSurface(
          borderRadius: BorderRadius.circular(999),
          padding: padding,
          blur: 18,
          child: Icon(icon, size: size, color: iconColor ?? scheme.onSurface),
        ),
      ),
    );
  }
}
