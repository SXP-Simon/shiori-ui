import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui/shiori_ui.dart';

Widget _app(Widget child, {double width = 300, double scale = 1}) =>
    MaterialApp(
      theme: buildNouveauTheme(BotanicalPalette.iris, Brightness.dark),
      home: Scaffold(
        body: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(scale)),
            child: SingleChildScrollView(
              child: SizedBox(width: width, child: child),
            ),
          ),
        ),
      ),
    );

void main() {
  testWidgets(
    'article line limits count nested paragraphs but never clip embeds',
    (t) async {
      var expanded = false;
      await t.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (context, update) => NouveauArticle(
              collapsedMaxLines: 2,
              expanded: expanded,
              onExpansionChanged: (value) => update(() => expanded = value),
              blocks: const [
                NouveauArticleBlock.text(
                  TextSpan(text: 'Title'),
                  centered: true,
                ),
                NouveauArticleBlock.text(
                  TextSpan(text: 'one\ntwo'),
                  code: true,
                  quoteDepth: 3,
                ),
                NouveauArticleBlock.divider(),
                NouveauArticleBlock.text(TextSpan(text: 'Tail')),
                NouveauArticleBlock.embed(Text('Picture')),
              ],
            ),
          ),
        ),
      );
      final code = find.descendant(
        of: find.byType(NouveauCodeBlock),
        matching: find.byType(Text),
      );
      expect(t.widget<Text>(code).maxLines, 1);
      expect(find.byType(SelectionArea), findsOneWidget);
      expect(find.text('Tail'), findsNothing);
      expect(find.byType(Divider), findsNothing);
      expect(find.text('Picture'), findsOneWidget);
      await t.tap(find.text('Read more'));
      await t.pumpAndSettle();
      expect(t.widget<Text>(code).maxLines, isNull);
      expect(find.text('Tail'), findsOneWidget);
      expect(find.byType(Divider), findsOneWidget);
      await t.tap(find.text('Show less'));
      await t.pumpAndSettle();
      expect(find.text('Tail'), findsNothing);
      expect(find.text('Picture'), findsOneWidget);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'preview leaves media authorization and expansion state with the caller',
    (t) async {
      var requests = 0;
      await t.pumpWidget(
        _app(
          NouveauArticle(
            preview: true,
            hasMoreContent: true,
            expandLabel: 'View additional artwork',
            onExpansionChanged: (expanded) {
              expect(expanded, isTrue);
              requests++;
            },
            blocks: const [NouveauArticleBlock.embed(Text('First'))],
          ),
          width: 160,
          scale: 2,
        ),
      );
      expect(find.byType(SelectionArea), findsNothing);
      await t.tap(find.text('View additional artwork'));
      await t.pumpAndSettle();
      expect(requests, 1);
      expect(find.text('View additional artwork'), findsOneWidget);
      expect(find.text('Show less'), findsNothing);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'a resized article recalculates overflow at the current text scale',
    (t) async {
      final article = NouveauArticle(
        collapsedMaxLines: 1,
        onExpansionChanged: (_) {},
        blocks: const [
          NouveauArticleBlock.text(
            TextSpan(text: 'Alpha beta gamma delta'),
            quoteDepth: 2,
          ),
        ],
      );
      await t.pumpWidget(_app(article, width: 670));
      expect(find.text('Read more'), findsNothing);
      await t.pumpWidget(_app(article, width: 215, scale: 1.8));
      expect(find.text('Read more'), findsOneWidget);
      await t.pumpWidget(_app(article, width: 670));
      expect(find.text('Read more'), findsNothing);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'nested typography preserves heading sizes and combined decorations',
    (t) async {
      late NouveauPostTypography type;
      await t.pumpWidget(
        _app(
          Builder(
            builder: (context) {
              type = NouveauPostTypography.article(context);
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      final heading = type.mark(type.body, NouveauTextMark.title);
      final emphasis = type.mark(heading, NouveauTextMark.italic);
      final link = type.mark(emphasis, NouveauTextMark.link);
      final line = type.mark(link, NouveauTextMark.underline);
      final deleted = type.mark(line, NouveauTextMark.strike);
      expect(deleted.fontSize, heading.fontSize);
      expect(deleted.fontStyle, FontStyle.italic);
      expect(deleted.decoration!.contains(TextDecoration.underline), isTrue);
      expect(deleted.decoration!.contains(TextDecoration.lineThrough), isTrue);
      final spoiler = type.mark(type.body, NouveauTextMark.spoiler);
      final foreground = spoiler.color!.computeLuminance() + .05;
      final background = spoiler.backgroundColor!.computeLuminance() + .05;
      final ratio = foreground / background;
      expect(ratio >= 4.5 || ratio <= 1 / 4.5, isTrue);
    },
  );
}
