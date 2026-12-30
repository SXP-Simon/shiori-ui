import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/nouveau_theme.dart';
import 'nouveau_pills.dart';
import 'prism_press.dart';
import 'prism_selection.dart';

@immutable
class PillOption<T> {
  const PillOption({
    required this.value,
    this.label,
    this.shortLabel,
    this.icon,
    this.key,
  });

  /// Optional anchor for the entire interactive slot. The enclosing scroll
  /// view can use this to reveal a selected segment, including icon-only ones.
  final Key? key;

  final T value;
  final String? label;

  /// Optional localized abbreviation. Assistive technology and tooltips
  /// continue to announce [label].
  final String? shortLabel;
  final IconData? icon;
}

/// A controlled, single-selection strip that can adapt to a constrained width.
///
/// Set [enabled] to false while submitting a value. The current selection and
/// accessible labels remain available in both the strip and wrapped layouts.
///
/// Pass [progress] (e.g. from a `NouveauPagerController`) to drive the sliding
/// glass inset and segment foreground colors 1:1 with horizontal swipe gestures.
class PrismSegmentedPill<T> extends StatelessWidget {
  const PrismSegmentedPill({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
    this.progress,
    this.enabled = true,
    this.compact = false,
    this.adaptToWidth = false,
    this.minSlotWidth,
  });

  final List<PillOption<T>> options;
  final T selected;
  final ValueChanged<T> onChanged;

  /// Optional continuous page progress in `[0, options.length - 1]`.
  final ValueListenable<double>? progress;

  /// When false, every option is unavailable to pointer, keyboard and
  /// accessibility actions. Neither selection feedback nor [onChanged] fires.
  final bool enabled;
  final bool compact;

  /// For labeled controls on bounded surfaces. Prefer the full text over
  /// icons, then short labels, then individually wrapping buttons.
  final bool adaptToWidth;
  final double? minSlotWidth;

  @override
  Widget build(BuildContext context) {
    if (options.isEmpty) return const SizedBox.shrink();
    if (adaptToWidth && options.every((o) => o.label?.isNotEmpty == true)) {
      return LayoutBuilder(
        builder: (context, bounds) => _buildStrip(context, bounds.maxWidth),
      );
    }
    return _buildStrip(context, double.infinity);
  }

  void _select(T value) {
    if (!enabled || value == selected) return;
    HapticFeedback.selectionClick();
    onChanged(value);
  }

  Widget _buildStrip(BuildContext context, double available) {
    final palette = context.nouveau;
    final scheme = palette.scheme;
    final count = options.length;
    final selectedIndex = options.indexWhere((o) => o.value == selected);
    final radius = BorderRadius.circular(999);

    final fontSize = compact ? 12.5 : 14.0;
    final labelStyle = Theme.of(context).textTheme.labelMedium?.copyWith(
      fontSize: fontSize,
      fontWeight: adaptToWidth ? FontWeight.w700 : FontWeight.w600,
      height: 1.2,
    );
    // Use measured text widths so mixed CJK and Latin segments stay balanced.
    final scaler = MediaQuery.textScalerOf(context);
    final painter = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: scaler,
      maxLines: 1,
    );
    var width = math.max(
      kMinInteractiveDimension,
      minSlotWidth ?? (compact ? 48.0 : 62.0),
    );
    double measure(String label) {
      painter.text = TextSpan(text: label, style: labelStyle);
      painter.layout();
      return painter.width.ceilToDouble();
    }

    var widestLabel = 0.0;
    var widestContent = 0.0;
    for (final option in options) {
      final label = option.label ?? '';
      final text = measure(label);
      final iconWidth = option.icon == null
          ? 0.0
          : label.isEmpty
          ? 16.0
          : 22.0;
      widestLabel = math.max(widestLabel, text);
      widestContent = math.max(widestContent, text + iconWidth);
    }
    // Frame = 3 px padding plus 1 px border on each side. Each slot
    // has 6 px horizontal padding. Preserve equal hit areas when shrinking.
    const frame = 8.0, slotPadding = 12.0;
    final capacity = (available - frame) / count;
    final hideIcons = widestContent + slotPadding > capacity;
    final shorten = widestLabel + slotPadding > capacity;
    String display(PillOption<T> o) =>
        (shorten ? o.shortLabel : null) ?? o.label ?? '';
    if (shorten) {
      widestLabel = options.map((o) => measure(display(o))).reduce(math.max);
    }
    painter.dispose();
    if (capacity < math.max(width, widestLabel + slotPadding)) {
      return Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          for (final option in options)
            NouveauSelectablePill(
              key: option.key,
              label: option.label!,
              selected: option.value == selected,
              enabled: enabled,
              onTap: () => _select(option.value),
            ),
        ],
      );
    }
    width = math.max(
      width,
      (hideIcons ? widestLabel : widestContent) + (compact ? 20 : 28),
    );
    final slotHeight = math.max(
      compact ? 36.0 : 40.0,
      scaler.scale(fontSize) * 1.2 + 12,
    );

    Widget buildSlot(int idx, double? livePage) {
      final option = options[idx];
      final isSelected = option.value == selected;
      final weight = livePage != null
          ? (1.0 - (idx - livePage).abs()).clamp(0.0, 1.0)
          : (isSelected ? 1.0 : 0.0);
      final fgColor = !enabled
          ? Theme.of(context).disabledColor
          : Color.lerp(scheme.onSurfaceVariant, palette.accentInk, weight)!;
      final hasLabel = option.label?.isNotEmpty ?? false;
      final tooltip = hasLabel ? option.label! : '${option.value}';

      return Tooltip(
        key: option.key,
        message: tooltip,
        excludeFromSemantics: true,
        enableFeedback: enabled,
        child: PrismPress(
          selected: isSelected,
          onTap: enabled ? () => _select(option.value) : null,
          scaleDown: 0.95,
          borderRadius: radius,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (!hideIcons && option.icon != null)
                    Icon(
                      option.icon,
                      semanticLabel: hasLabel ? null : tooltip,
                      size: compact ? 15 : 16,
                      color: fgColor,
                    ),
                  if (!hideIcons && option.icon != null && hasLabel)
                    const SizedBox(width: 4),
                  if (hasLabel)
                    Flexible(
                      child: Text(
                        display(option),
                        semanticsLabel: shorten ? option.label : null,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: labelStyle?.copyWith(
                          color: fgColor,
                          fontWeight: weight > 0.5
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    Widget buildSelectionStrip(double? livePage) => PrismSelectionStrip(
      index: selectedIndex,
      progress: progress,
      radius: radius,
      children: [for (var i = 0; i < count; i++) buildSlot(i, livePage)],
    );

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: radius,
        border: Border.all(color: palette.hairline, width: 1),
      ),
      child: SizedBox(
        width: width * count,
        height: slotHeight,
        child: progress != null
            ? ValueListenableBuilder<double>(
                valueListenable: progress!,
                builder: (_, value, _) => buildSelectionStrip(value),
              )
            : buildSelectionStrip(null),
      ),
    );
  }
}
