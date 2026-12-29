import 'package:flutter/material.dart';

import '../theme/nouveau_palette.dart';
import '../theme/nouveau_theme.dart';
import 'nouveau_cinema_panel.dart';

/// A bounded whole-number setting with precise step buttons. Dragging updates
/// the displayed label locally and calls [onChanged] once on release.
class NouveauCinemaStepper extends StatefulWidget {
  const NouveauCinemaStepper({
    super.key,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    required this.labelBuilder,
    required this.decreaseTooltip,
    required this.increaseTooltip,
    required this.resetLabel,
    required this.resetValue,
  }) : assert(min < max),
       assert(value >= min && value <= max),
       assert(resetValue >= min && resetValue <= max);

  final int value;
  final int min;
  final int max;
  final int resetValue;
  final String resetLabel;
  final String decreaseTooltip;
  final String increaseTooltip;
  final String Function(int) labelBuilder;
  final ValueChanged<int> onChanged;

  @override
  State<NouveauCinemaStepper> createState() => _NouveauCinemaStepperState();
}

class _NouveauCinemaStepperState extends State<NouveauCinemaStepper> {
  int? _drag;

  @override
  void didUpdateWidget(NouveauCinemaStepper oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.min != widget.min || oldWidget.max != widget.max) {
      _drag = null;
    }
  }

  void _commit(int value) {
    if (_drag != null) setState(() => _drag = null);
    widget.onChanged(value);
  }

  @override
  Widget build(BuildContext context) {
    final accent = context.nouveau.cinemaAccent;
    final value = _drag ?? widget.value;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        OverflowBar(
          alignment: MainAxisAlignment.spaceBetween,
          overflowAlignment: OverflowBarAlignment.start,
          children: [
            Text(
              widget.labelBuilder(value),
              style: const TextStyle(
                color: NouveauColors.cinemaForeground,
                fontSize: 14,
                fontWeight: FontWeight.w600,
                fontFamilyFallback: kNouveauCjkFallback,
              ),
            ),
            TextButton(
              onPressed: () => _commit(widget.resetValue),
              child: Text(
                widget.resetLabel,
                style: TextStyle(color: accent, fontSize: 12),
              ),
            ),
          ],
        ),
        Row(
          children: [
            IconButton(
              tooltip: widget.decreaseTooltip,
              onPressed: value > widget.min ? () => _commit(value - 1) : null,
              icon: const Icon(Icons.remove_rounded),
            ),
            Expanded(
              child: Slider(
                activeColor: accent,
                min: widget.min.toDouble(),
                max: widget.max.toDouble(),
                divisions: widget.max - widget.min,
                value: value.toDouble(),
                semanticFormatterCallback: (n) =>
                    widget.labelBuilder(n.round()),
                onChanged: (n) => setState(() => _drag = n.round()),
                onChangeEnd: (n) => _commit(n.round()),
              ),
            ),
            IconButton(
              tooltip: widget.increaseTooltip,
              onPressed: value < widget.max ? () => _commit(value + 1) : null,
              icon: const Icon(Icons.add_rounded),
            ),
          ],
        ),
      ],
    );
  }
}

/// Integer editor for a dark cinema panel. Use with `showDialog<int>` to get
/// the validated number or null when dismissed. [presets] maps each value
/// to a localized label. Keyboard submission follows the same validation as
/// the confirmation button.
class NouveauCinemaNumberDialog extends StatefulWidget {
  const NouveauCinemaNumberDialog({
    super.key,
    required this.initialValue,
    required this.min,
    required this.max,
    required this.title,
    required this.fieldLabel,
    required this.errorMessage,
    required this.cancelLabel,
    required this.confirmLabel,
    this.presets = const {},
  }) : assert(min <= initialValue && initialValue <= max);

  final int initialValue;
  final int min;
  final int max;
  final String title;
  final String fieldLabel;
  final String errorMessage;
  final String cancelLabel;
  final String confirmLabel;
  final Map<int, String> presets;

  @override
  State<NouveauCinemaNumberDialog> createState() =>
      _NouveauCinemaNumberDialogState();
}

class _NouveauCinemaNumberDialogState extends State<NouveauCinemaNumberDialog> {
  late final _controller = TextEditingController(
    text: '${widget.initialValue}',
  );

  int? get _value {
    final value = int.tryParse(_controller.text.trim(), radix: 10);
    return value != null && value >= widget.min && value <= widget.max
        ? value
        : null;
  }

  void _submit() {
    final value = _value;
    if (value != null) Navigator.pop(context, value);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = context.nouveau.cinemaAccent;
    final value = _value;
    final presets = {
      for (final entry in widget.presets.entries)
        if (entry.key >= widget.min && entry.key <= widget.max)
          entry.key: entry.value,
    };
    return AlertDialog(
      scrollable: true,
      backgroundColor: NouveauColors.cinemaPopup,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: accent.withValues(alpha: .30)),
      ),
      title: Text(
        widget.title,
        style: const TextStyle(
          color: NouveauColors.cinemaForeground,
          fontSize: 16,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (presets.isNotEmpty) ...[
            NouveauCinemaChoices<int>(
              options: presets,
              value: value,
              onChanged: (n) => setState(() => _controller.text = '$n'),
            ),
            const SizedBox(height: 12),
          ],
          TextField(
            controller: _controller,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            style: const TextStyle(color: NouveauColors.cinemaForeground),
            decoration: InputDecoration(
              labelText: widget.fieldLabel,
              errorText: value == null ? widget.errorMessage : null,
              errorMaxLines: 3,
              labelStyle: const TextStyle(color: Colors.white70),
            ),
            onChanged: (_) => setState(() {}),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            widget.cancelLabel,
            style: const TextStyle(color: Colors.white70),
          ),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: accent,
            foregroundColor: NouveauColors.cinemaBackground,
          ),
          onPressed: value == null ? null : _submit,
          child: Text(widget.confirmLabel),
        ),
      ],
    );
  }
}
