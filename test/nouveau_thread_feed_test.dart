import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui/shiori_ui.dart';

Widget _app(Widget child) => MaterialApp(
  theme: buildNouveauTheme(BotanicalPalette.iris, Brightness.dark),
  home: Scaffold(
    body: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: const TextScaler.linear(1.9)),
        child: SizedBox(width: 250, child: child),
      ),
    ),
  ),
);

void main() {
  for (final scrollable in [true, false]) {
    testWidgets(
      'thread reading order and actions at large scale (scrollable: $scrollable)',
      (t) async {
        var opened = '';
        final feed = NouveauThreadFeed(
          scrollable: scrollable,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          header: const Text('Header'),
          controls: NouveauThreadToolbar(
            title: 'Episode 02',
            actions: [
              TextButton.icon(
                onPressed: () => opened = 'sort',
                icon: const Icon(Icons.sort),
                label: const Text('Newest first'),
              ),
              IconButton(onPressed: () {}, icon: const Icon(Icons.refresh)),
            ],
            links: [
              TextButton(onPressed: () {}, child: const Text('All threads')),
            ],
          ),
          intro: NouveauThreadSummary(
            title: 'Discussion',
            body: '2 replies',
            highlighted: true,
            onTap: () => opened = 'discussion',
          ),
          replyCount: 2,
          replyBuilder: (_, i) => Text('Reply $i'),
          footer: const Text('More'),
          relatedTitle: 'Other threads',
          relatedCount: 1,
          relatedBuilder: (_, i) => Text('Thread $i'),
        );
        await t.pumpWidget(
          _app(scrollable ? feed : SingleChildScrollView(child: feed)),
        );
        await t.tap(find.text('Newest first'));
        expect(opened, 'sort');
        await t.ensureVisible(find.text('Discussion'));
        await t.tap(find.text('Discussion'));
        expect(opened, 'discussion');
        await t.ensureVisible(find.text('Thread 0'));
        await t.pumpAndSettle();
        final labels = [
          'Discussion',
          'Reply 0',
          'Reply 1',
          'More',
          'Other threads',
          'Thread 0',
        ];
        final positions = labels
            .map((s) => t.getTopLeft(find.text(s)).dy)
            .toList();
        expect(positions, orderedEquals(positions.toList()..sort()));
        expect(t.getTopLeft(find.text('Thread 0')).dx, 12);
        expect(t.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'scrollable threads lazily build replies and replace stale rows on errors',
    (t) async {
      final built = <int>{};
      await t.pumpWidget(
        _app(
          NouveauThreadFeed(
            scrollable: true,
            intro: const Text('Discussion'),
            replyCount: 500,
            replyBuilder: (_, i) {
              built.add(i);
              return SizedBox(height: 100, child: Text('Reply $i'));
            },
          ),
        ),
      );
      expect(built, contains(0));
      expect(built.length, lessThan(25));
      await t.drag(find.byType(CustomScrollView), const Offset(0, -400));
      await t.pumpAndSettle();
      expect(built.length, greaterThan(10));
      expect(built, isNot(contains(499)));
      var retried = false;
      await t.pumpWidget(
        _app(
          NouveauThreadFeed(
            scrollable: true,
            intro: NouveauThreadSummary(
              body: 'No message',
              action: TextButton(
                onPressed: () => retried = true,
                child: const Text('Retry'),
              ),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(find.textContaining('Reply'), findsNothing);
      await t.tap(find.text('Retry'));
      expect(retried, isTrue);
      expect(t.takeException(), isNull);
    },
  );
}
