import 'package:flutter/material.dart';

import '../theme/nouveau_theme.dart';

/// A grid of localized label/value pairs with room for larger text.
/// A lone fact on the final row uses the remaining width.
class NouveauFactHighlights extends StatelessWidget {
  const NouveauFactHighlights({super.key, required this.facts});

  final List<({String label, String value})> facts;

  @override
  Widget build(BuildContext context) {
    if (facts.isEmpty) return const SizedBox.shrink();
    final palette = context.nouveau;
    final scheme = palette.scheme;
    final type = Theme.of(context).textTheme;
    final minWidth = MediaQuery.textScalerOf(context).scale(15) * 5.8 + 20;
    return LayoutBuilder(
      builder: (context, box) {
        const gap = 10.0;
        final available = box.hasBoundedWidth ? box.maxWidth : minWidth;
        final columns = ((available + gap) / (minWidth + gap)).floor().clamp(
          1,
          facts.length,
        );
        final width = (available - gap * (columns - 1)) / columns;
        return SizedBox(
          width: available,
          child: Wrap(
            spacing: gap,
            runSpacing: gap,
            children: [
              for (var i = 0; i < facts.length; i++)
                Container(
                  width: i == facts.length - 1 && i % columns == 0
                      ? available
                      : width,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainer,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: palette.accentStroke, width: .7),
                  ),
                  child: MergeSemantics(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          facts[i].label,
                          style: type.labelSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          facts[i].value,
                          style: type.titleSmall?.copyWith(
                            color: scheme.onSurface,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
