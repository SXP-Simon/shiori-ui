import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../theme/nouveau_theme.dart';
import 'nouveau_drag_scroll.dart';

/// The sliding glass inset shared by navigation and segmented controls.
/// It paints behind the press targets, leaving the full slot interactive.
///
/// When [progress] is supplied (for example from a `NouveauPagerController`),
/// the glass inset tracks the continuous fractional page position 1:1 with the
/// user's finger instead of snapping only on discrete integer indices.
class PrismSelectionStrip extends StatelessWidget {
  const PrismSelectionStrip({
    super.key,
    required this.index,
    required this.children,
    required this.radius,
    this.progress,
    this.vertical = false,
    this.inset = EdgeInsets.zero,
  });

  final int index;
  final List<Widget> children;
  final BorderRadius radius;
  final ValueListenable<double>? progress;
  final bool vertical;
  final EdgeInsets inset;

  @override
  Widget build(BuildContext context) {
    final axis = vertical ? Axis.vertical : Axis.horizontal;
    final strip = Stack(
      fit: StackFit.expand,
      children: [
        if (index >= 0)
          progress != null
              ? ValueListenableBuilder<double>(
                  valueListenable: progress!,
                  builder: (context, value, _) =>
                      _indicator(context, continuous: value),
                )
              : _indicator(context),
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

  Widget _indicator(BuildContext context, {double? continuous}) {
    final palette = context.nouveau;
    final count = children.length;
    final activePos = continuous != null
        ? continuous.clamp(0.0, (count - 1).clamp(0, count).toDouble())
        : index.toDouble();
    final position = count > 1 ? 2.0 * activePos / (count - 1) - 1 : 0.0;
    final dark = palette.brightness == Brightness.dark;
    final pill = FractionallySizedBox(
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
    );
    final alignment = vertical
        ? AlignmentDirectional(0, position)
        : AlignmentDirectional(position, 0);
    if (continuous != null || MediaQuery.disableAnimationsOf(context)) {
      return Align(alignment: alignment, child: pill);
    }
    return AnimatedAlign(
      alignment: alignment,
      duration: NouveauMotion.quick,
      curve: NouveauMotion.curve,
      child: pill,
    );
  }
}
