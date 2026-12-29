import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui/shiori_ui.dart';

final surface = find.byKey(const ValueKey('shiori-toast-surface'));

Future<BuildContext> _open(
  WidgetTester t, {
  Size size = const Size(390, 844),
  Brightness brightness = Brightness.dark,
  BotanicalPalette palette = BotanicalPalette.coralRose,
  double scale = 1,
  double keyboard = 0,
  EdgeInsets safe = const EdgeInsets.only(top: 27, bottom: 16),
  bool reduced = false,
  bool accessible = false,
  VoidCallback? onTap,
}) async {
  t.view
    ..devicePixelRatio = 1
    ..physicalSize = size;
  addTearDown(t.view.reset);
  late BuildContext context;
  await t.pumpWidget(
    MaterialApp(
      theme: buildNouveauTheme(palette, brightness),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          viewPadding: safe,
          viewInsets: EdgeInsets.only(bottom: keyboard),
          textScaler: TextScaler.linear(scale),
          disableAnimations: reduced,
          accessibleNavigation: accessible,
        ),
        child: child!,
      ),
      home: Scaffold(
        body: Builder(
          builder: (ctx) {
            context = ctx;
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onTap,
              child: const SizedBox.expand(),
            );
          },
        ),
      ),
    ),
  );
  return context;
}

Future<void> _shown(WidgetTester t) async {
  await t.pump();
  await t.pump(const Duration(milliseconds: 210));
  expect(surface, findsOneWidget);
  expect(t.takeException(), isNull);
}

void main() {
  for (final brightness in Brightness.values) {
    testWidgets(
      '$brightness uses a tonal, legible surface across all botanical palettes',
      (t) async {
        for (final palette in BotanicalPalette.values) {
          final context = await _open(
            t,
            palette: palette,
            brightness: brightness,
          );
          await t.pumpAndSettle();
          showNouveauToast(context, '已加入书签匣', tone: NouveauToastTone.success);
          await _shown(t);
          final card = t.widget<Container>(surface);
          final fill = (card.decoration as BoxDecoration).color!;
          final ink = t.widget<Text>(find.text('已加入书签匣')).style!.color!;
          final light = brightness == Brightness.light;
          final fallback = Theme.of(context).snackBarTheme;
          expect(fill.a, 1);
          expect(fallback.behavior, SnackBarBehavior.floating);
          expect(fallback.backgroundColor, fill);
          expect(fallback.contentTextStyle?.color, ink);
          expect(ThemeData.estimateBrightnessForColor(fill), brightness);
          final a = fill.computeLuminance() + .05;
          final b = ink.computeLuminance() + .05;
          expect(light ? a / b : b / a, greaterThanOrEqualTo(4.5));
          final c = fallback.actionTextColor!.computeLuminance() + .05;
          expect(light ? a / c : c / a, greaterThanOrEqualTo(4.5));
          final area = t.getRect(surface);
          expect(area.width, lessThan(320));
          expect(area.height, inInclusiveRange(48, 60));
          expect(area.bottom, lessThanOrEqualTo(844 - 92 - 16));
          expect(find.byIcon(Icons.check_rounded), findsOneWidget);
          expect(
            find.descendant(
              of: find.byType(NouveauToast),
              matching: find.byWidgetPredicate(
                (w) => w is Semantics && w.properties.liveRegion == true,
              ),
            ),
            findsOneWidget,
          );
          dismissNouveauToast(context);
          await t.pump();
        }
      },
    );
  }

  testWidgets(
    'only the latest result is shown, duplicate taps restart expiry and leave content tappable',
    (t) async {
      var taps = 0;
      final context = await _open(t, onTap: () => taps++);
      showNouveauToast(context, 'first');
      showNouveauToast(context, 'second', tone: NouveauToastTone.error);
      showNouveauToast(context, 'last', tone: NouveauToastTone.success);
      await _shown(t);
      expect(find.text('first'), findsNothing);
      expect(find.text('second'), findsNothing);
      await t.tapAt(t.getCenter(surface));
      expect(taps, 1);
      await t.pump(const Duration(milliseconds: 1710));
      showNouveauToast(context, 'last', tone: NouveauToastTone.success);
      await t.pump();
      await t.pump(const Duration(milliseconds: 600));
      expect(find.text('last'), findsOneWidget);
      await t.pump(const Duration(seconds: 2));
      await t.pump(const Duration(milliseconds: 150));
      expect(find.byType(NouveauToast), findsNothing);
      await t.pump(const Duration(seconds: 5));
      expect(surface, findsNothing);
    },
  );

  testWidgets(
    'a sheet receives its own message above the sheet with large type and a keyboard',
    (t) async {
      final context = await _open(
        t,
        size: const Size(320, 620),
        scale: 1.8,
        keyboard: 240,
      );
      late BuildContext sheet;
      unawaited(
        showModalBottomSheet<void>(
          context: context,
          builder: (host) {
            sheet = host;
            return const SizedBox(height: 100);
          },
        ),
      );
      await t.pumpAndSettle();
      showNouveauToast(sheet, '连接失败，请检查网络后重试。', tone: NouveauToastTone.error);
      await _shown(t);
      final bounds = t.getRect(surface);
      expect(bounds.top, greaterThanOrEqualTo(27));
      expect(bounds.bottom, lessThan(620 - 240));
      expect(bounds.left, greaterThanOrEqualTo(16));
      expect(bounds.right, lessThanOrEqualTo(304));
      expect(find.byIcon(Icons.report_gmailerrorred_rounded), findsOneWidget);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(sheet.mounted, isFalse);
      showNouveauToast(sheet, 'should be ignored');
      expect(find.text('should be ignored'), findsNothing);
    },
  );

  for (final (size, scale, keyboard) in [
    (const Size(320, 568), 2.0, 220.0),
    (const Size(568, 270), 2.0, 162.0),
    (const Size(1140, 820), 1.0, 0.0),
  ]) {
    testWidgets(
      'undo at $size, $scale× and $keyboard keyboard inset is a single reachable action',
      (t) async {
        final context = await _open(
          t,
          size: size,
          scale: scale,
          keyboard: keyboard,
          reduced: true,
        );
        var calls = 0;
        showNouveauToast(
          context,
          'History entry removed',
          tone: NouveauToastTone.success,
          action: (
            label: 'Undo',
            onTap: () {
              calls++;
              showNouveauToast(
                context,
                'Restored',
                tone: NouveauToastTone.success,
              );
            },
          ),
        );
        await t.pump();
        expect(find.text('Undo').hitTestable(), findsOneWidget);
        expect(t.getSize(surface).width, lessThanOrEqualTo(416));
        expect(t.getBottomRight(surface).dy, lessThan(size.height - keyboard));
        await t.tap(find.text('Undo'));
        await t.pump();
        expect(calls, 1);
        expect(find.text('Undo'), findsNothing);
        expect(find.text('Restored'), findsOneWidget);
        await t.pump(const Duration(seconds: 3));
        expect(surface, findsNothing);
        expect(t.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'screen readers get longer to read and no entry survives disposal',
    (t) async {
      final context = await _open(t, accessible: true);
      showNouveauToast(context, 'A long error', tone: NouveauToastTone.warning);
      await t.pump();
      await t.pump(const Duration(seconds: 6));
      expect(surface, findsOneWidget);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 10));
      expect(t.takeException(), isNull);
    },
  );

  testWidgets('an expired action cannot return when navigating back', (
    t,
  ) async {
    final context = await _open(t);
    var undos = 0;
    showNouveauToast(
      context,
      'Removed',
      tone: NouveauToastTone.success,
      action: (label: 'Undo', onTap: () => undos++),
    );
    await _shown(t);
    final original = t.widget<TextButton>(
      find.widgetWithText(TextButton, 'Undo'),
    );
    unawaited(
      Navigator.of(
        context,
      ).push<void>(MaterialPageRoute(builder: (_) => const Scaffold())),
    );
    await t.pumpAndSettle();
    await t.pump(const Duration(seconds: 7));
    await t.pumpAndSettle();
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.text('Undo'), findsNothing);
    original.onPressed!();
    expect(undos, 0);
  });

  testWidgets('an inline toast respects theming and is owned by its host', (
    t,
  ) async {
    var tapped = false;
    await t.pumpWidget(
      MaterialApp(
        theme: ThemeData(
          snackBarTheme: const SnackBarThemeData(
            backgroundColor: Colors.black,
            contentTextStyle: TextStyle(color: Colors.white),
          ),
        ),
        home: Center(
          child: NouveauToast(
            message: 'Offline',
            icon: Icons.cloud_off,
            accentColor: Colors.amber,
            action: (label: 'Retry', onTap: () => tapped = true),
          ),
        ),
      ),
    );
    final decoration = t.widget<Container>(surface).decoration as BoxDecoration;
    expect(decoration.color, Colors.black);
    expect(t.widget<Text>(find.text('Offline')).style!.color, Colors.white);
    expect(t.widget<Icon>(find.byIcon(Icons.cloud_off)).color, Colors.amber);
    await t.tap(find.text('Retry'));
    await t.pump(const Duration(seconds: 20));
    expect(tapped, isTrue);
    expect(find.text('Offline'), findsOneWidget);
  });

  testWidgets('a navigator overlay context can both show and dismiss', (
    t,
  ) async {
    final context = await _open(t, reduced: true);
    final root = Navigator.of(context).overlay!.context;
    showNouveauToast(root, 'At the top', position: NouveauToastPosition.top);
    await t.pump();
    expect(t.getTopLeft(surface).dy, 27 + 18);
    showNouveauToast(root, '   ');
    await t.pump();
    expect(find.text('At the top'), findsOneWidget);
    dismissNouveauToast(root);
    dismissNouveauToast(root);
    await t.pump();
    expect(surface, findsNothing);
  });

  testWidgets('local overlays keep their own theme and dismissal scope', (
    t,
  ) async {
    late BuildContext inner;
    await t.pumpWidget(
      MaterialApp(
        theme: buildNouveauTheme(BotanicalPalette.coralRose, Brightness.light),
        home: Theme(
          data: buildNouveauTheme(BotanicalPalette.azure, Brightness.dark),
          child: Navigator(
            onGenerateRoute: (_) => MaterialPageRoute<void>(
              builder: (context) {
                inner = context;
                return const Scaffold();
              },
            ),
          ),
        ),
      ),
    );
    showNouveauToast(inner, 'Window');
    showNouveauToast(inner, 'Pane', useRootOverlay: false);
    await t.pump();
    await t.pump(const Duration(milliseconds: 300));
    expect(
      Theme.of(t.element(find.text('Window'))).brightness,
      Brightness.light,
    );
    expect(Theme.of(t.element(find.text('Pane'))).brightness, Brightness.dark);
    dismissNouveauToast(inner, useRootOverlay: false);
    await t.pump();
    expect(find.text('Window'), findsOneWidget);
    expect(find.text('Pane'), findsNothing);
    dismissNouveauToast(inner);
    await t.pump();
    expect(find.byType(NouveauToast), findsNothing);
  });

  testWidgets('an opaque overlay cannot resurrect a stale action', (t) async {
    final context = await _open(t);
    var tapped = false;
    showNouveauToast(
      context,
      'Removed',
      action: (label: 'Undo', onTap: () => tapped = true),
    );
    await _shown(t);
    final stale = t.widget<TextButton>(find.byType(TextButton)).onPressed!;
    final cover = OverlayEntry(
      opaque: true,
      builder: (_) => const SizedBox.expand(),
    );
    Overlay.of(context).insert(cover);
    await t.pump();
    expect(surface, findsNothing);
    cover.remove();
    cover.dispose();
    await t.pumpAndSettle();
    stale();
    expect(tapped, isFalse);
    expect(surface, findsNothing);
  });

  testWidgets('rebuilding an overlay does not extend a custom timeout', (
    t,
  ) async {
    final context = await _open(t, reduced: true);
    showNouveauToast(
      context,
      'Temporary',
      duration: const Duration(seconds: 1),
    );
    await t.pump();
    await t.pump(const Duration(milliseconds: 800));
    final other = OverlayEntry(builder: (_) => const SizedBox.shrink());
    Overlay.of(context).insert(other);
    await t.pump();
    other.remove();
    other.dispose();
    await t.pump(const Duration(milliseconds: 250));
    expect(surface, findsNothing);
  });

  testWidgets('a duplicate can revive an exiting toast without remounting', (
    t,
  ) async {
    final context = await _open(t);
    void show() => showNouveauToast(
      context,
      'Again',
      duration: const Duration(milliseconds: 500),
    );
    show();
    await _shown(t);
    final original = t.element(surface);
    await t.pump(const Duration(milliseconds: 300));
    await t.pump(const Duration(milliseconds: 50));
    show();
    await t.pump(const Duration(milliseconds: 180));
    expect(t.element(surface), same(original));
    await t.pump(const Duration(milliseconds: 500));
    await t.pumpAndSettle();
    expect(surface, findsNothing);
  });

  testWidgets('expiration pauses while the action has keyboard focus', (
    t,
  ) async {
    final context = await _open(t, reduced: true);
    showNouveauToast(context, 'Removed', action: (label: 'Undo', onTap: () {}));
    await t.pump();
    final focus = Focus.of(t.element(find.text('Undo')));
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pump();
    expect(focus.hasFocus, isTrue);
    await t.pump(const Duration(seconds: 6));
    expect(surface, findsOneWidget);
    focus.unfocus();
    await t.pump();
    await t.pump(const Duration(seconds: 6));
    expect(surface, findsNothing);
  });

  testWidgets(
    'safe sides, large text and the keyboard leave a reachable action',
    (t) async {
      const message =
          'The complete announcement is available even when the message is very long.';
      final context = await _open(
        t,
        size: const Size(240, 640),
        safe: const EdgeInsets.fromLTRB(34, 24, 44, 14),
        scale: 2.5,
        keyboard: 280,
        reduced: true,
      );
      showNouveauToast(
        context,
        message,
        action: (label: 'Retry', onTap: () {}),
      );
      await t.pump();
      final rect = t.getRect(surface);
      expect(rect.left, greaterThanOrEqualTo(34));
      expect(rect.right, lessThanOrEqualTo(240 - 44));
      expect(rect.top, greaterThanOrEqualTo(24));
      expect(rect.bottom, lessThanOrEqualTo(640 - 280));
      expect(find.bySemanticsLabel(message), findsOneWidget);
      expect(find.text('Retry').hitTestable(), findsOneWidget);
      expect(
        t.getSize(find.byType(TextButton)).height,
        greaterThanOrEqualTo(48),
      );
      expect(
        t.getTopLeft(find.text('Retry')).dy,
        greaterThan(t.getBottomRight(find.text(message)).dy),
      );
      dismissNouveauToast(context);
      await t.pump();
    },
  );

  testWidgets('show and dismiss requests from build retain their order', (
    t,
  ) async {
    var first = true;
    await t.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            if (first) {
              first = false;
              showNouveauToast(context, 'Cancelled');
              dismissNouveauToast(context);
            }
            return const Scaffold();
          },
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(surface, findsNothing);
  });

  testWidgets('simultaneous root overlays keep separate messages', (t) async {
    final left = GlobalKey<NavigatorState>();
    final right = GlobalKey<NavigatorState>();
    Widget window(GlobalKey<NavigatorState> key) => Expanded(
      child: MaterialApp(navigatorKey: key, home: const Scaffold()),
    );
    await t.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Row(children: [window(left), window(right)]),
      ),
    );
    final leftContext = left.currentState!.overlay!.context;
    final rightContext = right.currentState!.overlay!.context;
    showNouveauToast(leftContext, 'Left');
    showNouveauToast(rightContext, 'Right');
    await t.pumpAndSettle();
    expect(find.text('Left'), findsOneWidget);
    expect(find.text('Right'), findsOneWidget);
    dismissNouveauToast(leftContext);
    await t.pump();
    expect(find.text('Left'), findsNothing);
    expect(find.text('Right'), findsOneWidget);
    dismissNouveauToast(rightContext);
    await t.pump();
  });
}
