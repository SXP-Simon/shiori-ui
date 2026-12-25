import 'package:flutter/widgets.dart';

import 'color_scheme.dart';
import 'theme.dart';
import 'tokens.dart';

/// Semantic elevation depth for nested alabaster, slate, and glass surfaces.
enum ShioriSurfaceLevel {
  ground,
  vellum,
  pavilion,
  alcove,
  stained;

  /// Advances one step deeper in the surface hierarchy for nested containers.
  ShioriSurfaceLevel get next => switch (this) {
    ShioriSurfaceLevel.ground => ShioriSurfaceLevel.vellum,
    ShioriSurfaceLevel.vellum => ShioriSurfaceLevel.pavilion,
    ShioriSurfaceLevel.pavilion => ShioriSurfaceLevel.alcove,
    ShioriSurfaceLevel.alcove => ShioriSurfaceLevel.stained,
    ShioriSurfaceLevel.stained => ShioriSurfaceLevel.stained,
  };

  /// Resolves this tier to a concrete color from [colors].
  Color resolveColor(ShioriColorScheme colors) => switch (this) {
    ShioriSurfaceLevel.ground => colors.background,
    ShioriSurfaceLevel.vellum => colors.surface,
    ShioriSurfaceLevel.pavilion => colors.surfaceElevated,
    ShioriSurfaceLevel.alcove => colors.surfaceAlcove,
    ShioriSurfaceLevel.stained => colors.surfaceTranslucent,
  };
}

/// Propagates the ambient [ShioriSurfaceLevel] to descendant widgets.
class ShioriSurfaceScope extends InheritedWidget {
  const ShioriSurfaceScope({
    super.key,
    required this.level,
    required super.child,
  });

  final ShioriSurfaceLevel level;

  /// Reads the enclosing surface tier, defaulting to [ShioriSurfaceLevel.ground].
  static ShioriSurfaceLevel of(BuildContext context) {
    return context
            .dependOnInheritedWidgetOfExactType<ShioriSurfaceScope>()
            ?.level ??
        ShioriSurfaceLevel.ground;
  }

  @override
  bool updateShouldNotify(ShioriSurfaceScope oldWidget) {
    return oldWidget.level != level;
  }
}

/// Rounded surface container that resolves its background from [ShioriSurfaceLevel]
/// and establishes a new [ShioriSurfaceScope] for its subtree.
class ShioriSurface extends StatelessWidget {
  const ShioriSurface({
    super.key,
    this.level,
    this.border,
    this.shadows,
    this.padding,
    this.borderRadius,
    required this.child,
  });

  /// Explicit surface tier; when omitted, advances the enclosing scope via
  /// [ShioriSurfaceLevel.next].
  final ShioriSurfaceLevel? level;
  final BoxBorder? border;
  final List<BoxShadow>? shadows;
  final EdgeInsetsGeometry? padding;
  final BorderRadius? borderRadius;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ShioriColorScheme colors = ShioriTheme.of(context).colorScheme;
    final ShioriSurfaceLevel effectiveLevel =
        level ?? ShioriSurfaceScope.of(context).next;
    final BorderRadius effectiveRadius =
        borderRadius ?? ShioriRadius.cardBorder;

    return ShioriSurfaceScope(
      level: effectiveLevel,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: effectiveLevel.resolveColor(colors),
          border: border,
          borderRadius: effectiveRadius,
          boxShadow: shadows,
        ),
        child: padding != null ? Padding(padding: padding!, child: child) : child,
      ),
    );
  }
}
