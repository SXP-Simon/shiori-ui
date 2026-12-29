import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui/shiori_ui.dart';
import 'package:shiori_ui_example/component_showcase.dart';
import 'package:shiori_ui_example/main.dart';
import 'package:shiori_ui_example/sample_data.dart';

Future<void> _open(
  WidgetTester t, {
  double width = 390,
  double systemScale = 1,
}) async {
  t.view.physicalSize = Size(width, 760);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    MaterialApp(
      locale: const Locale('zh'),
      supportedLocales: const [Locale('zh'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: buildNouveauTheme(BotanicalPalette.coralRose, Brightness.light),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(systemScale),
          disableAnimations: true,
        ),
        child: child!,
      ),
      home: const ComponentShowcase(),
    ),
  );
  await t.pumpAndSettle();
}

Future<void> _tap(WidgetTester t, Finder finder) async {
  await t.ensureVisible(finder);
  await t.pumpAndSettle();
  await t.tap(finder);
  await t.pumpAndSettle();
}

void main() {
  testWidgets('catalog poster and adaptive segments have working actions', (
    t,
  ) async {
    await _open(t, width: 320, systemScale: 2);
    await _tap(t, find.byTooltip('查找与试用组件'));
    final search = find.descendant(
      of: find.byType(NouveauSearchBar),
      matching: find.byType(TextField),
    );
    await t.enterText(search, 'PrismSegmentedPill');
    await t.pumpAndSettle();
    await _tap(t, find.text('夏季'));
    await _tap(t, find.text('允许切换'));
    final strip = t.widget<PrismSegmentedPill<int>>(
      find.byType(PrismSegmentedPill<int>),
    );
    expect(strip.selected, 1);
    expect(strip.enabled, isFalse);
    await t.enterText(search, 'sensitive');
    await t.pumpAndSettle();
    await _tap(t, find.text('关闭键盘学习'));
    expect(
      t
          .widgetList<TextField>(find.byType(TextField))
          .any(
            (field) =>
                !field.enableIMEPersonalizedLearning &&
                field.controller?.text == 'Shiori',
          ),
      isTrue,
    );
    await t.enterText(search, 'NouveauPosterCard');
    await t.pumpAndSettle();
    final card = find.byType(NouveauPosterCard);
    await t.ensureVisible(card);
    await t.pumpAndSettle();
    await t.longPress(card);
    await t.pumpAndSettle();
    await _tap(t, find.widgetWithText(NouveauButton, '置顶海报'));
    expect(t.widget<NouveauPosterCard>(card).secondaryActionLabel, '取消置顶');
    expect(t.takeException(), isNull);
  });

  testWidgets('catalog previews, source and search survive large text', (
    t,
  ) async {
    await _open(t, width: 320, systemScale: 2);
    await _tap(t, find.byTooltip('查找与试用组件'));
    final search = find.descendant(
      of: find.byType(NouveauSearchBar),
      matching: find.byType(TextField),
    );
    expect(search, findsOneWidget);
    Future<void> query(String text) async {
      await t.enterText(search, text);
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
    }

    await query('BUTTON');
    await _tap(t, find.text('禁用'));
    final button = find.widgetWithText(NouveauButton, 'tonal');
    expect(t.widget<NouveauButton>(button).onPressed, isNull);
    await _tap(t, find.text('忙碌'));
    expect(t.widget<NouveauButton>(button).loading, isTrue);
    await _tap(t, find.text('可用'));
    await _tap(t, find.text('查看用法'));
    expect(find.byType(NouveauCodeBlock), findsOneWidget);
    expect(find.textContaining('NouveauButtonVariant.tonal'), findsOneWidget);
    await query('empty list');
    expect(find.textContaining('没有匹配'), findsOneWidget);
    await query('进度');
    expect(find.byType(NouveauSlider), findsOneWidget);
    await query('NouveauSelectionArea');
    expect(find.textContaining('跨段落选择'), findsOneWidget);
    expect(find.byType(NouveauSelectionArea), findsOneWidget);
    await query('Toast');
    await _tap(t, find.byTooltip('移除标签'));
    expect(find.text('已移除标签'), findsOneWidget);
    await _tap(t, find.text('撤销'));
    expect(find.byTooltip('移除标签'), findsOneWidget);
    await _tap(t, find.byTooltip('重试'));
    expect(find.textContaining('加载成功'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('try reordering, refresh the original order and return', (
    t,
  ) async {
    await _open(t);
    await _tap(t, find.text('English'));
    await _tap(t, find.byTooltip('Try controls'));
    final search = find.descendant(
      of: find.byType(NouveauSearchBar),
      matching: find.byType(TextField),
    );
    await t.enterText(search, 'reorder');
    await t.pumpAndSettle();
    await _tap(t, find.text('Try reordering and refresh'));
    final first = find.text('Episode 1');
    final second = find.text('Episode 2');
    await _tap(t, find.byTooltip('Move Episode 1 down'));
    expect(t.getTopLeft(first).dy, greaterThan(t.getTopLeft(second).dy));
    await t.drag(second, const Offset(0, 420));
    await t.pumpAndSettle();
    await t.pump(const Duration(milliseconds: 520));
    await t.pumpAndSettle();
    expect(t.getTopLeft(first).dy, lessThan(t.getTopLeft(second).dy));
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.text('reorder'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('home opens the editor and back restores the original shell', (
    t,
  ) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(const ShioriShowcaseApp());
    await t.pump(const Duration(milliseconds: 600));
    await t.tap(find.text('组件体验'));
    await t.pumpAndSettle();
    expect(find.byType(ComponentShowcase), findsOneWidget);
    final controls = ['深色主题', '大字号', '紧凑控件'];
    expect(
      controls.map((label) => t.getCenter(find.byTooltip(label)).dy).toSet(),
      hasLength(1),
    );
    await _tap(t, find.text('English'));
    await _tap(t, find.byTooltip('Dark theme'));
    await _tap(t, find.byTooltip('View component names'));
    expect(find.textContaining('NouveauMetrics'), findsOneWidget);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.byType(NouveauDialog), findsNothing);
    expect(find.text('Components'), findsOneWidget);
    await t.tap(find.byTooltip('Back'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 600));
    expect(find.text('首页'), findsOneWidget);
    expect(
      Theme.of(t.element(find.byType(NouveauAdaptiveShell))).brightness,
      Brightness.light,
    );
    expect(t.takeException(), isNull);
  });

  testWidgets(
    'language, palette, type scale and compact metrics preserve a draft',
    (t) async {
      await _open(t, width: 310);
      await t.enterText(find.byType(TextField), '书签 12');
      await t.pumpAndSettle();
      await _tap(t, find.text('English'));
      await _tap(t, find.byTooltip('Dark theme'));
      await _tap(t, find.byTooltip('Compact controls'));
      await _tap(t, find.byTooltip('Large text'));
      await _tap(t, find.byType(NouveauOptionPicker<BotanicalPalette>));
      expect(find.text('Palette'), findsOneWidget);
      await _tap(t, find.text('Azure'));
      final field = t.element(find.byType(NouveauTextField));
      expect(field.nouveauKind, BotanicalPalette.azure);
      expect(Localizations.localeOf(field).languageCode, 'en');
      expect(field.nouveauMetrics.controlSize, NouveauControlSize.compact);
      expect(Theme.of(field).brightness, Brightness.dark);
      expect(MediaQuery.textScalerOf(field).scale(10), 18);
      expect(
        t.widget<TextField>(find.byType(TextField)).controller!.text,
        '书签 12',
      );
      await _tap(t, find.text('Reset'));
      expect(find.text('Reset bookmark?'), findsOneWidget);
      final dialog = t.element(find.byType(NouveauDialog));
      expect(MediaQuery.textScalerOf(dialog).scale(10), 18);
      expect(Theme.of(dialog).brightness, Brightness.dark);
      await _tap(t, find.text('Cancel'));
      expect(
        t.widget<TextField>(find.byType(TextField)).controller!.text,
        '书签 12',
      );
      await _tap(t, find.text('Reset'));
      await _tap(
        t,
        find.descendant(
          of: find.byType(NouveauDialog),
          matching: find.text('Reset'),
        ),
      );
      expect(
        t.widget<TextField>(find.byType(TextField)).controller!.text,
        kSampleShows.first.enTitle,
      );
      expect(find.text('Sample restored'), findsOneWidget);
      expect(
        Theme.of(t.element(find.byType(NouveauToast))).brightness,
        Brightness.dark,
      );
      await t.pump(const Duration(seconds: 6));
      expect(t.takeException(), isNull);
    },
  );

  testWidgets('a valid local bookmark can be previewed, pinned and undone', (
    t,
  ) async {
    await _open(t, width: 1024);
    await t.enterText(find.byType(TextField), '   ');
    await t.pumpAndSettle();
    expect(find.text('请输入片名'), findsOneWidget);
    expect(
      t
          .widget<NouveauSharePanel>(find.byType(NouveauSharePanel))
          .actions
          .single
          .onPressed,
      isNull,
    );
    await t.enterText(find.byType(TextField), '藍色列車');
    await t.pumpAndSettle();
    await _tap(t, find.byType(NouveauDropdown<int>));
    await _tap(t, find.text('6 集').last);
    for (var i = 0; i < 2; i++) {
      await _tap(t, find.byTooltip('增加一集'));
    }
    final progress = t.widget<NouveauProgressBar>(
      find.byType(NouveauProgressBar),
    );
    expect(progress.value, 1);
    expect(progress.semanticsLabel, '已看 6 / 6 集');
    expect(
      t
          .widget<NouveauIconButton>(
            find.widgetWithIcon(NouveauIconButton, Icons.add_rounded),
          )
          .onPressed,
      isNull,
    );
    await _tap(t, find.text('纯文字'));
    await _tap(t, find.text('预览图卡'));
    final poster = t.widget<NouveauShareCard>(find.byType(NouveauShareCard));
    expect(poster.content.title, '藍色列車');
    expect(poster.cover, isNull);
    await _tap(t, find.text('固定到本页'));
    expect(find.text('藍色列車 · 6 / 6'), findsOneWidget);
    expect(find.text('书签已固定'), findsOneWidget);
    await _tap(t, find.text('撤销'));
    expect(find.text('藍色列車 · 6 / 6'), findsNothing);
    expect(t.takeException(), isNull);
  });

  testWidgets(
    'keyboard controls announce progress and Escape keeps the draft',
    (t) async {
      await _open(t, width: 780);
      final add = find.byIcon(Icons.add_rounded);
      await t.ensureVisible(add);
      Focus.of(t.element(add)).requestFocus();
      await t.pumpAndSettle();
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pumpAndSettle();
      final node = t.getSemantics(find.byType(NouveauProgressBar));
      expect(node.label, contains('已看 5 / 12 集'));
      expect(node.value, anyOf('42', '42%'));
      await _tap(t, find.text('重置'));
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      await t.pumpAndSettle();
      expect(find.byType(NouveauDialog), findsNothing);
      expect(
        t.widget<NouveauProgressBar>(find.byType(NouveauProgressBar)).value,
        5 / 12,
      );
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'large-text preview respects larger system text and remains dismissible',
    (t) async {
      await _open(t, width: 280, systemScale: 2);
      await _tap(t, find.byTooltip('大字号'));
      expect(
        MediaQuery.textScalerOf(
          t.element(find.byType(NouveauTextField)),
        ).scale(10),
        20,
      );
      await _tap(t, find.text('预览图卡'));
      expect(find.byType(ShioriWordmark), findsOneWidget);
      expect(
        t.widget<NouveauShareCard>(find.byType(NouveauShareCard)).cover,
        isA<BotanicalPosterArt>(),
      );
      await _tap(t, find.text('关闭'));
      expect(find.byType(NouveauShareDialog), findsNothing);
      expect(t.takeException(), isNull);
    },
  );
}
