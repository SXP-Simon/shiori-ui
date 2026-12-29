import 'dart:ui' show PointerDeviceKind, SemanticsAction, Tristate;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui/shiori_ui.dart';

Widget _host(
  Widget child, {
  double width = 560,
  double scale = 1,
  bool reduced = false,
  BotanicalPalette palette = BotanicalPalette.iris,
  Brightness brightness = Brightness.light,
}) => MaterialApp(
  theme: buildNouveauTheme(palette, brightness),
  themeAnimationDuration: Duration.zero,
  home: Scaffold(
    body: Center(
      child: MediaQuery(
        data: MediaQueryData(
          disableAnimations: reduced,
          textScaler: TextScaler.linear(scale),
        ),
        child: SizedBox(width: width, child: child),
      ),
    ),
  ),
);

Widget _control({
  required ValueChanged<int> onChanged,
  bool enabled = true,
  int selected = 0,
}) => PrismSegmentedPill<int>(
  enabled: enabled,
  compact: true,
  adaptToWidth: true,
  options: const [
    PillOption(value: 0, label: '中文'),
    PillOption(value: 1, label: 'English'),
  ],
  selected: selected,
  onChanged: onChanged,
);

void _checkOption(
  WidgetTester t,
  Finder target, {
  required String label,
  required bool enabled,
  required bool selected,
}) {
  final data = t.getSemantics(target).getSemanticsData();
  expect(data.label, label);
  expect(data.flagsCollection.isButton, isTrue);
  expect(
    data.flagsCollection.isSelected,
    selected ? Tristate.isTrue : Tristate.isFalse,
  );
  expect(
    data.flagsCollection.isEnabled,
    enabled ? Tristate.isTrue : Tristate.isFalse,
  );
  expect(data.hasAction(SemanticsAction.tap), enabled);
  if (!enabled) {
    expect(data.flagsCollection.isFocused, isNot(Tristate.isTrue));
    expect(data.hasAction(SemanticsAction.longPress), isFalse);
  }
}

Future<void> _key(WidgetTester t, LogicalKeyboardKey key) async {
  await t.sendKeyEvent(key);
  await t.pumpAndSettle();
}

void main() {
  for (final wrapped in [false, true]) {
    final variant = wrapped ? 'wrapped' : 'inline';
    Widget page(Widget control) => _host(
      control,
      width: wrapped ? 138 : 560,
      scale: wrapped ? 2 : 1,
      reduced: wrapped,
    );

    testWidgets(
      '$variant segments retain state without taps or haptic feedback while disabled',
      (t) async {
        final values = <int>[];
        final haptics = <Object?>[];
        final messenger = t.binding.defaultBinaryMessenger;
        messenger.setMockMethodCallHandler(SystemChannels.platform, (
          call,
        ) async {
          if (call.method == 'HapticFeedback.vibrate') {
            haptics.add(call.arguments);
          }
          return null;
        });
        addTearDown(
          () =>
              messenger.setMockMethodCallHandler(SystemChannels.platform, null),
        );
        await t.pumpWidget(
          page(_control(enabled: false, onChanged: values.add)),
        );
        expect(
          find.byType(NouveauSelectablePill),
          findsNWidgets(wrapped ? 2 : 0),
        );
        _checkOption(
          t,
          find.text('中文'),
          label: '中文',
          enabled: false,
          selected: true,
        );
        final next = find.text('English');
        _checkOption(
          t,
          next,
          label: 'English',
          enabled: false,
          selected: false,
        );
        await t.tap(next, warnIfMissed: false);
        await t.tap(next, kind: PointerDeviceKind.mouse, warnIfMissed: false);
        await t.pumpAndSettle();
        expect(values, isEmpty);
        expect(haptics, isEmpty);

        await t.pumpWidget(page(_control(onChanged: values.add)));
        await t.pumpAndSettle();
        _checkOption(t, next, label: 'English', enabled: true, selected: false);
        await t.tap(find.text('中文'));
        expect(haptics, isEmpty);
        expect(values, isEmpty);
        final node = t.getSemantics(next);
        node.owner!.performAction(node.id, SemanticsAction.tap);
        await t.pumpAndSettle();
        expect(values, [1]);
        expect(haptics, ['HapticFeedbackType.selectionClick']);
        // The caller owns the current value and may change it while disabled.
        await t.pumpWidget(
          page(_control(enabled: false, selected: 1, onChanged: values.add)),
        );
        await t.pumpAndSettle();
        _checkOption(t, next, label: 'English', enabled: false, selected: true);
        expect(t.takeException(), isNull);
      },
    );

    testWidgets(
      '$variant keyboard traversal skips disabled options and drops stale focus',
      (t) async {
        final values = <int>[];
        final first = FocusNode();
        final last = FocusNode();
        addTearDown(first.dispose);
        addTearDown(last.dispose);
        Widget controls(bool enabled) => page(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Focus(focusNode: first, child: const Text('Before')),
              _control(enabled: enabled, onChanged: values.add),
              Focus(focusNode: last, child: const Text('After')),
            ],
          ),
        );
        await t.pumpWidget(controls(false));
        first.requestFocus();
        await t.pump();
        await _key(t, LogicalKeyboardKey.tab);
        expect(last.hasPrimaryFocus, isTrue);

        await t.pumpWidget(controls(true));
        first.requestFocus();
        await t.pump();
        await _key(t, LogicalKeyboardKey.tab);
        await _key(t, LogicalKeyboardKey.tab);
        await _key(t, LogicalKeyboardKey.enter);
        expect(values, [1]);

        await t.pumpWidget(controls(false));
        await t.pumpAndSettle();
        await _key(t, LogicalKeyboardKey.space);
        expect(values, [1]);
        _checkOption(
          t,
          find.text('English'),
          label: 'English',
          enabled: false,
          selected: false,
        );
        await t.pumpWidget(controls(true));
        await t.pumpAndSettle();
        await _key(t, LogicalKeyboardKey.enter);
        expect(values, [1]);
      },
    );

    testWidgets(
      '$variant pending pointer is canceled when the form becomes busy',
      (t) async {
        final values = <int>[];
        await t.pumpWidget(page(_control(onChanged: values.add)));
        final next = find.text('English');
        final press = await t.startGesture(t.getCenter(next));
        await t.pump(const Duration(milliseconds: 160));
        await t.pumpWidget(
          page(_control(enabled: false, onChanged: values.add)),
        );
        await press.up();
        await t.pumpAndSettle();
        expect(values, isEmpty);
        await t.pumpWidget(page(_control(onChanged: values.add)));
        await t.pumpAndSettle();
        await t.tap(next);
        await t.pumpAndSettle();
        expect(values, [1]);
      },
    );
  }

  testWidgets('icon-only values and shortened labels retain their full names', (
    t,
  ) async {
    for (final palette in BotanicalPalette.values) {
      for (final brightness in Brightness.values) {
        await t.pumpWidget(
          _host(
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                PrismSegmentedPill<String>(
                  enabled: false,
                  selected: 'Star',
                  onChanged: (_) => fail('disabled icon'),
                  options: const [
                    PillOption(value: 'Star', icon: Icons.star),
                    PillOption(value: 'Moon', icon: Icons.dark_mode),
                  ],
                ),
                PrismSegmentedPill<int>(
                  enabled: false,
                  compact: true,
                  adaptToWidth: true,
                  selected: 0,
                  onChanged: (_) => fail('disabled label'),
                  options: const [
                    PillOption(
                      value: 0,
                      label: 'Automatically selected',
                      shortLabel: 'A',
                    ),
                    PillOption(
                      value: 1,
                      label: 'Direct connection',
                      shortLabel: 'D',
                    ),
                  ],
                ),
              ],
            ),
            width: 220,
            scale: 2,
            palette: palette,
            brightness: brightness,
          ),
        );
        await t.pumpAndSettle();
        _checkOption(
          t,
          find.byIcon(Icons.star),
          label: 'Star',
          enabled: false,
          selected: true,
        );
        _checkOption(
          t,
          find.text('D'),
          label: 'Direct connection',
          enabled: false,
          selected: false,
        );
        expect(t.takeException(), isNull);
      }
    }
  });

  testWidgets('a standalone selectable pill supports the same disabled state', (
    t,
  ) async {
    var calls = 0;
    Widget page(bool enabled) => _host(
      NouveauSelectablePill(
        label: '本地',
        icon: Icons.bolt,
        selected: true,
        enabled: enabled,
        onTap: () => calls++,
      ),
      width: 190,
      scale: 2,
    );
    final target = find.text('本地');
    await t.pumpWidget(page(false));
    _checkOption(t, target, label: '本地', enabled: false, selected: true);
    await t.tap(target, warnIfMissed: false);
    expect(calls, 0);
    await t.pumpWidget(page(true));
    await t.pumpAndSettle();
    _checkOption(t, target, label: '本地', enabled: true, selected: true);
    await t.tap(target);
    expect(calls, 1);
  });

  for (final hold in [false, true]) {
    testWidgets(
      'PrismPress cancels an active ${hold ? 'hold' : 'tap'} on disable without rebuilding from cancellation',
      (t) async {
        var calls = 0;
        Widget page(bool enabled) => _host(
          PrismPress(
            onTap: enabled && !hold ? () => calls++ : null,
            onLongPress: enabled && hold ? () => calls++ : null,
            child: const SizedBox(height: 56, child: Text('Action')),
          ),
        );
        final action = find.byType(PrismPress);
        final scale = find.descendant(
          of: action,
          matching: find.byType(AnimatedScale),
        );
        await t.pumpWidget(page(true));
        final gesture = await t.startGesture(t.getCenter(action));
        await t.pump(const Duration(milliseconds: 160));
        expect(t.widget<AnimatedScale>(scale).scale, lessThan(1));
        await t.pumpWidget(page(false));
        await t.pump(const Duration(milliseconds: 600));
        await gesture.up();
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
        expect(calls, 0);
        await t.pumpWidget(page(true));
        await t.pumpAndSettle();
        expect(t.widget<AnimatedScale>(scale).scale, 1);
        if (hold) {
          await t.longPress(action);
        } else {
          await t.tap(action);
        }
        await t.pumpAndSettle();
        expect(calls, 1);
      },
    );
  }
}
