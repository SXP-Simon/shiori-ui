import 'dart:ui' show SemanticsAction, Tristate;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui/shiori_ui.dart';

const _commands = [
  NouveauMenuItem(value: 'pin', label: 'Pin', icon: Icons.push_pin_outlined),
  NouveauMenuItem(
    value: 'delete',
    label: 'Delete',
    enabled: false,
    destructive: true,
  ),
];

Widget _host(
  Widget child, {
  double width = 192,
  double scale = 1,
  TextDirection direction = TextDirection.ltr,
}) => MaterialApp(
  theme: buildNouveauTheme(BotanicalPalette.celadon, Brightness.light),
  home: Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: TextScaler.linear(scale), disableAnimations: true),
      child: Directionality(
        textDirection: direction,
        child: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(width: width, child: child),
          ),
        ),
      ),
    ),
  ),
);

Widget _bar({
  int selected = 0,
  ValueChanged<int>? onSelect,
  ValueChanged<String>? onAction,
  ValueChanged<int>? onViewAll,
  List<NouveauMenuItem<String>> actions = _commands,
  Map<int, String> captions = const {1: 'Fri · JST'},
}) => NouveauHeadingBar<int, String>(
  options: const {0: 'Albums', 1: 'Playlists'},
  shortLabels: const {0: 'A', 1: 'P'},
  selected: selected,
  onSelect: onSelect ?? (_) {},
  actions: actions,
  actionsTooltip: 'Edit library',
  onAction: onAction,
  onViewAll: onViewAll,
  trailingLabels: captions,
);

void main() {
  testWidgets('Controls stay fixed across externally driven tab changes', (
    t,
  ) async {
    final selected = <int>[];
    final opened = <int>[];
    Widget pane(int current) => _host(
      _bar(
        selected: current,
        onSelect: selected.add,
        onViewAll: opened.add,
        onAction: (_) {},
      ),
    );
    await t.pumpWidget(pane(0));
    await t.pumpAndSettle();

    final menu = find.byTooltip('Edit library');
    final bounds = t.getRect(menu);
    final all = find.byTooltip('View all');
    expect(t.getSemantics(menu).tooltip, 'Edit library');
    expect(t.getSemantics(find.text('P')).label, 'Playlists');
    expect(t.getRect(find.text('P')).right, lessThan(bounds.left));
    expect(bounds.right, lessThanOrEqualTo(t.getRect(all).left));
    expect(
      find.ancestor(of: menu, matching: find.byType(NouveauScrollStrip)),
      findsNothing,
    );

    await t.tap(find.text('A'));
    await t.tap(find.text('P'));
    await t.tap(all);
    expect(selected, [1]);
    expect(opened, [0]);
    expect(find.text('Fri · JST'), findsNothing);
    await t.pumpWidget(pane(1));
    await t.pumpAndSettle();
    expect(all, findsNothing);
    expect(t.getRect(menu), bounds);
    expect(find.text('Fri · JST').hitTestable(), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets(
    'Inline and menu commands preserve disabled state and current callbacks',
    (t) async {
      final calls = <String>[];
      await t.pumpWidget(_host(_bar(onAction: calls.add), width: 790));
      await t.pumpAndSettle();
      expect(find.byType(NouveauMenu<String>), findsNothing);
      expect(find.text('Playlists').hitTestable(), findsOneWidget);
      await t.tap(find.text('Pin'));
      final disabled = t.widget<NouveauButton>(
        find.ancestor(
          of: find.text('Delete'),
          matching: find.byType(NouveauButton),
        ),
      );
      expect(disabled.destructive, isTrue);
      expect(disabled.onPressed, isNull);
      expect(calls, ['pin']);
      await t.pumpWidget(
        _host(_bar(onAction: (value) => calls.add('menu-$value'))),
      );
      await t.pumpAndSettle();
      await t.tap(find.byTooltip('Edit library'));
      await t.pumpAndSettle();
      await t.tap(find.text('Delete'));
      await t.pumpAndSettle();
      expect(calls, ['pin']);
      await t.tap(find.text('Pin'));
      await t.pumpAndSettle();
      expect(calls, ['pin', 'menu-pin']);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'Recalculates when command or trailing labels change at the same width',
    (t) async {
      const longer = [
        NouveauMenuItem(
          value: 'rename',
          label: 'Rename the selected playlist and refresh the current queue',
        ),
      ];
      Widget pane(
        List<NouveauMenuItem<String>> actions,
        Map<int, String> captions,
      ) => _host(
        _bar(actions: actions, captions: captions, onAction: (_) {}),
        width: 310,
      );
      await t.pumpWidget(pane(_commands, const {}));
      expect(find.text('Pin'), findsOneWidget);
      await t.pumpWidget(pane(longer, const {}));
      expect(find.byTooltip('Edit library'), findsOneWidget);
      expect(find.text('Playlists'), findsOneWidget);
      await t.pumpWidget(
        pane(longer, const {1: 'Updated today at 10:00 AM JST'}),
      );
      expect(find.text('P'), findsOneWidget);
      expect(t.getSemantics(find.text('P')).label, 'Playlists');
      await t.pumpWidget(pane(_commands, const {}));
      expect(find.text('Pin'), findsOneWidget);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'Large type wraps full headings and keeps the selected tab inert',
    (t) async {
      final selected = <int>[];
      Widget pane(double scale) => _host(
        _bar(onSelect: selected.add, onAction: (_) {}, onViewAll: (_) {}),
        scale: scale,
        direction: TextDirection.rtl,
      );
      await t.pumpWidget(pane(1));
      expect(find.text('A'), findsOneWidget);
      expect(
        t.getRect(find.byTooltip('Edit library')).right,
        lessThanOrEqualTo(t.getRect(find.text('P')).left),
      );
      await t.pumpWidget(pane(2));
      await t.pumpAndSettle();
      expect(find.byType(NouveauScrollStrip), findsNothing);
      final state = t.getSemantics(find.text('Albums')).getSemanticsData();
      expect(state.flagsCollection.isButton, isTrue);
      expect(state.flagsCollection.isSelected, Tristate.isTrue);
      expect(state.hasAction(SemanticsAction.tap), isTrue);
      final other = t.getSemantics(find.text('Playlists')).getSemanticsData();
      expect(other.flagsCollection.isSelected, Tristate.isFalse);
      expect(other.hasAction(SemanticsAction.tap), isTrue);
      await t.tap(find.text('Albums'));
      await t.tap(find.text('Playlists'));
      expect(selected, [1]);
      expect(find.byTooltip('View all').hitTestable(), findsOneWidget);
      expect(find.byTooltip('Edit library').hitTestable(), findsOneWidget);
      await t.pumpWidget(pane(1));
      expect(find.text('A'), findsOneWidget);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'Unbounded parents and absent controls do not require flex space',
    (t) async {
      await t.pumpWidget(
        _host(
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: _bar(actions: const [], captions: const {}),
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(find.text('Albums'), findsOneWidget);
      expect(find.byType(NouveauMenu<String>), findsNothing);
      expect(find.byType(NouveauIconButton), findsNothing);
      await t.pumpWidget(
        _host(
          NouveauHeadingBar<int, String>(
            options: const {},
            selected: 1,
            onSelect: (_) {},
          ),
        ),
      );
      expect(find.byType(NouveauTabs<int>), findsNothing);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'Standalone heading tabs remeasure changed labels with the same keys',
    (t) async {
      Widget pane(String caption) => _host(
        NouveauTabs<int>.headings(
          options: {0: 'Albums', 1: caption},
          shortLabels: const {0: 'A', 1: 'P'},
          selected: 0,
          onSelect: (_) {},
          adaptToWidth: true,
        ),
      );
      await t.pumpWidget(pane('Playlists'));
      expect(find.text('Playlists'), findsOneWidget);
      const long = 'All playlists saved to this device';
      await t.pumpWidget(pane(long));
      expect(t.getSemantics(find.text('P')).label, long);
      await t.pumpWidget(pane('Playlists'));
      expect(find.text('Playlists'), findsOneWidget);
      expect(t.takeException(), isNull);
    },
  );
}
