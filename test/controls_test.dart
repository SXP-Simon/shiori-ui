import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui/shiori_ui.dart';

Widget _wrap(Widget child) {
  return ShioriApp(
    theme: ShioriThemeData.fromPreset(
      ShioriThemePreset.washi,
      usePaperGrain: false,
      useGlassChrome: false,
    ),
    home: ShioriScaffold(
      usePaperGrain: false,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: child,
        ),
      ),
    ),
  );
}

void main() {
  group('ShioriButton', () {
    testWidgets('fires onPressed when enabled', (WidgetTester tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _wrap(
          ShioriButton(
            label: 'Confirm',
            onPressed: () => taps++,
          ),
        ),
      );

      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();
      expect(taps, 1);
    });

    testWidgets('blocks taps when disabled or onPressed is null', (
      WidgetTester tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        _wrap(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ShioriButton(
                label: 'Disabled',
                enabled: false,
                onPressed: () => taps++,
              ),
              const SizedBox(height: 12),
              const ShioriButton(
                label: 'NullCallback',
                onPressed: null,
              ),
            ],
          ),
        ),
      );

      await tester.tap(find.text('Disabled'));
      await tester.tap(find.text('NullCallback'));
      await tester.pumpAndSettle();
      expect(taps, 0);
    });

    testWidgets('blocks taps when loading is true', (
      WidgetTester tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        _wrap(
          ShioriButton(
            label: 'Saving',
            loading: true,
            onPressed: () => taps++,
          ),
        ),
      );

      // Use bounded pump because loading renders a repeating arc spinner.
      await tester.pump(const Duration(milliseconds: 120));
      await tester.tap(find.text('Saving'));
      await tester.pump(const Duration(milliseconds: 120));
      expect(taps, 0);
    });
  });

  group('ShioriConnectedButtonGroup', () {
    testWidgets('selects item and invokes onChanged', (
      WidgetTester tester,
    ) async {
      var selected = 'day';
      await tester.pumpWidget(
        _wrap(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return ShioriConnectedButtonGroup<String>(
                value: selected,
                items: const <ShioriConnectedButtonItem<String>>[
                  ShioriConnectedButtonItem<String>(value: 'day', label: 'Day'),
                  ShioriConnectedButtonItem<String>(
                    value: 'week',
                    label: 'Week',
                  ),
                  ShioriConnectedButtonItem<String>(
                    value: 'month',
                    label: 'Month',
                  ),
                ],
                onChanged: (String next) => setState(() => selected = next),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Week'));
      await tester.pumpAndSettle();
      expect(selected, 'week');

      await tester.tap(find.text('Month'));
      await tester.pumpAndSettle();
      expect(selected, 'month');
    });
  });

  group('ShioriSegmentedControl', () {
    testWidgets('renders segments, switches selection, and settles spring', (
      WidgetTester tester,
    ) async {
      var selected = 'notes';
      await tester.pumpWidget(
        _wrap(
          SizedBox(
            width: 360,
            child: StatefulBuilder(
              builder: (BuildContext context, StateSetter setState) {
                return ShioriSegmentedControl<String>(
                  expand: true,
                  value: selected,
                  segments: const <ShioriSegment<String>>[
                    ShioriSegment<String>(value: 'notes', label: 'Notes'),
                    ShioriSegment<String>(value: 'quotes', label: 'Quotes'),
                    ShioriSegment<String>(value: 'archive', label: 'Archive'),
                  ],
                  onChanged: (String next) => setState(() => selected = next),
                );
              },
            ),
          ),
        ),
      );

      expect(find.text('Notes'), findsOneWidget);
      expect(find.text('Quotes'), findsOneWidget);
      expect(find.text('Archive'), findsOneWidget);

      await tester.tap(find.text('Archive'));
      await tester.pumpAndSettle();
      expect(selected, 'archive');

      await tester.tap(find.text('Quotes'));
      await tester.pumpAndSettle();
      expect(selected, 'quotes');
    });
  });

  group('ShioriSwitch', () {
    testWidgets('toggles boolean value and respects null onChanged', (
      WidgetTester tester,
    ) async {
      var enabledValue = false;
      await tester.pumpWidget(
        _wrap(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              StatefulBuilder(
                builder: (BuildContext context, StateSetter setState) {
                  return ShioriSwitch(
                    semanticLabel: 'ActiveSwitch',
                    value: enabledValue,
                    onChanged: (bool next) =>
                        setState(() => enabledValue = next),
                  );
                },
              ),
              const SizedBox(height: 16),
              const ShioriSwitch(
                semanticLabel: 'DisabledSwitch',
                value: false,
                onChanged: null,
              ),
            ],
          ),
        ),
      );

      await tester.tap(find.bySemanticsLabel('ActiveSwitch'));
      await tester.pumpAndSettle();
      expect(enabledValue, isTrue);

      await tester.tap(find.bySemanticsLabel('ActiveSwitch'));
      await tester.pumpAndSettle();
      expect(enabledValue, isFalse);

      final semantics = tester.getSemantics(
        find.bySemanticsLabel('DisabledSwitch'),
      );
      expect(semantics.flagsCollection.isEnabled.toBoolOrNull(), isFalse);
      await tester.tap(find.bySemanticsLabel('DisabledSwitch'));
      await tester.pumpAndSettle();
      expect(enabledValue, isFalse);
    });
  });

  group('ShioriCheckbox & ShioriRadio', () {
    testWidgets('checkbox toggles binary value and cycles tristate', (
      WidgetTester tester,
    ) async {
      bool? binary = false;
      bool? tri = false;
      final triHistory = <bool?>[];

      await tester.pumpWidget(
        _wrap(
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              StatefulBuilder(
                builder: (BuildContext context, StateSetter setState) {
                  return ShioriCheckbox(
                    label: 'Binary',
                    value: binary,
                    onChanged: (bool? next) => setState(() => binary = next),
                  );
                },
              ),
              const SizedBox(height: 12),
              StatefulBuilder(
                builder: (BuildContext context, StateSetter setState) {
                  return ShioriCheckbox(
                    label: 'Tristate',
                    tristate: true,
                    value: tri,
                    onChanged: (bool? next) {
                      triHistory.add(next);
                      setState(() => tri = next);
                    },
                  );
                },
              ),
            ],
          ),
        ),
      );

      await tester.tap(find.text('Binary'));
      await tester.pumpAndSettle();
      expect(binary, isTrue);

      await tester.tap(find.text('Binary'));
      await tester.pumpAndSettle();
      expect(binary, isFalse);

      await tester.tap(find.text('Tristate'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tristate'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tristate'));
      await tester.pumpAndSettle();
      expect(triHistory, <bool?>[true, null, false]);
      expect(tri, isFalse);
    });

    testWidgets('radio selects new option and ignores tapping current option', (
      WidgetTester tester,
    ) async {
      String? groupValue = 'a';
      var calls = 0;

      await tester.pumpWidget(
        _wrap(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  ShioriRadio<String>(
                    label: 'Option A',
                    value: 'a',
                    groupValue: groupValue,
                    onChanged: (String? next) {
                      calls++;
                      setState(() => groupValue = next);
                    },
                  ),
                  ShioriRadio<String>(
                    label: 'Option B',
                    value: 'b',
                    groupValue: groupValue,
                    onChanged: (String? next) {
                      calls++;
                      setState(() => groupValue = next);
                    },
                  ),
                ],
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Option A'));
      await tester.pumpAndSettle();
      expect(calls, 0);
      expect(groupValue, 'a');

      await tester.tap(find.text('Option B'));
      await tester.pumpAndSettle();
      expect(calls, 1);
      expect(groupValue, 'b');
    });
  });

  group('ShioriSlider', () {
    testWidgets('drag updates continuous value within [min, max]', (
      WidgetTester tester,
    ) async {
      var value = 20.0;
      double? started;
      double? ended;

      await tester.pumpWidget(
        _wrap(
          SizedBox(
            width: 328,
            child: StatefulBuilder(
              builder: (BuildContext context, StateSetter setState) {
                return ShioriSlider(
                  min: 0,
                  max: 100,
                  value: value,
                  onChangeStart: (double v) => started = v,
                  onChanged: (double v) => setState(() => value = v),
                  onChangeEnd: (double v) => ended = v,
                );
              },
            ),
          ),
        ),
      );

      final sliderFinder = find.byType(ShioriSlider);
      await tester.drag(sliderFinder, const Offset(150, 0));
      await tester.pumpAndSettle();

      expect(started, isNotNull);
      expect(ended, isNotNull);
      expect(value, greaterThan(50));
      expect(value, lessThanOrEqualTo(100));
    });

    testWidgets('discrete divisions snap to step increments', (
      WidgetTester tester,
    ) async {
      var value = 0.0;
      const min = 0.0;
      const max = 100.0;
      const divisions = 4;

      await tester.pumpWidget(
        _wrap(
          SizedBox(
            width: 328, // 300px usable track width after 14px inset each side
            child: StatefulBuilder(
              builder: (BuildContext context, StateSetter setState) {
                return ShioriSlider(
                  min: min,
                  max: max,
                  divisions: divisions,
                  value: value,
                  onChanged: (double v) => setState(() => value = v),
                );
              },
            ),
          ),
        ),
      );

      final rect = tester.getRect(find.byType(ShioriSlider));
      // Tap near 30% of the track; with 4 divisions it should snap to 25.0.
      await tester.tapAt(Offset(rect.left + 14 + 300 * 0.30, rect.center.dy));
      await tester.pumpAndSettle();
      expect(value, closeTo(25.0, 1e-6));

      // Tap near 72% of the track; with 4 divisions it should snap to 75.0.
      await tester.tapAt(Offset(rect.left + 14 + 300 * 0.72, rect.center.dy));
      await tester.pumpAndSettle();
      expect(value, closeTo(75.0, 1e-6));
    });
  });

  group('ShioriChip, ShioriTextField & ShioriSearchField', () {
    testWidgets('chip handles onSelected and onDeleted callbacks', (
      WidgetTester tester,
    ) async {
      var selected = false;
      var deleted = false;

      await tester.pumpWidget(
        _wrap(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return ShioriChip(
                label: 'Washi',
                selected: selected,
                onSelected: (bool next) => setState(() => selected = next),
                onDeleted: () => setState(() => deleted = true),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Washi'));
      await tester.pumpAndSettle();
      expect(selected, isTrue);

      await tester.tap(
        find.byWidgetPredicate(
          (Widget widget) =>
              widget is ShioriIcon && widget.icon == ShioriIcons.close,
        ),
      );
      await tester.pumpAndSettle();
      expect(deleted, isTrue);
    });

    testWidgets('text field enters and clears text with clear button', (
      WidgetTester tester,
    ) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      final changes = <String>[];
      var cleared = false;

      await tester.pumpWidget(
        _wrap(
          SizedBox(
            width: 300,
            child: ShioriTextField(
              controller: controller,
              label: 'Note',
              hintText: 'Write here',
              showClearButton: true,
              onChanged: changes.add,
              onClear: () => cleared = true,
            ),
          ),
        ),
      );

      expect(find.bySemanticsLabel('Clear'), findsNothing);

      await tester.enterText(find.byType(EditableText), 'Hello Shiori');
      await tester.pumpAndSettle();
      expect(controller.text, 'Hello Shiori');
      expect(changes.last, 'Hello Shiori');
      expect(find.bySemanticsLabel('Clear'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Clear'));
      await tester.pumpAndSettle();
      expect(controller.text, isEmpty);
      expect(changes.last, '');
      expect(cleared, isTrue);
    });

    testWidgets('search field renders shortcut hint and clears text', (
      WidgetTester tester,
    ) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      var cleared = false;

      await tester.pumpWidget(
        _wrap(
          SizedBox(
            width: 320,
            child: ShioriSearchField(
              controller: controller,
              hintText: 'Search entries',
              shortcutHint: const <String>['⌘', 'K'],
              onClear: () => cleared = true,
            ),
          ),
        ),
      );

      expect(find.text('⌘'), findsOneWidget);
      expect(find.text('K'), findsOneWidget);

      await tester.enterText(find.byType(EditableText), 'ink');
      await tester.pumpAndSettle();
      expect(controller.text, 'ink');
      expect(find.text('⌘'), findsNothing);

      await tester.tap(find.bySemanticsLabel('Clear'));
      await tester.pumpAndSettle();
      expect(controller.text, isEmpty);
      expect(cleared, isTrue);
    });

    testWidgets(
      'ShioriButton(expanded: false) and ShioriKbd shrink-wrap inside Wrap',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          _wrap(
            SizedBox(
              width: 600,
              child: Wrap(
                spacing: 8,
                children: <Widget>[
                  ShioriButton(
                    label: 'Primary',
                    variant: ShioriButtonVariant.primary,
                    onPressed: () {},
                  ),
                  const ShioriKbd(label: 'ESC'),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final buttonWidth = tester.getSize(find.byType(ShioriButton)).width;
        final kbdSize = tester.getSize(find.byType(ShioriKbd));

        expect(buttonWidth, lessThan(220));
        expect(kbdSize.width, lessThan(120));
        expect(kbdSize.height, lessThan(40));
      },
    );
  });
}
