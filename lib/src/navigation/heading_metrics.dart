import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Shared heading geometry. Callers cache the resulting numbers, never the
/// painter, and remeasure when labels, typography or the locale change.
class HeadingMetrics {
  HeadingMetrics(BuildContext context)
    : text = Theme.of(context).textTheme,
      _bold = MediaQuery.boldTextOf(context),
      _painter = TextPainter(
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        locale: Localizations.maybeLocaleOf(context),
        maxLines: 1,
      );

  static const gap = 8.0;
  static const underline = 22.0;
  static const compactSize = 14.0;
  static double inset(bool compact) => compact ? 2 : 5;

  final TextTheme text;
  final bool _bold;
  final TextPainter _painter;

  double width(String label, TextStyle? style) {
    _painter.text = TextSpan(
      text: label,
      style: _bold ? style?.copyWith(fontWeight: FontWeight.bold) : style,
    );
    _painter.layout();
    return _painter.width.ceilToDouble();
  }

  /// Reserve the selected weight for every label so selection stays stable.
  double tabs<T>(Map<T, String> options, {Map<T, String>? shortLabels}) {
    if (options.isEmpty) return 0;
    final compact = shortLabels != null;
    final style = text.titleMedium?.copyWith(
      fontWeight: FontWeight.w700,
      fontSize: compact ? compactSize : null,
    );
    var total = gap * (options.length - 1);
    for (final option in options.entries) {
      final label = shortLabels?[option.key] ?? option.value;
      total += 2 * inset(compact) + math.max(underline, width(label, style));
    }
    return total;
  }

  void dispose() => _painter.dispose();
}
