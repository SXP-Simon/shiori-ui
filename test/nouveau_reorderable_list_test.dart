import 'dart:ui' show PointerDeviceKind, SemanticsAction;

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
  double scale = 1,
  double width = 400,
  double height = 560,
  TextDirection direction = TextDirection.ltr,
}) => MaterialApp(
  theme: buildNouveauTheme(palette, brightness),
  themeAnimationDuration: Duration.zero,
  home: Scaffold(
    body: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          disableAnimations: reduced,
          textScaler: TextScaler.linear(scale),
        ),
        child: Directionality(
          textDirection: direction,
          child: SizedBox(width: width, height: height, child: child),
        ),
      ),
    ),
  ),
);

Widget _tracks(List<String> tracks, List<(int, int)> moves) => StatefulBuilder(
  builder: (context, update) => NouveauReorderableList(
    title: 'Playlist',
    description: 'Arrange your tracks.',
    itemCount: tracks.length,
    onMove: (from, to) {
      moves.add((from, to));
      update(() => tracks.insert(to, tracks.removeAt(from)));
    },
    itemBuilder: (context, index) => NouveauReorderableRow(
      key: ValueKey(tracks[index]),
      title: tracks[index],
      subtitle: 'Track',
      leading: const Icon(Icons.music_note),
      highlighted: tracks[index] == 'Lake',
    ),
  ),
);

NouveauIconButton _arrow(WidgetTester t, String label) =>
    t.widget<NouveauIconButton>(
      find.byWidgetPredicate(
        (w) => w is NouveauIconButton && w.tooltip == label,
      ),
    );

Future<void> _press(WidgetTester t, LogicalKeyboardKey key) async {
  await t.sendKeyEvent(key);
  await t.pumpAndSettle();
}

Future<void> _drag(
  WidgetTester t,
  int from,
  int to,
  PointerDeviceKind kind,
) async {
  final handles = find.byType(ReorderableDragStartListener);
  final start = t.getCenter(handles.at(from));
  final distance = t.getCenter(handles.at(to)) - start;
  final gesture = await t.startGesture(start, kind: kind);
  for (var i = 0; i < 10; i++) {
    await gesture.moveBy(distance / 10);
    await t.pump(const Duration(milliseconds: 16));
  }
  await t.pump(const Duration(milliseconds: 350));
  await gesture.up();
  await t.pumpAndSettle();
}

void main() {
  testWidgets('arrows report final indices and preserve item identity', (
    t,
  ) async {
    final tracks = ['Lake', 'Star', 'Snow'];
    final moves = <(int, int)>[];
    await t.pumpWidget(_app(_tracks(tracks, moves)));
    expect(_arrow(t, 'Move Lake up').onPressed, isNull);
    expect(_arrow(t, 'Move Snow down').onPressed, isNull);
    expect(find.byTooltip('Drag to reorder'), findsNWidgets(3));
    expect(find.byIcon(Icons.music_note), findsNWidgets(3));

    await t.tap(find.byTooltip('Move Lake down'));
    await t.pumpAndSettle();
    expect(moves, [(0, 1)]);
    expect(tracks, ['Star', 'Lake', 'Snow']);
    final row = find.byKey(const ValueKey('Lake'));
    expect(
      find.descendant(of: row, matching: find.text('#2 · Track')),
      findsOneWidget,
    );
    final panel = t.widget<NouveauContentPanel>(
      find.descendant(of: row, matching: find.byType(NouveauContentPanel)),
    );
    expect(panel.highlighted, isTrue);
    await t.tap(find.byTooltip('Move Snow up'));
    await t.pumpAndSettle();
    expect(moves, [(0, 1), (2, 1)]);
    expect(tracks, ['Star', 'Snow', 'Lake']);
    expect(_arrow(t, 'Move Lake down').onPressed, isNull);
  });

  testWidgets(
    'keyboard focus follows the item and switches direction at the boundary',
    (t) async {
      final tracks = ['Lake', 'Star', 'Snow'];
      final moves = <(int, int)>[];
      await t.pumpWidget(_app(_tracks(tracks, moves)));
      await _press(t, LogicalKeyboardKey.tab);
      expect(_arrow(t, 'Move Lake down').focusNode!.hasPrimaryFocus, isTrue);
      await _press(t, LogicalKeyboardKey.enter);
      expect(tracks, ['Star', 'Lake', 'Snow']);
      expect(_arrow(t, 'Move Lake down').focusNode!.hasPrimaryFocus, isTrue);
      await _press(t, LogicalKeyboardKey.space);
      expect(tracks, ['Star', 'Snow', 'Lake']);
      expect(_arrow(t, 'Move Lake up').focusNode!.hasPrimaryFocus, isTrue);
      await _press(t, LogicalKeyboardKey.enter);
      expect(_arrow(t, 'Move Lake up').focusNode!.hasPrimaryFocus, isTrue);
      expect(moves, [(0, 1), (1, 2), (2, 1)]);
    },
  );

  testWidgets(
    'screen reader actions move to the end, start and adjacent rows',
    (t) async {
      final tracks = ['Lake', 'Star', 'Snow'];
      final moves = <(int, int)>[];
      await t.pumpWidget(_app(_tracks(tracks, moves)));
      final labels = WidgetsLocalizations.of(t.element(find.text('Lake')));
      Future<void> perform(String label) async {
        final node = t.getSemantics(find.text('Lake'));
        final id = node
            .getSemanticsData()
            .customSemanticsActionIds!
            .singleWhere(
              (id) => CustomSemanticsAction.getAction(id)?.label == label,
            );
        node.owner!.performAction(node.id, SemanticsAction.customAction, id);
        await t.pumpAndSettle();
      }

      await perform(labels.reorderItemToEnd);
      await perform(labels.reorderItemUp);
      await perform(labels.reorderItemDown);
      await perform(labels.reorderItemToStart);
      expect(moves, [(0, 2), (2, 1), (1, 2), (2, 0)]);
      expect(tracks, ['Lake', 'Star', 'Snow']);
    },
  );

  for (final kind in [PointerDeviceKind.touch, PointerDeviceKind.mouse]) {
    testWidgets('handle drag with ${kind.name} works both ways', (t) async {
      final tracks = ['Lake', 'Star', 'Snow'];
      final moves = <(int, int)>[];
      final reduced = kind == PointerDeviceKind.mouse;
      await t.pumpWidget(_app(_tracks(tracks, moves), reduced: reduced));
      await _drag(t, 0, 2, kind);
      expect(tracks, ['Star', 'Snow', 'Lake']);
      await _drag(t, 2, 0, kind);
      expect(moves, [(0, 2), (2, 0)]);
      expect(tracks, ['Lake', 'Star', 'Snow']);
      expect(t.binding.transientCallbackCount, 0);
    });
  }

  testWidgets(
    'disabling removes all move actions and protects against stale callbacks',
    (t) async {
      final moves = <(int, int)>[];
      var names = ['Lake', 'Star', 'Snow'];
      Widget page(bool enabled) => _app(
        NouveauReorderableList(
          onMove: enabled ? (from, to) => moves.add((from, to)) : null,
          itemCount: names.length,
          itemBuilder: (context, i) =>
              NouveauReorderableRow(key: ValueKey(names[i]), title: names[i]),
        ),
      );
      await t.pumpWidget(page(true));
      final stale = _arrow(t, 'Move Lake down').onPressed!;
      await t.pumpWidget(page(false));
      stale();
      expect(find.byType(ReorderableListView), findsNothing);
      expect(find.byTooltip('Drag to reorder'), findsNothing);
      expect(_arrow(t, 'Move Lake down').onPressed, isNull);
      expect(
        t
            .getSemantics(find.text('Lake'))
            .getSemanticsData()
            .customSemanticsActionIds,
        isEmpty,
      );
      final handle = find.byType(ReorderableDragStartListener).first;
      expect(t.widget<ReorderableDragStartListener>(handle).enabled, isFalse);
      await t.drag(handle, const Offset(0, 100));
      await t.pumpAndSettle();
      names = ['Lake'];
      await t.pumpWidget(page(true));
      expect(_arrow(t, 'Move Lake down').onPressed, isNull);
      expect(_arrow(t, 'Move Lake up').onPressed, isNull);
      names = [];
      await t.pumpWidget(page(true));
      expect(find.byType(NouveauReorderableRow), findsNothing);
      await t.pumpWidget(const SizedBox.shrink());
      stale();
      expect(moves, isEmpty);
    },
  );

  testWidgets(
    'disabled progress retains the scroll offset, header and error feedback',
    (t) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      Widget page(bool enabled) => _app(
        NouveauReorderableList(
          title: 'Order',
          header: const Text('Draft'),
          description: 'Reorder the list',
          errorText: 'Unable to save',
          controller: controller,
          onMove: enabled ? (_, _) {} : null,
          itemCount: 30,
          itemBuilder: (context, i) =>
              NouveauReorderableRow(key: ValueKey(i + 100), title: 'Item $i'),
        ),
        height: 260,
      );
      await t.pumpWidget(page(true));
      expect(find.text('Draft'), findsOneWidget);
      final status = t.getSemantics(find.text('Unable to save'));
      expect(status.getSemanticsData().flagsCollection.isLiveRegion, isTrue);
      controller.jumpTo(330);
      await t.pumpAndSettle();
      await t.pumpWidget(page(false));
      await t.pumpAndSettle();
      expect(controller.offset, 330);
      await t.drag(find.byType(ListView), const Offset(0, -120));
      await t.pumpAndSettle();
      final offset = controller.offset;
      expect(offset, greaterThan(330));
      await t.pumpWidget(page(true));
      await t.pumpAndSettle();
      expect(controller.offset, offset);
    },
  );

  testWidgets(
    'large text, narrow layouts, palettes and both directions retain full targets',
    (t) async {
      for (final palette in BotanicalPalette.values) {
        for (final brightness in Brightness.values) {
          final dark = brightness == Brightness.dark;
          await t.pumpWidget(
            _app(
              NouveauReorderableList(
                padding: const EdgeInsetsDirectional.fromSTEB(4, 2, 8, 2),
                onMove: (_, _) {},
                itemCount: 2,
                itemBuilder: (context, index) => NouveauReorderableRow(
                  key: ValueKey('id-$index'),
                  title: '第$index 首非常非常长的曲目名称',
                  subtitle: '很长的副标题',
                  leading: const SizedBox(width: 100, height: 58),
                  moveUpLabel: '上移 $index',
                  moveDownLabel: '下移 $index',
                  dragLabel: '拖动排序',
                ),
              ),
              scale: 2.4,
              width: dark ? 168 : 280,
              direction: dark ? TextDirection.rtl : TextDirection.ltr,
              palette: palette,
              brightness: brightness,
            ),
          );
          await t.pumpAndSettle();
          expect(t.takeException(), isNull);
          final scheme = Theme.of(
            t.element(find.byType(NouveauReorderableList)),
          ).colorScheme;
          expect(
            t.widget<Text>(find.text('#1 · 很长的副标题')).style!.color,
            scheme.primary,
          );
          for (final target in [
            find.byType(ReorderableDragStartListener).first,
            find
                .widgetWithIcon(IconButton, Icons.keyboard_arrow_down_rounded)
                .first,
            find
                .widgetWithIcon(IconButton, Icons.keyboard_arrow_up_rounded)
                .first,
          ]) {
            expect(
              t.getSize(target).shortestSide,
              greaterThanOrEqualTo(kMinInteractiveDimension),
            );
          }
          expect(find.byTooltip('下移 0'), findsOneWidget);
          expect(find.byTooltip('拖动排序'), findsWidgets);
        }
      }
    },
  );

  testWidgets('a permission change during a drag cancels the move', (t) async {
    final moves = <(int, int)>[];
    Widget page(bool enabled) => _app(
      NouveauReorderableList(
        onMove: enabled ? (from, to) => moves.add((from, to)) : null,
        itemCount: 3,
        itemBuilder: (context, i) =>
            NouveauReorderableRow(key: ValueKey('id-$i'), title: 'Song $i'),
      ),
    );
    await t.pumpWidget(page(true));
    final handle = find.byType(ReorderableDragStartListener).first;
    final gesture = await t.startGesture(t.getCenter(handle));
    await gesture.moveBy(const Offset(0, 80));
    await t.pump(const Duration(milliseconds: 100));
    await t.pumpWidget(page(false));
    await gesture.up();
    await t.pumpAndSettle();
    expect(moves, isEmpty);
    expect(find.text('Song 0'), findsOneWidget);
    expect(find.byType(ReorderableListView), findsNothing);
  });

  testWidgets(
    'a rejected request does not change the order or steal keyboard focus',
    (t) async {
      final moves = <(int, int)>[];
      final tracks = ['Lake', 'Star', 'Snow'];
      await t.pumpWidget(
        _app(
          NouveauReorderableList(
            onMove: (from, to) => moves.add((from, to)),
            itemCount: tracks.length,
            itemBuilder: (context, i) => NouveauReorderableRow(
              key: ValueKey(tracks[i]),
              title: tracks[i],
            ),
          ),
        ),
      );
      await _press(t, LogicalKeyboardKey.tab);
      await _press(t, LogicalKeyboardKey.enter);
      await _press(t, LogicalKeyboardKey.enter);
      expect(moves, [(0, 1), (0, 1)]);
      expect(_arrow(t, 'Move Lake down').focusNode!.hasPrimaryFocus, isTrue);
      expect(_arrow(t, 'Move Lake up').onPressed, isNull);
    },
  );

  testWidgets('a missing stable key reports an actionable error', (t) async {
    await t.pumpWidget(
      _app(
        NouveauReorderableList(
          onMove: (_, _) {},
          itemCount: 1,
          itemBuilder: (_, _) => const Text('Unkeyed'),
        ),
      ),
    );
    final error = t.takeException();
    expect(error, isA<FlutterError>());
    expect(error.toString(), contains('stable key'));
  });

  testWidgets('rapid activations cannot move the next item at the old index', (
    t,
  ) async {
    final tracks = ['Lake', 'Star', 'Snow'];
    final moves = <(int, int)>[];
    await t.pumpWidget(_app(_tracks(tracks, moves)));
    final move = _arrow(t, 'Move Lake down').onPressed!;
    move();
    move();
    await t.pumpAndSettle();
    expect(tracks, ['Star', 'Lake', 'Snow']);
    expect(moves, [(0, 1)]);
    await t.tap(find.byTooltip('Move Lake down'));
    await t.pumpAndSettle();
    expect(moves, [(0, 1), (1, 2)]);
  });

  testWidgets('focused controls stay attached across responsive layouts', (
    t,
  ) async {
    final tracks = ['Lake', 'Star', 'Snow'];
    final moves = <(int, int)>[];
    final list = _tracks(tracks, moves);
    await t.pumpWidget(_app(list));
    await _press(t, LogicalKeyboardKey.tab);
    for (final width in [280.0, 168.0, 620.0]) {
      await t.pumpWidget(_app(list, width: width));
      await t.pumpAndSettle();
      expect(_arrow(t, 'Move Lake down').focusNode!.hasPrimaryFocus, isTrue);
    }
    await _press(t, LogicalKeyboardKey.enter);
    expect(moves, [(0, 1)]);
  });
}
