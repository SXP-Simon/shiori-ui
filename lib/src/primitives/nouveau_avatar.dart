import 'package:flutter/material.dart';

import 'nouveau_network_image.dart';

/// A circular avatar or a cropped portrait using [NouveauNetworkImage].
///
/// The default size is 48 × 48. To show a poster, set [height] and [radius].
/// If a [child] is supplied it replaces the network image entirely, including
/// the fallback request. This lets the host supply an access-controlled image.
class NouveauAvatar extends StatelessWidget {
  const NouveauAvatar({
    super.key,
    this.url = '',
    this.fallbackUrl = '',
    this.name = '',
    this.size = 48,
    this.height,
    this.radius,
    this.alignment = Alignment.center,
    this.fallbackIcon = Icons.person_outline_rounded,
    this.placeholder,
    this.child,
    this.semanticLabel,
    this.decodeToDisplaySize = true,
  }) : assert(size > 0),
       assert(height == null || height > 0),
       assert(radius == null || radius >= 0);

  final String url;
  final String fallbackUrl;

  /// The first grapheme is used as a fallback when [placeholder] is absent.
  final String name;

  /// Width in logical pixels. Also sets the height unless [height] is supplied.
  final double size;
  final double? height;
  final double? radius;
  final AlignmentGeometry alignment;
  final IconData fallbackIcon;
  final Widget? placeholder;
  final Widget? child;

  /// Omit for decorative images alongside the corresponding name.
  final String? semanticLabel;
  final bool decodeToDisplaySize;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final initial = name.trim().characters.firstOrNull;
    final fallback = ExcludeSemantics(
      child: ColoredBox(
        color: initial == null || placeholder != null
            ? scheme.surfaceContainerHigh
            : scheme.primaryContainer,
        child: Center(
          child:
              placeholder ??
              (initial == null
                  ? Icon(
                      fallbackIcon,
                      size: size.clamp(16, 48) * .68,
                      color: scheme.primary,
                    )
                  : Text(
                      initial,
                      style: TextStyle(
                        color: scheme.onPrimaryContainer,
                        fontSize: size * .4,
                      ),
                      textScaler: TextScaler.noScaling,
                    )),
        ),
      ),
    );
    final shape = BorderRadius.circular(radius ?? size / 2);
    final custom = child;
    final image = SizedBox(
      width: size,
      height: height ?? size,
      child: custom == null
          ? NouveauNetworkImage(
              url: url,
              fallbackUrl: fallbackUrl,
              alignment: alignment,
              borderRadius: shape,
              placeholder: fallback,
              decodeToDisplaySize: decodeToDisplaySize,
            )
          : ClipRRect(borderRadius: shape, child: custom),
    );
    return semanticLabel == null
        ? image
        : Semantics(
            label: semanticLabel,
            image: true,
            excludeSemantics: true,
            child: image,
          );
  }
}
