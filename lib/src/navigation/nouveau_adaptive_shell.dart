import 'package:flutter/material.dart';

import '../primitives/prism_glass_bar.dart';
import '../theme/nouveau_theme.dart';

/// Responsive shell extracted from Shiori's RootShell.
/// Displays a vertical left glass dock on wide viewports and a floating bottom
/// glass dock on narrower viewports, with animated opacity/slide transitions.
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
  });

  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final List<Widget> pages;
  final List<IconData> icons;
  final List<String> labels;
  final double wideBreakpoint;
  final double wideContentLeftPadding;
  final double dockLeftInset;
  final double dockBottomInset;

  @override
  Widget build(BuildContext context) {
    final disableMotion = MediaQuery.disableAnimationsOf(context);
    final duration = disableMotion
        ? Duration.zero
        : const Duration(milliseconds: 420);
    final safeIndex = pages.isEmpty
        ? 0
        : selectedIndex.clamp(0, pages.length - 1);

    return Scaffold(
      extendBody: true,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= wideBreakpoint;

          final content = IndexedStack(
            index: safeIndex,
            children: List<Widget>.generate(pages.length, (index) {
              final active = index == safeIndex;
              return AnimatedOpacity(
                opacity: active ? 1.0 : 0.0,
                duration: duration,
                curve: NouveauMotion.curve,
                child: AnimatedSlide(
                  offset: active ? Offset.zero : const Offset(0, 0.012),
                  duration: duration,
                  curve: NouveauMotion.curve,
                  child: pages[index],
                ),
              );
            }),
          );

          return Stack(
            fit: StackFit.expand,
            children: [
              Padding(
                padding: EdgeInsets.only(
                  left: isWide ? wideContentLeftPadding : 0,
                ),
                child: content,
              ),
              if (isWide)
                Positioned(
                  left: dockLeftInset,
                  top: 0,
                  bottom: 0,
                  child: SafeArea(
                    child: Center(
                      child: PrismGlassDock(
                        selectedIndex: safeIndex,
                        onSelect: onSelect,
                        icons: icons,
                        labels: labels,
                        vertical: true,
                      ),
                    ),
                  ),
                )
              else
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: dockBottomInset,
                  child: SafeArea(
                    top: false,
                    child: Center(
                      child: PrismGlassDock(
                        selectedIndex: safeIndex,
                        onSelect: onSelect,
                        icons: icons,
                        labels: labels,
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
