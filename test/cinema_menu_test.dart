import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui/shiori_ui.dart';

void main() {
  testWidgets('an open menu survives the player hiding its controls', (
    tester,
  ) async {
    final show = ValueNotifier(true);
    addTearDown(show.dispose);
    final actions = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: ValueListenableBuilder(
              valueListenable: show,
              builder: (_, visible, _) => visible
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        NouveauCinemaSpeedPopupButton(
                          currentRate: 1,
                          onSelected: (v) => actions.add('speed $v'),
                        ),
                        NouveauCinemaSubtitlePopupButton(
                          activeIndex: 0,
                          tracks: const [
                            NouveauCinemaSubtitleTrack(
                              label: 'English',
                              lang: 'en',
                            ),
                            NouveauCinemaSubtitleTrack(
                              label: '日本語',
                              lang: 'ja',
                            ),
                          ],
                          onSelected: (v) => actions.add('track $v'),
                          onStyle: () => actions.add('style'),
                        ),
                      ],
                    )
                  : const SizedBox.shrink(),
            ),
          ),
        ),
      ),
    );
    final captions = find.byIcon(Icons.closed_caption_rounded);
    for (final (button, label) in [
      (find.text('1.0×'), '1.5×'),
      (captions, '日本語'),
      (captions, 'Subtitles off'),
      (captions, 'Caption style'),
    ]) {
      show.value = true;
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();
      show.value = false;
      await tester.pumpAndSettle();
      expect(button, findsNothing);
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }
    expect(actions, ['speed 1.5', 'track 1', 'track -1', 'style']);
  });
}
