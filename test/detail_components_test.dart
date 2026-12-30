import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui/shiori_ui.dart';

Widget _wrap(
  Widget child, {
  Brightness brightness = Brightness.light,
  double textScale = 1.0,
}) => MaterialApp(
  theme: buildNouveauTheme(BotanicalPalette.values.first, brightness),
  home: MediaQuery(
    data: MediaQueryData(
      size: const Size(390, 844),
      textScaler: TextScaler.linear(textScale),
    ),
    child: Scaffold(body: SingleChildScrollView(child: child)),
  ),
);

void main() {
  testWidgets('NouveauStarRating renders score, stars, and caption', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(const NouveauStarRating(score: 7.7, caption: '11751 人评 · #536')),
    );
    expect(find.text('7.7'), findsOneWidget);
    expect(find.text('11751 人评 · #536'), findsOneWidget);
    expect(find.byIcon(Icons.star_rounded), findsNWidgets(4));
    expect(find.byIcon(Icons.star_outline_rounded), findsOneWidget);
  });

  testWidgets('NouveauDetailMetricsBar wraps cleanly on narrow screens', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const SizedBox(
          width: 300,
          child: NouveauDetailMetricsBar(
            summary: '28k 收藏 / 2.7k 在看 / 612 抛弃',
            trailing: NouveauFactPill(label: '已看过'),
          ),
        ),
        textScale: 1.5,
      ),
    );
    expect(find.text('28k 收藏 / 2.7k 在看 / 612 抛弃'), findsOneWidget);
    expect(find.text('已看过'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('NouveauDetailActionBar triggers primary and leading callbacks', (
    tester,
  ) async {
    var primary = 0;
    var leading = 0;
    await tester.pumpWidget(
      _wrap(
        NouveauDetailActionBar(
          primaryLabel: '继续观看 · EP 2',
          onPrimaryPressed: () => primary++,
          leadingIcon: Icons.grid_view_rounded,
          leadingTooltip: '全部剧集',
          onLeadingPressed: () => leading++,
        ),
      ),
    );
    await tester.tap(find.text('继续观看 · EP 2'));
    await tester.tap(find.byIcon(Icons.grid_view_rounded));
    expect(primary, 1);
    expect(leading, 1);
  });

  testWidgets(
    'NouveauEpisodeStrip and sheet display number, title, watched, and DUB',
    (tester) async {
      NouveauEpisodeItem? selected;
      final episodes = const [
        NouveauEpisodeItem(number: 1, title: '初来乍到', hasDub: true),
        NouveauEpisodeItem(number: 2, title: '心绪不宁'),
      ];
      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (context) => NouveauEpisodeStrip(
              episodes: episodes,
              currentEpisodeNumber: 2,
              watchedEpisodes: const {1},
              onSelectEpisode: (ep) => selected = ep,
              onViewAll: () async {
                final picked = await showNouveauEpisodeSheet(
                  context: context,
                  episodes: episodes,
                  currentEpisodeNumber: 2,
                  watchedEpisodes: const {1},
                );
                if (picked != null) selected = picked;
              },
            ),
          ),
          brightness: Brightness.dark,
        ),
      );
      expect(find.text('01  初来乍到'), findsOneWidget);
      expect(find.text('02  心绪不宁'), findsOneWidget);
      expect(find.text('Watched'), findsOneWidget);
      expect(find.text('DUB'), findsOneWidget);

      await tester.tap(find.text('01  初来乍到'));
      expect(selected?.number, 1);
    },
  );

  testWidgets(
    'NouveauRecommendationRow renders title, date, stats, and badge',
    (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        _wrap(
          NouveauRecommendationRow(
            title: '辉夜大小姐想让我告白',
            dateLabel: '2023 年 4 月',
            statsLabel: '2 万收藏 · 8.0 分',
            badge: '英配',
            onTap: () => tapped = true,
          ),
        ),
      );
      expect(find.text('辉夜大小姐想让我告白'), findsOneWidget);
      expect(find.text('2023 年 4 月'), findsOneWidget);
      expect(find.text('2 万收藏 · 8.0 分'), findsOneWidget);
      expect(find.text('英配'), findsOneWidget);
      await tester.tap(find.text('辉夜大小姐想让我告白'));
      expect(tapped, isTrue);
    },
  );

  testWidgets(
    'NouveauRelationTimeline highlights current node and handles tap',
    (tester) async {
      var tapped = 0;
      await tester.pumpWidget(
        _wrap(
          NouveauRelationTimeline(
            nodes: [
              NouveauRelationTimelineNode(
                label: '第 1 部',
                statusLabel: '想看',
                title: '星光物语',
                meta: '2024 · TV · 25 话',
                hasProgress: true,
                onTap: () => tapped = 1,
              ),
              const NouveauRelationTimelineNode(
                label: '第 2 部',
                statusLabel: '当前',
                title: '星光物语 第二季',
                meta: '2026 · TV · 12 话',
                isCurrent: true,
              ),
              const NouveauRelationTimelineNode(
                label: '第 3 部',
                title: '星光物语 第三季',
                meta: 'TV',
              ),
            ],
          ),
          brightness: Brightness.dark,
        ),
      );
      expect(find.text('星光物语'), findsOneWidget);
      expect(find.text('· 当前'), findsOneWidget);
      expect(find.text('星光物语 第三季'), findsOneWidget);
      await tester.tap(find.text('星光物语'));
      expect(tapped, 1);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'NouveauEpisodeCard shows streaming shimmer only while loadingThumbnails is true',
    (tester) async {
      const episodes = [
        NouveauEpisodeItem(number: 1, title: '初来乍到'),
        NouveauEpisodeItem(number: 2, title: '心绪不宁'),
      ];
      await tester.pumpWidget(
        _wrap(
          NouveauEpisodeStrip(
            episodes: episodes,
            loadingThumbnails: true,
            onSelectEpisode: (_) {},
          ),
        ),
      );
      expect(find.byType(NouveauStreamingShimmer), findsNWidgets(2));
      expect(find.text('01  初来乍到'), findsOneWidget);

      await tester.pumpWidget(
        _wrap(
          NouveauEpisodeStrip(
            episodes: episodes,
            loadingThumbnails: false,
            onSelectEpisode: (_) {},
          ),
        ),
      );
      expect(find.byType(NouveauStreamingShimmer), findsNothing);
      expect(find.byType(ShioriCrest), findsNWidgets(2));
    },
  );
}
