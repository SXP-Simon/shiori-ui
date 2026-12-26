import 'package:flutter/material.dart';

import '../theme/nouveau_theme.dart';
import 'nouveau_drag_scroll.dart';

/// The sliding glass inset shared by navigation and segmented controls.
/// It paints behind the press targets, leaving the full slot interactive.
class PrismSelectionStrip extends StatelessWidget {
  const PrismSelectionStrip({
    super.key,
    required this.index,
    required this.children,
    required this.radius,
    this.vertical = false,
    this.inset = EdgeInsets.zero,
  });

  final int index;
  final List<Widget> children;
  final BorderRadius radius;
  final bool vertical;
  final EdgeInsets inset;

  @override
  Widget build(BuildContext context) {
    final axis = vertical ? Axis.vertical : Axis.horizontal;
    final strip = Stack(
      fit: StackFit.expand,
      children: [
        if (index >= 0) _indicator(context),
        Flex(
          direction: axis,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [for (final child in children) Expanded(child: child)],
        ),
      ],
    );
    return LayoutBuilder(
      builder: (context, bounds) {
        // Preserve independent press targets even with a keyboard open.
        final available = vertical ? bounds.maxHeight : bounds.maxWidth;
        final minimum = children.length * kMinInteractiveDimension;
        if (available >= minimum) return strip;
        return NouveauDragScroll(
          child: SingleChildScrollView(
            primary: false,
            scrollDirection: axis,
            child: SizedBox(
              width: vertical ? null : minimum,
              height: vertical ? minimum : null,
              child: strip,
            ),
          ),
        );
      },
    );
  }

  Widget _indicator(BuildContext context) {
    final palette = context.nouveau;
    final count = children.length;
    final position = count > 1 ? 2.0 * index / (count - 1) - 1 : 0.0;
    final dark = palette.brightness == Brightness.dark;
    return AnimatedAlign(
      alignment: vertical
          ? AlignmentDirectional(0, position)
          : AlignmentDirectional(position, 0),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : NouveauMotion.quick,
      curve: NouveauMotion.curve,
      child: FractionallySizedBox(
        widthFactor: vertical ? 1 : 1 / count,
        heightFactor: vertical ? 1 / count : 1,
        child: Padding(
          padding: inset,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(color: palette.accentStroke),
              // Catch the light at the top edge in either brightness.
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: dark
                    ? [palette.accentHighlight, palette.accentFill]
                    : [palette.accentFill, palette.accentHighlight],
              ),
              boxShadow: [
                BoxShadow(
                  color: palette.shadowColor,
                  blurStyle: BlurStyle.outer,
                  blurRadius: 6,
                  spreadRadius: -2,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
