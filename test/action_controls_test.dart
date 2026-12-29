import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui/shiori_ui.dart';

Widget _host(
  Widget child, {
  bool reduce = true,
  Brightness brightness = Brightness.light,
  NouveauMetrics metrics = const NouveauMetrics(),
}) => MaterialApp(
  themeAnimationDuration: Duration.zero,
  theme: buildNouveauTheme(
    BotanicalPalette.coralRose,
    brightness,
    metrics: metrics,
  ),
  home: Scaffold(
    body: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: reduce),
        child: Center(child: child),
      ),
    ),
  ),
);

void main() {
  testWidgets('Episode descriptions keep the native progress role numeric', (
    t,
  ) async {
    await t.pumpWidget(
      _host(
        const NouveauProgressBar(
          value: 4 / 12,
          semanticsLabel: '播放进度',
          semanticsValue: '已看 4 / 12 集',
        ),
      ),
    );
    final node = t.getSemantics(find.byType(NouveauProgressBar));
    expect(node.label, contains('已看 4 / 12 集'));
    expect(node.value, anyOf('33', '33%'));
    expect(t.takeException(), isNull);
  });

  for (final variant in NouveauButtonVariant.values) {
    for (final withIcon in [false, true]) {
      testWidgets(
        '$variant preserves size and announces a busy action with icon=$withIcon',
        (t) async {
          var taps = 0;
          Widget page(bool loading) => _host(
            NouveauButton(
              variant: variant,
              label: const Text('Save'),
              icon: withIcon ? const Icon(Icons.save) : null,
              onPressed: () => taps++,
              loading: loading,
              loadingLabel: 'Saving',
            ),
          );
          await t.pumpWidget(page(false));
          final button = find.byType(NouveauButton);
          final size = t.getSize(button);
          await t.tap(button);
          await t.pumpAndSettle();
          expect(taps, 1);
          await t.pumpWidget(page(true));
          await t.pumpAndSettle();
          expect(t.getSize(button), size);
          expect(t.getSemantics(find.text('Save')).value, 'Saving');
          expect(t.getSemantics(find.text('Save')).label, 'Save');
          expect(find.byType(NouveauSpinner), findsOneWidget);
          await t.tap(button);
          await t.pumpAndSettle();
          expect(taps, 1);
          expect(t.takeException(), isNull);
        },
      );
    }
  }

  testWidgets(
    'Icon actions are keyboard accessible, controlled and can be disabled',
    (t) async {
      var count = 0;
      Widget page(bool loading) => _host(
        NouveauIconButton(
          tooltip: 'Save for later',
          icon: const Icon(Icons.bookmark_outline),
          selectedIcon: const Icon(Icons.bookmark),
          selected: true,
          onPressed: () => count++,
          autofocus: true,
          loading: loading,
        ),
      );
      await t.pumpWidget(page(false));
      await t.pumpAndSettle();
      expect(find.byTooltip('Save for later'), findsOneWidget);
      expect(find.byIcon(Icons.bookmark), findsOneWidget);
      expect(
        t.getSize(find.byType(NouveauIconButton)).shortestSide,
        greaterThanOrEqualTo(48),
      );
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pumpAndSettle();
      expect(count, 1);
      await t.pumpWidget(page(true));
      await t.pumpAndSettle();
      await t.tap(find.byType(NouveauIconButton));
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pumpAndSettle();
      expect(count, 1);
    },
  );

  for (final brightness in Brightness.values) {
    testWidgets(
      'Destructive colors resolve only for enabled commands ($brightness)',
      (t) async {
        await t.pumpWidget(
          _host(
            NouveauButton(
              label: const Text('Delete'),
              onPressed: () {},
              destructive: true,
            ),
            brightness: brightness,
          ),
        );
        final b = find.byType(FilledButton);
        final scheme = Theme.of(t.element(b)).colorScheme;
        final style = t.widget<FilledButton>(b).style!;
        expect(style.backgroundColor!.resolve({}), scheme.error);
        expect(style.foregroundColor!.resolve({}), scheme.onError);
        expect(style.foregroundColor!.resolve({WidgetState.disabled}), isNull);
      },
    );
  }

  testWidgets(
    'Unknown progress remains stationary without reporting a percentage',
    (t) async {
      for (final value in [null, double.nan, double.infinity]) {
        await t.pumpWidget(
          _host(NouveauProgressBar(value: value, semanticsLabel: 'Syncing')),
        );
        await t.pumpAndSettle();
        final semantics = t.getSemantics(find.byType(NouveauProgressBar));
        expect(semantics.label, 'Syncing');
        expect(semantics.value, isEmpty);
        expect(t.binding.hasScheduledFrame, isFalse);
      }
      await t.pumpWidget(_host(const NouveauProgressBar(value: 1.1)));
      expect(
        t
            .widget<LinearProgressIndicator>(
              find.byType(LinearProgressIndicator),
            )
            .value,
        1,
      );
      await t.pumpWidget(_host(const NouveauProgressBar(value: -.3)));
      expect(
        t
            .widget<LinearProgressIndicator>(
              find.byType(LinearProgressIndicator),
            )
            .value,
        0,
      );
    },
  );

  testWidgets(
    'Theme metrics interpolate and reach Flutter and Nouveau components',
    (t) async {
      const base = NouveauMetrics();
      final custom = base.copyWith(
        cardRadius: 12,
        fieldRadius: 6,
        progressHeight: 8,
        controlSize: NouveauControlSize.compact,
      );
      expect(base.lerp(custom, .5).cardRadius, 16);
      expect(base.lerp(custom, .5).fieldRadius, 11);
      await t.pumpWidget(
        _host(const NouveauProgressBar(value: .3), metrics: custom),
      );
      final context = t.element(find.byType(NouveauProgressBar));
      expect(context.nouveauMetrics, custom);
      final theme = Theme.of(context);
      expect(
        (theme.cardTheme.shape! as RoundedRectangleBorder).borderRadius,
        BorderRadius.circular(12),
      );
      expect(
        (theme.inputDecorationTheme.border! as OutlineInputBorder).borderRadius,
        BorderRadius.circular(6),
      );
      expect(t.getSize(find.byType(NouveauProgressBar)).height, 8);
    },
  );
}
