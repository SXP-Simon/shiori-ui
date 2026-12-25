import 'package:flutter/widgets.dart';

import 'color_scheme.dart';
import 'localizations.dart';
import 'motion.dart';
import 'surface.dart';
import 'theme_data.dart';
import 'typography.dart';

/// Provides a [ShioriThemeData] configuration to descendant widgets.
class ShioriTheme extends InheritedWidget {
  const ShioriTheme({
    super.key,
    required this.data,
    required super.child,
  });

  final ShioriThemeData data;

  /// Returns the enclosing [ShioriThemeData], falling back to
  /// [ShioriThemeData.muchaLight] when no [ShioriTheme] ancestor exists.
  static ShioriThemeData of(BuildContext context) {
    return maybeOf(context) ?? ShioriThemeData.muchaLight();
  }

  /// Returns the enclosing [ShioriThemeData], or `null` if absent.
  static ShioriThemeData? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<ShioriTheme>()?.data;
  }

  @override
  bool updateShouldNotify(ShioriTheme oldWidget) {
    return oldWidget.data != data;
  }
}

/// Interpolation tween for [ShioriThemeData].
class ShioriThemeDataTween extends Tween<ShioriThemeData> {
  ShioriThemeDataTween({super.begin, super.end});

  @override
  ShioriThemeData lerp(double t) {
    final ShioriThemeData? start = begin;
    final ShioriThemeData? finish = end;
    if (start == null && finish == null) {
      return ShioriThemeData.muchaLight();
    }
    if (start == null) return finish!;
    if (finish == null) return start;
    return ShioriThemeData.lerp(start, finish, t);
  }
}

/// Smoothly transitions descendant widgets whenever [data] changes.
class ShioriAnimatedTheme extends ImplicitlyAnimatedWidget {
  const ShioriAnimatedTheme({
    super.key,
    required this.data,
    super.duration = ShioriMotion.themeTransitionDuration,
    super.curve = ShioriMotion.bloomCurve,
    super.onEnd,
    required this.child,
  });

  final ShioriThemeData data;
  final Widget child;

  @override
  AnimatedWidgetBaseState<ShioriAnimatedTheme> createState() =>
      _ShioriAnimatedThemeState();
}

class _ShioriAnimatedThemeState
    extends AnimatedWidgetBaseState<ShioriAnimatedTheme> {
  ShioriThemeDataTween? _data;

  @override
  void forEachTween(TweenVisitor<dynamic> visitor) {
    _data =
        visitor(
              _data,
              widget.data,
              (dynamic value) =>
                  ShioriThemeDataTween(begin: value as ShioriThemeData),
            )
            as ShioriThemeDataTween?;
  }

  @override
  Widget build(BuildContext context) {
    final bool disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final ShioriThemeData resolved = disableAnimations || _data == null
        ? widget.data
        : _data!.evaluate(animation);
    return ShioriTheme(
      data: resolved,
      child: widget.child,
    );
  }
}

/// Ergonomic theme and localization accessors on [BuildContext].
extension ShioriBuildContext on BuildContext {
  ShioriThemeData get shioriTheme => ShioriTheme.of(this);
  ShioriColorScheme get shioriColors => shioriTheme.colorScheme;
  ShioriTypography get shioriText => shioriTheme.typography;
  ShioriLocalizations get shioriL10n => ShioriLocalizations.of(this);
  ShioriSurfaceLevel get shioriSurfaceLevel => ShioriSurfaceScope.of(this);
}
