import 'package:flutter/material.dart';

import '../theme/nouveau_metrics.dart';

enum _Kind { label, action, choice, input }

/// Theme-aware tags, actions, single selections and removable filter tokens.
/// Constructors expose only the callbacks relevant to that role. Action and
/// delete targets retain separate keyboard and accessibility behavior.
class NouveauChip extends StatelessWidget {
  const NouveauChip({super.key, required this.label, this.avatar, this.size})
    : _kind = _Kind.label,
      onPressed = null,
      onSelected = null,
      onDeleted = null,
      selected = false,
      showCheckmark = false,
      deleteTooltip = null;

  const NouveauChip.action({
    super.key,
    required this.label,
    required this.onPressed,
    this.avatar,
    this.size,
  }) : _kind = _Kind.action,
       onSelected = null,
       onDeleted = null,
       selected = false,
       showCheckmark = false,
       deleteTooltip = null;

  const NouveauChip.choice({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
    this.avatar,
    this.showCheckmark = true,
    this.size,
  }) : _kind = _Kind.choice,
       onPressed = null,
       onDeleted = null,
       deleteTooltip = null;

  const NouveauChip.input({
    super.key,
    required this.label,
    required this.onDeleted,
    this.onPressed,
    this.avatar,
    this.selected = false,
    this.showCheckmark = true,
    this.deleteTooltip,
    this.size,
  }) : _kind = _Kind.input,
       onSelected = null;

  final _Kind _kind;
  final Widget label;
  final Widget? avatar;
  final VoidCallback? onPressed, onDeleted;
  final ValueChanged<bool>? onSelected;
  final bool selected, showCheckmark;
  final String? deleteTooltip;
  final NouveauControlSize? size;

  @override
  Widget build(BuildContext context) {
    final scale = size ?? context.nouveauMetrics.controlSize;
    final density = scale == NouveauControlSize.regular
        ? null
        : VisualDensity.compact;
    final target = scale == NouveauControlSize.inline
        ? MaterialTapTargetSize.shrinkWrap
        : null;
    final caption = DefaultTextStyle.merge(
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      child: label,
    );
    return switch (_kind) {
      _Kind.label => Chip(
        label: caption,
        avatar: avatar,
        visualDensity: density,
        materialTapTargetSize: target,
      ),
      _Kind.action => ActionChip(
        label: caption,
        avatar: avatar,
        onPressed: onPressed,
        visualDensity: density,
        materialTapTargetSize: target,
      ),
      _Kind.choice => ChoiceChip(
        label: caption,
        avatar: avatar,
        selected: selected,
        onSelected: onSelected,
        showCheckmark: showCheckmark,
        visualDensity: density,
        materialTapTargetSize: target,
      ),
      _Kind.input => InputChip(
        label: caption,
        avatar: avatar,
        selected: selected,
        onPressed: onPressed,
        onDeleted: onDeleted,
        deleteButtonTooltipMessage: deleteTooltip,
        showCheckmark: showCheckmark,
        visualDensity: density,
        materialTapTargetSize: target,
      ),
    };
  }
}
