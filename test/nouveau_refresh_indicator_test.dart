import 'dart:async';
import 'dart:ui' show SemanticsAction;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui/shiori_ui.dart';

Widget _app(
  Widget child, {
  BotanicalPalette palette = BotanicalPalette.iris,
  Brightness brightness = Brightness.light,
  bool reduced = false,
  bool chinese = false,
  double scale = 1,
}) => MaterialApp(
  theme: buildNouveauTheme(palette, brightness),
  themeAnimationDuration: Duration.zero,
  localizationsDelegates: [if (chinese) const _ChineseMaterialDelegate()],
  home: Scaffold(
    body: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          disableAnimations: reduced,
          textScaler: TextScaler.linear(scale),
        ),
        child: SizedBox(width: 280, height: 260, child: child),
      ),
    ),
  ),
);

class _ChineseMaterialDelegate
    extends LocalizationsDelegate<MaterialLocalizations> {
  const _ChineseMaterialDelegate();
  @override
  bool isSupported(Locale locale) => true;
  @override
  Future<MaterialLocalizations> load(Locale locale) =>
      SynchronousFuture(_ChineseMaterial());
  @override
  bool shouldReload(_ChineseMaterialDelegate old) => false;
}

class _ChineseMaterial extends DefaultMaterialLocalizations {
  @override
  String get refreshIndicatorSemanticLabel => '刷新';
}

Widget _list([Widget? child]) => ListView(
  physics: const AlwaysScrollableScrollPhysics(),
  children: [child ?? const Text('Library')],
);

Future<void> _snap(WidgetTester t) async {
  await t.pump();
  await t.pump(const Duration(milliseconds: 220));
  await t.pump();
}

Future<void> _pull(WidgetTester t, Finder view) async {
  await t.drag(view, const Offset(0, 190));
  await _snap(t);
}

void main() {
  testWidgets(
    'a short list refreshes by pulling and keeps its existing content',
    (t) async {
      final response = Completer<List<String>>();
      var items = ['First'];
      var calls = 0;
      await t.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (context, update) => NouveauRefreshIndicator(
              onRefresh: () async {
                calls++;
                final fresh = await response.future;
                if (context.mounted) update(() => items = fresh);
              },
              child: ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: items.length,
                itemBuilder: (_, index) => Text(items[index]),
              ),
            ),
          ),
        ),
      );
      await _pull(t, find.byType(ListView));
      expect(calls, 1);
      expect(find.text('First'), findsOneWidget);
      expect(find.byType(RefreshProgressIndicator), findsOneWidget);
      await _pull(t, find.byType(ListView));
      expect(calls, 1);
      response.complete(['Updated']);
      await t.pumpAndSettle();
      expect(find.text('Updated'), findsOneWidget);
      expect(find.byType(RefreshProgressIndicator), findsNothing);
    },
  );

  testWidgets(
    'the native indicator follows every palette, brightness and trigger setting',
    (t) async {
      for (final palette in BotanicalPalette.values) {
        for (final brightness in Brightness.values) {
          await t.pumpWidget(
            _app(
              NouveauRefreshIndicator(
                onRefresh: () async {},
                triggerMode: RefreshIndicatorTriggerMode.anywhere,
                edgeOffset: 12,
                displacement: 34,
                child: _list(),
              ),
              brightness: brightness,
              palette: palette,
            ),
          );
          final indicator = t.widget<RefreshIndicator>(
            find.byType(RefreshIndicator),
          );
          final scheme = buildNouveauTheme(palette, brightness).colorScheme;
          expect(indicator.color, scheme.primary);
          expect(indicator.backgroundColor, scheme.surfaceContainerLow);
          expect(indicator.triggerMode, RefreshIndicatorTriggerMode.anywhere);
          expect(indicator.edgeOffset, 12);
          expect(indicator.displacement, 34);
        }
      }
    },
  );

  testWidgets(
    'programmatic, keyboard and callback entry points share a pending request',
    (t) async {
      final key = GlobalKey<NouveauRefreshIndicatorState>();
      final pending = Completer<void>();
      var calls = 0;
      late RefreshCallback run;
      await t.pumpWidget(
        _app(
          NouveauRefreshIndicator(
            key: key,
            onRefresh: () {
              calls++;
              unawaited(run());
              return pending.future;
            },
            child: _list(),
          ),
        ),
      );
      run = t.widget<RefreshIndicator>(find.byType(RefreshIndicator)).onRefresh;
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pump();
      final show = key.currentState!.show();
      expect(key.currentState!.show(), same(show));
      await _snap(t);
      final active = run();
      await t.sendKeyEvent(LogicalKeyboardKey.f5);
      await t.pump();
      expect(calls, 1);
      pending.complete();
      await t.pumpAndSettle();
      await Future.wait([show, active]);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'asynchronous and synchronous failures settle once and permit retry',
    (t) async {
      final key = GlobalKey<NouveauRefreshIndicatorState>();
      final errors = <Object>[];
      final failure = StateError('Request failed');
      final handling = Completer<void>();
      var calls = 0;
      await t.pumpWidget(
        _app(
          NouveauRefreshIndicator(
            key: key,
            onRefresh: () {
              calls++;
              if (calls == 1) throw failure;
              if (calls == 2) return Future<void>.error(failure);
              return Future<void>.value();
            },
            onError: (error, stack) {
              errors.add(error);
              return handling.future;
            },
            child: _list(),
          ),
        ),
      );
      final first = key.currentState!.show();
      await _snap(t);
      expect(errors, [failure]);
      expect(key.currentState!.show(), same(first));
      handling.complete();
      await t.pumpAndSettle();
      await first;
      for (var i = 0; i < 2; i++) {
        final next = key.currentState!.show();
        await t.pumpAndSettle();
        await next;
      }
      expect(calls, 3);
      expect(errors, [failure, failure]);
      expect(find.textContaining('Request failed'), findsNothing);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'unhandled errors are reported through Flutter once without a stuck spinner',
    (t) async {
      final error = Exception('Offline');
      final key = GlobalKey<NouveauRefreshIndicatorState>();
      await t.pumpWidget(
        _app(
          NouveauRefreshIndicator(
            key: key,
            onRefresh: () => Future<void>.error(error),
            child: _list(),
          ),
        ),
      );
      final result = key.currentState!.show();
      await t.pumpAndSettle();
      await result;
      expect(t.takeException(), same(error));
      expect(t.takeException(), isNull);
      expect(find.byType(RefreshProgressIndicator), findsNothing);
    },
  );

  for (final started in [false, true]) {
    testWidgets(
      'detaching settles waiters and ignores late failures (started: $started)',
      (t) async {
        final error = Exception('Expired');
        final key = GlobalKey<NouveauRefreshIndicatorState>();
        final task = Completer<void>();
        var calls = 0;
        await t.pumpWidget(
          _app(
            NouveauRefreshIndicator(
              key: key,
              onRefresh: () {
                calls++;
                return task.future;
              },
              onError: (_, _) => fail('disposed error handler'),
              child: _list(),
            ),
          ),
        );
        final state = key.currentState!;
        final callback = t
            .widget<RefreshIndicator>(find.byType(RefreshIndicator))
            .onRefresh;
        final result = state.show();
        if (started) await _snap(t);
        await t.pumpWidget(const SizedBox.shrink());
        await result;
        await state.show();
        await callback();
        if (started) task.completeError(error);
        await t.pumpAndSettle();
        expect(calls, started ? 1 : 0);
        expect(t.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'disabled refresh preserves scrolling and cannot start from stale callbacks',
    (t) async {
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      final key = GlobalKey<NouveauRefreshIndicatorState>();
      var calls = 0;
      Widget page(bool enabled) => _app(
        NouveauRefreshIndicator(
          key: key,
          onRefresh: enabled
              ? () async {
                  calls++;
                }
              : null,
          child: ListView.builder(
            controller: scroll,
            itemCount: 20,
            itemExtent: 70,
            itemBuilder: (_, index) => Text('Result $index'),
          ),
        ),
      );
      await t.pumpWidget(page(true));
      final callback = t
          .widget<RefreshIndicator>(find.byType(RefreshIndicator))
          .onRefresh;
      scroll.jumpTo(120);
      await t.pumpWidget(page(false));
      expect(scroll.offset, 120);
      scroll.jumpTo(0);
      await _pull(t, find.byType(ListView));
      await callback();
      await key.currentState!.show();
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.sendKeyEvent(LogicalKeyboardKey.f5);
      await t.pumpAndSettle();
      expect(calls, 0);
      await t.pumpWidget(page(true));
      await _pull(t, find.byType(ListView));
      await t.pumpAndSettle();
      expect(calls, 1);
    },
  );

  testWidgets(
    'the default pull skips nested lists and can target a specific viewport',
    (t) async {
      var calls = 0;
      const inner = ValueKey('nested');
      Widget page(int? depth) => _app(
        NouveauRefreshIndicator(
          notificationPredicate: depth == null
              ? defaultScrollNotificationPredicate
              : (event) => event.depth == depth,
          onRefresh: () async {
            calls++;
          },
          child: ListView(
            physics: const NeverScrollableScrollPhysics(),
            children: [
              SizedBox(
                height: 180,
                child: ListView(
                  key: inner,
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: const [Text('Nested list')],
                ),
              ),
            ],
          ),
        ),
      );
      await t.pumpWidget(page(null));
      await _pull(t, find.byKey(inner));
      await t.pumpAndSettle();
      expect(calls, 0);
      await t.pumpWidget(page(1));
      await _pull(t, find.byKey(inner));
      await t.pumpAndSettle();
      expect(calls, 1);
    },
  );

  testWidgets('F5 respects the focused pane and a host shortcut override', (
    t,
  ) async {
    final nodes = [FocusNode(), FocusNode()];
    for (final node in nodes) {
      addTearDown(node.dispose);
    }
    final calls = <int>[];
    await t.pumpWidget(
      _app(
        Row(
          children: [
            for (final (i, node) in nodes.indexed)
              Expanded(
                child: NouveauRefreshIndicator(
                  shortcut: i == 0
                      ? const SingleActivator(LogicalKeyboardKey.f5)
                      : const SingleActivator(LogicalKeyboardKey.f6),
                  onRefresh: () async {
                    calls.add(i);
                  },
                  child: _list(
                    TextButton(
                      focusNode: node,
                      onPressed: () {},
                      child: Text('Pane $i'),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
    for (final node in nodes) {
      node.requestFocus();
      await t.pump();
      await t.sendKeyEvent(LogicalKeyboardKey.f5);
      await t.pumpAndSettle();
      await t.sendKeyEvent(LogicalKeyboardKey.f6);
      await t.pumpAndSettle();
    }
    expect(calls, [0, 1]);
  });

  testWidgets(
    'reduced motion exposes a localized, static live status and a scoped refresh action',
    (t) async {
      final response = Completer<void>();
      var calls = 0;
      await t.pumpWidget(
        _app(
          NouveauRefreshIndicator(
            onRefresh: () {
              calls++;
              return response.future;
            },
            child: _list(const Text('书架')),
          ),
          reduced: true,
          chinese: true,
          scale: 2.4,
          brightness: Brightness.dark,
        ),
      );
      final region = find.byType(NouveauRefreshIndicator);
      final node = t.getSemantics(region);
      final action = node.getSemanticsData().customSemanticsActionIds!.single;
      expect(CustomSemanticsAction.getAction(action)?.label, '刷新');
      node.owner!.performAction(node.id, SemanticsAction.customAction, action);
      await t.pumpAndSettle();
      expect(calls, 1);
      expect(find.byType(NouveauSpinner), findsOneWidget);
      expect(find.byType(RefreshProgressIndicator), findsNothing);
      expect(t.binding.transientCallbackCount, 0);
      final status = t.getSemantics(find.bySemanticsLabel('刷新'));
      expect(status.getSemanticsData().flagsCollection.isLiveRegion, isTrue);
      expect(status.value, isEmpty);
      expect(
        t.getSemantics(region).getSemanticsData().customSemanticsActionIds,
        isEmpty,
      );
      expect(find.bySemanticsLabel('书架'), findsOneWidget);
      response.complete();
      await t.pumpAndSettle();
      expect(find.byType(NouveauSpinner), findsNothing);
      expect(
        t.getSemantics(region).getSemanticsData().customSemanticsActionIds,
        contains(action),
      );
    },
  );
  testWidgets(
    'switching motion preferences mid-refresh preserves the request and status',
    (t) async {
      final response = Completer<void>();
      final key = GlobalKey<NouveauRefreshIndicatorState>();
      var calls = 0;
      Widget page(bool reduced) => _app(
        NouveauRefreshIndicator(
          key: key,
          onRefresh: () {
            calls++;
            return response.future;
          },
          semanticsLabel: 'Sync books',
          semanticsValue: 'New items',
          child: _list(),
        ),
        reduced: reduced,
      );
      await t.pumpWidget(page(false));
      final request = key.currentState!.show();
      await _snap(t);
      expect(
        t
            .widget<RefreshProgressIndicator>(
              find.byType(RefreshProgressIndicator),
            )
            .semanticsLabel,
        'Sync books, New items',
      );
      await t.pumpWidget(page(true));
      await t.pumpAndSettle();
      expect(find.byType(NouveauSpinner), findsOneWidget);
      expect(find.bySemanticsLabel('Sync books, New items'), findsOneWidget);
      expect(t.binding.transientCallbackCount, 0);
      await t.pumpWidget(page(false));
      await t.pump();
      expect(find.byType(RefreshProgressIndicator), findsOneWidget);
      response.complete();
      await t.pumpAndSettle();
      await request;
      expect(calls, 1);
      expect(find.byType(RefreshProgressIndicator), findsNothing);
    },
  );

  testWidgets('a short pull cancels without blocking the next drag', (t) async {
    var calls = 0;
    await t.pumpWidget(
      _app(
        NouveauRefreshIndicator(
          onRefresh: () async {
            calls++;
          },
          child: _list(),
        ),
        reduced: true,
      ),
    );
    final view = find.byType(ListView);
    final gesture = await t.startGesture(t.getCenter(view));
    await gesture.moveBy(const Offset(0, 35));
    await t.pump();
    await gesture.up();
    await t.pumpAndSettle();
    expect(calls, 0);
    expect(find.byType(NouveauSpinner), findsNothing);
    await _pull(t, view);
    await t.pumpAndSettle();
    expect(calls, 1);
    expect(find.byType(NouveauSpinner), findsNothing);
  });

  testWidgets('the region itself accepts F5 after keyboard traversal', (
    t,
  ) async {
    var calls = 0;
    await t.pumpWidget(
      _app(
        NouveauRefreshIndicator(
          onRefresh: () async {
            calls++;
          },
          child: _list(),
        ),
      ),
    );
    await t.sendKeyEvent(LogicalKeyboardKey.f5);
    await t.pumpAndSettle();
    expect(calls, 0);
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pump();
    await t.sendKeyEvent(LogicalKeyboardKey.f5);
    await t.pumpAndSettle();
    expect(calls, 1);
  });

  testWidgets(
    'canceling a pull after a motion change restores screen reader actions',
    (t) async {
      var calls = 0;
      Widget page(bool reduced) => _app(
        NouveauRefreshIndicator(
          onRefresh: () async {
            calls++;
          },
          child: _list(),
        ),
        reduced: reduced,
      );
      await t.pumpWidget(page(true));
      final region = find.byType(NouveauRefreshIndicator);
      final action = t
          .getSemantics(region)
          .getSemanticsData()
          .customSemanticsActionIds!
          .single;
      final gesture = await t.startGesture(t.getCenter(find.byType(ListView)));
      await gesture.moveBy(const Offset(0, 22));
      await t.pump();
      await gesture.moveBy(const Offset(0, 52));
      await t.pump();
      expect(find.byType(NouveauSpinner), findsOneWidget);
      await t.pumpWidget(page(false));
      await gesture.moveBy(const Offset(0, -32));
      await t.pump();
      await gesture.up();
      await t.pumpAndSettle();
      expect(calls, 0);
      expect(
        t.getSemantics(region).getSemanticsData().customSemanticsActionIds,
        contains(action),
      );
      await t.pumpWidget(page(true));
      expect(find.byType(NouveauSpinner), findsNothing);
    },
  );

  testWidgets(
    'a late failure in the async error handler is ignored after disposal',
    (t) async {
      final key = GlobalKey<NouveauRefreshIndicatorState>();
      final handling = Completer<void>();
      var handled = false;
      await t.pumpWidget(
        _app(
          NouveauRefreshIndicator(
            key: key,
            onRefresh: () => Future<void>.error(Exception('expired')),
            onError: (_, _) {
              handled = true;
              return handling.future;
            },
            child: _list(),
          ),
        ),
      );
      final request = key.currentState!.show();
      await _snap(t);
      expect(handled, isTrue);
      await t.pumpWidget(const SizedBox.shrink());
      await request;
      handling.completeError(Exception('detached'));
      await t.pump();
      expect(t.takeException(), isNull);
    },
  );
}
