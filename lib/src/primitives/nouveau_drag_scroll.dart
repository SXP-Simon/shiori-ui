import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

/// Extends touch dragging to a mouse for horizontal shelves and page views.
/// Keep this local to the strip so text selection and vertical scrollbars
/// elsewhere in a desktop window retain their platform behavior.
class NouveauDragScroll extends StatelessWidget {
  const NouveauDragScroll({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final behavior = ScrollConfiguration.of(context);
    return ScrollConfiguration(
      behavior: behavior.copyWith(
        dragDevices: {...behavior.dragDevices, PointerDeviceKind.mouse},
        scrollbars: false,
      ),
      child: child,
    );
  }
}
