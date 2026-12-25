import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui/shiori_ui.dart';

Widget _appShell(Widget home) {
  return ShioriApp(
    theme: ShioriThemeData.fromPreset(
      ShioriThemePreset.washi,
      usePaperGrain: false,
      useGlassChrome: false,
    ),
    home: home,
  );
}

void main() {
  group('ShioriApp & ShioriScaffold', () {
    testWidgets('mounts with zero Material ancestor and page surface level', (
      WidgetTester tester,
    ) async {
      ShioriSurfaceLevel? level;

      await tester.pumpWidget(
        _appShell(
          ShioriScaffold(
            usePaperGrain: false,
            body: Builder(
              builder: (BuildContext context) {
                level = ShioriSurfaceScope.of(context);
                return const Center(child: Text('Shell Body'));
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Shell Body'), findsOneWidget);
      expect(level, ShioriSurfaceLevel.page);
      expect(
        find.byWidgetPredicate(
          (Widget widget) => widget.runtimeType.toString() == 'Material',
        ),
        findsNothing,
      );
    });
  });

  group('ShioriAppBar', () {
    testWidgets('switches selected item and fires onThemeToggle with Offset', (
      WidgetTester tester,
    ) async {
      var selected = 0;
      Offset? toggleOrigin;

      await tester.pumpWidget(
        _appShell(
          StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return ShioriScaffold(
                usePaperGrain: false,
                appBar: ShioriAppBar(
                  brand: const Text('Shiori'),
                  items: const <ShioriNavItem>[
                    ShioriNavItem(label: 'Home'),
                    ShioriNavItem(label: 'Library'),
                    ShioriNavItem(label: 'Settings'),
                  ],
                  selectedIndex: selected,
                  onItemSelected: (int index) =>
                      setState(() => selected = index),
                  showThemeToggle: true,
                  isDark: false,
                  onThemeToggle: (Offset origin) => toggleOrigin = origin,
                ),
                body: const Center(child: Text('Body')),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Shiori'), findsOneWidget);
      await tester.tap(find.text('Library'));
      await tester.pumpAndSettle();
      expect(selected, 1);

      await tester.tap(find.bySemanticsLabel('切换至夜间模式（夜）'));
      await tester.pumpAndSettle();
      expect(toggleOrigin, isNotNull);
      expect(toggleOrigin!.dx, greaterThan(0));
      expect(toggleOrigin!.dy, greaterThan(0));
    });
  });

  group('ShioriNavigationDock & ShioriTabs', () {
    testWidgets('navigation dock switches items cleanly', (
      WidgetTester tester,
    ) async {
      var selected = 0;

      await tester.pumpWidget(
        _appShell(
          ShioriScaffold(
            usePaperGrain: false,
            body: const SizedBox.shrink(),
            bottomDock: StatefulBuilder(
              builder: (BuildContext context, StateSetter setState) {
                return ShioriNavigationDock(
                  items: const <ShioriNavItem>[
                    ShioriNavItem(label: 'Feed', icon: ShioriIcons.grid),
                    ShioriNavItem(label: 'Notes', icon: ShioriIcons.bookmark),
                    ShioriNavItem(label: 'Profile', icon: ShioriIcons.user),
                  ],
                  selectedIndex: selected,
                  onSelected: (int index) => setState(() => selected = index),
                );
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Notes'));
      await tester.pumpAndSettle();
      expect(selected, 1);

      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      expect(selected, 2);
    });

    testWidgets('ShioriTabs switches underline and pill tabs cleanly', (
      WidgetTester tester,
    ) async {
      var underlineIndex = 0;
      var pillIndex = 0;

      await tester.pumpWidget(
        _appShell(
          ShioriScaffold(
            usePaperGrain: false,
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  StatefulBuilder(
                    builder: (BuildContext context, StateSetter setState) {
                      return ShioriTabs(
                        tabs: const <String>['Overview', 'Details', 'History'],
                        selectedIndex: underlineIndex,
                        onChanged: (int i) =>
                            setState(() => underlineIndex = i),
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  StatefulBuilder(
                    builder: (BuildContext context, StateSetter setState) {
                      return ShioriTabs(
                        pillStyle: true,
                        tabs: const <String>['Day', 'Week'],
                        selectedIndex: pillIndex,
                        onChanged: (int i) => setState(() => pillIndex = i),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('History'));
      await tester.pumpAndSettle();
      expect(underlineIndex, 2);

      await tester.tap(find.text('Week'));
      await tester.pumpAndSettle();
      expect(pillIndex, 1);
    });
  });

  group('ShioriToast', () {
    testWidgets('shows message and dismisses cleanly after duration elapses', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _appShell(
          ShioriScaffold(
            usePaperGrain: false,
            body: Center(
              child: Builder(
                builder: (BuildContext context) {
                  return ShioriButton(
                    label: 'Show Toast',
                    onPressed: () {
                      ShioriToast.show(
                        context,
                        message: 'Saved draft',
                        tone: ShioriToastTone.success,
                        duration: const Duration(milliseconds: 800),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Show Toast'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text('Saved draft'), findsOneWidget);

      // Advance past auto-dismiss timer and let exit animation settle.
      await tester.pump(const Duration(milliseconds: 900));
      await tester.pumpAndSettle();
      expect(find.text('Saved draft'), findsNothing);
    });
  });

  group('ShioriCommandPalette', () {
    testWidgets('filters live via query and activates item on Enter or tap', (
      WidgetTester tester,
    ) async {
      ShioriCommandItem? activated;
      var closedCount = 0;

      final items = <ShioriCommandItem>[
        const ShioriCommandItem(
          id: 'open-theme',
          title: 'Switch Theme',
          group: 'Appearance',
          keywords: <String>['color', 'palette'],
        ),
        const ShioriCommandItem(
          id: 'new-note',
          title: 'Create Note',
          group: 'Actions',
          keywords: <String>['write', 'draft'],
        ),
        const ShioriCommandItem(
          id: 'export-md',
          title: 'Export Markdown',
          group: 'Actions',
        ),
      ];

      await tester.pumpWidget(
        _appShell(
          ShioriScaffold(
            usePaperGrain: false,
            body: Center(
              child: ShioriCommandPalette(
                items: items,
                emptyText: 'No matches',
                onClose: () => closedCount++,
                onItemSelected: (ShioriCommandItem item) => activated = item,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Switch Theme'), findsOneWidget);
      expect(find.text('Create Note'), findsOneWidget);
      expect(find.text('Export Markdown'), findsOneWidget);

      await tester.enterText(find.byType(EditableText), 'markdown');
      await tester.pumpAndSettle();
      expect(find.text('Export Markdown'), findsOneWidget);
      expect(find.text('Switch Theme'), findsNothing);
      expect(find.text('Create Note'), findsNothing);

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(activated?.id, 'export-md');

      await tester.enterText(find.byType(EditableText), 'zzzzzz');
      await tester.pumpAndSettle();
      expect(find.text('No matches'), findsOneWidget);

      await tester.enterText(find.byType(EditableText), 'note');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Create Note'));
      await tester.pumpAndSettle();
      expect(activated?.id, 'new-note');

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(closedCount, 1);
    });
  });

  group('Modals: dialog, bottom sheet & side sheet', () {
    testWidgets('showShioriDialog opens and dismisses cleanly', (
      WidgetTester tester,
    ) async {
      String? result;

      await tester.pumpWidget(
        _appShell(
          ShioriScaffold(
            usePaperGrain: false,
            body: Center(
              child: Builder(
                builder: (BuildContext context) {
                  return ShioriButton(
                    label: 'Open Dialog',
                    onPressed: () async {
                      result = await showShioriDialog<String>(
                        context,
                        builder: (BuildContext dialogContext) {
                          return ShioriDialog(
                            title: 'Confirm Archive',
                            subtitle: 'Move entry to archive?',
                            actions: <Widget>[
                              ShioriButton(
                                label: 'Archive Now',
                                onPressed: () =>
                                    Navigator.of(dialogContext).pop('archived'),
                              ),
                            ],
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Dialog'));
      await tester.pumpAndSettle();
      expect(find.text('Confirm Archive'), findsOneWidget);

      await tester.tap(find.text('Archive Now'));
      await tester.pumpAndSettle();
      expect(find.text('Confirm Archive'), findsNothing);
      expect(result, 'archived');
    });

    testWidgets('showShioriBottomSheet opens and dismisses via close button', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _appShell(
          ShioriScaffold(
            usePaperGrain: false,
            body: Center(
              child: Builder(
                builder: (BuildContext context) {
                  return ShioriButton(
                    label: 'Open Sheet',
                    onPressed: () {
                      showShioriBottomSheet<void>(
                        context,
                        title: 'Sheet Title',
                        builder: (BuildContext sheetContext) {
                          return const Padding(
                            padding: EdgeInsets.all(24),
                            child: Text('Bottom Sheet Content'),
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Sheet'));
      await tester.pumpAndSettle();
      expect(find.text('Sheet Title'), findsOneWidget);
      expect(find.text('Bottom Sheet Content'), findsOneWidget);

      await tester.tap(
        find.byWidgetPredicate(
          (Widget widget) =>
              widget is ShioriIcon && widget.icon == ShioriIcons.close,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Sheet Title'), findsNothing);
    });

    testWidgets('showShioriSideSheet opens and dismisses via close button', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _appShell(
          ShioriScaffold(
            usePaperGrain: false,
            body: Center(
              child: Builder(
                builder: (BuildContext context) {
                  return ShioriButton(
                    label: 'Open Drawer',
                    onPressed: () {
                      showShioriSideSheet<void>(
                        context,
                        title: 'Reader Drawer',
                        subtitle: 'Full report view',
                        builder: (BuildContext drawerContext) {
                          return const Padding(
                            padding: EdgeInsets.all(24),
                            child: Text('Drawer Body'),
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Drawer'));
      await tester.pumpAndSettle();
      expect(find.text('Reader Drawer'), findsOneWidget);
      expect(find.text('Full report view'), findsOneWidget);
      expect(find.text('Drawer Body'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('关闭'));
      await tester.pumpAndSettle();
      expect(find.text('Reader Drawer'), findsNothing);
    });
  });

  group('ShioriListSection, ShioriListRow & ShioriCollapsible', () {
    testWidgets('renders grouped rows and handles enabled/disabled taps', (
      WidgetTester tester,
    ) async {
      var tappedFirst = 0;
      var tappedDisabled = 0;

      await tester.pumpWidget(
        _appShell(
          ShioriScaffold(
            usePaperGrain: false,
            body: Center(
              child: SizedBox(
                width: 400,
                child: ShioriListSection(
                  header: 'PREFERENCES',
                  footer: 'Changes apply immediately.',
                  children: <Widget>[
                    ShioriListRow(
                      leading: const ShioriIcon(ShioriIcons.palette, size: 18),
                      title: 'Theme',
                      subtitle: 'Washi light',
                      showChevron: true,
                      onTap: () => tappedFirst++,
                    ),
                    ShioriListRow(
                      title: 'Disabled Row',
                      enabled: false,
                      onTap: () => tappedDisabled++,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('PREFERENCES'), findsOneWidget);
      expect(find.text('Changes apply immediately.'), findsOneWidget);
      expect(find.text('Theme'), findsOneWidget);
      expect(find.text('Washi light'), findsOneWidget);

      await tester.tap(find.text('Theme'));
      await tester.pumpAndSettle();
      expect(tappedFirst, 1);

      await tester.tap(find.text('Disabled Row'));
      await tester.pumpAndSettle();
      expect(tappedDisabled, 0);
    });

    testWidgets('ShioriCollapsible expands and collapses body on tap', (
      WidgetTester tester,
    ) async {
      final states = <bool>[];

      await tester.pumpWidget(
        _appShell(
          ShioriScaffold(
            usePaperGrain: false,
            body: Center(
              child: SizedBox(
                width: 400,
                child: ShioriCollapsible(
                  index: '01',
                  title: 'Disclosure Heading',
                  subtitle: 'Tap to reveal details',
                  onExpansionChanged: states.add,
                  child: const Text('Collapsible Body Copy'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.getSize(find.byType(SizeTransition)).height, 0.0);

      await tester.tap(find.text('Disclosure Heading'));
      await tester.pumpAndSettle();
      expect(
        tester.getSize(find.byType(SizeTransition)).height,
        greaterThan(0.0),
      );
      expect(states, <bool>[true]);

      await tester.tap(find.text('Disclosure Heading'));
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(SizeTransition)).height, 0.0);
      expect(states, <bool>[true, false]);
    });
  });
}
