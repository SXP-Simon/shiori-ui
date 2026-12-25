import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../art/icons.dart';
import '../controls/chip.dart';
import '../theme/motion.dart';
import '../theme/shapes.dart';
import '../theme/theme.dart';

/// Searchable action descriptor displayed inside [ShioriCommandPalette].
@immutable
class ShioriCommandItem {
  const ShioriCommandItem({
    required this.id,
    required this.title,
    this.subtitle,
    this.group,
    this.icon,
    this.shortcut,
    this.keywords = const <String>[],
    this.onSelected,
  });

  final String id;
  final String title;
  final String? subtitle;
  final String? group;
  final ShioriIcons? icon;
  final List<String>? shortcut;
  final List<String> keywords;
  final VoidCallback? onSelected;
}

/// Spotlight command palette (`⌘K`) with live fuzzy filtering, grouped sections,
/// full keyboard navigation, and editorial keycap legend.
class ShioriCommandPalette extends StatefulWidget {
  const ShioriCommandPalette({
    super.key,
    required this.items,
    this.placeholder = '搜索组件、主题或操作...',
    this.emptyText = '未找到匹配项',
    this.onClose,
    this.onItemSelected,
    this.maxWidth = 580,
    this.maxHeight = 460,
  });

  final List<ShioriCommandItem> items;
  final String placeholder;
  final String emptyText;
  final VoidCallback? onClose;
  final ValueChanged<ShioriCommandItem>? onItemSelected;
  final double maxWidth;
  final double maxHeight;

  @override
  State<ShioriCommandPalette> createState() => _ShioriCommandPaletteState();
}

class _PaletteEntry {
  const _PaletteEntry.header(this.groupTitle)
    : item = null,
      flatIndex = -1;

  const _PaletteEntry.item(this.item, this.flatIndex) : groupTitle = null;

  final String? groupTitle;
  final ShioriCommandItem? item;
  final int flatIndex;

  bool get isHeader => groupTitle != null;
}

class _ShioriCommandPaletteState extends State<ShioriCommandPalette> {
  late final TextEditingController _searchController;
  late final FocusNode _searchFocusNode;
  late final ScrollController _scrollController;
  final Map<int, GlobalKey> _itemKeys = <int, GlobalKey>{};

  List<ShioriCommandItem> _filtered = <ShioriCommandItem>[];
  List<_PaletteEntry> _entries = <_PaletteEntry>[];
  int _activeIndex = 0;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController()..addListener(_applyFilter);
    _searchFocusNode = FocusNode(onKeyEvent: _handleKeyEvent);
    _scrollController = ScrollController();
    _applyFilter();
  }

  @override
  void didUpdateWidget(covariant ShioriCommandPalette oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.items != widget.items) {
      _applyFilter();
    }
  }

  @override
  void dispose() {
    _searchController.removeListener(_applyFilter);
    _searchController.dispose();
    _searchFocusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  int? _scoreItem(ShioriCommandItem item, String query) {
    if (query.isEmpty) return 0;

    final title = item.title.toLowerCase();
    final subtitle = (item.subtitle ?? '').toLowerCase();
    final group = (item.group ?? '').toLowerCase();
    final keywords = item.keywords.map((String k) => k.toLowerCase()).toList();

    if (title == query) return 1000;
    if (title.startsWith(query)) return 750 - title.length;
    final titlePos = title.indexOf(query);
    if (titlePos >= 0) return 550 - titlePos * 2;

    for (final kw in keywords) {
      if (kw == query) return 500;
      if (kw.startsWith(query)) return 420;
      if (kw.contains(query)) return 320;
    }

    if (subtitle.contains(query)) return 260;
    if (group.contains(query)) return 180;

    // Ordered character subsequence fuzzy match on title + keywords.
    final combined = '$title ${keywords.join(' ')}';
    var qIdx = 0;
    var lastMatch = -1;
    var bonus = 0;
    for (var i = 0; i < combined.length && qIdx < query.length; i++) {
      if (combined[i] == query[qIdx]) {
        if (lastMatch >= 0 && i == lastMatch + 1) {
          bonus += 6;
        }
        lastMatch = i;
        qIdx += 1;
      }
    }
    if (qIdx == query.length) {
      return 60 + bonus;
    }
    return null;
  }

  void _applyFilter() {
    final query = _searchController.text.trim().toLowerCase();
    final scored = <(ShioriCommandItem, int, int)>[];

    for (var i = 0; i < widget.items.length; i++) {
      final item = widget.items[i];
      final score = _scoreItem(item, query);
      if (score != null) {
        scored.add((item, score, i));
      }
    }

    if (query.isNotEmpty) {
      scored.sort((a, b) {
        final cmp = b.$2.compareTo(a.$2);
        return cmp != 0 ? cmp : a.$3.compareTo(b.$3);
      });
    }

    final grouped = <String?, List<ShioriCommandItem>>{};
    for (final entry in scored) {
      grouped.putIfAbsent(entry.$1.group, () => <ShioriCommandItem>[]).add(
        entry.$1,
      );
    }

    final nextFiltered = <ShioriCommandItem>[];
    final nextEntries = <_PaletteEntry>[];
    for (final mapEntry in grouped.entries) {
      final groupTitle = mapEntry.key;
      if (groupTitle != null && groupTitle.isNotEmpty) {
        nextEntries.add(_PaletteEntry.header(groupTitle));
      }
      for (final item in mapEntry.value) {
        nextEntries.add(_PaletteEntry.item(item, nextFiltered.length));
        nextFiltered.add(item);
      }
    }

    if (!mounted) return;
    setState(() {
      _filtered = nextFiltered;
      _entries = nextEntries;
      _itemKeys.clear();
      _activeIndex = _filtered.isEmpty
          ? 0
          : _activeIndex.clamp(0, _filtered.length - 1);
      if (query.isNotEmpty) {
        _activeIndex = 0;
      }
    });
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }

    if (event.logicalKey == LogicalKeyboardKey.escape) {
      _dismiss();
      return KeyEventResult.handled;
    }

    if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
      _moveSelection(1);
      return KeyEventResult.handled;
    }

    if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
      _moveSelection(-1);
      return KeyEventResult.handled;
    }

    if (event.logicalKey == LogicalKeyboardKey.enter ||
        event.logicalKey == LogicalKeyboardKey.numpadEnter) {
      _activateSelected();
      return KeyEventResult.handled;
    }

    return KeyEventResult.ignored;
  }

  void _moveSelection(int delta) {
    if (_filtered.isEmpty) return;
    final count = _filtered.length;
    final next = (_activeIndex + delta + count) % count;
    setState(() => _activeIndex = next);
    _scrollActiveIntoView(movingDown: delta > 0);
  }

  void _scrollActiveIntoView({required bool movingDown}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final itemContext = _itemKeys[_activeIndex]?.currentContext;
      if (itemContext != null) {
        Scrollable.ensureVisible(
          itemContext,
          alignmentPolicy: movingDown
              ? ScrollPositionAlignmentPolicy.keepVisibleAtEnd
              : ScrollPositionAlignmentPolicy.keepVisibleAtStart,
          duration: context.motionDuration(const Duration(milliseconds: 120)),
          curve: ShioriEasing.standard,
        );
      }
    });
  }

  void _dismiss() {
    if (widget.onClose != null) {
      widget.onClose!();
    } else {
      Navigator.of(context).maybePop();
    }
  }

  void _activateItem(ShioriCommandItem item) {
    if (widget.onItemSelected != null) {
      widget.onItemSelected!(item);
      return;
    }
    if (widget.onClose != null) {
      widget.onClose!();
    }
    item.onSelected?.call();
  }

  void _activateSelected() {
    if (_filtered.isEmpty) return;
    final clamped = _activeIndex.clamp(0, _filtered.length - 1);
    _activateItem(_filtered[clamped]);
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.shiori;
    final colors = theme.colorScheme;
    final text = theme.typography;
    final hasQuery = _searchController.text.isNotEmpty;

    return ShioriSurfaceScope(
      level: ShioriSurfaceLevel.card,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: widget.maxWidth,
          maxHeight: widget.maxHeight,
        ),
        child: ClipRSuperellipse(
          borderRadius: ShioriRadius.xl,
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: colors.card.withValues(
                  alpha: colors.isDark ? 0.92 : 0.96,
                ),
                shape: ShioriShape.xl(
                  side: BorderSide(
                    color: colors.border.withValues(
                      alpha: colors.isDark ? 0.85 : 0.92,
                    ),
                    width: 0.75,
                  ),
                ),
                shadows: ShioriShadows.floating(colors),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  // Spotlight search input row
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 14, 14, 14),
                    child: Row(
                      children: <Widget>[
                        ShioriIcon(
                          ShioriIcons.search,
                          size: 18,
                          color: colors.mutedForeground,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Stack(
                            alignment: Alignment.centerLeft,
                            children: <Widget>[
                              if (!hasQuery)
                                IgnorePointer(
                                  child: Text(
                                    widget.placeholder,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: text.bodyLarge.copyWith(
                                      color: colors.faintForeground,
                                    ),
                                  ),
                                ),
                              EditableText(
                                controller: _searchController,
                                focusNode: _searchFocusNode,
                                autofocus: true,
                                style: text.bodyLarge.copyWith(
                                  color: colors.foreground,
                                ),
                                cursorColor: colors.primary,
                                backgroundCursorColor: colors.muted,
                                selectionColor: colors.primary.withValues(
                                  alpha: colors.isDark ? 0.30 : 0.20,
                                ),
                                maxLines: 1,
                                onSubmitted: (_) => _activateSelected(),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: GestureDetector(
                            onTap: _dismiss,
                            child: const ShioriKbd(label: 'ESC'),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    height: 0.75,
                    color: colors.border.withValues(alpha: 0.78),
                  ),

                  // Scrollable grouped results
                  Flexible(
                    child: _filtered.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 40,
                            ),
                            child: Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  ShioriIcon(
                                    ShioriIcons.search,
                                    size: 22,
                                    color: colors.faintForeground,
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    widget.emptyText,
                                    style: text.bodyMedium.copyWith(
                                      color: colors.mutedForeground,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : ListView.builder(
                            controller: _scrollController,
                            shrinkWrap: true,
                            padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
                            itemCount: _entries.length,
                            itemBuilder: (BuildContext context, int index) {
                              final entry = _entries[index];
                              if (entry.isHeader) {
                                return Padding(
                                  padding: EdgeInsets.fromLTRB(
                                    12,
                                    index == 0 ? 4 : 12,
                                    12,
                                    5,
                                  ),
                                  child: Text(
                                    entry.groupTitle!,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: text.labelSmall.copyWith(
                                      color: colors.faintForeground,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 0.7,
                                    ),
                                  ),
                                );
                              }

                              final item = entry.item!;
                              final flatIndex = entry.flatIndex;
                              final key = _itemKeys.putIfAbsent(
                                flatIndex,
                                GlobalKey.new,
                              );
                              return _ShioriCommandRow(
                                key: key,
                                item: item,
                                selected: flatIndex == _activeIndex,
                                onHover: () {
                                  if (_activeIndex != flatIndex) {
                                    setState(() => _activeIndex = flatIndex);
                                  }
                                },
                                onTap: () => _activateItem(item),
                              );
                            },
                          ),
                  ),

                  // Keycap legend footer
                  Container(
                    height: 0.75,
                    color: colors.border.withValues(alpha: 0.65),
                  ),
                  ColoredBox(
                    color: colors.backgroundSecondary.withValues(
                      alpha: colors.isDark ? 0.55 : 0.72,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      child: Row(
                        children: <Widget>[
                          Flexible(
                            child: Wrap(
                              spacing: 14,
                              runSpacing: 6,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: <Widget>[
                                _KeycapHint(
                                  keys: const <String>['↑', '↓'],
                                  label: '导航',
                                  colorsText: colors.mutedForeground,
                                ),
                                _KeycapHint(
                                  keys: const <String>['↵'],
                                  label: '执行',
                                  colorsText: colors.mutedForeground,
                                ),
                                _KeycapHint(
                                  keys: const <String>['ESC'],
                                  label: '关闭',
                                  colorsText: colors.mutedForeground,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${_filtered.length} 项',
                            style: text.monoSmall.copyWith(
                              color: colors.faintForeground,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _KeycapHint extends StatelessWidget {
  const _KeycapHint({
    required this.keys,
    required this.label,
    required this.colorsText,
  });

  final List<String> keys;
  final String label;
  final Color colorsText;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        ShioriKbd(keys: keys),
        const SizedBox(width: 5),
        Text(
          label,
          style: context.shioriText.labelSmall.copyWith(color: colorsText),
        ),
      ],
    );
  }
}

class _ShioriCommandRow extends StatelessWidget {
  const _ShioriCommandRow({
    super.key,
    required this.item,
    required this.selected,
    required this.onHover,
    required this.onTap,
  });

  final ShioriCommandItem item;
  final bool selected;
  final VoidCallback onHover;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = context.shiori;
    final colors = theme.colorScheme;
    final text = theme.typography;
    final duration = context.motionDuration(const Duration(milliseconds: 120));

    return Semantics(
      button: true,
      selected: selected,
      label: item.title,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => onHover(),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: AnimatedContainer(
            duration: duration,
            curve: ShioriEasing.standard,
            margin: const EdgeInsets.symmetric(vertical: 1.5),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
            decoration: ShapeDecoration(
              color: selected
                  ? colors.primarySoft.withValues(
                      alpha: colors.isDark ? 0.78 : 0.94,
                    )
                  : const Color(0x00000000),
              shape: ShioriShape.md(
                side: selected
                    ? BorderSide(
                        color: colors.primaryLine.withValues(alpha: 0.45),
                        width: 0.75,
                      )
                    : BorderSide.none,
              ),
            ),
            child: Row(
              children: <Widget>[
                if (item.icon != null) ...<Widget>[
                  DecoratedBox(
                    decoration: ShapeDecoration(
                      color: selected ? colors.card : colors.muted,
                      shape: ShioriShape.sm(
                        side: BorderSide(
                          color: selected
                              ? colors.primaryLine.withValues(alpha: 0.35)
                              : colors.border.withValues(alpha: 0.5),
                          width: 0.75,
                        ),
                      ),
                    ),
                    child: SizedBox(
                      width: 30,
                      height: 30,
                      child: Center(
                        child: ShioriIcon(
                          item.icon!,
                          size: 15,
                          color: selected
                              ? colors.primary
                              : colors.mutedForeground,
                          strokeWidth: selected ? 1.9 : 1.65,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 11),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.labelLarge.copyWith(
                          color: selected ? colors.primary : colors.foreground,
                          fontWeight: selected
                              ? FontWeight.w600
                              : FontWeight.w500,
                        ),
                      ),
                      if (item.subtitle != null &&
                          item.subtitle!.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 1.5),
                        Text(
                          item.subtitle!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.bodySmall.copyWith(
                            color: colors.mutedForeground,
                            fontSize: 12,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (item.shortcut != null && item.shortcut!.isNotEmpty) ...<Widget>[
                  const SizedBox(width: 10),
                  ShioriKbd(keys: item.shortcut),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Opens [ShioriCommandPalette] as an upper-center spotlight overlay.
///
/// When an item is selected, pops the palette route first (returning the item
/// if [T] accepts [ShioriCommandItem]) and then invokes [ShioriCommandItem.onSelected].
Future<T?> showShioriCommandPalette<T>(
  BuildContext context, {
  required List<ShioriCommandItem> items,
  String placeholder = '搜索组件、主题或操作...',
  String emptyText = '未找到匹配项',
}) async {
  final isDark = context.colors.isDark;
  final reducedMotion = context.animationsDisabled;
  ShioriCommandItem? pickedItem;

  final result = await showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: '关闭命令面板',
    barrierColor: const Color(0x00000000),
    transitionDuration: reducedMotion
        ? Duration.zero
        : const Duration(milliseconds: 220),
    pageBuilder: (
      BuildContext dialogContext,
      Animation<double> animation,
      Animation<double> secondaryAnimation,
    ) {
      final mediaQuery = MediaQuery.maybeOf(dialogContext);
      final screenHeight = mediaQuery?.size.height ?? 800;
      final viewInsets = mediaQuery?.viewInsets ?? EdgeInsets.zero;
      final topOffset = math.max(24.0, math.min(screenHeight * 0.14, 112.0));
      final availableHeight = math.max(
        240.0,
        screenHeight - topOffset - viewInsets.bottom - 32.0,
      );

      return SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            18,
            topOffset,
            18,
            18 + viewInsets.bottom,
          ),
          child: Align(
            alignment: Alignment.topCenter,
            child: ShioriCommandPalette(
              items: items,
              placeholder: placeholder,
              emptyText: emptyText,
              maxHeight: math.min(460.0, availableHeight),
              onClose: () => Navigator.of(dialogContext).maybePop<T>(),
              onItemSelected: (ShioriCommandItem item) {
                pickedItem = item;
                if (item is T) {
                  Navigator.of(dialogContext).pop<T>(item as T);
                } else {
                  Navigator.of(dialogContext).pop<T>();
                }
              },
            ),
          ),
        ),
      );
    },
    transitionBuilder: (
      BuildContext dialogContext,
      Animation<double> animation,
      Animation<double> secondaryAnimation,
      Widget child,
    ) {
      final fade = CurvedAnimation(
        parent: animation,
        curve: ShioriEasing.standard,
        reverseCurve: ShioriEasing.standardAccelerate,
      );
      final scale = CurvedAnimation(
        parent: animation,
        curve: ShioriEasing.emphasizedDecelerate,
        reverseCurve: ShioriEasing.standardAccelerate,
      );
      return Stack(
        fit: StackFit.expand,
        children: <Widget>[
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: animation,
                builder: (BuildContext context, Widget? _) {
                  final t = ShioriEasing.standard
                      .transform(animation.value.clamp(0.0, 1.0))
                      .clamp(0.0, 1.0);
                  if (t <= 0.005) return const SizedBox.shrink();
                  final sigma = 5.0 * t;
                  final scrimAlpha = (isDark ? 0.56 : 0.28) * t;
                  final scrim = ColoredBox(
                    color: const Color(0xFF0A0B0E).withValues(alpha: scrimAlpha),
                  );
                  return BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
                    child: scrim,
                  );
                },
              ),
            ),
          ),
          FadeTransition(
            opacity: fade,
            child: ScaleTransition(
              alignment: const Alignment(0, -0.45),
              scale: Tween<double>(begin: 0.96, end: 1.0).animate(scale),
              child: child,
            ),
          ),
        ],
      );
    },
  );

  pickedItem?.onSelected?.call();
  return result;
}
