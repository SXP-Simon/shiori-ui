import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui/shiori_ui.dart';

void _expectReadable(Color ink, Color background) {
  final a = Color.alphaBlend(ink, background).computeLuminance();
  final b = background.computeLuminance();
  expect(
    (math.max(a, b) + 0.05) / (math.min(a, b) + 0.05),
    greaterThanOrEqualTo(4.5),
    reason: '$ink on $background',
  );
}

void main() {
  testWidgets(
    'primary actions stand apart from tonal actions in every palette',
    (t) async {
      for (final kind in BotanicalPalette.values) {
        for (final brightness in Brightness.values) {
          final theme = buildNouveauTheme(kind, brightness);
          await t.pumpWidget(
            MaterialApp(
              theme: theme,
              themeAnimationDuration: Duration.zero,
              home: NouveauPage(
                body: Row(
                  children: [
                    for (final variant in [
                      NouveauButtonVariant.filled,
                      NouveauButtonVariant.tonal,
                    ])
                      NouveauButton(
                        variant: variant,
                        label: Text(variant.name),
                        onPressed: () {},
                      ),
                  ],
                ),
              ),
            ),
          );
          await t.pumpAndSettle();
          Color materialColor(String label) => t
              .widget<Material>(
                find
                    .ancestor(
                      of: find.text(label),
                      matching: find.byType(Material),
                    )
                    .first,
              )
              .color!;
          final fill = materialColor('filled');
          final tonal = materialColor('tonal');
          expect(fill, theme.colorScheme.primary);
          expect(tonal, isNot(fill));
          final ink = DefaultTextStyle.of(
            t.element(find.text('filled')),
          ).style.color!;
          expect(ink, theme.colorScheme.onPrimary);
          _expectReadable(ink, fill);
          final overlay = theme.filledButtonTheme.style!.overlayColor!;
          for (final state in [
            WidgetState.hovered,
            WidgetState.pressed,
            WidgetState.focused,
          ]) {
            final color = overlay.resolve({state});
            if (color != null) {
              _expectReadable(ink, Color.alphaBlend(color, fill));
            }
          }
        }
      }
    },
  );

  for (final brightness in Brightness.values) {
    test('Each $brightness palette retains its own tint and ink', () {
      final palettes = BotanicalPalette.values.map(
        (kind) => NouveauPalette.of(kind, brightness),
      );
      expect(palettes.map((p) => p.accentFill).toSet(), hasLength(4));
      expect(palettes.map((p) => p.accentInk).toSet(), hasLength(4));
    });

    for (final kind in BotanicalPalette.values) {
      test(
        '$kind $brightness separates modal text from the page underneath',
        () {
          final theme = buildNouveauTheme(kind, brightness);
          for (final surface in [
            theme.dialogTheme.backgroundColor!,
            theme.bottomSheetTheme.backgroundColor!,
            theme.popupMenuTheme.color!,
            theme.dropdownMenuTheme.menuStyle!.backgroundColor!.resolve({})!,
          ]) {
            expect(surface.a, 1);
            _expectReadable(theme.colorScheme.onSurface, surface);
            _expectReadable(theme.colorScheme.onSurfaceVariant, surface);
          }
        },
      );

      test('$kind $brightness keeps accent text readable after blending', () {
        final p = NouveauPalette.of(kind, brightness);
        final scheme = p.scheme;
        expect(p.accentInk.a, 1);
        expect(p.accentFill.a, inExclusiveRange(0, p.accentHighlight.a));
        expect(p.accentStroke.a, inExclusiveRange(p.accentHighlight.a, 1));
        expect(
          scheme.primaryContainer,
          Color.alphaBlend(p.accentFill, scheme.surface),
        );
        expect(scheme.onPrimaryContainer, p.accentInk);

        for (final layer in [
          scheme.surfaceContainerLowest,
          scheme.surfaceContainerLow,
          scheme.surfaceContainer,
          scheme.surfaceContainerHigh,
          scheme.surfaceContainerHighest,
          p.glassFill,
          scheme.surface,
        ]) {
          final base = Color.alphaBlend(layer, scheme.surface);
          _expectReadable(scheme.primary, base);
          _expectReadable(p.accentInk, base);
          _expectReadable(p.accentInk, Color.alphaBlend(p.accentFill, base));
          _expectReadable(
            p.accentInk,
            Color.alphaBlend(p.accentHighlight, base),
          );
        }
        _expectReadable(scheme.onPrimary, scheme.primary);
        _expectReadable(scheme.onSecondary, scheme.secondary);
        _expectReadable(scheme.onTertiary, scheme.tertiary);
        _expectReadable(scheme.onSecondaryContainer, scheme.secondaryContainer);
        _expectReadable(scheme.onTertiaryContainer, scheme.tertiaryContainer);
        _expectReadable(scheme.inversePrimary, scheme.inverseSurface);
      });
    }
  }

  test('Material controls respect selected, disabled and error states', () {
    const selected = {WidgetState.selected};
    const disabled = {WidgetState.selected, WidgetState.disabled};
    const error = {WidgetState.selected, WidgetState.error};

    for (final kind in BotanicalPalette.values) {
      for (final brightness in Brightness.values) {
        final theme = buildNouveauTheme(kind, brightness);
        final p = theme.extension<NouveauThemeExtension>()!.palette;
        for (final style in [
          theme.filledButtonTheme.style!,
          theme.elevatedButtonTheme.style!,
        ]) {
          expect(style.backgroundColor?.resolve({}), p.accentFill);
          expect(style.foregroundColor?.resolve({}), p.accentInk);
          expect(style.side?.resolve({})?.color, p.accentStroke);
          expect(style.backgroundColor?.resolve(disabled), isNull);
          expect(style.foregroundColor?.resolve(disabled), isNull);
          final pressed = style.overlayColor!.resolve({WidgetState.pressed})!;
          final fill = Color.alphaBlend(
            p.accentFill,
            p.scheme.surfaceContainerHighest,
          );
          _expectReadable(
            p.accentInk,
            Color.alphaBlend(pressed, Color.alphaBlend(fill, p.scheme.surface)),
          );
        }
        for (final style in [
          theme.iconButtonTheme.style!,
          theme.segmentedButtonTheme.style!,
        ]) {
          expect(style.backgroundColor?.resolve(selected), p.accentFill);
          expect(style.foregroundColor?.resolve(selected), p.accentInk);
          expect(style.backgroundColor?.resolve(disabled), isNull);
        }
        expect(theme.switchTheme.thumbColor?.resolve(selected), p.accentInk);
        expect(
          theme.switchTheme.trackColor?.resolve(selected),
          p.accentHighlight,
        );
        expect(theme.switchTheme.thumbColor?.resolve(disabled), isNull);
        expect(
          theme.checkboxTheme.fillColor?.resolve(selected),
          p.accentHighlight,
        );
        expect(theme.checkboxTheme.checkColor?.resolve(selected), p.accentInk);
        expect(theme.checkboxTheme.fillColor?.resolve(error), isNull);
        expect(theme.checkboxTheme.checkColor?.resolve(disabled), isNull);
      }
    }
  });

  testWidgets('Choice and filter chips follow animated theme changes', (
    tester,
  ) async {
    for (final brightness in Brightness.values) {
      final theme = buildNouveauTheme(BotanicalPalette.azure, brightness);
      final p = theme.extension<NouveauThemeExtension>()!.palette;
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: Wrap(
              children: [
                ChoiceChip(
                  label: const Text('Choice'),
                  selected: true,
                  onSelected: (_) {},
                ),
                FilterChip(
                  label: const Text('Filter'),
                  selected: true,
                  onSelected: (_) {},
                ),
                Checkbox(value: true, onChanged: (_) {}),
                Switch(value: true, onChanged: (_) {}),
              ],
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();
      for (final label in ['Choice', 'Filter']) {
        final context = tester.element(find.text(label));
        expect(DefaultTextStyle.of(context).style.color, p.accentInk);
      }
      expect(tester.takeException(), isNull);
    }
  });
}
