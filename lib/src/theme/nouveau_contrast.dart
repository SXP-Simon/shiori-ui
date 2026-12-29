import 'package:flutter/material.dart';

/// Picks the more legible of black and white using WCAG contrast ratios.
///
/// For translucent fills, pass the opaque [backdrop] the fill is painted on.
/// The default is white.
Color nouveauContrastingInk(Color background, {Color backdrop = Colors.white}) {
  final surface = Color.alphaBlend(background, backdrop);
  final luminance = surface.computeLuminance() + .05;
  return luminance / .05 >= 1.05 / luminance ? Colors.black : Colors.white;
}
