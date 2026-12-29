import 'package:flutter/material.dart';

import '../theme/nouveau_labels.dart';
import '../theme/nouveau_metrics.dart';
import '../theme/nouveau_theme.dart';

/// Theme-aware progress for a download, timeline, or short background task.
///
/// Omit [value] when the total is unknown. Finite fractions are clamped to
/// 0–1. An unknown value never announces an invented percentage, including
/// when reduced motion replaces the animated track with a stationary cue.
class NouveauProgressBar extends StatelessWidget {
  const NouveauProgressBar({
    super.key,
    this.value,
    this.height,
    this.color,
    this.backgroundColor,
    this.semanticsLabel,
    this.semanticsValue,
  }) : assert(height == null || height > 0);

  final double? value;
  final double? height;
  final Color? color;
  final Color? backgroundColor;
  final String? semanticsLabel;
  final String? semanticsValue;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final thickness = height ?? context.nouveauMetrics.progressHeight;
    final progress = value?.isFinite == true ? value!.clamp(0.0, 1.0) : null;
    final stationary =
        progress == null && MediaQuery.disableAnimationsOf(context);
    final track = LinearProgressIndicator(
      value: stationary ? .35 : progress,
      minHeight: thickness,
      borderRadius: BorderRadius.circular(thickness / 2),
      color: color ?? palette.accentInk,
      backgroundColor: backgroundColor ?? palette.accentFill,
      semanticsLabel: semanticsLabel,
      semanticsValue: semanticsValue,
    );
    if (!stationary) return track;
    return Semantics(
      excludeSemantics: true,
      label: semanticsLabel ?? context.nouveauText('加载中', 'Loading'),
      value: semanticsValue,
      child: track,
    );
  }
}

/// A bounded loading indicator that respects the system motion preference.
class NouveauSpinner extends StatelessWidget {
  const NouveauSpinner({
    super.key,
    this.size = 22,
    this.strokeWidth = 2,
    this.color,
    this.semanticsLabel,
  }) : assert(size > 0),
       assert(strokeWidth > 0);

  final double size;
  final double strokeWidth;
  final Color? color;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final stationary = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      excludeSemantics: true,
      label: semanticsLabel ?? context.nouveauText('加载中', 'Loading'),
      child: SizedBox.square(
        dimension: size,
        child: CircularProgressIndicator(
          value: stationary ? .72 : null,
          strokeWidth: strokeWidth,
          strokeCap: StrokeCap.round,
          color: color ?? context.nouveau.accentInk,
        ),
      ),
    );
  }
}
