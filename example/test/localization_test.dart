import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui/shiori_ui.dart';

void main() {
  testWidgets('Changing locale preserves episode order and explicit labels', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final search = TextEditingController();
    addTearDown(search.dispose);
    Widget view(String language) => MaterialApp(
      theme: buildNouveauTheme(BotanicalPalette.azure, Brightness.light),
      locale: Locale(language),
      supportedLocales: const [Locale('en'), Locale('zh')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: Scaffold(
        body: ListView(
          children: [
            NouveauSearchBar(
              controller: search,
              hintText: 'Custom title',
              showFilterButton: true,
              onToggleFilters: () {},
            ),
            NouveauEpisodePillGrid(
              episodes: const [
                NouveauEpisodeItem(number: 1),
                NouveauEpisodeItem(number: 2),
              ],
              onSelectEpisode: (_) {},
              watchedEpisodes: const {1},
            ),
            const NouveauExpandableText(text: 'Example'),
            NouveauCinemaRetryPill(onTap: () {}),
          ],
        ),
      ),
    );
    await tester.pumpWidget(view('en'));
    await tester.pumpAndSettle();
    expect(find.text('Episodes'), findsOneWidget);
    expect(find.text('1 / 2 watched'), findsOneWidget);
    expect(find.text('Custom title'), findsOneWidget);
    expect(find.text('Read more'), findsOneWidget);
    await tester.tap(find.text('First'));
    await tester.pumpAndSettle();
    expect(find.text('Latest'), findsOneWidget);
    await tester.pumpWidget(view('zh'));
    await tester.pumpAndSettle();
    expect(find.text('选集列表'), findsOneWidget);
    expect(find.text('倒序'), findsOneWidget);
    expect(find.text('已看 1 / 2 集'), findsOneWidget);
    expect(find.text('Custom title'), findsOneWidget);
    expect(find.text('展开全文'), findsOneWidget);
    expect(find.text('重试加载'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
