import 'package:flutter/material.dart';

import '../primitives/nouveau_pills.dart';
import '../theme/nouveau_theme.dart';

/// Release notes with a summary and optional expanded text.
///
/// Use [NouveauReleaseNotes.sheet] to bound the changelog height and keep
/// actions visible below it. Use a key based on the release identifier to
/// reset expansion when a new version becomes available.
class NouveauReleaseNotes extends StatefulWidget {
  const NouveauReleaseNotes({
    super.key,
    required String this.title,
    required this.highlights,
    required this.details,
    required this.expandLabel,
    required this.collapseLabel,
    required this.emptyLabel,
  }) : maxHeight = null,
       actions = const [];

  const NouveauReleaseNotes.sheet({
    super.key,
    required this.highlights,
    required this.details,
    required this.expandLabel,
    required this.collapseLabel,
    required this.emptyLabel,
    this.actions = const [],
    double maxHeight = 240,
  }) : title = null,
       maxHeight = maxHeight,
       assert(maxHeight > 0);

  final String? title;
  final List<String> highlights;
  final String details;
  final String expandLabel;
  final String collapseLabel;
  final String emptyLabel;
  final List<Widget> actions;
  final double? maxHeight;

  @override
  State<NouveauReleaseNotes> createState() => _NouveauReleaseNotesState();
}

class _NouveauReleaseNotesState extends State<NouveauReleaseNotes> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final scheme = palette.scheme;
    final text = Theme.of(context).textTheme;
    final height = widget.maxHeight;
    final sheet = height != null;
    final expandable =
        widget.highlights.isNotEmpty && widget.details.isNotEmpty;
    final expanded = expandable && _expanded;
    final toggleLabel = expanded ? widget.collapseLabel : widget.expandLabel;
    void toggle() => setState(() => _expanded = !expanded);
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.title case final title?) ...[
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              Text(
                title,
                style: text.labelMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              if (expandable)
                NouveauSectionLinkPill(
                  maxLines: null,
                  label: toggleLabel,
                  onTap: toggle,
                ),
            ],
          ),
          const SizedBox(height: 8),
        ],
        if (expanded || widget.highlights.isEmpty)
          Text(
            widget.details.isNotEmpty ? widget.details : widget.emptyLabel,
            style: text.bodySmall?.copyWith(
              color: scheme.onSurface,
              height: 1.5,
            ),
          )
        else
          for (final item in widget.highlights)
            Padding(
              padding: EdgeInsets.only(bottom: sheet ? 7 : 5),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ExcludeSemantics(
                    child: Text(
                      '•  ',
                      style: text.bodySmall?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      item,
                      style: text.bodySmall?.copyWith(
                        color: scheme.onSurface,
                        height: 1.44,
                      ),
                    ),
                  ),
                ],
              ),
            ),
      ],
    );
    final notes = Container(
      width: double.infinity,
      constraints: sheet ? BoxConstraints(maxHeight: height) : null,
      padding: EdgeInsets.all(sheet ? 14 : 12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(sheet ? 18 : 16),
        border: Border.all(color: palette.goldStroke, width: .8),
      ),
      child: sheet
          ? SingleChildScrollView(
              key: ValueKey(expanded),
              primary: false,
              physics: const BouncingScrollPhysics(),
              child: content,
            )
          : content,
    );
    if (!sheet || !expandable && widget.actions.isEmpty) return notes;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        notes,
        const SizedBox(height: 6),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [
            if (expandable)
              TextButton(onPressed: toggle, child: Text(toggleLabel)),
            ...widget.actions,
          ],
        ),
      ],
    );
  }
}
