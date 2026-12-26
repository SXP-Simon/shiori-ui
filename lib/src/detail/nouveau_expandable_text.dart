import 'package:flutter/material.dart';

import '../theme/nouveau_labels.dart';
import '../primitives/prism_press.dart';
import '../theme/nouveau_theme.dart';

/// Expandable synopsis/description text extracted verbatim from AnimeDetailScreen.
class NouveauExpandableText extends StatefulWidget {
  const NouveauExpandableText({
    super.key,
    required this.text,
    this.collapsedMaxLines = 3,
    this.expandLabel,
    this.collapseLabel,
    this.initiallyExpanded = false,
  });

  final String text;
  final int collapsedMaxLines;
  final String? expandLabel;
  final String? collapseLabel;
  final bool initiallyExpanded;

  @override
  State<NouveauExpandableText> createState() => _NouveauExpandableTextState();
}

class _NouveauExpandableTextState extends State<NouveauExpandableText> {
  late bool _expanded = widget.initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final textTheme = Theme.of(context).textTheme;
    final disableMotion = MediaQuery.disableAnimationsOf(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedSize(
          duration: disableMotion ? Duration.zero : NouveauMotion.quick,
          curve: NouveauMotion.curve,
          alignment: Alignment.topLeft,
          child: Text(
            widget.text,
            maxLines: _expanded ? null : widget.collapsedMaxLines,
            overflow: _expanded ? TextOverflow.visible : TextOverflow.ellipsis,
            style: textTheme.bodyMedium?.copyWith(
              fontSize: 14.5,
              height: 1.48,
              color: palette.scheme.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(height: 6),
        PrismPress(
          onTap: () => setState(() => _expanded = !_expanded),
          borderRadius: BorderRadius.circular(999),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _expanded
                      ? widget.collapseLabel ??
                            context.nouveauText('收起', 'Show less')
                      : widget.expandLabel ??
                            context.nouveauText('展开全文', 'Read more'),
                  style: textTheme.labelMedium?.copyWith(
                    color: palette.accentInk,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 2),
                AnimatedRotation(
                  turns: _expanded ? 0.5 : 0.0,
                  duration: disableMotion ? Duration.zero : NouveauMotion.quick,
                  curve: NouveauMotion.curve,
                  child: Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 18,
                    color: palette.accentInk,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
