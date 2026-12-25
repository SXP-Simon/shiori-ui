import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:shiori_ui/shiori_ui.dart';

import 'showcase_data.dart';
import 'views/console_view.dart';
import 'views/garden_view.dart';
import 'views/hero_studio_view.dart';
import 'views/workbench_view.dart';

void main() {
  runApp(const ShioriShowcaseApp());
}

class _OpenCommandPaletteIntent extends Intent {
  const _OpenCommandPaletteIntent();
}

/// Flagship interactive showcase for `shiori_ui` (栞).
class ShioriShowcaseApp extends StatefulWidget {
  const ShioriShowcaseApp({super.key});

  @override
  State<ShioriShowcaseApp> createState() => _ShioriShowcaseAppState();
}

class _ShioriShowcaseAppState extends State<ShioriShowcaseApp> {
  ShioriThemePreset _preset = ShioriThemePreset.washi;
  Brightness _brightness = Brightness.light;
  Color _seedColor = ShowcaseData.seedSwatches.first.color;
  ShioriColorStyle _colorStyle = ShioriColorStyle.editorial;
  bool _useCustomSeed = false;
  bool _usePaperGrain = true;
  bool _useGlassChrome = true;
  Offset? _revealOrigin;
  int _selectedIndex = 0;

  ShioriThemeData _buildTheme() {
    if (_useCustomSeed) {
      return ShioriThemeData.fromSeed(
        seedColor: _seedColor,
        brightness: _brightness,
        style: _colorStyle,
        preset: _preset,
        usePaperGrain: _usePaperGrain,
        useGlassChrome: _useGlassChrome,
      );
    }
    return ShioriThemeData.fromPreset(
      _preset,
      brightness: _brightness,
      usePaperGrain: _usePaperGrain,
      useGlassChrome: _useGlassChrome,
    );
  }

  void _selectPreset(ShioriThemePreset preset, {Offset? origin}) {
    setState(() {
      _preset = preset;
      _useCustomSeed = false;
      _revealOrigin = origin;
    });
  }

  void _selectSeedColor(Color color, {Offset? origin}) {
    setState(() {
      _seedColor = color;
      _useCustomSeed = true;
      _revealOrigin = origin;
    });
  }

  void _selectColorStyle(ShioriColorStyle style) {
    setState(() {
      _colorStyle = style;
      _useCustomSeed = true;
      _revealOrigin = null;
    });
  }

  void _resetToPreset() {
    setState(() {
      _useCustomSeed = false;
      _revealOrigin = null;
    });
  }

  void _toggleBrightness(Offset? origin) {
    setState(() {
      _brightness = _brightness == Brightness.light
          ? Brightness.dark
          : Brightness.light;
      _revealOrigin = origin;
    });
  }

  void _togglePaperGrain(bool value) {
    setState(() {
      _usePaperGrain = value;
      _revealOrigin = null;
    });
  }

  void _toggleGlassChrome(bool value) {
    setState(() {
      _useGlassChrome = value;
      _revealOrigin = null;
    });
  }

  void _navigate(int index) {
    if (index == _selectedIndex) return;
    setState(() {
      _selectedIndex = index.clamp(0, 3);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = _buildTheme();
    return ShioriApp(
      title: '栞 Shiori UI · 现代文学感 Flutter 组件库',
      theme: theme,
      themeRevealOrigin: _revealOrigin,
      home: _ShowcaseHome(
        preset: _preset,
        brightness: _brightness,
        seedColor: _seedColor,
        colorStyle: _colorStyle,
        useCustomSeed: _useCustomSeed,
        usePaperGrain: _usePaperGrain,
        useGlassChrome: _useGlassChrome,
        selectedIndex: _selectedIndex,
        onSelectPreset: _selectPreset,
        onSelectSeedColor: _selectSeedColor,
        onSelectColorStyle: _selectColorStyle,
        onResetToPreset: _resetToPreset,
        onToggleBrightness: _toggleBrightness,
        onTogglePaperGrain: _togglePaperGrain,
        onToggleGlassChrome: _toggleGlassChrome,
        onNavigate: _navigate,
      ),
    );
  }
}

class _ShowcaseHome extends StatefulWidget {
  const _ShowcaseHome({
    required this.preset,
    required this.brightness,
    required this.seedColor,
    required this.colorStyle,
    required this.useCustomSeed,
    required this.usePaperGrain,
    required this.useGlassChrome,
    required this.selectedIndex,
    required this.onSelectPreset,
    required this.onSelectSeedColor,
    required this.onSelectColorStyle,
    required this.onResetToPreset,
    required this.onToggleBrightness,
    required this.onTogglePaperGrain,
    required this.onToggleGlassChrome,
    required this.onNavigate,
  });

  final ShioriThemePreset preset;
  final Brightness brightness;
  final Color seedColor;
  final ShioriColorStyle colorStyle;
  final bool useCustomSeed;
  final bool usePaperGrain;
  final bool useGlassChrome;
  final int selectedIndex;
  final void Function(ShioriThemePreset preset, {Offset? origin}) onSelectPreset;
  final void Function(Color color, {Offset? origin}) onSelectSeedColor;
  final ValueChanged<ShioriColorStyle> onSelectColorStyle;
  final VoidCallback onResetToPreset;
  final ValueChanged<Offset?> onToggleBrightness;
  final ValueChanged<bool> onTogglePaperGrain;
  final ValueChanged<bool> onToggleGlassChrome;
  final ValueChanged<int> onNavigate;

  @override
  State<_ShowcaseHome> createState() => _ShowcaseHomeState();
}

class _ShowcaseHomeState extends State<_ShowcaseHome> {
  final ScrollController _scrollController = ScrollController();

  static const List<ShioriNavItem> _navItems = <ShioriNavItem>[
    ShioriNavItem(label: '扉页', icon: ShioriIcons.sparkle),
    ShioriNavItem(label: '控制台', icon: ShioriIcons.chart),
    ShioriNavItem(label: '数字花园', icon: ShioriIcons.bookmark),
    ShioriNavItem(label: '组件工坊', icon: ShioriIcons.sliders),
  ];

  @override
  void didUpdateWidget(_ShowcaseHome oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedIndex != widget.selectedIndex &&
        _scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _openCommandPalette() {
    final items = <ShioriCommandItem>[
      ShioriCommandItem(
        id: 'nav-hero',
        group: '导航视图',
        title: '扉页 · 美学画廊',
        subtitle: '主视觉、6 套封面预设与材质调校',
        icon: ShioriIcons.sparkle,
        shortcut: const <String>['1'],
        keywords: const <String>['home', 'hero', 'gallery', 'cover', '扉页'],
        onSelected: () => widget.onNavigate(0),
      ),
      ShioriCommandItem(
        id: 'nav-console',
        group: '导航视图',
        title: '群聊日报 · 控制台',
        subtitle: 'KPI 曲线、占比条、管线追踪与群友画像',
        icon: ShioriIcons.chart,
        shortcut: const <String>['2'],
        keywords: const <String>['console', 'astrbot', 'chart', '控制台', '日报'],
        onSelected: () => widget.onNavigate(1),
      ),
      ShioriCommandItem(
        id: 'nav-garden',
        group: '导航视图',
        title: '数字花园 · 排版全景',
        subtitle: 'I–V 章节、五种批注、代码块、黑胶播放器与 FAQ',
        icon: ShioriIcons.bookmark,
        shortcut: const <String>['3'],
        keywords: const <String>['garden', 'blog', 'code', 'audio', '数字花园'],
        onSelected: () => widget.onNavigate(2),
      ),
      ShioriCommandItem(
        id: 'nav-workbench',
        group: '导航视图',
        title: '组件工坊 · 交互细节',
        subtitle: '物理滑块、按钮族、嵌套层级、毛玻璃与浮层',
        icon: ShioriIcons.sliders,
        shortcut: const <String>['4'],
        keywords: const <String>['workbench', 'prism', 'controls', '组件工坊'],
        onSelected: () => widget.onNavigate(3),
      ),
      ShioriCommandItem(
        id: 'toggle-brightness',
        group: '外观与材质',
        title: widget.brightness == Brightness.dark ? '切换至日间宣纸（昼）' : '切换至夜间墨色（夜）',
        subtitle: '触发圆形虹膜主题过渡',
        icon: widget.brightness == Brightness.dark
            ? ShioriIcons.sun
            : ShioriIcons.moon,
        keywords: const <String>['theme', 'dark', 'light', '昼', '夜'],
        onSelected: () => widget.onToggleBrightness(null),
      ),
      ShioriCommandItem(
        id: 'toggle-grain',
        group: '外观与材质',
        title: widget.usePaperGrain ? '关闭和纸纹理 (Paper Grain)' : '开启和纸纹理 (Paper Grain)',
        subtitle: '切换全局程序化宣纸纤维叠加层',
        icon: ShioriIcons.layers,
        keywords: const <String>['paper', 'grain', 'washi', '纹理'],
        onSelected: () {
          final next = !widget.usePaperGrain;
          widget.onTogglePaperGrain(next);
          ShioriToast.show(
            context,
            message: next ? '已开启和纸纤维纹理' : '已关闭和纸纤维纹理',
            tone: ShioriToastTone.info,
          );
        },
      ),
      ShioriCommandItem(
        id: 'toggle-glass',
        group: '外观与材质',
        title: widget.useGlassChrome ? '关闭光学毛玻璃 (Chrome Glass)' : '开启光学毛玻璃 (Chrome Glass)',
        subtitle: '切换顶栏、悬浮 Dock 与玻璃卡片折射',
        icon: ShioriIcons.eye,
        keywords: const <String>['glass', 'blur', 'frosted', '毛玻璃'],
        onSelected: () {
          final next = !widget.useGlassChrome;
          widget.onToggleGlassChrome(next);
          ShioriToast.show(
            context,
            message: next ? '已开启光学毛玻璃折射' : '已切换为不透明纸面模式',
            tone: ShioriToastTone.info,
          );
        },
      ),
      for (final preset in ShioriThemePreset.values)
        ShioriCommandItem(
          id: 'preset-${preset.name}',
          group: '封面预设',
          title: '切换封面 · ${preset.label}',
          subtitle: preset.subtitle,
          icon: ShioriIcons.palette,
          keywords: <String>[preset.name, preset.label, 'preset', 'theme'],
          onSelected: () {
            widget.onSelectPreset(preset);
            ShioriToast.show(
              context,
              message: '已切换至 ${preset.label}',
              tone: ShioriToastTone.success,
            );
          },
        ),
    ];

    showShioriCommandPalette<ShioriCommandItem>(context, items: items);
  }

  Widget _buildActiveView() {
    return switch (widget.selectedIndex) {
      0 => HeroStudioView(
        key: const ValueKey<int>(0),
        preset: widget.preset,
        seedColor: widget.seedColor,
        colorStyle: widget.colorStyle,
        useCustomSeed: widget.useCustomSeed,
        usePaperGrain: widget.usePaperGrain,
        useGlassChrome: widget.useGlassChrome,
        onSelectPreset: widget.onSelectPreset,
        onSelectSeedColor: widget.onSelectSeedColor,
        onSelectColorStyle: widget.onSelectColorStyle,
        onResetToPreset: widget.onResetToPreset,
        onTogglePaperGrain: widget.onTogglePaperGrain,
        onToggleGlassChrome: widget.onToggleGlassChrome,
        onNavigate: widget.onNavigate,
        onOpenPalette: _openCommandPalette,
      ),
      1 => const ConsoleView(key: ValueKey<int>(1)),
      2 => const GardenView(key: ValueKey<int>(2)),
      _ => WorkbenchView(
        key: const ValueKey<int>(3),
        usePaperGrain: widget.usePaperGrain,
        useGlassChrome: widget.useGlassChrome,
        onTogglePaperGrain: widget.onTogglePaperGrain,
        onToggleGlassChrome: widget.onToggleGlassChrome,
        onOpenPalette: _openCommandPalette,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isCompact = screenWidth < 640;
    final mediaPadding = MediaQuery.paddingOf(context);
    final colors = context.colors;

    final brand = MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => widget.onNavigate(0),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            DecoratedBox(
              decoration: ShapeDecoration(
                color: colors.card,
                shape: ShioriShape.xs(
                  side: BorderSide(
                    color: colors.secondary.withValues(alpha: 0.45),
                    width: 1,
                  ),
                ),
                shadows: ShioriShadows.card(colors),
              ),
              child: SizedBox.square(
                dimension: 30,
                child: Center(
                  child: Text(
                    '栞',
                    style: context.shioriText.titleSmall.copyWith(
                      fontFamily: context.shioriText.displayLarge.fontFamily,
                      fontFamilyFallback:
                          context.shioriText.displayLarge.fontFamilyFallback,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      height: 1.0,
                      color: colors.foreground,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 9),
            Text(
              'Shiori UI',
              style: context.shioriText.headlineSmall.copyWith(
                fontSize: 16.5,
                letterSpacing: -0.2,
                color: colors.foreground,
              ),
            ),
            if (screenWidth >= 460) ...<Widget>[
              const SizedBox(width: 8),
              const ShioriBadge(
                label: 'v0.1',
                tone: ShioriBadgeTone.neutral,
                compact: true,
              ),
            ],
          ],
        ),
      ),
    );

    final paletteAction = isCompact
        ? ShioriIconButton(
            icon: ShioriIcons.search,
            size: ShioriButtonSize.sm,
            variant: ShioriButtonVariant.outline,
            tooltip: '打开命令面板',
            onPressed: _openCommandPalette,
          )
        : ShioriPressSurface(
            onPressed: _openCommandPalette,
            borderRadius: ShioriRadius.full,
            borderSide: BorderSide(
              color: colors.border.withValues(alpha: 0.9),
              width: 0.9,
            ),
            fill: colors.card.withValues(alpha: colors.isDark ? 0.55 : 0.78),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            semanticLabel: '打开命令面板',
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                ShioriIcon(
                  ShioriIcons.search,
                  size: 13.5,
                  color: colors.mutedForeground,
                ),
                const SizedBox(width: 6),
                Text(
                  '搜索',
                  style: context.shioriText.labelSmall.copyWith(
                    color: colors.mutedForeground,
                  ),
                ),
                const SizedBox(width: 8),
                ShioriKbd(keys: const <String>['⌘', 'K'], compact: true),
              ],
            ),
          );

    return Shortcuts(
      shortcuts: const <ShortcutActivator, Intent>{
        SingleActivator(LogicalKeyboardKey.keyK, control: true):
            _OpenCommandPaletteIntent(),
        SingleActivator(LogicalKeyboardKey.keyK, meta: true):
            _OpenCommandPaletteIntent(),
      },
      child: Actions(
        actions: <Type, Action<Intent>>{
          _OpenCommandPaletteIntent: CallbackAction<_OpenCommandPaletteIntent>(
            onInvoke: (_) {
              _openCommandPalette();
              return null;
            },
          ),
        },
        child: Focus(
          autofocus: true,
          child: ShioriScaffold(
            dotGrid: true,
            appBar: ShioriAppBar(
              brand: brand,
              items: _navItems,
              selectedIndex: widget.selectedIndex,
              onItemSelected: widget.onNavigate,
              actions: <Widget>[paletteAction],
              showThemeToggle: true,
              isDark: widget.brightness == Brightness.dark,
              onThemeToggle: (Offset origin) => widget.onToggleBrightness(origin),
            ),
            bottomDock: isCompact
                ? ShioriNavigationDock(
                    items: _navItems,
                    selectedIndex: widget.selectedIndex,
                    onSelected: widget.onNavigate,
                  )
                : null,
            body: Builder(
              builder: (BuildContext bodyContext) {
                final bodyPad = MediaQuery.paddingOf(bodyContext);
                final horizontal = isCompact ? 16.0 : (screenWidth < 1000 ? 24.0 : 32.0);
                return SingleChildScrollView(
                  controller: _scrollController,
                  padding: EdgeInsets.fromLTRB(
                    horizontal,
                    bodyPad.top + (isCompact ? 20 : 34),
                    horizontal,
                    (isCompact ? bodyPad.bottom : mediaPadding.bottom) + 48,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1200),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          AnimatedSwitcher(
                            duration: bodyContext.motionDuration(
                              const Duration(milliseconds: 240),
                            ),
                            switchInCurve: ShioriEasing.emphasizedDecelerate,
                            switchOutCurve: ShioriEasing.standardAccelerate,
                            layoutBuilder: (
                              Widget? currentChild,
                              List<Widget> previousChildren,
                            ) {
                              return Stack(
                                alignment: Alignment.topCenter,
                                children: <Widget>[
                                  ...previousChildren,
                                  ?currentChild,
                                ],
                              );
                            },
                            child: _buildActiveView(),
                          ),
                          const SizedBox(height: 56),
                          _ShowcaseColophon(
                            preset: widget.preset,
                            onNavigate: widget.onNavigate,
                            onOpenPalette: _openCommandPalette,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _ShowcaseColophon extends StatelessWidget {
  const _ShowcaseColophon({
    required this.preset,
    required this.onNavigate,
    required this.onOpenPalette,
  });

  final ShioriThemePreset preset;
  final ValueChanged<int> onNavigate;
  final VoidCallback onOpenPalette;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.shioriText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: <Color>[
                colors.border.withValues(alpha: 0.0),
                colors.border,
                colors.border.withValues(alpha: 0.0),
              ],
            ),
          ),
          child: const SizedBox(height: 1),
        ),
        const SizedBox(height: 22),
        Wrap(
          spacing: 16,
          runSpacing: 12,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const ShioriStampBadge(label: '栞', compact: true, angle: -0.05),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    'Shiori UI v0.1 · 当前封面：${preset.label} · 零 Material 依赖',
                    style: text.bodySmall.copyWith(color: colors.faintForeground),
                  ),
                ),
              ],
            ),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: <Widget>[
                ShioriButton(
                  label: '扉页',
                  size: ShioriButtonSize.sm,
                  variant: ShioriButtonVariant.ghost,
                  onPressed: () => onNavigate(0),
                ),
                ShioriButton(
                  label: '控制台',
                  size: ShioriButtonSize.sm,
                  variant: ShioriButtonVariant.ghost,
                  onPressed: () => onNavigate(1),
                ),
                ShioriButton(
                  label: '数字花园',
                  size: ShioriButtonSize.sm,
                  variant: ShioriButtonVariant.ghost,
                  onPressed: () => onNavigate(2),
                ),
                ShioriButton(
                  label: '组件工坊',
                  size: ShioriButtonSize.sm,
                  variant: ShioriButtonVariant.ghost,
                  onPressed: () => onNavigate(3),
                ),
                ShioriButton(
                  label: '⌘K 面板',
                  size: ShioriButtonSize.sm,
                  variant: ShioriButtonVariant.ghost,
                  onPressed: onOpenPalette,
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
