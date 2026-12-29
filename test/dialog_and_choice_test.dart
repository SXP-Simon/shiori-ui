import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui/shiori_ui.dart';

Future<BuildContext> _host(
  WidgetTester t, {
  Size size = const Size(320, 600),
  Brightness brightness = Brightness.light,
  double scale = 1.4,
}) async {
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = size;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    MaterialApp(
      theme: buildNouveauTheme(BotanicalPalette.coralRose, brightness),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(scale),
          padding: const EdgeInsets.only(top: 22),
        ),
        child: child!,
      ),
      home: const Scaffold(body: SizedBox.expand()),
    ),
  );
  return t.element(find.byType(Scaffold));
}

void main() {
  for (final brightness in Brightness.values) {
    testWidgets(
      'Destructive actions use theme contrast, dismissal is safe ($brightness)',
      (t) async {
        final context = await _host(t, brightness: brightness);
        Future<bool> open() => showNouveauConfirmation(
          context: context,
          icon: Icons.delete_outline,
          title: 'Remove source?',
          message:
              'Downloaded episodes and your watch progress will stay on this device. ' *
              12,
          confirmLabel: 'Remove',
          destructive: true,
        );
        var result = open();
        await t.pumpAndSettle();
        final scheme = Theme.of(context).colorScheme;
        final button = t.widget<FilledButton>(find.byType(FilledButton));
        expect(button.style!.backgroundColor!.resolve({}), scheme.error);
        expect(button.style!.foregroundColor!.resolve({}), scheme.onError);
        expect(find.text('Remove').hitTestable(), findsOneWidget);
        await t.tapAt(const Offset(2, 280));
        await t.pumpAndSettle();
        expect(await result, isFalse);
        result = open();
        await t.pumpAndSettle();
        await t.sendKeyEvent(LogicalKeyboardKey.escape);
        await t.pumpAndSettle();
        expect(await result, isFalse);
        result = open();
        await t.pumpAndSettle();
        await t.tap(find.text('Remove'));
        await t.pumpAndSettle();
        expect(await result, isTrue);
        expect(t.takeException(), isNull);
      },
    );
  }

  testWidgets('Choices wrap in a dialog and expose one enabled radio action', (
    t,
  ) async {
    final context = await _host(t, size: const Size(320, 540), scale: 1.8);
    var changes = 0;
    final route = showNouveauConfirmation(
      context: context,
      title: 'Mode',
      confirmLabel: 'Save',
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          NouveauChoiceCard(
            title: 'Streaming',
            subtitle: 'Search all available sources',
            leading: const Icon(Icons.live_tv),
            selected: true,
            onTap: () => changes++,
          ),
          const NouveauChoiceCard(
            title: 'Offline',
            selected: false,
            onTap: null,
          ),
        ],
      ),
    );
    await t.pumpAndSettle();
    expect(
      t.getSemantics(find.text('Streaming')),
      matchesSemantics(
        label: 'Streaming\nSearch all available sources',
        isChecked: true,
        hasCheckedState: true,
        hasEnabledState: true,
        isEnabled: true,
        isInMutuallyExclusiveGroup: true,
        hasTapAction: true,
        isFocusable: true,
        hasFocusAction: true,
      ),
    );
    await t.tap(find.text('Streaming'));
    await t.ensureVisible(find.text('Offline'));
    await t.pumpAndSettle();
    await t.tap(find.text('Offline'));
    expect(changes, 1);
    await t.tap(find.text('Cancel'));
    await t.pumpAndSettle();
    expect(await route, isFalse);
    expect(t.takeException(), isNull);
  });

  testWidgets(
    'A standard sheet respects the safe area, result and drag policy',
    (t) async {
      final context = await _host(t, size: const Size(740, 320));
      final result = showNouveauModalSheet<int>(
        context: context,
        enableDrag: false,
        surface: NouveauSheetSurface.standard,
        constraints: const BoxConstraints(maxWidth: 500),
        builder: (ctx) => SizedBox.expand(
          child: Center(
            child: TextButton(
              onPressed: () => Navigator.pop(ctx, 7),
              child: const Text('Seven'),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      final sheet = find.byType(BottomSheet);
      expect(t.widget<BottomSheet>(sheet).enableDrag, isFalse);
      expect(t.widget<BottomSheet>(sheet).showDragHandle, isFalse);
      expect(t.getTopLeft(find.text('Seven')).dy, greaterThan(22));
      final body = find
          .ancestor(of: find.text('Seven'), matching: find.byType(SizedBox))
          .last;
      expect(t.getSize(body).width, lessThanOrEqualTo(500));
      expect(t.getTopLeft(body).dy, greaterThanOrEqualTo(22));
      await t.tap(find.text('Seven'));
      await t.pumpAndSettle();
      expect(await result, 7);
    },
  );

  testWidgets(
    'Messages stay bounded on a desktop and close from their action',
    (t) async {
      final context = await _host(t, size: const Size(1300, 840));
      final result = showNouveauMessage(
        context: context,
        title: 'About',
        message: 'Long message ' * 90,
        actionLabel: 'Understood',
      );
      await t.pumpAndSettle();
      expect(
        t.getSize(find.byType(IntrinsicWidth).first).width,
        lessThanOrEqualTo(480),
      );
      await t.tap(find.text('Understood'));
      await t.pumpAndSettle();
      await result;
      expect(find.byType(NouveauDialog), findsNothing);
    },
  );
}
