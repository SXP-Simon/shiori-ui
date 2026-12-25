import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/widgets.dart';

import '../overlays/toast.dart';
import '../surfaces/paper_grain.dart';
import '../surfaces/theme_cross_fade.dart';
import '../theme/motion.dart';
import '../theme/palette.dart';
import '../theme/theme.dart';

/// Root application shell wiring [WidgetsApp] with `shiori_ui` theming,
/// typography, selection styling, editing shortcuts, smooth scroll physics,
/// [ShioriThemeCrossFade], and [ShioriToastHost] without any `Material` dependency.
class ShioriApp extends StatelessWidget {
  const ShioriApp({
    super.key,
    this.title = 'Shiori UI',
    this.theme,
    this.themeRevealOrigin,
    this.home,
    this.builder,
    this.debugShowCheckedModeBanner = false,
    this.color,
    this.shortcuts,
    this.actions,
    this.locale,
    this.localizationsDelegates,
    this.supportedLocales = const <Locale>[
      Locale('zh', 'CN'),
      Locale('en', 'US'),
    ],
    this.onGenerateRoute,
    this.onUnknownRoute,
    this.routes = const <String, WidgetBuilder>{},
    this.initialRoute,
    this.navigatorKey,
  });

  final String title;
  final ShioriThemeData? theme;
  final Offset? themeRevealOrigin;
  final Widget? home;
  final TransitionBuilder? builder;
  final bool debugShowCheckedModeBanner;
  final Color? color;
  final Map<ShortcutActivator, Intent>? shortcuts;
  final Map<Type, Action<Intent>>? actions;
  final Locale? locale;
  final Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates;
  final Iterable<Locale> supportedLocales;
  final RouteFactory? onGenerateRoute;
  final RouteFactory? onUnknownRoute;
  final Map<String, WidgetBuilder> routes;
  final String? initialRoute;
  final GlobalKey<NavigatorState>? navigatorKey;

  ShioriThemeData _resolveTheme(BuildContext context) {
    final explicit = theme;
    if (explicit != null) return explicit;
    final brightness =
        MediaQuery.maybePlatformBrightnessOf(context) ??
        WidgetsBinding.instance.platformDispatcher.platformBrightness;
    return ShioriThemeData.fromPreset(
      ShioriThemePreset.washi,
      brightness: brightness,
    );
  }

  PageRoute<T> _pageRouteBuilder<T>(
    RouteSettings settings,
    WidgetBuilder pageBuilder,
  ) {
    return PageRouteBuilder<T>(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 240),
      reverseTransitionDuration: const Duration(milliseconds: 180),
      pageBuilder: (
        BuildContext context,
        Animation<double> animation,
        Animation<double> secondaryAnimation,
      ) => pageBuilder(context),
      transitionsBuilder: (
        BuildContext context,
        Animation<double> animation,
        Animation<double> secondaryAnimation,
        Widget child,
      ) {
        if (context.animationsDisabled) return child;
        final curved = CurvedAnimation(
          parent: animation,
          curve: ShioriEasing.emphasizedDecelerate,
          reverseCurve: ShioriEasing.standardAccelerate,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.018),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final resolvedTheme = _resolveTheme(context);
    final mergedShortcuts = shortcuts == null
        ? WidgetsApp.defaultShortcuts
        : <ShortcutActivator, Intent>{
            ...WidgetsApp.defaultShortcuts,
            ...shortcuts!,
          };
    final mergedActions = actions == null
        ? WidgetsApp.defaultActions
        : <Type, Action<Intent>>{
            ...WidgetsApp.defaultActions,
            ...actions!,
          };

    return WidgetsApp(
      navigatorKey: navigatorKey,
      title: title,
      color: color ?? resolvedTheme.colorScheme.primary,
      debugShowCheckedModeBanner: debugShowCheckedModeBanner,
      home: home,
      routes: routes,
      initialRoute: initialRoute,
      onGenerateRoute: onGenerateRoute,
      onUnknownRoute: onUnknownRoute,
      locale: locale,
      localizationsDelegates: localizationsDelegates,
      supportedLocales: supportedLocales,
      textStyle: resolvedTheme.typography.bodyMedium,
      shortcuts: mergedShortcuts,
      actions: mergedActions,
      pageRouteBuilder: _pageRouteBuilder,
      builder: (BuildContext context, Widget? child) {
        final effectiveChild = child ?? const SizedBox.shrink();
        final wrappedContent = DefaultTextEditingShortcuts(
          child: Actions(
            actions: mergedActions,
            child: ShioriTheme(
              data: resolvedTheme,
              child: DefaultTextStyle(
                style: resolvedTheme.typography.bodyMedium,
                child: DefaultSelectionStyle(
                  selectionColor: resolvedTheme.colorScheme.primary.withValues(
                    alpha: resolvedTheme.isDark ? 0.30 : 0.18,
                  ),
                  cursorColor: resolvedTheme.colorScheme.primary,
                  child: IconTheme(
                    data: IconThemeData(
                      color: resolvedTheme.colorScheme.foreground,
                      size: 18,
                    ),
                    child: ScrollConfiguration(
                      behavior: const _ShioriScrollBehavior(),
                      child: ShioriToastHost(
                        child: ShioriThemeCrossFade(
                          revealOrigin: themeRevealOrigin,
                          child: builder != null
                              ? builder!(context, effectiveChild)
                              : effectiveChild,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        return wrappedContent;
      },
    );
  }
}

class _ShioriScrollBehavior extends ScrollBehavior {
  const _ShioriScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => const <PointerDeviceKind>{
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.stylus,
    PointerDeviceKind.invertedStylus,
  };

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return child;
  }
}

/// Page scaffold establishing [ShioriSurfaceLevel.page], optional paper grain,
/// a sticky translucent [appBar], optional desktop [sidebar], scrollable [body],
/// and a floating [bottomDock].
class ShioriScaffold extends StatelessWidget {
  const ShioriScaffold({
    super.key,
    this.appBar,
    this.sidebar,
    required this.body,
    this.bottomDock,
    this.backgroundColor,
    this.usePaperGrain,
    this.dotGrid = false,
    this.floatingAction,
    this.resizeToAvoidBottomInset = true,
  });

  final Widget? appBar;
  final Widget? sidebar;
  final Widget body;
  final Widget? bottomDock;
  final Color? backgroundColor;
  final bool? usePaperGrain;
  final bool dotGrid;
  final Widget? floatingAction;
  final bool resizeToAvoidBottomInset;

  @override
  Widget build(BuildContext context) {
    final theme = context.shiori;
    final colors = theme.colorScheme;
    final mediaQuery = MediaQuery.maybeOf(context);
    final topSafe = mediaQuery?.padding.top ?? 0;
    final bottomSafe = mediaQuery?.padding.bottom ?? 0;
    final bottomKeyboard = resizeToAvoidBottomInset
        ? (mediaQuery?.viewInsets.bottom ?? 0)
        : 0.0;

    final enableGrain = usePaperGrain ?? theme.usePaperGrain;
    final resolvedBg = backgroundColor ?? colors.background;
    final appBarWidget = appBar;
    final overlapAppBar = appBarWidget is PreferredSizeWidget;
    final appBarTotalHeight = overlapAppBar
        ? appBarWidget.preferredSize.height + topSafe
        : 0.0;

    final bodyMediaQuery = mediaQuery?.copyWith(
      padding: mediaQuery.padding.copyWith(
        top: overlapAppBar ? appBarTotalHeight : mediaQuery.padding.top,
        bottom: bottomDock != null ? bottomSafe + 88 : mediaQuery.padding.bottom,
      ),
      viewInsets: resizeToAvoidBottomInset
          ? mediaQuery.viewInsets.copyWith(bottom: 0)
          : mediaQuery.viewInsets,
    );

    Widget contentArea = Stack(
      fit: StackFit.expand,
      children: <Widget>[
        bodyMediaQuery != null
            ? MediaQuery(data: bodyMediaQuery, child: body)
            : body,
        if (bottomDock != null)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: bottomDock!,
          ),
        if (floatingAction != null)
          Positioned(
            right: 24,
            bottom: bottomSafe + (bottomDock != null ? 92 : 24),
            child: floatingAction!,
          ),
      ],
    );

    if (sidebar != null) {
      contentArea = Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: EdgeInsets.only(top: overlapAppBar ? appBarTotalHeight : 0),
            child: sidebar!,
          ),
          Expanded(child: contentArea),
        ],
      );
    }

    Widget shell;
    if (appBarWidget != null && overlapAppBar) {
      shell = Stack(
        fit: StackFit.expand,
        children: <Widget>[
          contentArea,
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: appBarWidget,
          ),
        ],
      );
    } else if (appBarWidget != null) {
      shell = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          appBarWidget,
          Expanded(child: contentArea),
        ],
      );
    } else {
      shell = contentArea;
    }

    if (bottomKeyboard > 0) {
      shell = Padding(
        padding: EdgeInsets.only(bottom: bottomKeyboard),
        child: shell,
      );
    }

    if (enableGrain || dotGrid) {
      shell = ShioriPaperGrain(
        dotGrid: dotGrid,
        opacity: enableGrain ? null : 0.0,
        child: shell,
      );
    }

    return ShioriSurfaceScope(
      level: ShioriSurfaceLevel.page,
      child: ColoredBox(
        color: resolvedBg,
        child: shell,
      ),
    );
  }
}
