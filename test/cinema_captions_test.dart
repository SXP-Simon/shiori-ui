import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui/shiori_ui.dart';

void main() {
  test(
    'low resolution frames keep readable glyphs without enlarging HD subtitles',
    () {
      const style = NouveauCaptionStyle();
      double pixels(Size size) => style.textStyle(size, export: true).fontSize!;
      expect(pixels(const Size(288, 162)), closeTo(12.96, .01));
      expect(pixels(const Size(160, 90)), closeTo(7.2, .01));
      expect(pixels(const Size(1280, 720)), 30);
      expect(pixels(const Size(1920, 1080)), 45);
    },
  );

  testWidgets('bilingual captions share one inset, rounded background', (
    tester,
  ) async {
    const cue = 'See you tomorrow.\nまた明日。明天见。';
    Future<void> show(NouveauCaptionStyle style) => tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: SizedBox(
            width: 320,
            height: 180,
            child: NouveauCinemaCaption(cue: cue, style: style),
          ),
        ),
      ),
    );
    await show(const NouveauCaptionStyle());
    final plate = find.descendant(
      of: find.byType(NouveauCinemaCaption),
      matching: find.byType(DecoratedBox),
    );
    expect(plate, findsOneWidget);
    final shape =
        tester.widget<DecoratedBox>(plate).decoration as BoxDecoration;
    expect(shape.borderRadius, isNotNull);
    final rect = tester.getRect(plate);
    final text = tester.getRect(find.text(cue));
    expect(rect.contains(text.topLeft), isTrue);
    expect(rect.contains(text.bottomRight), isTrue);
    expect(rect.width - text.width, greaterThan(8));
    expect(rect.height - text.height, greaterThan(2));
    expect(rect.width, lessThanOrEqualTo(320 * .92));
    expect(tester.widget<Text>(find.text(cue)).style?.backgroundColor, isNull);
    await show(const NouveauCaptionStyle(backdrop: false, systemFont: true));
    expect(plate, findsNothing);
    expect(tester.widget<Text>(find.text(cue)).style?.fontFamily, isNull);
  });
}
