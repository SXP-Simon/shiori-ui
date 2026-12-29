import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

/// Controls keep a normal touch target unless a compact treatment is requested.
/// [inline] is intended for links inside a larger row, such as a spoiler toggle.
enum NouveauControlSize { regular, compact, inline }

/// Shared geometry for Shiori form controls, surfaces and dialogs.
///
/// Pass an instance to `buildNouveauTheme` to set app-wide defaults. Override
/// just one area by copying this extension into a nested [Theme]. All values
/// are logical pixels, independent of the system's text scale.
@immutable
class NouveauMetrics extends ThemeExtension<NouveauMetrics> {
  const NouveauMetrics({
    this.fieldRadius = 16,
    this.cardRadius = 20,
    this.modalRadius = 24,
    this.actionPadding = const EdgeInsets.symmetric(
      horizontal: 22,
      vertical: 14,
    ),
    this.fieldPadding = const EdgeInsets.symmetric(
      horizontal: 20,
      vertical: 14,
    ),
    this.controlSize = NouveauControlSize.regular,
    this.progressHeight = 4,
  }) : assert(fieldRadius >= 0),
       assert(cardRadius >= 0),
       assert(modalRadius >= 0),
       assert(progressHeight > 0);

  final double fieldRadius;
  final double cardRadius;
  final double modalRadius;
  final EdgeInsets actionPadding;
  final EdgeInsets fieldPadding;
  final NouveauControlSize controlSize;
  final double progressHeight;

  @override
  NouveauMetrics copyWith({
    double? fieldRadius,
    double? cardRadius,
    double? modalRadius,
    EdgeInsets? actionPadding,
    EdgeInsets? fieldPadding,
    NouveauControlSize? controlSize,
    double? progressHeight,
  }) => NouveauMetrics(
    fieldRadius: fieldRadius ?? this.fieldRadius,
    cardRadius: cardRadius ?? this.cardRadius,
    modalRadius: modalRadius ?? this.modalRadius,
    actionPadding: actionPadding ?? this.actionPadding,
    fieldPadding: fieldPadding ?? this.fieldPadding,
    controlSize: controlSize ?? this.controlSize,
    progressHeight: progressHeight ?? this.progressHeight,
  );

  @override
  NouveauMetrics lerp(covariant NouveauMetrics? other, double t) {
    if (other == null || identical(this, other)) return this;
    return NouveauMetrics(
      fieldRadius: lerpDouble(fieldRadius, other.fieldRadius, t)!,
      cardRadius: lerpDouble(cardRadius, other.cardRadius, t)!,
      modalRadius: lerpDouble(modalRadius, other.modalRadius, t)!,
      actionPadding: EdgeInsets.lerp(actionPadding, other.actionPadding, t)!,
      fieldPadding: EdgeInsets.lerp(fieldPadding, other.fieldPadding, t)!,
      controlSize: t < .5 ? controlSize : other.controlSize,
      progressHeight: lerpDouble(progressHeight, other.progressHeight, t)!,
    );
  }
}

extension NouveauMetricsContext on BuildContext {
  NouveauMetrics get nouveauMetrics =>
      Theme.of(this).extension<NouveauMetrics>() ?? const NouveauMetrics();
}
