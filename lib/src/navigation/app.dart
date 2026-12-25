import 'package:flutter/widgets.dart';

import '../theme/theme_barrel.dart';
import 'scroll_behavior.dart';

/// Controls which [ShioriThemeData] preset [ShioriApp] selects.
enum ShioriThemeMode {
  /// Follows the enclosing platform brightness (light or dark).
  system,

  /// Always uses the daylight [ShioriApp.theme].
  light,

  /// Always uses the nocturnal [ShioriApp.darkTheme].
  dark,
}

/// Pure `WidgetsApp` root widget configured for the Art Nouveau design system.
///
/// Wraps application routes and overlays in [ShioriAnimatedTheme],
/// [ShioriLocalizationsScope], [ScrollConfiguration] with [ShioriScrollBehavior],
/// and a serene fade-plus-rise default page transition.
class ShioriApp extends StatefulWidget {
  /// Creates a Shiori UI application root.
  const ShioriApp({
    super.key,
    this.home,
    this.routes,
    this.initialRoute,
    this.onGenerateRoute,
    this.onUnknownRoute,
    this.navigatorKey,
    this.builder,
    this.title = '',
    this.onGenerateTitle,
    this.theme,
    this.darkTheme,
    this.themeMode = ShioriThemeMode.system,
    this.locale,
    this.supportedLocales = const <Locale>[
      Locale('en', 'US'),
      Locale('zh', 'CN'),
    ],
    this.localizationsDelegates,
    this.localizations,
    this.debugShowCheckedModeBanner = false,
    this.pageTransitionDuration,
    this.shortcuts,
    this.actions,
  });

  /// Default route widget rendered for `/`.
  final Widget? home;

  /// Named route table resolved when pushing routes.
  final Map<String, WidgetBuilder>? routes;

  /// Initial route name when overriding [Navigator.defaultRouteName].
  final String? initialRoute;

  /// Fallback route generator for dynamic route names.
  final RouteFactory? onGenerateRoute;

  /// Handler invoked when no route matches a requested name.
  final RouteFactory? onUnknownRoute;

  /// Optional key granting external access to the root [NavigatorState].
  final GlobalKey<NavigatorState>? navigatorKey;

  /// Optional wrapper inserted around the [Navigator] subtree.
  final TransitionBuilder? builder;

  /// Static application title passed to the operating system.
  final String title;

  /// Dynamic title callback taking precedence over [title].
  final GenerateAppTitle? onGenerateTitle;

  /// Daylight theme preset; defaults to [ShioriThemeData.muchaLight].
  final ShioriThemeData? theme;

  /// Moonlight Conservatory theme preset; defaults to [ShioriThemeData.muchaDark].
  final ShioriThemeData? darkTheme;

  /// Strategy selecting between [theme] and [darkTheme].
  final ShioriThemeMode themeMode;

  /// Optional explicit locale override.
  final Locale? locale;

  /// Locales supported by the application.
  final Iterable<Locale> supportedLocales;

  /// Additional localization delegates merged into [WidgetsApp].
  final Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates;

  /// Explicit [ShioriLocalizations] override applied across descendants.
  final ShioriLocalizations? localizations;

  /// Displays the debug banner in debug mode when `true`.
  final bool debugShowCheckedModeBanner;

  /// Duration for the default fade-plus-rise page transition.
  final Duration? pageTransitionDuration;

  /// Additional keyboard shortcuts registered on the application root.
  final Map<ShortcutActivator, Intent>? shortcuts;

  /// Additional actions registered on the application root.
  final Map<Type, Action<Intent>>? actions;

  @override
  State<ShioriApp> createState() => _ShioriAppState();
}

class _ShioriAppState extends State<ShioriApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangePlatformBrightness() {
    if (widget.themeMode == ShioriThemeMode.system && mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  ShioriThemeData _resolveTheme(BuildContext context) {
    final Brightness platformBrightness =
        MediaQuery.maybePlatformBrightnessOf(context) ??
        WidgetsBinding.instance.platformDispatcher.platformBrightness;

    return switch (widget.themeMode) {
      ShioriThemeMode.light => widget.theme ?? ShioriThemeData.muchaLight(),
      ShioriThemeMode.dark => widget.darkTheme ?? ShioriThemeData.muchaDark(),
      ShioriThemeMode.system =>
        platformBrightness == Brightness.dark
            ? (widget.darkTheme ?? ShioriThemeData.muchaDark())
            : (widget.theme ?? ShioriThemeData.muchaLight()),
    };
  }

  ShioriLocalizations _resolveLocalizations(BuildContext context) {
    final ShioriLocalizations? explicit = widget.localizations;
    if (explicit != null) {
      return explicit;
    }
    final Locale? activeLocale =
        widget.locale ?? Localizations.maybeLocaleOf(context);
    if (activeLocale != null &&
        activeLocale.languageCode.toLowerCase().startsWith('zh')) {
      return ShioriLocalizations.zh();
    }
    return ShioriLocalizations.en();
  }

  PageRoute<T> _buildPageRoute<T>(
    RouteSettings settings,
    WidgetBuilder builder,
  ) {
    final Duration duration =
        widget.pageTransitionDuration ?? ShioriMotion.unfurlDuration;
    return PageRouteBuilder<T>(
      settings: settings,
      transitionDuration: duration,
      reverseTransitionDuration: duration,
      pageBuilder:
          (
            BuildContext context,
            Animation<double> animation,
            Animation<double> secondaryAnimation,
          ) => builder(context),
      transitionsBuilder:
          (
            BuildContext context,
            Animation<double> animation,
            Animation<double> secondaryAnimation,
            Widget child,
          ) {
            if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
              return child;
            }
            final Animation<double> curved = animation.drive(
              CurveTween(curve: ShioriMotion.unfurlCurve),
            );
            return FadeTransition(
              opacity: curved,
              child: AnimatedBuilder(
                animation: curved,
                builder: (BuildContext context, Widget? inner) {
                  return Transform.translate(
                    offset: Offset(0.0, 10.0 * (1.0 - curved.value)),
                    child: inner,
                  );
                },
                child: child,
              ),
            );
          },
    );
  }

  Route<dynamic>? _onGenerateRoute(RouteSettings settings) {
    final String? name = settings.name;
    WidgetBuilder? builder;

    if (name == Navigator.defaultRouteName && widget.home != null) {
      builder = (BuildContext context) => widget.home!;
    } else if (widget.routes != null && name != null) {
      builder = widget.routes![name];
    }

    if (builder != null) {
      return _buildPageRoute<dynamic>(settings, builder);
    }

    return widget.onGenerateRoute?.call(settings);
  }

  @override
  Widget build(BuildContext context) {
    final ShioriThemeData resolvedTheme = _resolveTheme(context);

    return WidgetsApp(
      navigatorKey: widget.navigatorKey,
      color: resolvedTheme.colorScheme.primary,
      title: widget.title,
      onGenerateTitle: widget.onGenerateTitle,
      initialRoute: widget.initialRoute,
      onGenerateRoute: _onGenerateRoute,
      onUnknownRoute: widget.onUnknownRoute,
      pageRouteBuilder: _buildPageRoute,
      locale: widget.locale,
      supportedLocales: widget.supportedLocales,
      localizationsDelegates: widget.localizationsDelegates,
      debugShowCheckedModeBanner: widget.debugShowCheckedModeBanner,
      shortcuts: widget.shortcuts,
      actions: widget.actions,
      textStyle: resolvedTheme.typography.body.copyWith(
        color: resolvedTheme.colorScheme.ink,
      ),
      builder: (BuildContext appContext, Widget? child) {
        final ShioriThemeData activeTarget = _resolveTheme(appContext);
        final Widget content = widget.builder != null
            ? widget.builder!(appContext, child)
            : (child ?? const SizedBox.shrink());

        return ShioriAnimatedTheme(
          data: activeTarget,
          duration: ShioriMotion.themeTransitionDuration,
          curve: ShioriMotion.bloomCurve,
          child: Builder(
            builder: (BuildContext themedContext) {
              final ShioriThemeData theme = ShioriTheme.of(themedContext);
              final ShioriColorScheme colors = theme.colorScheme;
              final ShioriLocalizations l10n = _resolveLocalizations(
                themedContext,
              );

              return ShioriLocalizationsScope(
                localizations: l10n,
                child: ScrollConfiguration(
                  behavior: const ShioriScrollBehavior(),
                  child: ColoredBox(
                    color: colors.background,
                    child: DefaultTextStyle(
                      style: theme.typography.body.copyWith(color: colors.ink),
                      child: content,
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
