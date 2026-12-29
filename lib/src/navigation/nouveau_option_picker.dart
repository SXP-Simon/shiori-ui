import 'package:flutter/material.dart';

import '../overlays/nouveau_sheets.dart';
import '../theater/nouveau_theater_chrome.dart';
import '../theme/nouveau_theme.dart';

/// Compact, controlled selector that opens a scrollable glass sheet.
///
/// Use [title] to name the field, including when [selected] isn't in [options].
/// A null callback or empty collection disables the trigger. A result from an
/// obsolete sheet cannot select a removed option or undo a newer selection.
class NouveauOptionPicker<T extends Object> extends StatefulWidget {
  const NouveauOptionPicker({
    super.key,
    required this.title,
    required this.options,
    required this.selected,
    required this.onSelect,
    this.icon = Icons.sort_rounded,
    this.badgeText,
  });

  final String title;
  final Map<T, String> options;
  final T selected;
  final ValueChanged<T>? onSelect;
  final IconData icon;
  final String? badgeText;

  @override
  State<NouveauOptionPicker<T>> createState() => _NouveauOptionPickerState<T>();
}

class _NouveauOptionPickerState<T extends Object>
    extends State<NouveauOptionPicker<T>> {
  bool _open = false;

  Future<void> _select() async {
    if (_open) return;
    _open = true;
    final previous = widget.selected;
    try {
      final choice = await showNouveauSelectOptionSheet<T>(
        context: context,
        title: widget.title,
        titleIcon: widget.icon,
        badgeText: widget.badgeText,
        selectedValue: previous,
        options: [
          for (final entry in widget.options.entries)
            NouveauSelectOption(
              value: entry.key,
              label: entry.value,
              icon: widget.icon,
            ),
        ],
      );
      if (mounted &&
          choice != null &&
          widget.selected == previous &&
          choice != previous &&
          widget.options.containsKey(choice)) {
        widget.onSelect?.call(choice);
      }
    } finally {
      _open = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.options.isNotEmpty && widget.onSelect != null;
    final scheme = context.nouveau.scheme;
    return Semantics(
      label: widget.options.containsKey(widget.selected) ? widget.title : null,
      enabled: enabled,
      button: true,
      child: NouveauTheaterRoutePill(
        label: widget.options[widget.selected] ?? widget.title,
        icon: widget.icon,
        iconColor: enabled ? scheme.primary : scheme.outline,
        onTap: enabled ? _select : null,
      ),
    );
  }
}
