import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui/shiori_ui.dart';

Widget _host(
  Widget child, {
  double scale = 1,
  Brightness brightness = Brightness.light,
}) => MaterialApp(
  theme: buildNouveauTheme(BotanicalPalette.coralRose, brightness),
  themeAnimationDuration: Duration.zero,
  home: Scaffold(
    body: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(scale)),
        child: Center(child: SizedBox(width: 242, child: child)),
      ),
    ),
  ),
);

void main() {
  testWidgets(
    'A field preserves the editable subtree, selection and focus through theme changes',
    (t) async {
      final focus = FocusNode();
      addTearDown(focus.dispose);
      final value = TextEditingController();
      addTearDown(value.dispose);
      final submitted = <String>[];
      final changes = <String>[];
      Widget input(Brightness brightness) => _host(
        NouveauTextField(
          label: 'Episodes',
          controller: value,
          focusNode: focus,
          fieldKey: const ValueKey('episodes'),
          textInputAction: TextInputAction.done,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onChanged: changes.add,
          onSubmitted: submitted.add,
        ),
        brightness: brightness,
      );
      await t.pumpWidget(input(Brightness.light));
      await t.enterText(find.byKey(const ValueKey('episodes')), '1x2');
      expect(changes, ['12']);
      final before = t.state(find.byType(EditableText));
      value.selection = const TextSelection.collapsed(offset: 1);
      await t.pumpWidget(input(Brightness.dark));
      expect(t.state(find.byType(EditableText)), same(before));
      expect(focus.hasFocus, isTrue);
      expect(value.selection.extentOffset, 1);
      await t.testTextInput.receiveAction(TextInputAction.done);
      await t.pumpAndSettle();
      expect(submitted, ['12']);
    },
  );

  testWidgets(
    'Embedded inputs keep the surface border and requested privacy flags',
    (t) async {
      await t.pumpWidget(
        _host(
          const NouveauTextField(
            variant: NouveauFieldStyle.embedded,
            autofillHints: null,
            enableSuggestions: false,
            enableIMEPersonalizedLearning: false,
            autocorrect: false,
            obscureText: true,
            enabled: false,
            error: 'This value is unavailable',
            maxLength: 20,
            showCounter: false,
          ),
        ),
      );
      final field = t.widget<TextField>(find.byType(TextField));
      expect(field.decoration!.filled, isFalse);
      expect(field.decoration!.focusedBorder, InputBorder.none);
      expect(field.decoration!.errorBorder, InputBorder.none);
      expect(field.decoration!.disabledBorder, InputBorder.none);
      expect(field.decoration!.counterText, '');
      expect(field.enableSuggestions, isFalse);
      expect(field.enableIMEPersonalizedLearning, isFalse);
      expect(field.obscureText, isTrue);
      expect(field.autofillHints, isNull);
      expect(find.text('This value is unavailable'), findsOneWidget);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'An empty or missing dropdown selection never fabricates an option',
    (t) async {
      final values = <int>[];
      Widget menu(Map<int, String> options) => _host(
        NouveauDropdown<int>(
          selected: 42,
          options: options,
          onSelect: values.add,
          hint: 'Choose',
          label: 'Year',
        ),
      );
      await t.pumpWidget(menu({}));
      final field = find.byType(DropdownButton<int>);
      expect(t.widget<DropdownButton<int>>(field).onChanged, isNull);
      expect(find.text('Choose'), findsOneWidget);
      await t.pumpWidget(menu({12: '2012', 13: '2013'}));
      expect(t.widget<DropdownButton<int>>(field).value, isNull);
      await t.tap(field);
      await t.pumpAndSettle();
      await t.tap(find.text('2013').last);
      await t.pumpAndSettle();
      expect(values, [13]);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'A long label stays readable inside a short, narrow dropdown menu',
    (t) async {
      t.view.physicalSize = const Size(320, 312);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      const label = 'Recent arrivals and the complete catalogue';
      await t.pumpWidget(
        _host(
          NouveauDropdown<int>(
            selected: 1,
            options: const {1: label, 2: 'Series'},
            onSelect: (_) {},
            size: NouveauControlSize.compact,
          ),
          scale: 1.9,
        ),
      );
      await t.tap(find.byType(NouveauDropdown<int>));
      await t.pumpAndSettle();
      expect(find.text(label).last, findsOneWidget);
      expect(t.takeException(), isNull);
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      await t.pumpAndSettle();
    },
  );
}
