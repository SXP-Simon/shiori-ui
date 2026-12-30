import 'package:flutter/material.dart';

import '../primitives/prism_glass_bar.dart';
import '../theme/nouveau_theme.dart';

/// Keeps tab state when switching between a compact dock and a desktop rail.
/// Pass [railHeader] to expand the rail on large displays.
class NouveauAdaptiveShell extends StatelessWidget {
  const NouveauAdaptiveShell({
    super.key,
    required this.selectedIndex,
    required this.onSelect,
    required this.pages,
    required this.icons,
    this.labels = const <String>[],
    this.wideBreakpoint = 840,
    this.wideContentLeftPadding = 86,
    this.dockLeftInset = 16,
    this.dockBottomInset = 14,
    this.railHeader,
    this.railDecoration,
    this.onReselect,
  });

  static const double railBreakpoint = 1100;
  static const double _railWidth = 188;

  /// The portion of a page covered by the bottom dock and system safe area.
  ///
  /// Use this as the reserved bottom space for an empty state or add it to a
  /// list's own end padding. The value tracks the actual shell constraints,
  /// including custom breakpoints. Outside the shell and on a side rail,
  /// only the remaining safe area applies. A keyboard already consumes its
  /// own space in the active page.
  static double bottomInsetOf(BuildContext context) {
    final dock = context.dependOnInheritedWidgetOfExactType<_DockInset>();
    return (dock?.extent ?? 0) + MediaQuery.paddingOf(context).bottom;
  }

  /// End padding for vertical lists and grids, including room above the dock.
  /// Use [bottomInsetOf] alone for surfaces with their own end spacing, such
  /// as a full-page empty state.
  static double scrollPaddingOf(BuildContext context) =>
      bottomInsetOf(context) + 24;

  final int selectedIndex;
  final ValueChanged<int> onSelect;

  /// Optional callback invoked when the user taps the already-active tab
  /// (useful for scrolling the active page back to top).
  final ValueChanged<int>? onReselect;

  final List<Widget> pages;
  final List<IconData> icons;
  final List<String> labels;
  final double wideBreakpoint;
  final double wideContentLeftPadding;
  final double dockLeftInset;
  final double dockBottomInset;
  final Widget? railHeader;
  final Widget? railDecoration;

  @override
  Widget build(BuildContext context) {
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : NouveauMotion.quick;
    final safeIndex = pages.isEmpty
        ? 0
        : selectedIndex.clamp(0, pages.length - 1);
    final palette = context.nouveau;
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;

    return Scaffold(
      // Resize only the visible page. The keyboard in a search field should
      // not shrink or reset the scroll positions of the other tabs.
      resizeToAvoidBottomInset: false,
      extendBody: true,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= wideBreakpoint;
          final visibleHeight = constraints.maxHeight - keyboardInset;
          final bottomDock = !wide && icons.isNotEmpty;
          final expanded =
              wide &&
              railHeader != null &&
              constraints.maxWidth >= railBreakpoint;
          final dock = PrismGlassDock(
            selectedIndex: safeIndex,
            onSelect: onSelect,
            onReselect: onReselect,
            icons: icons,
            labels: labels,
            vertical: wide,
            expanded: expanded,
          );

          return Stack(
            fit: StackFit.expand,
            children: [
              Padding(
                padding: EdgeInsets.only(
                  left: expanded
                      ? _railWidth
                      : wide
                      ? wideContentLeftPadding
                      : 0,
                ),
                child: IndexedStack(
                  index: pages.isEmpty ? null : safeIndex,
                  children: List.generate(pages.length, (index) {
                    final active = index == safeIndex;
                    // The keyboard affects only the active page. Hidden pages
                    // keep their scroll geometry until the user returns.
                    final reserveDock =
                        bottomDock && (!active || keyboardInset == 0);
                    return ExcludeFocus(
                      excluding: !active,
                      child: TickerMode(
                        enabled: active,
                        child: AnimatedSlide(
                          offset: active ? Offset.zero : const Offset(0, 0.012),
                          duration: duration,
                          curve: NouveauMotion.curve,
                          child: Padding(
                            padding: EdgeInsets.only(
                              bottom: active ? keyboardInset : 0,
                            ),
                            child: MediaQuery.removeViewInsets(
                              context: context,
                              removeBottom: true,
                              child: _DockInset(
                                extent: reserveDock
                                    ? dockBottomInset +
                                          PrismGlassDock.horizontalExtent
                                    : 0,
                                child: pages[index],
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
              if (expanded)
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: keyboardInset,
                  width: _railWidth,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: palette.scheme.surfaceContainerLow,
                      border: Border(
                        right: BorderSide(color: palette.hairline),
                      ),
                    ),
                    child: SafeArea(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (visibleHeight >= 220)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(
                                24,
                                30,
                                20,
                                34,
                              ),
                              child: railHeader!,
                            ),
                          Expanded(
                            child: SingleChildScrollView(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                              ),
                              child: dock,
                            ),
                          ),
                          if (railDecoration != null &&
                              visibleHeight > 200 + icons.length * 56)
                            SizedBox(
                              height: (visibleHeight - 120 - icons.length * 56)
                                  .clamp(0.0, 220.0),
                              child: IgnorePointer(
                                child: ClipRect(child: railDecoration),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                )
              else if (wide)
                Positioned(
                  left: dockLeftInset,
                  top: 12,
                  bottom: 12 + keyboardInset,
                  child: SafeArea(child: Center(child: dock)),
                )
              else if (bottomDock && keyboardInset == 0)
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: dockBottomInset,
                  child: SafeArea(top: false, child: Center(child: dock)),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _DockInset extends InheritedWidget {
  const _DockInset({required this.extent, required super.child});

  final double extent;

  @override
  bool updateShouldNotify(_DockInset oldWidget) => oldWidget.extent != extent;
}
