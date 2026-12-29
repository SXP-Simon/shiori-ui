import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui/shiori_ui.dart';

Widget _host(Widget child, {double scale = 1, double width = 320}) =>
    MaterialApp(
      theme: buildNouveauTheme(BotanicalPalette.coralRose, Brightness.dark),
      home: Scaffold(
        body: MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(scale)),
          child: SizedBox(width: width, child: child),
        ),
      ),
    );

void main() {
  testWidgets('history grid reserves room for metadata and separate actions', (
    tester,
  ) async {
    var details = 0;
    var resume = 0;
    var deleted = 0;
    Widget history(double width, double scale) => _host(
      Builder(
        builder: (context) => GridView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          gridDelegate: NouveauHistoryCard.gridDelegate(
            context,
            width: width,
            horizontalInset: 18,
          ),
          itemCount: 1,
          itemBuilder: (_, index) => NouveauHistoryCard(
            title: 'A long title for the last watched episode',
            statusLabel: 'EP 11 · Watched',
            modeLabel: 'International · English',
            modeIcon: Icons.public,
            sourceLabel: 'Source with a very long name',
            summary: 'Recently watched · 2 hours · 5 episodes',
            onResume: () => resume++,
            onDelete: () => deleted++,
            onOpenDetail: () => details++,
            detailTooltip: 'Details',
            deleteTooltip: 'Remove',
          ),
        ),
      ),
      scale: scale,
      width: width,
    );
    for (final width in [240.0, 320.0, 560.0, 780.0]) {
      await tester.pumpWidget(history(width, 2.5));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
    await tester.tap(find.byTooltip('Details'));
    await tester.tap(find.byTooltip('Remove'));
    await tester.tap(find.byType(ResumeBackdropCard));
    expect((details, resume, deleted), (1, 1, 1));
  });

  testWidgets('label/value pairs adapt to the local width and remain grouped', (
    tester,
  ) async {
    const facts = NouveauFactHighlights(
      facts: [
        (label: 'Aired', value: '2024'),
        (label: 'Duration', value: '24 min'),
        (label: 'Status', value: 'Airing'),
      ],
    );
    await tester.pumpWidget(_host(facts, width: 260));
    expect(
      tester.getTopLeft(find.text('Duration')).dx,
      greaterThan(tester.getTopLeft(find.text('Aired')).dx),
    );
    expect(tester.getSemantics(find.text('Status')).label, contains('Airing'));
    await tester.pumpWidget(_host(facts, width: 260, scale: 2));
    expect(
      tester.getTopLeft(find.text('Duration')).dx,
      tester.getTopLeft(find.text('Aired')).dx,
    );
    await tester.pumpWidget(_host(const Row(children: [facts])));
    expect(tester.takeException(), isNull);
  });

  testWidgets('compact poster results and hints preserve full long labels', (
    tester,
  ) async {
    const title = 'A search with an exceptionally long translated title';
    await tester.pumpWidget(
      _host(
        const Column(
          children: [
            NouveauPosterResult(title: title, posterUrl: ''),
            NouveauSearchHint(message: title, icon: Icons.translate),
          ],
        ),
        scale: 2,
        width: 200,
      ),
    );
    expect(find.byTooltip(title), findsOneWidget);
    expect(find.text(title), findsNWidgets(2));
    expect(
      tester
          .widget<NouveauNetworkImage>(find.byType(NouveauNetworkImage))
          .decodeToDisplaySize,
      isTrue,
    );
    expect(tester.takeException(), isNull);
  });
}
