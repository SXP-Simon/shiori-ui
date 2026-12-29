import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui/shiori_ui.dart';

Widget _page(Widget child, {double scale = 1, double width = 260}) =>
    MaterialApp(
      theme: buildNouveauTheme(BotanicalPalette.celadon, Brightness.light),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          disableAnimations: true,
          textScaler: TextScaler.linear(scale),
        ),
        child: child!,
      ),
      home: Scaffold(
        body: SizedBox(
          width: width,
          child: SingleChildScrollView(child: child),
        ),
      ),
    );

void main() {
  late MemoryImage preview;
  setUpAll(() async {
    final recorder = ui.PictureRecorder();
    Canvas(recorder).drawColor(Colors.teal, BlendMode.src);
    final picture = recorder.endRecording();
    final frame = await picture.toImage(16, 9);
    final bytes = await frame.toByteData(format: ui.ImageByteFormat.png);
    preview = MemoryImage(bytes!.buffer.asUint8List());
    frame.dispose();
    picture.dispose();
  });

  testWidgets(
    'chooser blocks repeated requests while loading and labels local previews',
    (tester) async {
      var picked = 0;
      Widget chooser({bool busy = false, ImageProvider? image}) => _page(
        NouveauSceneChooser(
          chooseLabel: 'Pick a picture',
          previewLabel: 'Local preview',
          formats: 'PNG and JPEG',
          busy: busy,
          image: image,
          onChoose: () => picked++,
        ),
        scale: 2,
      );
      await tester.pumpWidget(chooser());
      await tester.tap(find.text('Pick a picture'));
      await tester.pumpWidget(chooser(busy: true));
      await tester.tap(find.byType(NouveauSceneChooser));
      expect(picked, 1);
      await tester.pumpWidget(chooser(image: preview));
      expect(find.bySemanticsLabel('Local preview'), findsOneWidget);
      await tester.pumpWidget(
        _page(
          NouveauSceneHeader(
            title: 'Looking for results',
            image: preview,
            changeTooltip: 'Swap picture',
            onChange: () => picked++,
          ),
          scale: 2,
        ),
      );
      await tester.tap(find.byTooltip('Swap picture'));
      expect(picked, 2);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'small matches stack, with no compare action for missing frames',
    (tester) async {
      var actions = 0;
      await tester.pumpWidget(
        _page(
          NouveauSceneMatchCard(
            title: 'A very long scene title',
            scene: 'Episode 6 · 05:30',
            similarityLabel: '82% match',
            lowConfidence: true,
            onCompare: () => actions++,
            compareTooltip: 'Compare',
            actions: [
              TextButton(
                onPressed: () => actions++,
                child: const Text('Details'),
              ),
            ],
          ),
          scale: 1.6,
        ),
      );
      expect(find.byTooltip('Compare'), findsNothing);
      expect(
        tester.getTopLeft(find.text('A very long scene title')).dy,
        greaterThan(tester.getBottomLeft(find.byType(NouveauNetworkImage)).dy),
      );
      await tester.ensureVisible(find.text('Details'));
      await tester.tap(find.text('Details'));
      expect(actions, 1);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'frame comparison reflows while open and closes without changing the host',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(900, 540);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _page(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => showNouveauSceneComparison(
                context: context,
                title: 'Compare',
                preview: preview,
                imageUrl: '',
                closeTooltip: 'Close',
                previewCaption: 'Original',
                resultCaption: 'Result',
              ),
              child: const Text('Show'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Show'));
      await tester.pumpAndSettle();
      double top(String text) => tester.getTopLeft(find.text(text)).dy;
      expect(top('Original'), top('Result'));
      tester.view.physicalSize = const Size(304, 440);
      await tester.pumpAndSettle();
      expect(top('Original'), lessThan(top('Result')));
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(find.text('Original'), findsNothing);
      expect(find.text('Show'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'bounded notes have reachable actions and reset for a new release',
    (tester) async {
      var opened = false;
      Widget notes(String release) => _page(
        NouveauReleaseNotes.sheet(
          key: ValueKey(release),
          highlights: const ['Faster loading'],
          details: 'More improvements. ' * 80,
          expandLabel: 'Read all',
          collapseLabel: 'Summary',
          emptyLabel: 'No changes',
          actions: [
            TextButton(
              onPressed: () => opened = true,
              child: const Text('Release page'),
            ),
          ],
          maxHeight: 120,
        ),
        scale: 2,
      );
      await tester.pumpWidget(notes('1'));
      await tester.tap(find.text('Read all'));
      await tester.pumpAndSettle();
      expect(find.text('Summary'), findsOneWidget);
      await tester.tap(find.text('Release page'));
      expect(opened, isTrue);
      await tester.pumpWidget(notes('2'));
      expect(find.text('Faster loading'), findsOneWidget);
      expect(find.text('Summary'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('empty releases have a message and no dead expansion link', (
    tester,
  ) async {
    await tester.pumpWidget(
      _page(
        const NouveauReleaseNotes(
          title: 'Updates',
          highlights: [],
          details: '',
          expandLabel: 'Read all',
          collapseLabel: 'Summary',
          emptyLabel: 'No changes',
        ),
      ),
    );
    expect(find.text('No changes'), findsOneWidget);
    expect(find.text('Read all'), findsNothing);
  });
}
