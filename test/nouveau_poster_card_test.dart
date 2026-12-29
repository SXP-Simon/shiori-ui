import 'dart:async';
import 'dart:ui' show SemanticsAction;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui/shiori_ui.dart';

Widget _posters({
  required VoidCallback onTap,
  FutureOr<void> Function()? onSecondaryAction,
  String? label,
  TargetPlatform platform = TargetPlatform.android,
}) => MaterialApp(
  theme: buildNouveauTheme(
    BotanicalPalette.iris,
    Brightness.light,
  ).copyWith(platform: platform),
  home: Scaffold(
    body: Row(
      children: [
        SizedBox(
          width: 164,
          child: NouveauPosterCard(
            title: 'First',
            onTap: onTap,
            onSecondaryAction: onSecondaryAction,
            secondaryActionLabel: label,
          ),
        ),
        SizedBox(
          width: 164,
          child: NouveauPosterCard(title: 'Second', onTap: onTap),
        ),
      ],
    ),
  ),
);

void main() {
  test(
    'compact spotlight uses the inner width and reserves room for large text',
    () {
      expect(NouveauPosterLayout.spotlightHeight(288), 248);
      expect(NouveauPosterLayout.spotlightHeight(358), closeTo(257.76, .01));
      expect(NouveauPosterLayout.spotlightHeight(500), 284);
      expect(NouveauPosterLayout.spotlightHeight(620), 300);
      expect(NouveauPosterLayout.spotlightHeight(1200), 376);
      expect(
        NouveauPosterLayout.spotlightHeight(
          288,
          textScaler: const TextScaler.linear(2),
        ),
        greaterThan(334),
      );
    },
  );

  testWidgets('VoiceOver gets one named secondary action and a primary tap', (
    t,
  ) async {
    var menus = 0;
    var details = 0;
    await t.pumpWidget(
      _posters(
        platform: TargetPlatform.iOS,
        label: 'Recommendation preferences',
        onTap: () => details++,
        onSecondaryAction: () => menus++,
      ),
    );
    final node = t.getSemantics(find.text('First'));
    final action = node.getSemanticsData().customSemanticsActionIds!.single;
    expect(
      CustomSemanticsAction.getAction(action)?.label,
      'Recommendation preferences',
    );
    node.owner!.performAction(node.id, SemanticsAction.customAction, action);
    await t.pump();
    expect((details, menus), (0, 1));
    node.owner!.performAction(node.id, SemanticsAction.tap);
    expect((details, menus), (1, 1));
  });

  testWidgets('one focus stop opens details or the focused poster menu', (
    t,
  ) async {
    var details = 0;
    var menus = 0;
    await t.pumpWidget(
      _posters(onTap: () => details++, onSecondaryAction: () => menus++),
    );
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pump();
    final first = Focus.of(t.element(find.text('First')));
    expect(first.hasPrimaryFocus, isTrue);
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.sendKeyEvent(LogicalKeyboardKey.space);
    await t.sendKeyEvent(LogicalKeyboardKey.f10);
    expect((details, menus), (2, 0));
    await t.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await t.sendKeyDownEvent(LogicalKeyboardKey.f10);
    await t.pump();
    await t.sendKeyRepeatEvent(LogicalKeyboardKey.f10);
    await t.sendKeyUpEvent(LogicalKeyboardKey.f10);
    await t.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    expect((details, menus), (2, 1));
    await t.sendKeyEvent(LogicalKeyboardKey.contextMenu);
    await t.pump();
    expect((details, menus), (2, 2));
    expect(first.hasPrimaryFocus, isTrue);
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pump();
    expect(Focus.of(t.element(find.text('Second'))).hasPrimaryFocus, isTrue);
    await t.sendKeyEvent(LogicalKeyboardKey.contextMenu);
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    expect((details, menus), (3, 2));
  });

  testWidgets('touch, mouse and screen reader share one pending menu', (
    t,
  ) async {
    var details = 0;
    var menus = 0;
    final pending = Completer<void>();
    await t.pumpWidget(
      _posters(
        onTap: () => details++,
        label: '推荐偏好',
        onSecondaryAction: () {
          menus++;
          return pending.future;
        },
      ),
    );
    final first = find.byType(NouveauPosterCard).first;
    final node = t.getSemantics(find.text('First'));
    expect(node.label, 'First');
    expect(node.hintOverrides?.onLongPressHint, '推荐偏好');
    expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    expect(
      node.getSemanticsData().hasAction(SemanticsAction.longPress),
      isTrue,
    );
    final second = t.getSemantics(find.text('Second'));
    expect(second.hintOverrides?.onLongPressHint, isNull);
    expect(
      second.getSemanticsData().hasAction(SemanticsAction.longPress),
      isFalse,
    );

    await t.tap(first);
    expect((details, menus), (1, 0));
    await t.longPress(first);
    expect((details, menus), (1, 1));
    Future<void> rightClick() => t.tap(
      first,
      kind: PointerDeviceKind.mouse,
      buttons: kSecondaryMouseButton,
    );
    await rightClick();
    node.owner!.performAction(node.id, SemanticsAction.longPress);
    await t.pumpAndSettle();
    expect((details, menus), (1, 1));

    pending.complete();
    await t.pump();
    await rightClick();
    await t.pumpAndSettle();
    expect((details, menus), (1, 2));
    node.owner!.performAction(node.id, SemanticsAction.longPress);
    await t.pump();
    expect((details, menus), (1, 3));
    node.owner!.performAction(node.id, SemanticsAction.tap);
    expect((details, menus), (2, 3));
  });

  testWidgets(
    'changing menu availability retains focus and updates semantics',
    (t) async {
      var menus = 0;
      Widget cards(bool enabled) => _posters(
        onTap: () {},
        label: '  ',
        onSecondaryAction: enabled ? () => menus++ : null,
      );
      await t.pumpWidget(cards(false));
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pump();
      final first = Focus.of(t.element(find.text('First')));
      await t.pumpWidget(cards(true));
      expect(first.hasPrimaryFocus, isTrue);
      expect(
        t.getSemantics(find.text('First')).hintOverrides?.onLongPressHint,
        'More actions',
      );
      await t.sendKeyEvent(LogicalKeyboardKey.contextMenu);
      expect(menus, 1);
      await t.pumpWidget(cards(false));
      expect(first.hasPrimaryFocus, isTrue);
      expect(t.getSemantics(find.text('First')).hintOverrides, isNull);
      await t.sendKeyEvent(LogicalKeyboardKey.contextMenu);
      expect(menus, 1);
    },
  );
}
