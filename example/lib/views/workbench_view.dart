import 'package:flutter/widgets.dart';
import 'package:shiori_ui/shiori_ui.dart';

/// View 3 — `组件工坊 · 交互细节` (prism_ui-inspired tactile lab showcasing
/// physics controls, buttons, chips, badges, inputs, surface pyramid, glass
/// refraction, grouped lists, overlays, and feedback states).
class WorkbenchView extends StatefulWidget {
  const WorkbenchView({
    super.key,
    required this.usePaperGrain,
    required this.useGlassChrome,
    required this.onTogglePaperGrain,
    required this.onToggleGlassChrome,
    required this.onOpenPalette,
  });

  final bool usePaperGrain;
  final bool useGlassChrome;
  final ValueChanged<bool> onTogglePaperGrain;
  final ValueChanged<bool> onToggleGlassChrome;
  final VoidCallback onOpenPalette;

  @override
  State<WorkbenchView> createState() => _WorkbenchViewState();
}

class _WorkbenchViewState extends State<WorkbenchView> {
  String _segment3 = 'read';
  String _segment4 = 'spring';
  bool _switchA = true;
  bool _switchB = false;
  bool _checkA = true;
  bool? _tristateCheck;
  String _paperMode = 'washi';
  double _sliderContinuous = 0.68;
  double _glassBlur = 16.0;

  bool _buttonsLoading = false;
  String _connectedValue = 'week';

  final Set<String> _selectedTags = <String>{'弹簧物理', '和纸纹理'};
  final List<String> _deletableChips = <String>['可移除标签', '超椭圆', '零依赖'];

  final TextEditingController _nameController = TextEditingController(
    text: '栞 Shiori',
  );
  final TextEditingController _searchController = TextEditingController();

  bool _listNotif = true;
  bool _showSkeleton = false;

  @override
  void dispose() {
    _nameController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _openDemoDialog() {
    showShioriDialog<void>(
      context,
      builder: (BuildContext dialogContext) {
        return ShioriDialog(
          icon: ShioriIcons.sparkle,
          title: '纸面模态对话框',
          subtitle: '连续超椭圆圆角边框配合模糊背幕与弹性缩放进场。',
          content: const Text(
            '对话框自动建立 ShioriSurfaceLevel.card 作用域，确保内部嵌套卡片与输入框在明暗模式下都具备清晰的层级对比。',
          ),
          actions: <Widget>[
            ShioriButton(
              label: '取消',
              variant: ShioriButtonVariant.ghost,
              onPressed: () => Navigator.of(dialogContext).maybePop(),
            ),
            ShioriButton(
              label: '确认',
              variant: ShioriButtonVariant.primary,
              onPressed: () {
                Navigator.of(dialogContext).maybePop();
                ShioriToast.show(
                  context,
                  message: '已确认对话框操作',
                  tone: ShioriToastTone.success,
                );
              },
            ),
          ],
        );
      },
    );
  }

  void _openDemoBottomSheet() {
    showShioriBottomSheet<void>(
      context,
      title: '可拖拽底部面板',
      builder: (BuildContext sheetContext) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              ShioriListSection(
                children: <Widget>[
                  ShioriListRow(
                    leading: const ShioriIcon(ShioriIcons.palette, size: 17),
                    title: '按住顶部胶囊向下轻拖',
                    subtitle: '超过阈值或带着速度下滑即可自然回弹收起',
                    showChevron: true,
                    onTap: () => Navigator.of(sheetContext).maybePop(),
                  ),
                  ShioriListRow(
                    leading: const ShioriIcon(ShioriIcons.layers, size: 17),
                    title: '表面层级自动继承',
                    subtitle: '内部列表自动从 card 抬升到 block',
                    onTap: () => Navigator.of(sheetContext).maybePop(),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ShioriButton(
                label: '关闭面板',
                variant: ShioriButtonVariant.editorial,
                expanded: true,
                onPressed: () => Navigator.of(sheetContext).maybePop(),
              ),
            ],
          ),
        );
      },
    );
  }

  void _openDemoSideSheet() {
    showShioriSideSheet<void>(
      context,
      title: '侧边阅读抽屉',
      subtitle: '适用于完整报表、文档批注或详情检视',
      builder: (BuildContext sheetContext) {
        final colors = sheetContext.colors;
        final text = sheetContext.shioriText;
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              ShioriSurface(
                level: ShioriSurfaceLevel.block,
                borderRadius: ShioriRadius.md,
                padding: const EdgeInsets.all(18),
                child: Text(
                  '侧边抽屉在宽屏下保持舒适的 560px 阅读宽度，在窄屏下自动收缩为视口的 94%，不会出现任何横向溢出。',
                  style: text.bodyMedium.copyWith(
                    color: colors.mutedForeground,
                    height: 1.7,
                  ),
                ),
              ),
              const Spacer(),
              ShioriButton(
                label: '收起抽屉',
                variant: ShioriButtonVariant.primary,
                expanded: true,
                onPressed: () => Navigator.of(sheetContext).maybePop(),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.shioriText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const ShioriSectionHeader(
          index: '01',
          title: '组件工坊与交互细节',
          subtitle: '以 prism_ui 触感标准打磨的弹簧分段控件、水滴开关、按钮家族、嵌套层级与光学毛玻璃。',
        ),
        const SizedBox(height: 20),

        // A. Segmented Controls
        ShioriCard(
          padding: const EdgeInsets.all(22),
          header: Row(
            children: <Widget>[
              ShioriIcon(ShioriIcons.sliders, size: 16, color: colors.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '速度耦合弹簧分段控件 (ShioriSegmentedControl)',
                  style: text.titleSmall.copyWith(color: colors.foreground),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                '试试点击或拖拽滑块体验弹簧形变：加速度越大，水滴滑块越会横向拉伸并保持面积守恒。',
                style: text.bodySmall.copyWith(color: colors.mutedForeground),
              ),
              const SizedBox(height: 16),
              LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  final wide = constraints.maxWidth >= 780;
                  final seg3 = ShioriSegmentedControl<String>(
                    expand: !wide,
                    value: _segment3,
                    onChanged: (String v) => setState(() => _segment3 = v),
                    segments: const <ShioriSegment<String>>[
                      ShioriSegment<String>(
                        value: 'read',
                        label: '阅读',
                        icon: ShioriIcons.fileText,
                      ),
                      ShioriSegment<String>(
                        value: 'write',
                        label: '书写',
                        icon: ShioriIcons.code,
                      ),
                      ShioriSegment<String>(
                        value: 'preview',
                        label: '预览',
                        icon: ShioriIcons.eye,
                      ),
                    ],
                  );
                  final seg4 = ShioriSegmentedControl<String>(
                    expand: !wide,
                    value: _segment4,
                    onChanged: (String v) => setState(() => _segment4 = v),
                    segments: const <ShioriSegment<String>>[
                      ShioriSegment<String>(value: 'spring', label: '弹簧'),
                      ShioriSegment<String>(value: 'droplet', label: '水滴'),
                      ShioriSegment<String>(value: 'snappy', label: '利落'),
                      ShioriSegment<String>(value: 'gentle', label: '柔和'),
                    ],
                  );

                  if (wide) {
                    return Wrap(
                      spacing: 18,
                      runSpacing: 14,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[seg3, seg4],
                    );
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      seg3,
                      const SizedBox(height: 12),
                      seg4,
                    ],
                  );
                },
              ),
            ],
          ),
        ),

        const SizedBox(height: 18),

        // A2. Switches, Checkboxes, Radios & Sliders
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final wide = constraints.maxWidth >= 820;

            final selectionCard = ShioriCard(
              padding: const EdgeInsets.all(22),
              header: Text(
                '水滴开关 · 勾选 · 单选',
                style: text.titleSmall.copyWith(color: colors.foreground),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Wrap(
                    spacing: 22,
                    runSpacing: 14,
                    children: <Widget>[
                      _LabeledSwitch(
                        label: '实时毛玻璃',
                        value: _switchA,
                        onChanged: (bool v) => setState(() => _switchA = v),
                      ),
                      _LabeledSwitch(
                        label: '夜间静音',
                        value: _switchB,
                        onChanged: (bool v) => setState(() => _switchB = v),
                      ),
                      const _LabeledSwitch(
                        label: '禁用示例',
                        value: true,
                        enabled: false,
                        onChanged: null,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.border.withValues(alpha: 0.65),
                    ),
                    child: const SizedBox(width: double.infinity, height: 0.75),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 24,
                    runSpacing: 10,
                    children: <Widget>[
                      ShioriCheckbox(
                        value: _checkA,
                        label: 'PathMetric 描边勾',
                        description: '勾选时按路径顺序书写',
                        onChanged: (bool? v) =>
                            setState(() => _checkA = v ?? false),
                      ),
                      ShioriCheckbox(
                        tristate: true,
                        value: _tristateCheck,
                        label: '三态复选 (${_tristateCheck == null ? "半选" : (_tristateCheck! ? "是" : "否")})',
                        description: '点击循环 false → true → null',
                        onChanged: (bool? v) =>
                            setState(() => _tristateCheck = v),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 20,
                    runSpacing: 8,
                    children: <Widget>[
                      ShioriRadio<String>(
                        value: 'washi',
                        groupValue: _paperMode,
                        label: '宣纸纹理',
                        onChanged: (String? v) =>
                            setState(() => _paperMode = v ?? 'washi'),
                      ),
                      ShioriRadio<String>(
                        value: 'grid',
                        groupValue: _paperMode,
                        label: '方格手账',
                        onChanged: (String? v) =>
                            setState(() => _paperMode = v ?? 'grid'),
                      ),
                      ShioriRadio<String>(
                        value: 'blank',
                        groupValue: _paperMode,
                        label: '纯白留白',
                        onChanged: (String? v) =>
                            setState(() => _paperMode = v ?? 'blank'),
                      ),
                    ],
                  ),
                ],
              ),
            );

            final sliderCard = ShioriCard(
              padding: const EdgeInsets.all(22),
              header: Text(
                '连续与分档滑块 (拖拽显示玻璃数值胶囊)',
                style: text.titleSmall.copyWith(color: colors.foreground),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          '进度与圆角张力',
                          style: text.labelMedium.copyWith(
                            color: colors.mutedForeground,
                          ),
                        ),
                      ),
                      Text(
                        '${(_sliderContinuous * 100).round()}%',
                        style: text.monoSmall.copyWith(
                          color: colors.foreground,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ShioriSlider(
                    value: _sliderContinuous,
                    min: 0,
                    max: 1,
                    labelBuilder: (double v) => '${(v * 100).round()}%',
                    onChanged: (double v) =>
                        setState(() => _sliderContinuous = v),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          '毛玻璃实时模糊半径（同步下方折射卡片）',
                          style: text.labelMedium.copyWith(
                            color: colors.mutedForeground,
                          ),
                        ),
                      ),
                      Text(
                        '${_glassBlur.round()} px',
                        style: text.monoSmall.copyWith(
                          color: colors.foreground,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ShioriSlider(
                    value: _glassBlur,
                    min: 4,
                    max: 28,
                    divisions: 4,
                    labelBuilder: (double v) => '${v.round()} px',
                    onChanged: (double v) => setState(() => _glassBlur = v),
                  ),
                  const SizedBox(height: 14),
                  ShioriProgressBar(
                    value: _sliderContinuous,
                    label: '实时联动进度条',
                    showPercentage: true,
                    color: colors.secondary,
                  ),
                ],
              ),
            );

            if (wide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(child: selectionCard),
                  const SizedBox(width: 16),
                  Expanded(child: sliderCard),
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                selectionCard,
                const SizedBox(height: 16),
                sliderCard,
              ],
            );
          },
        ),

        const SizedBox(height: 44),

        // B. Button Family
        const ShioriSectionHeader(
          index: '02',
          title: '按钮体系与连接按钮组',
          subtitle: '全部 7 种视觉变体、3 种尺寸、加载态指示器与内角收紧的 ShioriConnectedButtonGroup。',
        ),
        const SizedBox(height: 18),
        ShioriCard(
          padding: const EdgeInsets.all(22),
          header: Wrap(
            spacing: 12,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              Text(
                '7 种变体 × 3 种尺寸',
                style: text.titleSmall.copyWith(color: colors.foreground),
              ),
              _LabeledSwitch(
                label: '切换加载态',
                value: _buttonsLoading,
                onChanged: (bool v) => setState(() => _buttonsLoading = v),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: <Widget>[
                  ShioriButton(
                    label: 'Primary',
                    variant: ShioriButtonVariant.primary,
                    loading: _buttonsLoading,
                    leadingIcon: ShioriIcons.sparkle,
                    onPressed: () => ShioriToast.show(
                      context,
                      message: 'Primary 按钮触发',
                    ),
                  ),
                  ShioriButton(
                    label: 'Secondary',
                    variant: ShioriButtonVariant.secondary,
                    loading: _buttonsLoading,
                    onPressed: () => ShioriToast.show(
                      context,
                      message: 'Secondary 按钮触发',
                      tone: ShioriToastTone.neutral,
                    ),
                  ),
                  ShioriButton(
                    label: 'Editorial',
                    variant: ShioriButtonVariant.editorial,
                    loading: _buttonsLoading,
                    trailingIcon: ShioriIcons.arrowRight,
                    onPressed: () {},
                  ),
                  ShioriButton(
                    label: 'Outline',
                    variant: ShioriButtonVariant.outline,
                    loading: _buttonsLoading,
                    onPressed: () {},
                  ),
                  ShioriButton(
                    label: 'Ghost',
                    variant: ShioriButtonVariant.ghost,
                    loading: _buttonsLoading,
                    onPressed: () {},
                  ),
                  ShioriButton(
                    label: 'Destructive',
                    variant: ShioriButtonVariant.destructive,
                    loading: _buttonsLoading,
                    onPressed: () => ShioriToast.show(
                      context,
                      message: '危险操作已模拟',
                      tone: ShioriToastTone.error,
                    ),
                  ),
                  ShioriButton(
                    label: 'Glass',
                    variant: ShioriButtonVariant.glass,
                    loading: _buttonsLoading,
                    onPressed: () {},
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Wrap(
                spacing: 12,
                runSpacing: 10,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  ShioriButton(
                    label: '小号 sm',
                    size: ShioriButtonSize.sm,
                    variant: ShioriButtonVariant.outline,
                    onPressed: () {},
                  ),
                  ShioriButton(
                    label: '标准 md',
                    size: ShioriButtonSize.md,
                    variant: ShioriButtonVariant.outline,
                    onPressed: () {},
                  ),
                  ShioriButton(
                    label: '大号 lg',
                    size: ShioriButtonSize.lg,
                    variant: ShioriButtonVariant.outline,
                    onPressed: () {},
                  ),
                  const ShioriButton(
                    label: '已禁用',
                    enabled: false,
                    variant: ShioriButtonVariant.primary,
                    onPressed: null,
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  ShioriIconButton(
                    icon: ShioriIcons.bookmark,
                    selected: true,
                    tooltip: '已收藏',
                    onPressed: () {},
                  ),
                  ShioriIconButton(
                    icon: ShioriIcons.sparkle,
                    variant: ShioriButtonVariant.editorial,
                    badgeCount: 12,
                    tooltip: '12 条新灵感',
                    onPressed: () => ShioriToast.show(
                      context,
                      message: '打开 12 条新灵感',
                      tone: ShioriToastTone.info,
                    ),
                  ),
                  ShioriIconButton(
                    icon: ShioriIcons.palette,
                    variant: ShioriButtonVariant.glass,
                    tooltip: '玻璃图标按钮',
                    onPressed: () {},
                  ),
                  ShioriConnectedButtonGroup<String>(
                    value: _connectedValue,
                    onChanged: (String v) =>
                        setState(() => _connectedValue = v),
                    items: const <ShioriConnectedButtonItem<String>>[
                      ShioriConnectedButtonItem<String>(value: 'day', label: '日'),
                      ShioriConnectedButtonItem<String>(value: 'week', label: '周'),
                      ShioriConnectedButtonItem<String>(value: 'month', label: '月'),
                      ShioriConnectedButtonItem<String>(value: 'year', label: '年'),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 44),

        // C. Chips, Badges, Kbd & Text Fields
        const ShioriSectionHeader(
          index: '03',
          title: '标签、徽章、键帽与输入场',
          subtitle: '零 Material 的纯 EditableText 输入体验、7 种语义徽章与机械键帽斜边质感。',
        ),
        const SizedBox(height: 18),
        ShioriCard(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  for (final tag in const <String>['弹簧物理', '和纸纹理', '文学排版', '毛玻璃'])
                    ShioriChip(
                      label: tag,
                      selected: _selectedTags.contains(tag),
                      onSelected: (bool sel) {
                        setState(() {
                          if (sel) {
                            _selectedTags.add(tag);
                          } else {
                            _selectedTags.remove(tag);
                          }
                        });
                      },
                    ),
                  for (final chip in _deletableChips)
                    ShioriChip(
                      label: chip,
                      onDeleted: () {
                        setState(() => _deletableChips.remove(chip));
                      },
                    ),
                  if (_deletableChips.length < 3)
                    ShioriButton(
                      label: '恢复标签',
                      size: ShioriButtonSize.sm,
                      variant: ShioriButtonVariant.ghost,
                      leadingIcon: ShioriIcons.refresh,
                      onPressed: () {
                        setState(() {
                          _deletableChips
                            ..clear()
                            ..addAll(const <String>['可移除标签', '超椭圆', '零依赖']);
                        });
                      },
                    ),
                ],
              ),
              const SizedBox(height: 18),
              const Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  ShioriBadge(label: 'Neutral', tone: ShioriBadgeTone.neutral),
                  ShioriBadge(label: 'Primary', tone: ShioriBadgeTone.primary),
                  ShioriBadge(
                    label: 'Secondary',
                    tone: ShioriBadgeTone.secondary,
                  ),
                  ShioriBadge(label: 'Info', tone: ShioriBadgeTone.info, dot: true),
                  ShioriBadge(
                    label: 'Success',
                    tone: ShioriBadgeTone.success,
                    icon: ShioriIcons.check,
                  ),
                  ShioriBadge(
                    label: 'Warning',
                    tone: ShioriBadgeTone.warning,
                    outlined: true,
                  ),
                  ShioriBadge(
                    label: 'Destructive',
                    tone: ShioriBadgeTone.destructive,
                    outlined: true,
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Wrap(
                spacing: 14,
                runSpacing: 10,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  ShioriKbd(keys: const <String>['⌘', 'K']),
                  ShioriKbd(keys: const <String>['Ctrl', 'Shift', 'P']),
                  ShioriKbd(keys: const <String>['↑', '↓', '↵']),
                  const ShioriKbd(label: 'ESC'),
                ],
              ),
              const SizedBox(height: 22),
              LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  final wide = constraints.maxWidth >= 780;
                  final fields = <Widget>[
                    ShioriTextField(
                      controller: _nameController,
                      label: '刊物署名',
                      hintText: '输入署名…',
                      helperText: '支持一键清空与连续超椭圆聚焦光环',
                      showClearButton: true,
                    ),
                    const ShioriTextField(
                      label: '校验状态示例',
                      hintText: '请输入有效的邮箱地址',
                      errorText: '格式似乎不正确，请检查 @ 符号',
                    ),
                    ShioriSearchField(
                      controller: _searchController,
                      hintText: '搜索组件、色板或章节…',
                      shortcutHint: const <String>['⌘', 'K'],
                      onSubmitted: (String value) {
                        if (value.trim().isNotEmpty) {
                          ShioriToast.show(
                            context,
                            message: '搜索：$value',
                            tone: ShioriToastTone.info,
                          );
                        }
                      },
                    ),
                  ];

                  if (wide) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(child: fields[0]),
                        const SizedBox(width: 14),
                        Expanded(child: fields[1]),
                        const SizedBox(width: 14),
                        Expanded(child: fields[2]),
                      ],
                    );
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      fields[0],
                      const SizedBox(height: 14),
                      fields[1],
                      const SizedBox(height: 14),
                      fields[2],
                    ],
                  );
                },
              ),
            ],
          ),
        ),

        const SizedBox(height: 44),

        // D. Nested Surface Pyramid & Optical Glass Refraction
        const ShioriSectionHeader(
          index: '04',
          title: '嵌套纸面层级与光学毛玻璃',
          subtitle: '左侧展示 page → card → block → inset 自动步进亮度；右侧展示实时模糊折射与斜向高光边。',
        ),
        const SizedBox(height: 18),
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final wide = constraints.maxWidth >= 880;
            const pyramid = _SurfacePyramidInspector();
            final glassLab = _GlassRefractionShowcase(blur: _glassBlur);

            if (wide) {
              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    const Expanded(child: pyramid),
                    const SizedBox(width: 16),
                    Expanded(child: glassLab),
                  ],
                ),
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                pyramid,
                const SizedBox(height: 16),
                glassLab,
              ],
            );
          },
        ),

        const SizedBox(height: 44),

        // E. Grouped List Section
        const ShioriSectionHeader(
          index: '05',
          title: '内嵌分组列表',
          subtitle: '外角保持柔和超椭圆、内角自动贴合，配合缩进细线分隔的设置列表风格。',
        ),
        const SizedBox(height: 18),
        ShioriListSection(
          header: '展厅偏好设置',
          footer: '修改「和纸纹理」与「光学毛玻璃」将即时作用于整个应用外壳。',
          children: <Widget>[
            ShioriListRow(
              leading: const ShioriIcon(ShioriIcons.layers, size: 17),
              title: '和纸纤维纹理',
              subtitle: '在底层背景叠加 96×96 无缝宣纸噪点',
              trailing: ShioriSwitch(
                value: widget.usePaperGrain,
                onChanged: widget.onTogglePaperGrain,
              ),
            ),
            ShioriListRow(
              leading: const ShioriIcon(ShioriIcons.eye, size: 17),
              title: '光学毛玻璃',
              subtitle: '影响顶栏、悬浮 Dock 与玻璃折射卡片',
              trailing: ShioriSwitch(
                value: widget.useGlassChrome,
                onChanged: widget.onToggleGlassChrome,
              ),
            ),
            ShioriListRow(
              leading: const ShioriIcon(ShioriIcons.sparkle, size: 17),
              title: '分析完成浮窗提醒',
              subtitle: '模拟管线执行完毕后推送提示条',
              trailing: ShioriSwitch(
                value: _listNotif,
                onChanged: (bool v) => setState(() => _listNotif = v),
              ),
            ),
            ShioriListRow(
              leading: const ShioriIcon(ShioriIcons.command, size: 17),
              title: '快速命令面板',
              subtitle: '随时按 ⌘K 或 Ctrl+K 呼出',
              trailing: ShioriKbd(keys: const <String>['⌘', 'K'], compact: true),
              showChevron: true,
              onTap: widget.onOpenPalette,
            ),
            ShioriListRow(
              leading: const ShioriIcon(ShioriIcons.shieldAlert, size: 17),
              title: '清空本地演示缓存',
              subtitle: '此操作仅在展厅内弹出提示',
              destructive: true,
              onTap: () => ShioriToast.show(
                context,
                message: '已清理演示缓存（不会影响你的代码）',
                tone: ShioriToastTone.warning,
              ),
            ),
          ],
        ),

        const SizedBox(height: 44),

        // F. Overlays & Feedback States
        const ShioriSectionHeader(
          index: '06',
          title: '浮层系统与状态反馈',
          subtitle: '带三角指针的气泡菜单、模态框、抽屉、命令面板、浮窗提示以及加载/骨架/空状态。',
        ),
        const SizedBox(height: 18),
        ShioriCard(
          padding: const EdgeInsets.all(22),
          header: Text(
            '浮层触发器 (Overlays)',
            style: text.titleSmall.copyWith(color: colors.foreground),
          ),
          child: Wrap(
            spacing: 10,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              ShioriPopoverButton(
                items: <ShioriPopoverItem>[
                  ShioriPopoverItem(
                    label: '复制当前主题名',
                    icon: ShioriIcons.copy,
                    shortcut: '⌘C',
                    onSelected: () => ShioriToast.show(
                      context,
                      message: '已复制主题信息',
                      tone: ShioriToastTone.success,
                    ),
                  ),
                  ShioriPopoverItem(
                    label: '打开命令面板',
                    icon: ShioriIcons.search,
                    shortcut: '⌘K',
                    onSelected: widget.onOpenPalette,
                  ),
                  ShioriPopoverItem(
                    label: '重置演示状态',
                    icon: ShioriIcons.refresh,
                    destructive: true,
                    onSelected: () => ShioriToast.show(
                      context,
                      message: '演示状态已刷新',
                      tone: ShioriToastTone.warning,
                    ),
                  ),
                ],
                anchorBuilder: (
                  BuildContext ctx,
                  bool isOpen,
                  VoidCallback toggle,
                ) {
                  return ShioriButton(
                    label: isOpen ? '收起气泡菜单' : '气泡菜单 Popover',
                    variant: ShioriButtonVariant.editorial,
                    trailingIcon: ShioriIcons.chevronDown,
                    onPressed: toggle,
                  );
                },
              ),
              ShioriButton(
                label: '对话框 Dialog',
                variant: ShioriButtonVariant.outline,
                onPressed: _openDemoDialog,
              ),
              ShioriButton(
                label: '底部面板 Sheet',
                variant: ShioriButtonVariant.outline,
                onPressed: _openDemoBottomSheet,
              ),
              ShioriButton(
                label: '侧边抽屉 Drawer',
                variant: ShioriButtonVariant.outline,
                onPressed: _openDemoSideSheet,
              ),
              ShioriButton(
                label: '命令面板 ⌘K',
                variant: ShioriButtonVariant.primary,
                leadingIcon: ShioriIcons.command,
                onPressed: widget.onOpenPalette,
              ),
              ShioriButton(
                label: '成功 Toast',
                size: ShioriButtonSize.sm,
                variant: ShioriButtonVariant.ghost,
                onPressed: () => ShioriToast.show(
                  context,
                  message: '纸墨已就绪 · 操作成功',
                  tone: ShioriToastTone.success,
                ),
              ),
              ShioriButton(
                label: '提示 Toast',
                size: ShioriButtonSize.sm,
                variant: ShioriButtonVariant.ghost,
                onPressed: () => ShioriToast.show(
                  context,
                  message: '按下 ⌘K 可快速检索全站组件',
                  tone: ShioriToastTone.info,
                ),
              ),
              ShioriButton(
                label: '警告 Toast',
                size: ShioriButtonSize.sm,
                variant: ShioriButtonVariant.ghost,
                onPressed: () => ShioriToast.show(
                  context,
                  message: '毛玻璃半径越高，渲染开销越大',
                  tone: ShioriToastTone.warning,
                ),
              ),
              ShioriButton(
                label: '错误 Toast',
                size: ShioriButtonSize.sm,
                variant: ShioriButtonVariant.ghost,
                onPressed: () => ShioriToast.show(
                  context,
                  message: '这是一条模拟错误通知',
                  tone: ShioriToastTone.error,
                ),
              ),
              const ShioriTooltip(
                message: '这是一个基于 Overlay 的编辑感悬浮提示气泡',
                child: ShioriBadge(
                  label: '悬停或长按查看 Tooltip',
                  icon: ShioriIcons.info,
                  tone: ShioriBadgeTone.info,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Loading, Skeleton & Empty State
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final wide = constraints.maxWidth >= 820;

            final loadingCard = ShioriCard(
              padding: const EdgeInsets.all(22),
              header: Wrap(
                spacing: 12,
                runSpacing: 8,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  Text(
                    '加载 · 骨架屏 · 进度条',
                    style: text.titleSmall.copyWith(color: colors.foreground),
                  ),
                  _LabeledSwitch(
                    label: '骨架屏预览',
                    value: _showSkeleton,
                    onChanged: (bool v) => setState(() => _showSkeleton = v),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  if (_showSkeleton) ...<Widget>[
                    const ShioriSkeleton(height: 18, width: 180),
                    const SizedBox(height: 10),
                    const ShioriSkeleton(height: 14),
                    const SizedBox(height: 8),
                    const ShioriSkeleton(height: 14, width: 240),
                    const SizedBox(height: 16),
                    const Row(
                      children: <Widget>[
                        ShioriSkeleton(
                          width: 42,
                          height: 42,
                          borderRadius: ShioriRadius.full,
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              ShioriSkeleton(height: 13, width: 120),
                              SizedBox(height: 6),
                              ShioriSkeleton(height: 11, width: 200),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ] else ...<Widget>[
                    Row(
                      children: <Widget>[
                        const ShioriLoading(size: 28, label: '研墨中'),
                        const SizedBox(width: 28),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              const ShioriProgressBar(
                                value: 0.72,
                                label: '章节排版索引',
                                showPercentage: true,
                              ),
                              const SizedBox(height: 12),
                              ShioriProgressBar(
                                value: _sliderContinuous,
                                label: '与上方滑块实时同步',
                                showPercentage: true,
                                color: colors.success,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            );

            final emptyCard = ShioriCard(
              padding: const EdgeInsets.all(12),
              child: ShioriEmptyState(
                compact: true,
                title: '这一页暂时空着',
                description: '如同尚未落笔的宣纸，等待你的下一条书摘或灵感。',
                action: ShioriButton(
                  label: '夹入第一枚书签',
                  size: ShioriButtonSize.sm,
                  variant: ShioriButtonVariant.editorial,
                  leadingIcon: ShioriIcons.bookmark,
                  onPressed: () => ShioriToast.show(
                    context,
                    message: '第一枚书签已就位',
                    tone: ShioriToastTone.success,
                  ),
                ),
              ),
            );

            if (wide) {
              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Expanded(flex: 6, child: loadingCard),
                    const SizedBox(width: 16),
                    Expanded(flex: 5, child: emptyCard),
                  ],
                ),
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                loadingCard,
                const SizedBox(height: 16),
                emptyCard,
              ],
            );
          },
        ),
      ],
    );
  }
}

class _LabeledSwitch extends StatelessWidget {
  const _LabeledSwitch({
    required this.label,
    required this.value,
    required this.onChanged,
    this.enabled = true,
  });

  final String label;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.shioriText;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        ShioriSwitch(
          value: value,
          enabled: enabled,
          onChanged: onChanged,
          semanticLabel: label,
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: text.labelMedium.copyWith(
            color: enabled ? colors.foreground : colors.faintForeground,
          ),
        ),
      ],
    );
  }
}

class _SurfacePyramidInspector extends StatelessWidget {
  const _SurfacePyramidInspector();

  String _hex(Color color) =>
      '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).toUpperCase().padLeft(6, '0')}';

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.shioriText;

    Widget tierLabel(String name, Color color) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Text(
                name,
                style: text.labelSmall.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colors.foreground,
                ),
              ),
            ),
            Text(
              _hex(color),
              style: text.monoSmall.copyWith(
                fontSize: 10.5,
                color: colors.faintForeground,
              ),
            ),
          ],
        ),
      );
    }

    return ShioriSurface(
      level: ShioriSurfaceLevel.page,
      borderRadius: ShioriRadius.xl,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          tierLabel('Level 0 · page', colors.background),
          ShioriSurface(
            level: ShioriSurfaceLevel.card,
            borderRadius: ShioriRadius.lg,
            padding: const EdgeInsets.all(16),
            showShadow: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                tierLabel('Level 1 · card', colors.card),
                ShioriSurface(
                  level: ShioriSurfaceLevel.block,
                  borderRadius: ShioriRadius.md,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      tierLabel('Level 2 · block', colors.muted),
                      ShioriSurface(
                        level: ShioriSurfaceLevel.inset,
                        borderRadius: ShioriRadius.sm,
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            tierLabel('Level 3 · inset', colors.inset),
                            Text(
                              '嵌套层级在暗色主题下逐级抬升，绝不塌陷进阴影。',
                              style: text.bodySmall.copyWith(
                                color: colors.mutedForeground,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GlassRefractionShowcase extends StatelessWidget {
  const _GlassRefractionShowcase({required this.blur});

  final double blur;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.shioriText;

    return ShioriSurface(
      level: ShioriSurfaceLevel.card,
      borderRadius: ShioriRadius.xl,
      showShadow: true,
      constraints: const BoxConstraints(minHeight: 280),
      child: Stack(
        fit: StackFit.passthrough,
        children: <Widget>[
          // Rich artistic backdrop so frosted blur clearly pops.
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: <Color>[
                    colors.primary.withValues(alpha: colors.isDark ? 0.55 : 0.34),
                    colors.secondary.withValues(alpha: colors.isDark ? 0.48 : 0.32),
                    colors.info.withValues(alpha: colors.isDark ? 0.42 : 0.24),
                  ],
                ),
              ),
            ),
          ),
          const Positioned(
            top: -18,
            right: -12,
            child: ShioriPlanetIllustration(size: 168),
          ),
          Positioned(
            bottom: -24,
            left: -20,
            child: ShioriSunflowerConstellation(
              size: 150,
              color: colors.secondary,
              starColor: colors.foreground,
            ),
          ),
          Positioned(
            top: 22,
            left: 20,
            child: Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors.secondary.withValues(alpha: 0.42),
              ),
            ),
          ),
          // Floating frosted glass panes refracting the planet & gradient
          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                ShioriGlassSurface(
                  borderRadius: ShioriRadius.lg,
                  blur: blur,
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          ShioriIcon(
                            ShioriIcons.sparkle,
                            size: 15,
                            color: colors.foreground,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'ShioriGlassSurface · σ = ${blur.round()}',
                              style: text.labelLarge.copyWith(
                                color: colors.foreground,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '拖动上方「毛玻璃实时模糊半径」滑块，实时观察背景行星与斜向高光边折射变化。',
                        style: text.bodySmall.copyWith(
                          color: colors.foreground.withValues(alpha: 0.80),
                          height: 1.55,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: ShioriGlassSurface(
                    borderRadius: ShioriRadius.full,
                    blur: blur * 0.85,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    child: Text(
                      ShioriGlassScope.of(context) ? '光学折射已开启' : '实色退化模式',
                      style: text.labelSmall.copyWith(
                        color: colors.foreground,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
