import 'package:flutter/material.dart';

/// A two-tone AniList emblem drawn independently of any icon font.
class NouveauAniListIcon extends StatelessWidget {
  const NouveauAniListIcon({
    super.key,
    this.size = 18,
    this.color,
    this.accentColor,
  }) : assert(size > 0);

  final double size;
  final Color? color;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final primary = color ?? scheme.primary;
    final secondary = accentColor ?? primary.withValues(alpha: 0.72);
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _AniListMarkPainter(primary: primary, secondary: secondary),
      ),
    );
  }
}

/// Framed AniList mark for settings and list rows.
class NouveauAniListBadge extends StatelessWidget {
  const NouveauAniListBadge({super.key, this.size = 38}) : assert(size > 0);

  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: scheme.primary.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(size * 12 / 38),
        border: Border.all(
          color: scheme.primary.withValues(alpha: 0.28),
          width: 0.9,
        ),
      ),
      child: NouveauAniListIcon(
        size: size * 0.54,
        color: scheme.primary,
        accentColor: scheme.secondary,
      ),
    );
  }
}

class _AniListMarkPainter extends CustomPainter {
  const _AniListMarkPainter({required this.primary, required this.secondary});

  final Color primary;
  final Color secondary;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final aPaint = Paint()
      ..color = primary
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final lPaint = Paint()
      ..color = secondary
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    // Stylized geometric "A" (left)
    final aPath = Path()
      ..moveTo(w * 0.30, h * 0.14)
      ..lineTo(w * 0.45, h * 0.14)
      ..lineTo(w * 0.62, h * 0.86)
      ..lineTo(w * 0.46, h * 0.86)
      ..lineTo(w * 0.43, h * 0.72)
      ..lineTo(w * 0.25, h * 0.72)
      ..lineTo(w * 0.21, h * 0.86)
      ..lineTo(w * 0.06, h * 0.86)
      ..close();

    // Inner cutout for "A"
    final aHole = Path()
      ..moveTo(w * 0.36, h * 0.34)
      ..lineTo(w * 0.41, h * 0.59)
      ..lineTo(w * 0.28, h * 0.59)
      ..close();

    aPath
      ..fillType = PathFillType.evenOdd
      ..addPath(aHole, Offset.zero);
    canvas.drawPath(aPath, aPaint);

    // Stylized geometric "L" (right)
    final lVertical = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.62, h * 0.14, w * 0.15, h * 0.72),
      Radius.circular(w * 0.045),
    );
    final lHorizontal = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.62, h * 0.71, w * 0.32, h * 0.15),
      Radius.circular(w * 0.045),
    );
    // Fill the two legs together to avoid a darker seam with translucent ink.
    canvas.drawPath(
      Path()
        ..addRRect(lVertical)
        ..addRRect(lHorizontal),
      lPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _AniListMarkPainter oldDelegate) =>
      oldDelegate.primary != primary || oldDelegate.secondary != secondary;
}

const ColorFilter _kMutedFilter = ColorFilter.matrix(<double>[
  0.2126, 0.7152, 0.0722, 0, 0, //
  0.2126, 0.7152, 0.0722, 0, 0,
  0.2126, 0.7152, 0.0722, 0, 0,
  0, 0, 0, 0.50, 0,
]);

/// An image-based service icon with optional tint, muting and corner badge.
///
/// Supply an [AssetImage] from the host bundle or another [ImageProvider].
/// Badge presets account for the optical padding of their respective marks.
/// They never load or bundle third-party assets by name.
class NouveauBrandIcon extends StatelessWidget {
  const NouveauBrandIcon({
    super.key,
    required this.image,
    this.size = 18,
    this.color,
    this.muted = false,
    this.paddingFraction = 0,
    this.indicator,
    this.indicatorColor,
    this.semanticLabel,
  }) : assert(size > 0),
       assert(paddingFraction >= 0 && paddingFraction < .5);

  /// The pink television mark has a wider silhouette than the other badges.
  const NouveauBrandIcon.bangumiBadge({
    Key? key,
    required ImageProvider image,
    double size = 38,
    bool muted = false,
    String? semanticLabel,
  }) : this(
         key: key,
         image: image,
         size: size,
         muted: muted,
         paddingFraction: .06,
         semanticLabel: semanticLabel,
       );

  /// Optionally indicate a CDN-backed source with a small lightning badge.
  const NouveauBrandIcon.kazumiBadge({
    Key? key,
    required ImageProvider image,
    double size = 38,
    bool muted = false,
    bool cdn = false,
    String? semanticLabel,
  }) : this(
         key: key,
         image: image,
         size: size,
         muted: muted,
         paddingFraction: .04,
         indicator: cdn ? Icons.bolt_rounded : null,
         indicatorColor: const Color(0xFF4CAF50),
         semanticLabel: semanticLabel,
       );

  /// An optically centered round badge.
  const NouveauBrandIcon.animekoBadge({
    Key? key,
    required ImageProvider image,
    double size = 38,
    bool muted = false,
    String? semanticLabel,
  }) : this(
         key: key,
         image: image,
         size: size,
         muted: muted,
         paddingFraction: .05,
         semanticLabel: semanticLabel,
       );

  final ImageProvider image;
  final double size;

  /// Leave unset to preserve the original artwork.
  final Color? color;

  /// Desaturates the image and halves its opacity.
  final bool muted;

  /// Inset on each side as a fraction of [size].
  final double paddingFraction;

  /// Optional marker at the bottom right of the artwork.
  final IconData? indicator;
  final Color? indicatorColor;

  /// Omit when an adjacent label already identifies the service.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final dimension = size * (1 - paddingFraction * 2);
    Widget artwork = Image(
      image: image,
      width: dimension,
      height: dimension,
      color: color,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
      excludeFromSemantics: true,
    );
    if (muted) {
      artwork = ColorFiltered(colorFilter: _kMutedFilter, child: artwork);
    }
    final marker = indicator;
    final scheme = Theme.of(context).colorScheme;
    final tint = muted ? scheme.outline : indicatorColor ?? scheme.primary;
    final scale = size / 38;
    final icon = SizedBox.square(
      dimension: size,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          artwork,
          if (marker != null)
            Positioned(
              right: -2 * scale,
              bottom: -2 * scale,
              child: Container(
                width: 15 * scale,
                height: 15 * scale,
                decoration: BoxDecoration(
                  color: scheme.surface,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: tint.withValues(alpha: .55),
                    width: scale,
                  ),
                ),
                alignment: Alignment.center,
                child: Icon(marker, size: 11 * scale, color: tint),
              ),
            ),
        ],
      ),
    );
    return semanticLabel == null
        ? icon
        : Semantics(
            label: semanticLabel,
            image: true,
            excludeSemantics: true,
            child: icon,
          );
  }
}

/// Overlapping marks for two related services, fitted into one badge slot.
class NouveauBrandPair extends StatelessWidget {
  const NouveauBrandPair({
    super.key,
    required this.first,
    required this.second,
    this.size = 38,
    this.muted = false,
  }) : assert(size > 0);

  final ImageProvider first;
  final ImageProvider second;
  final double size;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final mini = size * .62;
    return SizedBox.square(
      dimension: size,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: 0,
            child: NouveauBrandIcon(image: first, size: mini, muted: muted),
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: NouveauBrandIcon(image: second, size: mini, muted: muted),
          ),
        ],
      ),
    );
  }
}
