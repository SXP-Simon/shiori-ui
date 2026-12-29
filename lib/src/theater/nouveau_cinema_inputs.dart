import 'package:flutter/material.dart';

import '../primitives/prism_kits.dart';
import '../primitives/prism_segmented_pill.dart';
import '../theme/nouveau_ornaments.dart';
import '../theme/nouveau_theme.dart';

/// Shortcuts and gestures in a scrollable settings sheet. Tab selection is
/// local to this widget and persists across edits to the host's bindings.
class NouveauCinemaInputSettings extends StatefulWidget {
  const NouveauCinemaInputSettings({
    super.key,
    required this.shortcutsLabel,
    required this.gesturesLabel,
    required this.instructions,
    required this.shortcutGroups,
    required this.gestures,
    required this.resetLabel,
    required this.onReset,
  });

  final String shortcutsLabel;
  final String gesturesLabel;
  final String instructions;
  final List<Widget> shortcutGroups;
  final Widget gestures;
  final String resetLabel;
  final VoidCallback onReset;

  @override
  State<NouveauCinemaInputSettings> createState() =>
      _NouveauCinemaInputSettingsState();
}

class _NouveauCinemaInputSettingsState
    extends State<NouveauCinemaInputSettings> {
  bool _gestures = false;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Center(
        child: PrismSegmentedPill<bool>(
          adaptToWidth: true,
          selected: _gestures,
          options: [
            PillOption(value: false, label: widget.shortcutsLabel),
            PillOption(value: true, label: widget.gesturesLabel),
          ],
          onChanged: (v) => setState(() => _gestures = v),
        ),
      ),
      const SizedBox(height: 16),
      if (_gestures)
        widget.gestures
      else ...[
        Text(widget.instructions, style: Theme.of(context).textTheme.bodySmall),
        for (final group in widget.shortcutGroups) ...[
          const SizedBox(height: 18),
          group,
        ],
      ],
      const SizedBox(height: 8),
      TextButton.icon(
        onPressed: widget.onReset,
        icon: const Icon(Icons.restore_rounded),
        label: Text(widget.resetLabel),
      ),
    ],
  );
}

/// An editable binding or, when [icon] is supplied, a gesture choice row.
/// Long key sequences remain readable in a narrow scrollable menu.
class NouveauCinemaInputRow extends StatelessWidget {
  const NouveauCinemaInputRow({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.icon,
  });

  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => PrismListRow(
    title: title,
    subtitle: subtitle,
    titleMaxLines: null,
    subtitleMaxLines: null,
    leading: icon == null ? null : PrismGlyphBadge(icon: icon!),
    trailing: Icon(
      icon == null ? Icons.edit_outlined : Icons.chevron_right_rounded,
      size: 18,
    ),
    onTap: onTap,
  );
}

/// A keyboard recorder with deletable labels and conflict feedback. The
/// host interprets [onKeyEvent], resolves conflicts and owns [bindings].
/// After a clear, reset or deletion, focus returns to the recording surface.
class NouveauCinemaShortcutEditor<T> extends StatefulWidget {
  const NouveauCinemaShortcutEditor({
    super.key,
    required this.bindings,
    required this.onKeyEvent,
    required this.onDelete,
    required this.listeningLabel,
    required this.idleLabel,
    required this.emptyLabel,
    required this.clearLabel,
    required this.onClear,
    required this.resetLabel,
    required this.onReset,
    required this.saveLabel,
    required this.onSave,
    required this.cancelLabel,
    required this.onCancel,
    this.conflictMessage,
    this.autofocus = true,
  });

  final Map<T, String> bindings;
  final FocusOnKeyEventCallback onKeyEvent;
  final ValueChanged<T> onDelete;
  final String listeningLabel;
  final String idleLabel;
  final String emptyLabel;
  final String clearLabel;
  final VoidCallback onClear;
  final String resetLabel;
  final VoidCallback onReset;
  final String saveLabel;
  final VoidCallback onSave;
  final String cancelLabel;
  final VoidCallback onCancel;
  final String? conflictMessage;
  final bool autofocus;

  @override
  State<NouveauCinemaShortcutEditor<T>> createState() =>
      _NouveauCinemaShortcutEditorState<T>();
}

class _NouveauCinemaShortcutEditorState<T>
    extends State<NouveauCinemaShortcutEditor<T>> {
  final _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  void _edit(VoidCallback callback) {
    callback();
    if (mounted) _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Focus(
          focusNode: _focus,
          autofocus: widget.autofocus,
          onKeyEvent: widget.onKeyEvent,
          child: Builder(
            builder: (context) {
              final listening = Focus.of(context).hasPrimaryFocus;
              return InkWell(
                canRequestFocus: false,
                onTap: _focus.requestFocus,
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: palette.accentFill,
                    border: Border.all(
                      color: listening ? palette.accentInk : palette.hairline,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    listening ? widget.listeningLabel : widget.idleLabel,
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        if (widget.bindings.isEmpty)
          Text(widget.emptyLabel)
        else
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final entry in widget.bindings.entries)
                InputChip(
                  label: Text(entry.value),
                  onDeleted: () => _edit(() => widget.onDelete(entry.key)),
                ),
            ],
          ),
        Wrap(
          children: [
            TextButton(
              onPressed: () => _edit(widget.onClear),
              child: Text(widget.clearLabel),
            ),
            TextButton(
              onPressed: () => _edit(widget.onReset),
              child: Text(widget.resetLabel),
            ),
          ],
        ),
        if (widget.conflictMessage != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Semantics(
              liveRegion: true,
              child: Text(
                widget.conflictMessage!,
                style: TextStyle(color: palette.scheme.error),
              ),
            ),
          ),
        NouveauVineButton(label: widget.saveLabel, onPressed: widget.onSave),
        TextButton(onPressed: widget.onCancel, child: Text(widget.cancelLabel)),
      ],
    );
  }
}
