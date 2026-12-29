import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui/shiori_ui.dart';

Widget _host(Widget child, {TargetPlatform? themePlatform}) => MaterialApp(
  theme: buildNouveauTheme(
    BotanicalPalette.iris,
    Brightness.light,
  ).copyWith(platform: themePlatform),
  home: Scaffold(body: child),
);

Future<void> _checkVisibleField(
  WidgetTester t, {
  required bool suggestions,
}) async {
  const sample = 'sample-abC_D.123-456';
  final messenger = t.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
    return switch (call.method) {
      'Clipboard.getData' => {'text': sample},
      'Clipboard.hasStrings' => {'value': true},
      _ => null,
    };
  });
  addTearDown(
    () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
  );
  final controller = TextEditingController();
  addTearDown(controller.dispose);
  final values = <String>[];
  await t.pumpWidget(
    _host(
      NouveauTextField(
        sensitive: true,
        keyboardType: TextInputType.text,
        controller: controller,
        onChanged: values.add,
        // The sensitive preset takes precedence over a general form default.
        autofillHints: const [AutofillHints.username],
      ),
      // The text input connection depends on the platform, not the visual theme.
      themePlatform: suggestions ? TargetPlatform.iOS : TargetPlatform.android,
    ),
  );
  final field = find.byType(TextField);
  await t.showKeyboard(field);
  await t.pump();
  final args = t.testTextInput.setClientArgs!;
  expect(args['inputType'], containsPair('name', 'TextInputType.text'));
  expect(args['obscureText'], isFalse);
  expect(args['enableInteractiveSelection'], isTrue);
  expect(args['enableSuggestions'], suggestions);
  expect(args['autocorrect'], isFalse);
  expect(args['enableIMEPersonalizedLearning'], isFalse);
  expect(args['autofill'], isNull);
  final editor = t.state<EditableTextState>(find.byType(EditableText));
  await editor.pasteText(SelectionChangedCause.toolbar);
  await t.pump();
  expect(controller.text, sample);
  expect(values, [sample]);
  expect(
    controller.selection,
    const TextSelection.collapsed(offset: sample.length),
  );
  expect(t.takeException(), isNull);
}

void main() {
  testWidgets(
    'visible sensitive input keeps a standard pasteable Android keyboard',
    (t) => _checkVisibleField(t, suggestions: !kIsWeb),
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets(
    'visible sensitive input disables suggestions on other platforms and still accepts paste',
    (t) => _checkVisibleField(t, suggestions: false),
    variant: TargetPlatformVariant.all(excluding: {TargetPlatform.android}),
  );

  testWidgets('sensitive text never overrides explicit masking', (t) async {
    await t.pumpWidget(
      _host(const NouveauTextField(sensitive: true, obscureText: true)),
    );
    final field = t.widget<TextField>(find.byType(TextField));
    expect(field.obscureText, isTrue);
    expect(field.enableSuggestions, isFalse);
    expect(field.enableIMEPersonalizedLearning, isFalse);
    expect(field.autocorrect, isFalse);
    expect(field.autofillHints, isNull);
  });

  testWidgets('a normal editor retains defaults and explicit input settings', (
    t,
  ) async {
    await t.pumpWidget(
      _host(
        const Column(
          children: [
            NouveauTextField(maxLines: 3),
            NouveauTextField(
              keyboardType: TextInputType.emailAddress,
              autofillHints: [AutofillHints.email],
              autocorrect: false,
              enableSuggestions: false,
              enableIMEPersonalizedLearning: false,
            ),
          ],
        ),
      ),
    );
    final fields = t.widgetList<TextField>(find.byType(TextField));
    final editor = fields.first;
    expect(editor.keyboardType, TextInputType.multiline);
    expect(editor.obscureText, isFalse);
    expect(editor.enableSuggestions, isTrue);
    expect(editor.autocorrect, isTrue);
    expect(editor.enableIMEPersonalizedLearning, isTrue);
    expect(editor.autofillHints, isEmpty);
    final mail = fields.last;
    expect(mail.keyboardType, TextInputType.emailAddress);
    expect(mail.autofillHints, [AutofillHints.email]);
    expect(mail.enableSuggestions, isFalse);
    expect(mail.autocorrect, isFalse);
    expect(mail.enableIMEPersonalizedLearning, isFalse);
  });
}
