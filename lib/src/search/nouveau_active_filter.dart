import 'package:flutter/material.dart';

import '../theme/nouveau_labels.dart';
import '../theme/nouveau_theme.dart';

/// A selected search filter with independent edit and removal targets.
///
/// For a toggle without a separate removal action, use NouveauSelectablePill.
/// This control works in a scroll strip or a wrapping group of filters.
class NouveauActiveFilter extends StatelessWidget {
  const NouveauActiveFilter({
    super.key,
    required this.label,
    required this.onTap,
    required this.onRemove,
    this.removeLabel,
  });

  final String label;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  /// Tooltip and accessibility label for the close control.
  final String? removeLabel;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    return Material(
      color: palette.companionFill,
      shape: StadiumBorder(
        side: BorderSide(color: palette.companionStroke, width: .8),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: InkWell(
              onTap: onTap,
              child: Container(
                constraints: const BoxConstraints(minHeight: 36),
                padding: const EdgeInsetsDirectional.fromSTEB(12, 4, 2, 4),
                child: Align(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: palette.companionInk,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Tooltip(
            message:
                removeLabel ??
                context.nouveauText('移除 $label', 'Remove $label'),
            child: InkWell(
              onTap: onRemove,
              child: SizedBox.square(
                dimension: 36,
                child: Icon(
                  Icons.close_rounded,
                  size: 15,
                  color: palette.companionInk,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A short visual separator between adjacent groups of filter pills.
class NouveauFilterDivider extends StatelessWidget {
  const NouveauFilterDivider({super.key, this.height = 16})
    : assert(height > 0);
  final double height;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 1,
    height: height,
    child: ColoredBox(color: context.nouveau.hairline),
  );
}
