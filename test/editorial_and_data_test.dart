import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui/shiori_ui.dart';

Widget _wrap(Widget child, {ShioriThemeData? theme}) {
  return ShioriApp(
    theme:
        theme ??
        ShioriThemeData.fromPreset(
          ShioriThemePreset.washi,
          usePaperGrain: false,
          useGlassChrome: false,
        ),
    home: ShioriScaffold(
      usePaperGrain: false,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: child,
      ),
    ),
  );
}

void main() {
  group('ShioriSectionHeader', () {
    testWidgets('renders index, title, subtitle, and trailing', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          const ShioriSectionHeader(
            index: '01',
            title: 'Editorial Typography',
            subtitle: 'Serif headings paired with quiet stone rules.',
            trailing: Text('MORE'),
          ),
        ),
      );

      expect(find.text('01'), findsOneWidget);
      expect(find.text('Editorial Typography'), findsOneWidget);
      expect(
        find.text('Serif headings paired with quiet stone rules.'),
        findsOneWidget,
      );
      expect(find.text('MORE'), findsOneWidget);
    });
  });

  group('ShioriCallout', () {
    testWidgets('renders all 5 callout types with default labels', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          const Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              ShioriCallout(type: ShioriCalloutType.note, body: 'Note body'),
              ShioriCallout(type: ShioriCalloutType.tip, body: 'Tip body'),
              ShioriCallout(
                type: ShioriCalloutType.important,
                body: 'Important body',
              ),
              ShioriCallout(
                type: ShioriCalloutType.warning,
                body: 'Warning body',
              ),
              ShioriCallout(
                type: ShioriCalloutType.caution,
                body: 'Caution body',
              ),
            ],
          ),
        ),
      );

      expect(find.text('NOTE'), findsOneWidget);
      expect(find.text('TIP'), findsOneWidget);
      expect(find.text('IMPORTANT'), findsOneWidget);
      expect(find.text('WARNING'), findsOneWidget);
      expect(find.text('CAUTION'), findsOneWidget);
      expect(find.text('Note body'), findsOneWidget);
      expect(find.text('Caution body'), findsOneWidget);
    });

    testWidgets('collapsible toggles body visibility on header tap', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          const ShioriCallout(
            type: ShioriCalloutType.tip,
            title: 'Reading Note',
            body: 'Hidden until expanded',
            collapsible: true,
            initiallyExpanded: false,
          ),
        ),
      );

      expect(tester.getSize(find.byType(SizeTransition)).height, 0.0);

      await tester.tap(find.text('Reading Note'));
      await tester.pumpAndSettle();
      expect(
        tester.getSize(find.byType(SizeTransition)).height,
        greaterThan(0.0),
      );

      await tester.tap(find.text('Reading Note'));
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(SizeTransition)).height, 0.0);
    });
  });

  group('ShioriQuoteCard', () {
    testWidgets('renders quote metadata, stamp, commentary, and bookmark', (
      WidgetTester tester,
    ) async {
      var bookmarked = false;

      await tester.pumpWidget(
        _wrap(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return ShioriQuoteCard(
                quote: 'Paper remembers the warmth of ink.',
                author: 'Soseki',
                role: 'Editor',
                timestamp: '2026-12-25',
                stampLabel: '精选',
                commentaryLabel: '编者按',
                commentary: 'Quiet typography leaves room to breathe.',
                showBookmark: true,
                bookmarked: bookmarked,
                onBookmarkToggle: () =>
                    setState(() => bookmarked = !bookmarked),
              );
            },
          ),
        ),
      );

      expect(find.text('Paper remembers the warmth of ink.'), findsOneWidget);
      expect(find.text('Soseki'), findsOneWidget);
      expect(find.text('· Editor'), findsOneWidget);
      expect(find.text('2026-12-25'), findsOneWidget);
      expect(find.text('精选'), findsOneWidget);
      expect(find.text('编者按'), findsOneWidget);
      expect(
        find.text('Quiet typography leaves room to breathe.'),
        findsOneWidget,
      );

      await tester.tap(find.bySemanticsLabel('Bookmark'));
      await tester.pumpAndSettle();
      expect(bookmarked, isTrue);

      await tester.tap(find.bySemanticsLabel('Bookmark'));
      await tester.pumpAndSettle();
      expect(bookmarked, isFalse);
    });
  });

  group('ShioriPersonaCard', () {
    testWidgets('renders profile metadata, traits, messageCount, and taps', (
      WidgetTester tester,
    ) async {
      var tapped = false;

      await tester.pumpWidget(
        _wrap(
          ShioriPersonaCard(
            name: 'Simon',
            title: '深夜架构师',
            summary: 'Writes serene widgets late at night.',
            traits: const <String>['Craft', 'Minimal'],
            activityBars: const <double>[0.2, 0.5, 0.9, 0.4],
            messageCount: 1234,
            rank: 1,
            onTap: () => tapped = true,
          ),
        ),
      );

      expect(find.text('Simon'), findsOneWidget);
      expect(find.text('深夜架构师'), findsOneWidget);
      expect(find.text('Writes serene widgets late at night.'), findsOneWidget);
      expect(find.text('# Craft'), findsOneWidget);
      expect(find.text('# Minimal'), findsOneWidget);
      expect(find.text('1,234 条'), findsOneWidget);
      expect(find.text('#1'), findsOneWidget);

      await tester.tap(find.text('Simon'));
      await tester.pumpAndSettle();
      expect(tapped, isTrue);
    });
  });

  group('ShioriCodeBlock', () {
    testWidgets('renders diff tints and copies code via clipboard channel', (
      WidgetTester tester,
    ) async {
      final theme = ShioriThemeData.fromPreset(
        ShioriThemePreset.washi,
        usePaperGrain: false,
        useGlassChrome: false,
      );
      final colors = theme.colorScheme;
      String? copiedText;
      var onCopiedCalls = 0;

      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(SystemChannels.platform, (
        MethodCall call,
      ) async {
        if (call.method == 'Clipboard.setData') {
          final args = call.arguments as Map<dynamic, dynamic>?;
          copiedText = args?['text'] as String?;
        }
        return null;
      });
      addTearDown(() {
        messenger.setMockMethodCallHandler(SystemChannels.platform, null);
      });

      const sample = '@@ -1,2 +1,2 @@\n-oldLine\n+newLine\ncontext';

      await tester.pumpWidget(
        _wrap(
          const ShioriCodeBlock(
            code: sample,
            language: 'diff',
            filename: 'patch.dart',
            enableDiff: true,
          ),
          theme: theme,
        ),
      );

      expect(find.text('patch.dart'), findsOneWidget);
      expect(find.text('diff'), findsOneWidget);

      Color? rowColorFor(String text) {
        final finder = find.ancestor(
          of: find.text(text, findRichText: true),
          matching: find.byType(DecoratedBox),
        );
        final box = tester.widget<DecoratedBox>(finder.first);
        return (box.decoration as BoxDecoration).color;
      }

      expect(
        rowColorFor('@@ -1,2 +1,2 @@'),
        colors.info.withValues(alpha: 0.09),
      );
      expect(rowColorFor('-oldLine'), colors.destructive.withValues(alpha: 0.09));
      expect(rowColorFor('+newLine'), colors.success.withValues(alpha: 0.10));
      expect(rowColorFor('context'), isNull);

      await tester.pumpWidget(
        _wrap(
          ShioriCodeBlock(
            code: sample,
            language: 'diff',
            enableDiff: true,
            onCopied: () => onCopiedCalls++,
          ),
          theme: theme,
        ),
      );

      await tester.tap(find.text('复制'));
      await tester.pump();
      expect(copiedText, sample);
      expect(onCopiedCalls, 1);
      expect(find.text('已复制'), findsOneWidget);

      // Flush the 2-second copy feedback reset timer cleanly.
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(find.text('复制'), findsOneWidget);
    });
  });

  group('ShioriAudioCard', () {
    testWidgets('renders track info and toggles standalone playback', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          const ShioriAudioCard(
            title: 'Skyward',
            artist: 'Washi Ensemble',
            album: 'Paper Notes',
            duration: Duration(seconds: 30),
          ),
        ),
      );

      expect(find.text('Skyward'), findsOneWidget);
      expect(find.text('Washi Ensemble'), findsOneWidget);
      expect(find.text('Paper Notes'), findsOneWidget);
      expect(find.text('00:00'), findsOneWidget);
      expect(find.text('00:30'), findsOneWidget);
      expect(find.bySemanticsLabel('播放'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('播放'));
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.bySemanticsLabel('暂停'), findsOneWidget);

      // Bounded pump advances the 250ms standalone demo timer past 1 second.
      await tester.pump(const Duration(milliseconds: 1000));
      expect(find.text('00:01'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('暂停'));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('播放'), findsOneWidget);
    });
  });

  group('ShioriCountdownBanner', () {
    testWidgets('renders label, units, and footnote with tick disabled', (
      WidgetTester tester,
    ) async {
      final target = DateTime.now().add(
        const Duration(days: 5, hours: 3, minutes: 12, seconds: 30),
      );

      await tester.pumpWidget(
        _wrap(
          ShioriCountdownBanner(
            label: 'Release Countdown',
            targetDate: target,
            footnote: 'Tomorrow still arrives.',
            tick: false,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Release Countdown'), findsOneWidget);
      expect(find.text('日'), findsOneWidget);
      expect(find.text('时'), findsOneWidget);
      expect(find.text('分'), findsOneWidget);
      expect(find.text('秒'), findsOneWidget);
      expect(find.text('Tomorrow still arrives.'), findsOneWidget);
    });
  });

  group('Data visualizations & feedback widgets', () {
    testWidgets('ShioriLineChart renders header, legend, and settles sweep', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          const ShioriLineChart(
            title: 'Weekly Traffic',
            subtitle: 'Unique readers',
            labels: <String>['Mon', 'Tue', 'Wed'],
            series: <ShioriChartSeries>[
              ShioriChartSeries(name: 'Readers', values: <double>[10, 24, 18]),
              ShioriChartSeries(name: 'Writers', values: <double>[4, 8, 12]),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Weekly Traffic'), findsOneWidget);
      expect(find.text('Unique readers'), findsOneWidget);
      expect(find.text('Readers'), findsOneWidget);
      expect(find.text('Writers'), findsOneWidget);
    });

    testWidgets('ShioriProportionBar renders title, total, and segments', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          const ShioriProportionBar(
            title: 'Storage Usage',
            segments: <ShioriProportionSegment>[
              ShioriProportionSegment(label: 'Docs', value: 60),
              ShioriProportionSegment(label: 'Media', value: 40),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Storage Usage'), findsOneWidget);
      expect(find.text('100'), findsOneWidget);
      expect(find.text('Docs'), findsOneWidget);
      expect(find.text('Media'), findsOneWidget);
      expect(find.text('(60%)'), findsOneWidget);
      expect(find.text('(40%)'), findsOneWidget);
    });

    testWidgets('ShioriPipelineTracker expands and collapses stage log drawer', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          const ShioriPipelineTracker(
            title: 'Build Pipeline',
            stages: <ShioriPipelineStage>[
              ShioriPipelineStage(
                id: 'fetch',
                title: 'Fetch Sources',
                status: ShioriStageStatus.completed,
                durationLabel: '1.2s',
                logs: <String>['[OK] Cloned repo'],
              ),
              ShioriPipelineStage(
                id: 'analyze',
                title: 'Static Analysis',
                status: ShioriStageStatus.pending,
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Build Pipeline'), findsOneWidget);
      expect(find.text('1 / 2'), findsOneWidget);
      expect(find.text('[OK] Cloned repo'), findsNothing);

      await tester.tap(find.text('Fetch Sources'));
      await tester.pumpAndSettle();
      expect(find.text('[OK] Cloned repo'), findsOneWidget);
      expect(find.text('1 line'), findsOneWidget);

      await tester.tap(find.text('Fetch Sources'));
      await tester.pumpAndSettle();
      expect(find.text('[OK] Cloned repo'), findsNothing);
    });

    testWidgets('ShioriPipelineTracker pumps running stage without hanging', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          const ShioriPipelineTracker(
            stages: <ShioriPipelineStage>[
              ShioriPipelineStage(
                id: 'run',
                title: 'Running Step',
                status: ShioriStageStatus.running,
                progress: 0.45,
              ),
            ],
          ),
        ),
      );

      // Bounded pump avoids hanging on repeating pulse ring animation.
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Running Step'), findsOneWidget);
      expect(find.text('执行中'), findsOneWidget);
      expect(find.text('45%'), findsOneWidget);
    });

    testWidgets('ShioriStatCard renders KPI details and handles tap', (
      WidgetTester tester,
    ) async {
      var tapped = false;

      await tester.pumpWidget(
        _wrap(
          ShioriStatCard(
            label: 'Active Readers',
            value: '2,480',
            delta: '+12%',
            deltaPositive: true,
            caption: 'vs last week',
            sparkline: const <double>[12, 18, 15, 24, 30],
            icon: ShioriIcons.chart,
            onTap: () => tapped = true,
          ),
        ),
      );

      expect(find.text('Active Readers'), findsOneWidget);
      expect(find.text('2,480'), findsOneWidget);
      expect(find.text('+12%'), findsOneWidget);
      expect(find.text('vs last week'), findsOneWidget);

      await tester.tap(find.text('Active Readers'));
      await tester.pumpAndSettle();
      expect(tapped, isTrue);
    });

    testWidgets('ShioriEmptyState renders title, description, and action', (
      WidgetTester tester,
    ) async {
      var actionTapped = false;

      await tester.pumpWidget(
        _wrap(
          ShioriEmptyState(
            title: 'Nothing Here Yet',
            description: 'Add your first note to begin.',
            action: ShioriButton(
              label: 'Create Note',
              onPressed: () => actionTapped = true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Nothing Here Yet'), findsOneWidget);
      expect(find.text('Add your first note to begin.'), findsOneWidget);
      expect(find.byType(ShioriPlanetIllustration), findsOneWidget);

      await tester.tap(find.text('Create Note'));
      await tester.pumpAndSettle();
      expect(actionTapped, isTrue);
    });
  });
}
