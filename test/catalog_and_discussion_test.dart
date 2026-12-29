import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui/shiori_ui.dart';

Widget _host(
  Widget child, {
  double width = 380,
  double scale = 1,
  Brightness brightness = Brightness.light,
  BotanicalPalette palette = BotanicalPalette.azure,
}) => MaterialApp(
  theme: buildNouveauTheme(palette, brightness),
  themeAnimationDuration: Duration.zero,
  builder: (context, app) => MediaQuery(
    data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
    child: app!,
  ),
  home: Scaffold(
    body: Align(
      alignment: Alignment.topCenter,
      child: SizedBox(
        width: width,
        child: SingleChildScrollView(child: child),
      ),
    ),
  ),
);

void main() {
  testWidgets('filter edit, remove and mode picker are independent', (t) async {
    final actions = <String>[];
    await t.pumpWidget(
      _host(
        Column(
          children: [
            ShioriWordmarkButton(
              label: 'Choose mode',
              onPressed: () => actions.add('mode'),
            ),
            const NouveauFilterDivider(),
            NouveauActiveFilter(
              label: 'A filter with a long label',
              onTap: () => actions.add('edit'),
              removeLabel: 'Remove selection',
              onRemove: () => actions.add('remove'),
            ),
          ],
        ),
        width: 180,
        scale: 1.8,
      ),
    );
    expect(find.byType(ShioriWordmark), findsOneWidget);
    await t.tap(find.byTooltip('Choose mode'));
    await t.tap(find.text('A filter with a long label'));
    await t.tap(find.byTooltip('Remove selection'));
    expect(actions, ['mode', 'edit', 'remove']);
    expect(t.takeException(), isNull);
  });

  testWidgets('year markers and release captions fit constrained panels', (
    t,
  ) async {
    var opened = 0;
    for (final width in [175.0, 400.0]) {
      await t.pumpWidget(
        _host(
          Column(
            children: [
              const NouveauMetadataLine(
                label: 'A pinned reply',
                icon: Icons.push_pin_rounded,
                compact: true,
                highlighted: true,
              ),
              NouveauCatalogTile(
                title: 'A title',
                subtitle: 'Alternate title',
                accent: 'Airing tomorrow',
                details: 'A matched name',
                leading: const NouveauYearBadge(label: '2026'),
                onTap: () => opened++,
              ),
            ],
          ),
          width: width,
          scale: 2,
        ),
      );
      await t.tap(find.text('A title'));
      expect(find.text('2026'), findsOneWidget);
      expect(find.text('A matched name'), findsOneWidget);
      expect(t.takeException(), isNull);
    }
    expect(opened, 2);
  });

  testWidgets(
    'collection metadata, optional progress and footer keep separate targets',
    (t) async {
      final actions = <String>[];
      for (final width in [170.0, 250.0, 520.0]) {
        final playable = width != 250;
        await t.pumpWidget(
          _host(
            NouveauCollectionCard(
              artwork: const SizedBox(width: 76, height: 108),
              title: 'Season two',
              metadata: playable ? '3 / 12' : 'Completed',
              hint: '2026',
              progress: playable ? .25 : null,
              excerpt: 'A matching review',
              tags: 'Family',
              onOpen: () => actions.add('open'),
              onEdit: () => actions.add('edit'),
              editLabel: 'Edit entry',
              footer: playable
                  ? TextButton(
                      onPressed: () => actions.add('play'),
                      child: const Text('Play'),
                    )
                  : null,
            ),
            width: width,
            scale: width == 170 ? 1.8 : 1,
            brightness: Brightness.dark,
          ),
        );
        await t.tap(find.text('Season two'));
        await t.tap(find.byTooltip('Edit entry'));
        if (playable) {
          final track = t.widget<NouveauProgressBar>(
            find.byType(NouveauProgressBar),
          );
          expect(track.value, .25);
          await t.ensureVisible(find.text('Play'));
          await t.tap(find.text('Play'));
        } else {
          expect(find.byType(NouveauProgressBar), findsNothing);
        }
        expect(t.takeException(), isNull);
      }
      expect(actions, [
        'open',
        'edit',
        'play',
        'open',
        'edit',
        'open',
        'edit',
        'play',
      ]);
    },
  );

  testWidgets('identity details mount rich content only on expansion', (
    t,
  ) async {
    var builds = 0;
    await t.pumpWidget(
      _host(
        NouveauIdentityCard(
          name: 'Reader',
          subtitle: '@reader',
          details: NouveauIdentityDetails(
            signature: 'Reading notes',
            metadata: 'Joined 2024',
            aboutLabel: 'About',
            about: Builder(
              builder: (_) {
                builds++;
                return const Text('Long biography');
              },
            ),
          ),
        ),
        width: 220,
        scale: 1.6,
      ),
    );
    expect(builds, 0);
    await t.tap(find.text('About'));
    await t.pumpAndSettle();
    expect(find.text('Long biography'), findsOneWidget);
    await t.ensureVisible(find.text('About'));
    await t.tap(find.text('About'));
    await t.pumpAndSettle();
    expect(find.text('Long biography', skipOffstage: false), findsNothing);
    expect(t.takeException(), isNull);
  });

  testWidgets('episode actions use typed state and command values', (t) async {
    final actions = <String>[];
    await t.pumpWidget(
      _host(
        NouveauEpisodeRow<String>(
          label: 'EP 3',
          title: 'A new chapter',
          metadata: '3 comments',
          onOpen: () => actions.add('open'),
          onPlay: () => actions.add('play'),
          playLabel: 'Play',
          states: const {'new': 'New', 'done': 'Watched'},
          selected: 'done',
          highlighted: true,
          statusIcon: Icons.check_circle,
          commands: const {'range': 'Through here'},
          onSelected: actions.add,
        ),
        width: 180,
        scale: 1.5,
      ),
    );
    await t.tap(find.text('EP 3'));
    await t.tap(find.byTooltip('Play'));
    for (final action in ['New', 'Through here']) {
      await t.tap(find.byTooltip('Watched'));
      await t.pumpAndSettle();
      expect(
        t
            .widget<CheckedPopupMenuItem<String>>(
              find.widgetWithText(CheckedPopupMenuItem<String>, 'Watched'),
            )
            .checked,
        isTrue,
      );
      await t.tap(
        find.byWidgetPredicate(
          (w) =>
              w is PopupMenuItem<String> &&
              w.value == (action == 'New' ? 'new' : 'range'),
        ),
      );
      await t.pumpAndSettle();
    }
    expect(actions, ['open', 'play', 'new', 'range']);
    expect(t.takeException(), isNull);
  });

  testWidgets(
    'episode navigation preserves a disabled boundary and spoken label',
    (t) async {
      final actions = <String>[];
      for (final width in [175.0, 350.0, 500.0]) {
        await t.pumpWidget(
          _host(
            NouveauEpisodeSwitcher(
              label: 'SP 2',
              spokenLabel: 'Special two',
              pickLabel: 'Choose segment',
              previousLabel: 'Previous',
              nextLabel: 'Next',
              onNext: () => actions.add('next'),
              onPick: () => actions.add('pick'),
            ),
            width: width,
            scale: width == 500 ? 1 : 2,
          ),
        );
        expect(t.widget<Text>(find.text('SP 2')).semanticsLabel, 'Special two');
        expect(
          t
              .widget<IconButton>(
                find.widgetWithIcon(IconButton, Icons.chevron_left_rounded),
              )
              .onPressed,
          isNull,
        );
        await t.tap(find.byTooltip('Choose segment'));
        await t.tap(find.byTooltip('Next'));
        expect(t.takeException(), isNull);
      }
      expect(actions, ['pick', 'next', 'pick', 'next', 'pick', 'next']);
    },
  );

  testWidgets('post links, author and reply actions do not open one another', (
    t,
  ) async {
    final actions = <String>[];
    final post = NouveauPostCard(
      highlighted: true,
      author: NouveauPostAuthor(
        name: 'A long display name',
        role: 'OP',
        timestamp: '2 hours ago',
        exactTime: '2026-01-02',
        position: '#1337',
        rating: '9 / 10',
        onTap: () => actions.add('author'),
      ),
      title: const Text('Thread'),
      body: const Text('Excerpt'),
      openLabel: 'Read discussion',
      replyCount: '23 comments',
      onOpen: () => actions.add('open'),
      replies: const [
        NouveauPostReply(
          highlighted: true,
          author: NouveauPostAuthor(name: 'Guest', compact: true),
          body: Text('Reply'),
        ),
      ],
      replyActions: [
        NouveauPostAction(
          label: 'Expand replies',
          icon: Icons.expand_more,
          onPressed: () => actions.add('replies'),
        ),
      ],
    );
    for (final width in [188.0, 560.0]) {
      await t.pumpWidget(
        _host(post, width: width, scale: width < 200 ? 1.8 : 1),
      );
      for (final label in [
        'A long display name',
        'Read discussion',
        'Expand replies',
      ]) {
        await t.ensureVisible(find.text(label));
        await t.pumpAndSettle();
        await t.tap(find.text(label));
      }
      expect(find.text('OP'), findsOneWidget);
      expect(find.byTooltip('2026-01-02'), findsOneWidget);
      expect(t.takeException(), isNull);
    }
    expect(actions, ['author', 'open', 'replies', 'author', 'open', 'replies']);
  });

  testWidgets('custom post ink stays legible in all light and dark palettes', (
    t,
  ) async {
    for (final palette in BotanicalPalette.values) {
      for (final brightness in Brightness.values) {
        await t.pumpWidget(
          _host(
            const SizedBox.shrink(),
            palette: palette,
            brightness: brightness,
          ),
        );
        final context = t.element(find.byType(Scaffold));
        final scheme = context.nouveau.scheme;
        final text = NouveauPostTypography.of(context);
        expect(text.code.fontFamily, 'monospace');
        expect(text.span(link: true).decoration, TextDecoration.underline);
        expect(text.span(mention: true).fontWeight, FontWeight.w700);
        final paper = Color.alphaBlend(
          scheme.surfaceContainerLow,
          scheme.surface,
        );
        for (final highlighted in [true, false]) {
          final span = text.span(
            color: paper.withValues(alpha: .2),
            highlighted: highlighted,
          );
          final bg = span.backgroundColor == null
              ? paper
              : Color.alphaBlend(span.backgroundColor!, paper);
          final ink = Color.alphaBlend(span.color!, bg).computeLuminance();
          final base = bg.computeLuminance();
          expect(
            (math.max(ink, base) + .05) / (math.min(ink, base) + .05),
            greaterThanOrEqualTo(4.5),
          );
        }
      }
    }
  });
}
