import 'dart:ui' show SemanticsAction;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui/shiori_ui.dart';

const _header = Key('header');
const _footer = Key('footer');
const _viewport = Key('viewport');

Widget _page(
  Widget body, {
  BotanicalPalette palette = BotanicalPalette.iris,
  Brightness brightness = Brightness.light,
  double scale = 1,
}) => MaterialApp(
  theme: buildNouveauTheme(palette, brightness),
  themeAnimationDuration: Duration.zero,
  home: Scaffold(
    body: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          disableAnimations: true,
          textScaler: TextScaler.linear(scale),
        ),
        child: body,
      ),
    ),
  ),
);

Widget _feed(
  Widget sliver, {
  double header = 132,
  ScrollController? controller,
}) => CustomScrollView(
  key: _viewport,
  controller: controller,
  physics: const AlwaysScrollableScrollPhysics(),
  slivers: [
    const SliverToBoxAdapter(child: SizedBox(height: 32)),
    SliverToBoxAdapter(
      child: SizedBox(key: _header, height: header),
    ),
    sliver,
  ],
);

void _screen(WidgetTester t, Size size) {
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = size;
  addTearDown(t.view.reset);
}

void _expectCentered(WidgetTester t, double bottom) {
  final start = t.getBottomLeft(find.byKey(_header)).dy;
  final end = t.getBottomLeft(find.byKey(_viewport)).dy - bottom;
  final above = t.getTopLeft(find.byType(ShioriCrest)).dy - start;
  final below = end - t.getBottomLeft(find.byKey(_footer)).dy;
  expect(above, greaterThanOrEqualTo(28));
  expect(below, greaterThanOrEqualTo(28));
  expect(above / (above + below), inInclusiveRange(.45, .5));
  expect(
    t.getCenter(find.byType(ShioriCrest)).dx,
    t.getCenter(find.byKey(_viewport)).dx,
  );
}

void main() {
  testWidgets('short wide view keeps the first action clear of the dock', (
    t,
  ) async {
    _screen(t, const Size(720, 360));
    var tapped = false;
    await t.pumpWidget(
      _page(
        _feed(
          NouveauCrestEmptyState.sliver(
            title: 'No bookmarks yet',
            subtitle: 'Save shows from their details page.',
            actionLabel: 'Explore',
            onAction: () => tapped = true,
            bottomPadding: 80,
          ),
          header: 117,
        ),
      ),
    );
    await t.pumpAndSettle();
    final button = find.byType(NouveauVineButton);
    expect(t.getBottomLeft(button).dy, lessThan(280));
    expect(t.getCenter(button).dy, t.getCenter(find.byType(ShioriCrest)).dy);
    await t.tap(button);
    expect(tapped, isTrue);
  });

  testWidgets(
    'sliver centers the complete group after changing headers and dock',
    (t) async {
      _screen(t, const Size(390, 844));
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      for (final (header, bottom) in [
        (48.0, 0.0),
        (168.0, 110.0),
        (210.0, 36.0),
        (52.0, 0.0),
      ]) {
        await t.pumpWidget(
          _page(
            _feed(
              NouveauCrestEmptyState.sliver(
                title: '还没有收藏的作品',
                subtitle: '在详情页点按书签即可收藏',
                bottomPadding: bottom,
                actionLabel: '前往探索',
                actionIcon: Icons.explore_rounded,
                onAction: () {},
                footer: LayoutBuilder(
                  builder: (context, bounds) => SizedBox(
                    key: _footer,
                    width: bounds.maxWidth,
                    height: 48,
                  ),
                ),
              ),
              header: header,
              controller: scroll,
            ),
          ),
        );
        await t.pumpAndSettle();
        _expectCentered(t, bottom);
        expect(scroll.position.maxScrollExtent, 0);
        expect(t.getSize(find.byKey(_footer)).width, 390 - 56);
        expect(
          t.getSize(find.byType(NouveauVineButton)).height,
          greaterThanOrEqualTo(48),
        );
        expect(find.byType(Scrollable), findsOneWidget);
        expect(t.binding.transientCallbackCount, 0);
        expect(t.takeException(), isNull);
      }
    },
  );

  testWidgets(
    'wide groups constrain reading width in every palette and theme',
    (t) async {
      _screen(t, const Size(1280, 800));
      for (final palette in BotanicalPalette.values) {
        for (final brightness in Brightness.values) {
          await t.pumpWidget(
            _page(
              _feed(
                const NouveauCrestEmptyState.sliver(
                  title: 'Bookmarks',
                  subtitle: 'Find something to watch and add it to this shelf.',
                  footer: SizedBox(
                    key: _footer,
                    width: double.infinity,
                    height: 24,
                  ),
                ),
              ),
              palette: palette,
              brightness: brightness,
            ),
          );
          await t.pumpAndSettle();
          expect(t.getSize(find.byKey(_footer)).width, 480);
          _expectCentered(t, 0);
          final title = find.text('Bookmarks');
          expect(
            t.getSemantics(title).getSemanticsData().flagsCollection.isHeader,
            isTrue,
          );
          final scheme = Theme.of(t.element(title)).colorScheme;
          expect(t.widget<Text>(title).style!.color, scheme.onSurface);
          expect(
            t.widget<Text>(find.textContaining('Find something')).style!.color,
            scheme.onSurfaceVariant,
          );
          expect(find.byType(NouveauVineButton), findsNothing);
          expect(t.takeException(), isNull);
        }
      }
    },
  );

  for (final size in [const Size(280, 520), const Size(680, 280)]) {
    testWidgets('long headers and 2× text scroll together at $size', (t) async {
      _screen(t, size);
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      var actions = 0;
      const label = 'Reconnect and reload the entire catalog';
      await t.pumpWidget(
        _page(
          _feed(
            NouveauCrestEmptyState.sliver(
              title: 'Connection interrupted',
              subtitle: 'Retry when your network connection is available.',
              bottomPadding: 72,
              actionLabel: label,
              actionIcon: Icons.refresh_rounded,
              onAction: () => actions++,
              footer: NouveauButton(
                key: _footer,
                variant: NouveauButtonVariant.text,
                onPressed: () => actions++,
                label: const Text('Settings'),
              ),
            ),
            header: 680,
            controller: scroll,
          ),
          scale: 2,
          brightness: Brightness.dark,
        ),
      );
      await t.pumpAndSettle();
      scroll.jumpTo(680);
      await t.pumpAndSettle();
      final above =
          t.getTopLeft(find.byType(ShioriCrest)).dy -
          t.getBottomLeft(find.byKey(_header)).dy;
      expect(above, closeTo(28, .01));
      final button = find.byType(NouveauVineButton);
      await t.ensureVisible(button);
      await t.pumpAndSettle();
      final text = t.renderObject<RenderParagraph>(find.text(label));
      expect(text.didExceedMaxLines, isFalse);
      expect(t.getSemantics(find.text(label)).label, label);
      await t.tap(button);
      scroll.jumpTo(scroll.position.maxScrollExtent);
      await t.pumpAndSettle();
      expect(
        size.height - t.getBottomLeft(find.byKey(_footer)).dy,
        closeTo(100, .01),
      );
      await t.tap(find.byKey(_footer));
      expect(actions, 2);
      expect(find.byType(Scrollable), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }

  testWidgets(
    'custom sliver accepts a layout-dependent notice and pull to refresh',
    (t) async {
      _screen(t, const Size(390, 700));
      var reloads = 0;
      await t.pumpWidget(
        _page(
          NouveauRefreshIndicator(
            onRefresh: () async {
              reloads++;
            },
            child: _feed(
              NouveauSliverRemainingSpace(
                horizontalPadding: 16,
                child: LayoutBuilder(
                  builder: (context, constraints) => SizedBox(
                    key: _footer,
                    width: constraints.maxWidth,
                    height: 80,
                    child: const Text('No connection'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(t.getSize(find.byKey(_footer)), const Size(358, 80));
      expect(find.byType(Scrollable), findsOneWidget);
      await t.drag(find.byKey(_viewport), const Offset(0, 320));
      await t.pumpAndSettle();
      expect(reloads, 1);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'heading and actions have distinct semantics and keyboard targets',
    (t) async {
      _screen(t, const Size(390, 844));
      final taps = <String>[];
      await t.pumpWidget(
        _page(
          _feed(
            NouveauCrestEmptyState.sliver(
              title: '未能加载',
              actionLabel: '重试',
              onAction: () => taps.add('重试'),
              footer: NouveauButton(
                onPressed: () => taps.add('诊断'),
                label: const Text('诊断'),
                variant: NouveauButtonVariant.text,
              ),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(find.bySemanticsLabel('未能加载'), findsOneWidget);
      for (final label in ['重试', '诊断']) {
        final target = find.bySemanticsLabel(label);
        expect(target, findsOneWidget);
        expect(
          t
              .getSemantics(target)
              .getSemanticsData()
              .hasAction(SemanticsAction.tap),
          isTrue,
        );
        await t.sendKeyEvent(LogicalKeyboardKey.tab);
        await t.pump();
        await t.sendKeyEvent(LogicalKeyboardKey.enter);
        await t.pumpAndSettle();
      }
      expect(taps, ['重试', '诊断']);
    },
  );

  testWidgets(
    'inline state keeps the natural height and bounded state scrolls',
    (t) async {
      _screen(t, const Size(320, 320));
      const state = NouveauCrestEmptyState(
        title: 'Your list is empty',
        bottomPadding: 0,
        footer: SizedBox(key: _footer, height: 48, width: 200),
      );
      await t.pumpWidget(_page(ListView(children: const [state])));
      await t.pumpAndSettle();
      final box = t.getRect(find.byType(NouveauCrestEmptyState));
      expect(box.top, t.getTopLeft(find.byType(ShioriCrest)).dy);
      expect(box.bottom, t.getBottomLeft(find.byKey(_footer)).dy);
      expect(box.height, lessThan(250));
      expect(find.byType(Scrollable), findsOneWidget);

      await t.pumpWidget(
        _page(const SizedBox(height: 120, child: state), scale: 2),
      );
      await t.pumpAndSettle();
      expect(t.getTopLeft(find.byType(ShioriCrest)).dy, 28);
      expect(find.byType(Scrollable), findsOneWidget);
      await t.ensureVisible(find.byKey(_footer));
      await t.pumpAndSettle();
      expect(t.getBottomLeft(find.byKey(_footer)).dy, lessThanOrEqualTo(120));
      expect(t.takeException(), isNull);
    },
  );
}
