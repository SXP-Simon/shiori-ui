import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../theme/nouveau_theme.dart';

/// Soft botanical frosted blur veil for age-restricted (R18 / NSFW) artwork.
///
/// When [masked] is `false`, returns [child] untouched with zero compositing
/// overhead. When [masked] is `true`, blurs the child surface and overlays a
/// calm translucent badge (e.g. `R18`) matching the active Shiori theme.
class NouveauSensitiveMask extends StatelessWidget {
  const NouveauSensitiveMask({
    super.key,
    required this.masked,
    required this.child,
    this.badge = 'R18',
    this.hint,
    this.sigma = 16,
    this.borderRadius = const BorderRadius.all(Radius.circular(12)),
    this.compact = false,
    this.onReveal,
  });

  /// Whether the blur veil is currently active.
  final bool masked;

  /// Artwork or surface to veil when [masked] is `true`.
  final Widget child;

  /// Short rating caption shown on the veil pill (defaults to `'R18'`).
  final String badge;

  /// Optional secondary reveal hint shown below [badge] on non-compact tiles.
  final String? hint;

  /// Blur sigma applied to [child] when [masked] is `true`.
  final double sigma;

  /// Corner radius used to clip the blurred artwork cleanly.
  final BorderRadius borderRadius;

  /// Uses a tighter pill layout suited to small thumbnails and list rows.
  final bool compact;

  /// Optional callback invoked when the user taps the veiled surface to reveal.
  final VoidCallback? onReveal;

  @override
  Widget build(BuildContext context) {
    if (!masked) return child;
    final palette = context.nouveau;
    final scheme = palette.scheme;
    final dark = palette.brightness == Brightness.dark;
    final veilColor = (dark ? Colors.black : scheme.surface).withValues(
      alpha: dark ? 0.34 : 0.28,
    );
    final pillBg = scheme.surfaceContainerHighest.withValues(
      alpha: dark ? 0.84 : 0.90,
    );

    final badgeWidget = Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 7 : 10,
        vertical: compact ? 3 : 4,
      ),
      decoration: BoxDecoration(
        color: pillBg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: palette.hairline, width: 0.9),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.visibility_off_rounded,
            size: compact ? 11 : 13,
            color: scheme.onSurface,
          ),
          const SizedBox(width: 4),
          Text(
            badge,
            maxLines: 1,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: scheme.onSurface,
              fontSize: compact ? 10.5 : 11.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
            ),
          ),
        ],
      ),
    );

    final overlay = ClipRRect(
      borderRadius: borderRadius,
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          ImageFiltered(
            imageFilter: ImageFilter.blur(
              sigmaX: sigma,
              sigmaY: sigma,
              tileMode: TileMode.clamp,
            ),
            child: child,
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(color: veilColor),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      badgeWidget,
                      if (!compact && hint != null && hint!.isNotEmpty) ...[
                        const SizedBox(height: 5),
                        Text(
                          hint!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: scheme.onSurface,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );

    if (onReveal == null) {
      return Semantics(label: badge, child: overlay);
    }
    return Semantics(
      button: true,
      label: hint == null ? badge : '$badge, $hint',
      child: GestureDetector(onTap: onReveal, child: overlay),
    );
  }
}
