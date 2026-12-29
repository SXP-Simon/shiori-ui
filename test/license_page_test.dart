import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui/shiori_ui.dart';

// The library only depends on Flutter itself. Supply Material's framework
// labels in the test while exercising the page's own Chinese translations.
class _Labels extends LocalizationsDelegate<MaterialLocalizations> {
  const _Labels();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<MaterialLocalizations> load(Locale locale) =>
      SynchronousFuture(const DefaultMaterialLocalizations());

  @override
  bool shouldReload(_Labels old) => false;
}

class _Notice extends LicenseEntry {
  const _Notice(this.packages, this.read);

  @override
  final Iterable<String> packages;
  final Iterable<LicenseParagraph> Function() read;

  @override
  Iterable<LicenseParagraph> get paragraphs => read();
}

Widget _page(
  LicenseEntryCollector licenses, {
  String locale = 'en',
  double scale = 1,
  Brightness brightness = Brightness.light,
}) => MaterialApp(
  theme: buildNouveauTheme(BotanicalPalette.iris, brightness),
  builder: (context, child) => Localizations.override(
    context: context,
    locale: Locale(locale),
    delegates: const [_Labels()],
    child: MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(disableAnimations: true, textScaler: TextScaler.linear(scale)),
      child: child!,
    ),
  ),
  home: NouveauLicensePage(applicationName: 'Sample', licenses: licenses),
);

void main() {
  testWidgets('each package retains every notice and its original text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const original = '  An original heading\r\n\r\nA line\n\tIndented line  \n';
    await tester.pumpWidget(
      _page(
        () => Stream.fromIterable(const [
          LicenseEntryWithLineBreaks(['Zebra', 'alpha', 'alpha'], original),
          LicenseEntryWithLineBreaks(['alpha'], 'Second notice'),
        ]),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(CustomScrollView)).width, 760);
    expect(
      tester.getTopLeft(find.text('alpha')).dy,
      lessThan(tester.getTopLeft(find.text('Zebra')).dy),
    );
    expect(find.text('2 licenses'), findsOneWidget);
    expect(find.text('1 license'), findsOneWidget);
    await tester.enterText(find.byType(TextField), ' ALp ');
    await tester.pumpAndSettle();
    expect(find.text('Zebra'), findsNothing);
    await tester.tap(find.text('alpha'));
    await tester.pumpAndSettle();
    expect(find.text('Zebra'), findsOneWidget);
    expect(find.text('License 1 of 2'), findsOneWidget);
    expect(find.text('License 2 of 2'), findsOneWidget);
    expect(find.text('Second notice'), findsOneWidget);
    expect(find.widgetWithText(SelectableText, original), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Zebra'), findsNothing);
    await tester.tap(find.byTooltip('Clear'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Zebra'));
    await tester.pumpAndSettle();
    expect(find.text('alpha'), findsOneWidget);
    expect(find.text(original), findsOneWidget);
    expect(find.text('Second notice'), findsNothing);
  });

  testWidgets(
    'stream errors keep earlier and later notices and offer a clean retry',
    (tester) async {
      var attempts = 0;
      Stream<LicenseEntry> collect() {
        if (++attempts == 1) {
          return Stream.multi((events) {
            events.add(const LicenseEntryWithLineBreaks(['Before'], 'A'));
            events.addError(StateError('Sensitive path'));
            events.add(const LicenseEntryWithLineBreaks(['After'], 'B'));
            events.close();
          });
        }
        return Stream.value(
          const LicenseEntryWithLineBreaks(['Reloaded'], 'C'),
        );
      }

      await tester.pumpWidget(_page(collect));
      await tester.pumpAndSettle();
      expect(find.textContaining('Sensitive'), findsNothing);
      expect(find.textContaining('incomplete'), findsOneWidget);
      expect(find.text('Before'), findsOneWidget);
      expect(find.text('After'), findsOneWidget);
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(attempts, 2);
      expect(find.text('Reloaded'), findsOneWidget);
      expect(find.text('Before'), findsNothing);
      expect(find.text('Retry'), findsNothing);
    },
  );

  testWidgets(
    'a failed collector, empty registry and missing package are distinct',
    (tester) async {
      var attempts = 0;
      Stream<LicenseEntry> collect() {
        if (++attempts == 1) throw StateError('Unavailable');
        return const Stream.empty();
      }

      await tester.pumpWidget(_page(collect, locale: 'zh'));
      await tester.pumpAndSettle();
      expect(find.text('开源许可'), findsOneWidget);
      expect(find.text('未登记开源许可。'), findsNothing);
      await tester.tap(find.text('重试'));
      await tester.pumpAndSettle();
      expect(find.text('未登记开源许可。'), findsOneWidget);
      await tester.pumpWidget(
        _page(
          () => Stream.value(
            const LicenseEntryWithLineBreaks([], 'No package provided'),
          ),
          locale: 'zh',
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('未标明软件包'));
      await tester.pumpAndSettle();
      expect(find.text('No package provided'), findsOneWidget);
    },
  );

  testWidgets(
    'a throwing registry collector cannot leave the page loading forever',
    (tester) async {
      LicenseRegistry.reset();
      addTearDown(LicenseRegistry.reset);
      var attempts = 0;
      LicenseRegistry.addLicense(() {
        if (++attempts == 1) throw StateError('Private asset location');
        return Stream.value(
          const LicenseEntryWithLineBreaks(['Recovered'], 'Terms'),
        );
      });
      await tester.pumpWidget(
        MaterialApp(
          theme: buildNouveauTheme(BotanicalPalette.iris, Brightness.light),
          home: const NouveauLicensePage(),
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(find.byType(NouveauProgressBar), findsNothing);
      expect(find.textContaining('Private asset'), findsNothing);
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(find.text('Recovered'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'pending subscriptions are cancelled on replacement and dismissal',
    (tester) async {
      final old = StreamController<LicenseEntry>();
      final current = StreamController<LicenseEntry>();
      await tester.pumpWidget(_page(() => old.stream));
      expect(old.hasListener, isTrue);
      expect(find.byType(NouveauProgressBar), findsOneWidget);
      await tester.pumpWidget(_page(() => current.stream));
      expect(old.hasListener, isFalse);
      expect(current.hasListener, isTrue);
      old.add(const LicenseEntryWithLineBreaks(['stale'], 'stale'));
      unawaited(old.close());
      await tester.pumpWidget(const SizedBox.shrink());
      expect(current.hasListener, isFalse);
      unawaited(current.close());
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'narrow Chinese search, formatted notices and retry respect large text',
    (tester) async {
      tester.view.physicalSize = const Size(246, 680);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      var reads = 0;
      const name = 'package_with_a_long_unbroken_name_2026';
      final entry = _Notice(const [name], () {
        if (++reads == 1) throw StateError('read error');
        return const [
          LicenseParagraph('小标题', LicenseParagraph.centeredIndent),
          LicenseParagraph('原始文本', 0),
          LicenseParagraph('缩进', 12),
        ];
      });
      await tester.pumpWidget(
        _page(
          () => Stream.value(entry),
          locale: 'zh',
          scale: 2,
          brightness: Brightness.dark,
        ),
      );
      await tester.pumpAndSettle();
      expect(reads, 0);
      await tester.enterText(find.byType(TextField), 'no match');
      await tester.pumpAndSettle();
      expect(find.text('没有匹配的软件包。'), findsOneWidget);
      await tester.tap(find.byTooltip('清除'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(name));
      await tester.pumpAndSettle();
      expect(find.text('无法加载这条许可。'), findsOneWidget);
      await tester.ensureVisible(find.text('重试'));
      await tester.tap(find.text('重试'));
      await tester.pumpAndSettle();
      expect(reads, 2);
      expect(find.byType(SelectionArea), findsOneWidget);
      expect(tester.widget<Text>(find.text('小标题')).textAlign, TextAlign.center);
      expect(
        tester.getTopLeft(find.text('缩进')).dx,
        greaterThan(tester.getTopLeft(find.text('原始文本')).dx),
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'collection yields between batches and parses only visible notices',
    (tester) async {
      var reads = 0;
      var emitted = 0;
      Iterable<LicenseEntry> data() sync* {
        for (var i = 0; i < 560; i++) {
          emitted++;
          yield _Notice(['library', 'pkg-$i'], () {
            reads++;
            return [LicenseParagraph('Source $i', 0)];
          });
        }
      }

      await tester.pumpWidget(_page(() => Stream.fromIterable(data())));
      await tester.pump();
      expect(emitted, inExclusiveRange(0, 560));
      await tester.pumpAndSettle();
      expect(emitted, 560);
      expect(reads, 0);
      expect(find.byType(PrismListRow).evaluate().length, lessThan(40));
      await tester.tap(find.text('library'));
      await tester.pumpAndSettle();
      expect(reads, inExclusiveRange(0, 40));
      expect(find.text('License 1 of 560'), findsOneWidget);
    },
  );
}
