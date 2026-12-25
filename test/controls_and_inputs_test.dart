import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui/shiori_ui.dart';

Widget _harness(Widget child) {
  return ShioriApp(
    themeMode: ShioriThemeMode.light,
    theme: ShioriThemeData(
      colorScheme: ShioriColorScheme.muchaGarden(),
      enableShaders: false,
    ),
    home: MediaQuery(
      data: const MediaQueryData(size: Size(900, 700)),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: child,
        ),
      ),
    ),
  );
}

void main() {
  group('Buttons & Segmented Control', () {
    testWidgets('ShioriButton renders all 6 variants and handles tap', (
      WidgetTester tester,
    ) async {
      int taps = 0;

      await tester.pumpWidget(
        _harness(
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: <Widget>[
              for (final ShioriButtonVariant variant
                  in ShioriButtonVariant.values)
                ShioriButton(
                  label: variant.name,
                  variant: variant,
                  leadingGlyph: ShioriGlyphs.lily,
                  showTrailingTendril: variant == ShioriButtonVariant.primary,
                  onPressed: () => taps++,
                ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      for (final ShioriButtonVariant variant in ShioriButtonVariant.values) {
        expect(find.text(variant.name), findsOneWidget);
      }

      await tester.tap(find.text('primary'));
      await tester.pumpAndSettle();
      expect(taps, equals(1));

      await tester.tap(find.text('ghost'));
      await tester.pumpAndSettle();
      expect(taps, equals(2));
    });

    testWidgets('ShioriButton disabled and isLoading ignore taps', (
      WidgetTester tester,
    ) async {
      int loadingTaps = 0;

      await tester.pumpWidget(
        _harness(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const ShioriButton(
                label: 'Withered',
                onPressed: null,
              ),
              const SizedBox(height: 12),
              ShioriButton(
                label: 'Blooming',
                isLoading: true,
                onPressed: () => loadingTaps++,
              ),
            ],
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));

      await tester.tap(find.text('Withered'));
      await tester.tap(find.text('Blooming'));
      await tester.pump(const Duration(milliseconds: 100));

      expect(loadingTaps, equals(0));
    });

    testWidgets('ShioriButton hover transition settles cleanly', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _harness(
          ShioriButton(
            label: 'Hover Vine',
            onPressed: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final TestGesture gesture = await tester.createGesture(
        kind: PointerDeviceKind.mouse,
      );
      await gesture.addPointer(location: Offset.zero);
      addTearDown(gesture.removePointer);

      await gesture.moveTo(tester.getCenter(find.text('Hover Vine')));
      await tester.pumpAndSettle();

      await gesture.moveTo(Offset.zero);
      await tester.pumpAndSettle();
    });

    testWidgets('ShioriIconButton and ShioriFloatingSealButton trigger callbacks', (
      WidgetTester tester,
    ) async {
      int iconTaps = 0;
      int sealTaps = 0;
      int extSealTaps = 0;

      await tester.pumpWidget(
        _harness(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ShioriIconButton(
                glyph: ShioriGlyphs.blossomRosette,
                tooltip: 'Rosette',
                selected: true,
                onPressed: () => iconTaps++,
              ),
              const SizedBox(width: 16),
              ShioriFloatingSealButton(
                glyph: ShioriGlyphs.waxSeal,
                semanticLabel: 'Seal action',
                onPressed: () => sealTaps++,
              ),
              const SizedBox(width: 16),
              ShioriFloatingSealButton(
                glyph: ShioriGlyphs.quill,
                label: 'Inscribe',
                onPressed: () => extSealTaps++,
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byType(ShioriIconButton));
      await tester.tap(find.bySemanticsLabel('Seal action'));
      await tester.tap(find.text('Inscribe'));
      await tester.pumpAndSettle();

      expect(iconTaps, equals(1));
      expect(sealTaps, equals(1));
      expect(extSealTaps, equals(1));
    });

    testWidgets('ShioriSegmentedControl<T> calls onChanged on selection', (
      WidgetTester tester,
    ) async {
      String selected = 'day';

      await tester.pumpWidget(
        _harness(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return ShioriSegmentedControl<String>(
                value: selected,
                segments: const <ShioriSegment<String>>[
                  ShioriSegment<String>(
                    value: 'day',
                    label: 'Daylight',
                    glyph: ShioriGlyphs.sunburst,
                  ),
                  ShioriSegment<String>(
                    value: 'dusk',
                    label: 'Twilight',
                    glyph: ShioriGlyphs.crescentMoon,
                  ),
                  ShioriSegment<String>(
                    value: 'night',
                    label: 'Nocturne',
                    glyph: ShioriGlyphs.starlight,
                  ),
                ],
                onChanged: (String value) {
                  setState(() => selected = value);
                },
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Twilight'));
      await tester.pumpAndSettle();
      expect(selected, equals('dusk'));

      await tester.tap(find.text('Nocturne'));
      await tester.pumpAndSettle();
      expect(selected, equals('night'));
    });
  });

  group('Text & Search Inputs', () {
    testWidgets(
      'ShioriTextField syncs controller, updates focus, shows error warningThorn, and supports multiline',
      (WidgetTester tester) async {
        final TextEditingController controller = TextEditingController();
        final FocusNode focusNode = FocusNode();
        addTearDown(controller.dispose);
        addTearDown(focusNode.dispose);

        await tester.pumpWidget(
          _harness(
            SizedBox(
              width: 360,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  ShioriTextField(
                    controller: controller,
                    focusNode: focusNode,
                    label: 'Manuscript Title',
                    placeholder: 'Enter title',
                    errorText: 'Required field',
                    prefixGlyph: ShioriGlyphs.quill,
                  ),
                  const SizedBox(height: 16),
                  const ShioriTextField(
                    label: 'Botanical Notes',
                    placeholder: 'Multiline alcove...',
                    maxLines: 4,
                    minLines: 3,
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('MANUSCRIPT TITLE'), findsOneWidget);
        expect(find.text('Required field'), findsOneWidget);

        // Error message renders ShioriGlyphs.warningThorn.
        final bool hasWarningThorn = tester
            .widgetList<ShioriGlyphIcon>(find.byType(ShioriGlyphIcon))
            .any(
              (ShioriGlyphIcon icon) =>
                  icon.glyph.name == ShioriGlyphs.warningThorn.name,
            );
        expect(hasWarningThorn, isTrue);

        // Focus update and text entry sync with controller.
        focusNode.requestFocus();
        await tester.pumpAndSettle();
        expect(focusNode.hasFocus, isTrue);

        await tester.enterText(find.byType(EditableText).first, 'Iris Pavilion');
        await tester.pumpAndSettle();
        expect(controller.text, equals('Iris Pavilion'));

        // External controller mutation updates EditableText.
        controller.text = 'Wisteria Hall';
        await tester.pumpAndSettle();
        expect(find.text('Wisteria Hall'), findsOneWidget);
      },
    );

    testWidgets('ShioriSearchField enters query and clears via clear button', (
      WidgetTester tester,
    ) async {
      final TextEditingController controller = TextEditingController();
      addTearDown(controller.dispose);
      int clearCount = 0;
      String latest = '';

      await tester.pumpWidget(
        _harness(
          SizedBox(
            width: 340,
            child: ShioriSearchField(
              controller: controller,
              onChanged: (String value) => latest = value,
              onClear: () => clearCount++,
              onFilterTap: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(EditableText), 'Mucha');
      await tester.pumpAndSettle();
      expect(controller.text, equals('Mucha'));
      expect(latest, equals('Mucha'));

      await tester.tap(find.bySemanticsLabel('Clear'));
      await tester.pumpAndSettle();
      expect(controller.text, isEmpty);
      expect(latest, isEmpty);
      expect(clearCount, equals(1));
    });
  });

  group('Selection Controls & Slider', () {
    testWidgets('ShioriSwitch toggles via tap', (WidgetTester tester) async {
      bool value = false;

      await tester.pumpWidget(
        _harness(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return ShioriSwitch(
                value: value,
                label: 'Gilded Aura',
                subtitle: 'Ambient conservatory shimmer',
                onChanged: (bool next) => setState(() => value = next),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byType(ShioriSwitch));
      await tester.pumpAndSettle();
      expect(value, isTrue);

      await tester.tap(find.byType(ShioriSwitch));
      await tester.pumpAndSettle();
      expect(value, isFalse);
    });

    testWidgets('ShioriCheckbox toggles and cycles tristate values', (
      WidgetTester tester,
    ) async {
      bool? value = false;
      final List<bool?> history = <bool?>[];

      await tester.pumpWidget(
        _harness(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return ShioriCheckbox(
                value: value,
                tristate: true,
                label: 'Preserve Vellum',
                onChanged: (bool? next) {
                  history.add(next);
                  setState(() => value = next);
                },
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byType(ShioriCheckbox));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(ShioriCheckbox));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(ShioriCheckbox));
      await tester.pumpAndSettle();

      expect(history, equals(<bool?>[true, null, false]));
    });

    testWidgets('ShioriRadio<T> selects mutually exclusive options', (
      WidgetTester tester,
    ) async {
      String? groupValue = 'iris';

      await tester.pumpWidget(
        _harness(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  ShioriRadio<String>(
                    value: 'iris',
                    groupValue: groupValue,
                    label: 'Iris',
                    onChanged: (String? next) => setState(() => groupValue = next),
                  ),
                  ShioriRadio<String>(
                    value: 'lily',
                    groupValue: groupValue,
                    label: 'Lily',
                    onChanged: (String? next) => setState(() => groupValue = next),
                  ),
                ],
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Lily'));
      await tester.pumpAndSettle();
      expect(groupValue, equals('lily'));
    });

    testWidgets('ShioriSlider updates value on horizontal drag', (
      WidgetTester tester,
    ) async {
      double value = 0.2;

      await tester.pumpWidget(
        _harness(
          SizedBox(
            width: 320,
            child: StatefulBuilder(
              builder: (BuildContext context, StateSetter setState) {
                return ShioriSlider(
                  value: value,
                  label: 'Illumination',
                  valueFormatter: (double v) => '${(v * 100).round()}%',
                  onChanged: (double next) => setState(() => value = next),
                );
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.drag(find.byType(ShioriSlider), const Offset(140, 0));
      await tester.pumpAndSettle();
      expect(value, greaterThan(0.5));
    });
  });
}
