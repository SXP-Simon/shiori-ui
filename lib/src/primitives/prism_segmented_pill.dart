import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/nouveau_theme.dart';
import 'prism_press.dart';

@immutable
class PillOption<T> {
  const PillOption({required this.value, this.label, this.icon});

  final T value;
  final String? label;
  final IconData? icon;
}

class PrismSegmentedPill<T> extends StatelessWidget {
  const PrismSegmentedPill({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
    this.compact = false,
    this.minSlotWidth,
  });

  final List<PillOption<T>> options;
  final T selected;
  final ValueChanged<T> onChanged;
  final bool compact;
  final double? minSlotWidth;

  @override
  Widget build(BuildContext context) {
    if (options.isEmpty) return const SizedBox.shrink();

    final palette = context.nouveau;
    final scheme = palette.scheme;
    final disableMotion = MediaQuery.disableAnimationsOf(context);
    final count = options.length;
    final selectedIndex = options
        .indexWhere((o) => o.value == selected)
        .clamp(0, count - 1);
    final alignX = count == 1
        ? 0.0
        : -1.0 + (2.0 * selectedIndex / (count - 1));

    final fontSize = compact ? 12.5 : 14.0;
    final labelStyle = Theme.of(context).textTheme.labelMedium?.copyWith(
      fontSize: fontSize,
      fontWeight: FontWeight.w600,
      height: 1.2,
    );
    // Use measured text widths so mixed CJK and Latin segments stay balanced.
    final scaler = MediaQuery.textScalerOf(context);
    final painter = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: scaler,
      maxLines: 1,
    );
    var width = minSlotWidth ?? (compact ? 48.0 : 62.0);
    for (final option in options) {
      final label = option.label ?? '';
      painter.text = TextSpan(text: label, style: labelStyle);
      painter.layout();
      final iconWidth = option.icon == null
          ? 0.0
          : label.isEmpty
          ? 16.0
          : 22.0;
      width = math.max(
        width,
        painter.width.ceilToDouble() + iconWidth + (compact ? 20 : 28),
      );
    }
    painter.dispose();
    final slotHeight = math.max(
      compact ? 32.0 : 38.0,
      scaler.scale(fontSize) * 1.2 + 12,
    );

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: palette.hairline, width: 1),
      ),
      child: SizedBox(
        width: width * count,
        height: slotHeight,
        child: Stack(
          children: [
            Positioned.fill(
              child: AnimatedAlign(
                alignment: Alignment(alignX, 0),
                duration: disableMotion ? Duration.zero : NouveauMotion.quick,
                curve: NouveauMotion.curve,
                child: FractionallySizedBox(
                  widthFactor: 1.0 / count,
                  heightFactor: 1.0,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: scheme.primary,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              ),
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: options.map((option) {
                final isSelected = option.value == selected;
                final fgColor = isSelected
                    ? scheme.onPrimary
                    : scheme.onSurfaceVariant;

                return Expanded(
                  child: PrismPress(
                    selected: isSelected,
                    onTap: () {
                      if (option.value != selected) {
                        HapticFeedback.selectionClick();
                        onChanged(option.value);
                      }
                    },
                    scaleDown: 0.95,
                    borderRadius: BorderRadius.circular(999),
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (option.icon != null)
                              Icon(
                                option.icon,
                                size: compact ? 15 : 16,
                                color: fgColor,
                              ),
                            if (option.icon != null &&
                                (option.label ?? '').isNotEmpty)
                              const SizedBox(width: 4),
                            if ((option.label ?? '').isNotEmpty)
                              Flexible(
                                child: Text(
                                  option.label!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: labelStyle?.copyWith(color: fgColor),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
