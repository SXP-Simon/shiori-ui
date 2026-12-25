import 'package:flutter/widgets.dart';
import 'package:shiori_ui/shiori_ui.dart';

import '../l10n.dart';
import '../widgets/atelier_helpers.dart';

/// 2. 藤蔓交互控件 · Botanical Controls
class ControlsPavilion extends StatefulWidget {
  const ControlsPavilion({
    super.key,
    required this.strings,
  });

  final AtelierStrings strings;

  @override
  State<ControlsPavilion> createState() => _ControlsPavilionState();
}

class _ControlsPavilionState extends State<ControlsPavilion> {
  bool _isLoading = false;
  String _segmentValue = 'ink';
  int _selectedGroupIndex = 0;
  bool _selectedIcon = true;

  // Form state
  final TextEditingController _titleController = TextEditingController(
    text: '鸢尾花手稿志',
  );
  final TextEditingController _notesController = TextEditingController(
    text: '以朱雀仿宋记录晨间采露与花瓣压制工序。',
  );
  String _searchQuery = '';
  bool _switchGilding = true;
  bool _switchAutoSeal = false;
  bool? _checkTristate;
  bool _checkPressed = true;
  bool _checkArch = false;
  String _paperChoice = 'cotton';
  double _sliderValue = 0.64;

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AtelierStrings s = widget.strings;
    final ShioriColorScheme colors = context.shioriColors;
    final ShioriTypography text = context.shioriText;

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = constraints.maxWidth;
        final bool isCompact = width < 600.0;

        final String searchLower = _searchQuery.trim().toLowerCase();
        final List<String> herbs = s.isZh
            ? const <String>['紫藤花露', '鸢尾根茎', '白玉兰叶', '常春藤芽', '金盏花瓣']
            : const <String>['Wisteria Dew', 'Iris Rhizome', 'Magnolia Leaf', 'Ivy Shoot', 'Marigold Petal'];
        final List<String> filteredHerbs = searchLower.isEmpty
            ? herbs
            : herbs
                .where((String h) => h.toLowerCase().contains(searchLower))
                .toList();

        return SingleChildScrollView(
          padding: atelierPagePadding(context, width),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: ShioriSpacing.pageMaxWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  AtelierPavilionHeader(
                    rubric: s.t('第二展馆 · BOTANICAL CONTROLS', 'PAVILION II · CONTROLS'),
                    title: s.t('藤蔓交互控件', 'Botanical Controls'),
                    subtitle: s.t(
                      '所有按钮、拨片、勾选框与滑块皆以藤蔓弧线、鎏金细边与 550ms 绽放缓动雕琢而成。',
                      'Every button, toggle, seed checkbox, and rosette slider blooms smoothly with organic curves and gilded hairlines.',
                    ),
                  ),
                  const SizedBox(height: ShioriSpacing.xl),

                  // 6 Button Variants
                  ShioriCard(
                    padding: EdgeInsets.all(
                      isCompact ? ShioriSpacing.lg : ShioriSpacing.xl + 4.0,
                    ),
                    header: Row(
                      children: <Widget>[
                        Expanded(
                          child: AtelierSubHeading(
                            title: s.t('六种藤蔓按钮变体', 'Six Button Variants'),
                            caption: s.t(
                              '悬停主按钮可观单一焦点色柔和浮起与微光边缘',
                              'Hover Primary to watch the focal pigment lift gently',
                            ),
                          ),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Wrap(
                          spacing: ShioriSpacing.md,
                          runSpacing: ShioriSpacing.md,
                          children: <Widget>[
                            ShioriButton(
                              label: s.t('主按钮 Primary', 'Primary'),
                              variant: ShioriButtonVariant.primary,
                              leadingGlyph: ShioriGlyphs.lily,
                              isLoading: _isLoading,
                              onPressed: () => _ping(s, 'Primary'),
                            ),
                            ShioriButton(
                              label: s.t('鎏金 Gilded', 'Gilded'),
                              variant: ShioriButtonVariant.gilded,
                              leadingGlyph: ShioriGlyphs.starlight,
                              isLoading: _isLoading,
                              onPressed: () => _ping(s, 'Gilded'),
                            ),
                            ShioriButton(
                              label: s.t('紫藤 Wisteria', 'Wisteria'),
                              variant: ShioriButtonVariant.wisteria,
                              leadingGlyph: ShioriGlyphs.wisteria,
                              isLoading: _isLoading,
                              onPressed: () => _ping(s, 'Wisteria'),
                            ),
                            ShioriButton(
                              label: s.t('苔绿 Sage', 'Sage'),
                              variant: ShioriButtonVariant.sage,
                              leadingGlyph: ShioriGlyphs.ivyLeaf,
                              isLoading: _isLoading,
                              onPressed: () => _ping(s, 'Sage'),
                            ),
                            ShioriButton(
                              label: s.t('金边 Outline', 'Outline'),
                              variant: ShioriButtonVariant.outline,
                              leadingGlyph: ShioriGlyphs.shioriBookmark,
                              isLoading: _isLoading,
                              onPressed: () => _ping(s, 'Outline'),
                            ),
                            ShioriButton(
                              label: s.t('幽微 Ghost', 'Ghost'),
                              variant: ShioriButtonVariant.ghost,
                              isLoading: _isLoading,
                              onPressed: () => _ping(s, 'Ghost'),
                            ),
                          ],
                        ),
                        const SizedBox(height: ShioriSpacing.xl),
                        DecoratedBox(
                          decoration: BoxDecoration(color: colors.borderGold),
                          child: const SizedBox(height: 1.0, width: double.infinity),
                        ),
                        const SizedBox(height: ShioriSpacing.xl),

                        // Sizes + Loading toggle + Withered disabled
                        Wrap(
                          spacing: ShioriSpacing.md,
                          runSpacing: ShioriSpacing.md,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: <Widget>[
                            ShioriButton(
                              label: s.t('小 · SM', 'Small'),
                              size: ShioriButtonSize.sm,
                              variant: ShioriButtonVariant.outline,
                              onPressed: () => _ping(s, 'SM'),
                            ),
                            ShioriButton(
                              label: s.t('中 · MD', 'Medium'),
                              size: ShioriButtonSize.md,
                              variant: ShioriButtonVariant.primary,
                              onPressed: () => _ping(s, 'MD'),
                            ),
                            ShioriButton(
                              label: s.t('大 · LG', 'Large'),
                              size: ShioriButtonSize.lg,
                              variant: ShioriButtonVariant.outline,
                              onPressed: () => _ping(s, 'LG'),
                            ),
                            ShioriButton(
                              label: s.t('枯萎禁用态', 'Withered'),
                              onPressed: null,
                            ),
                            ShioriSwitch(
                              value: _isLoading,
                              onChanged: (bool v) => setState(() => _isLoading = v),
                              label: s.t('加载花轮', 'Loading State'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: ShioriSpacing.xl),

                  // Icon medallions, Wax Seal, Segmented Control & Connected Group
                  AtelierResponsiveGrid(
                    desktopBreakpoint: 900.0,
                    tabletBreakpoint: 900.0,
                    children: <Widget>[
                      ShioriCard(
                        padding: EdgeInsets.all(
                          isCompact ? ShioriSpacing.lg : ShioriSpacing.xl + 4.0,
                        ),
                        header: AtelierSubHeading(
                          title: s.t('徽章按钮与火漆印', 'Medallions & Wax Seal'),
                          caption: s.t(
                            '圆形细边图标按钮与浮雕印章按钮',
                            'Circular hairline medallions and floating seal buttons',
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Wrap(
                              spacing: ShioriSpacing.sm + 4.0,
                              runSpacing: ShioriSpacing.sm + 4.0,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: <Widget>[
                                ShioriIconButton(
                                  glyph: ShioriGlyphs.quill,
                                  variant: ShioriButtonVariant.primary,
                                  tooltip: s.t('书写手稿', 'Write Manuscript'),
                                  onPressed: () => _ping(s, 'Quill'),
                                ),
                                ShioriIconButton(
                                  glyph: ShioriGlyphs.heartLeaf,
                                  variant: ShioriButtonVariant.outline,
                                  selected: _selectedIcon,
                                  tooltip: s.t('收藏标本', 'Favorite Specimen'),
                                  onPressed: () {
                                    setState(() => _selectedIcon = !_selectedIcon);
                                  },
                                ),
                                ShioriIconButton(
                                  glyph: ShioriGlyphs.palette,
                                  variant: ShioriButtonVariant.outline,
                                  tooltip: s.t('调制颜料', 'Mix Pigment'),
                                  onPressed: () => _ping(s, 'Palette'),
                                ),
                                ShioriIconButton(
                                  glyph: ShioriGlyphs.rosetteSettings,
                                  variant: ShioriButtonVariant.outline,
                                  tooltip: s.t('温室设定', 'Settings'),
                                  onPressed: () => _ping(s, 'Settings'),
                                ),
                                ShioriIconButton(
                                  glyph: ShioriGlyphs.locketLock,
                                  variant: ShioriButtonVariant.outline,
                                  tooltip: s.t('封存档案', 'Archive'),
                                  onPressed: () => _ping(s, 'Archive'),
                                ),
                              ],
                            ),
                            const SizedBox(height: ShioriSpacing.lg),
                            Wrap(
                              spacing: ShioriSpacing.md,
                              runSpacing: ShioriSpacing.md,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: <Widget>[
                                ShioriFloatingSealButton(
                                  glyph: ShioriGlyphs.waxSeal,
                                  label: s.t('加盖火漆', 'Seal Folio'),
                                  onPressed: () => _ping(s, s.t('已加盖火漆', 'Sealed')),
                                ),
                                ShioriFloatingSealButton(
                                  glyph: ShioriGlyphs.plusBud,
                                  variant: ShioriButtonVariant.outline,
                                  semanticLabel: s.t('新建卷页', 'New Folio'),
                                  onPressed: () => _ping(s, s.t('新建卷页', 'New Folio')),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      ShioriCard(
                        padding: EdgeInsets.all(
                          isCompact ? ShioriSpacing.lg : ShioriSpacing.xl + 4.0,
                        ),
                        header: AtelierSubHeading(
                          title: s.t('凹龛分段器与连体组', 'Segmented & Joined Groups'),
                          caption: s.t(
                            '丝滑 600ms 滑动雕塑感胶囊游标',
                            'Silky 600ms sliding porcelain capsule thumb',
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: ShioriSegmentedControl<String>(
                                value: _segmentValue,
                                onChanged: (String v) => setState(() => _segmentValue = v),
                                segments: <ShioriSegment<String>>[
                                  ShioriSegment<String>(
                                    value: 'ink',
                                    label: s.t('墨稿', 'Ink'),
                                    glyph: ShioriGlyphs.inkwell,
                                  ),
                                  ShioriSegment<String>(
                                    value: 'gold',
                                    label: s.t('泥金', 'Gild'),
                                    glyph: ShioriGlyphs.sunburst,
                                  ),
                                  ShioriSegment<String>(
                                    value: 'wash',
                                    label: s.t('彩绘', 'Wash'),
                                    glyph: ShioriGlyphs.palette,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: ShioriSpacing.lg),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: ShioriConnectedButtonGroup(
                                variant: ShioriButtonVariant.outline,
                                actions: <ShioriGroupAction>[
                                  ShioriGroupAction(
                                    label: s.t('复制', 'Copy'),
                                    glyph: ShioriGlyphs.copyLeaves,
                                    selected: _selectedGroupIndex == 0,
                                    onPressed: () => setState(() => _selectedGroupIndex = 0),
                                  ),
                                  ShioriGroupAction(
                                    label: s.t('分享', 'Share'),
                                    glyph: ShioriGlyphs.shareTendril,
                                    selected: _selectedGroupIndex == 1,
                                    onPressed: () => setState(() => _selectedGroupIndex = 1),
                                  ),
                                  ShioriGroupAction(
                                    label: s.t('典藏', 'Save'),
                                    glyph: ShioriGlyphs.shioriBookmark,
                                    selected: _selectedGroupIndex == 2,
                                    onPressed: () => setState(() => _selectedGroupIndex = 2),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: ShioriSpacing.md),
                            Text(
                              s.t(
                                '当前技法：${_segmentLabel(s, _segmentValue)}',
                                'Selected medium: ${_segmentLabel(s, _segmentValue)}',
                              ),
                              style: text.captionItalic.copyWith(color: colors.inkMuted),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: ShioriSpacing.xl + 4.0),

                  // Form Atelier Card
                  ShioriCard(
                    padding: EdgeInsets.all(
                      isCompact ? ShioriSpacing.lg : ShioriSpacing.xl + 4.0,
                    ),
                    header: ShioriWaveDivider(
                      label: s.t('表单工坊 · FORM ATELIER', 'FORM ATELIER'),
                    ),
                    child: AtelierResponsiveGrid(
                      desktopBreakpoint: 860.0,
                      tabletBreakpoint: 860.0,
                      children: <Widget>[
                        // Text inputs
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            ShioriTextField(
                              controller: _titleController,
                              label: s.t('手稿标题', 'Manuscript Title'),
                              placeholder: s.t('键入卷名…', 'Inscribe a title…'),
                              prefixGlyph: ShioriGlyphs.quill,
                              helperText: s.t(
                                '聚焦时细边转为焦点主色光晕',
                                'Focus illuminates the hairline rim in the active focal pigment',
                              ),
                            ),
                            const SizedBox(height: ShioriSpacing.md + 4.0),
                            ShioriTextField(
                              controller: _notesController,
                              label: s.t('多行批注凹龛', 'Multiline Alcove'),
                              placeholder: s.t('记下花材、光影与纸纹…', 'Note specimens, light, and canvas…'),
                              maxLines: 3,
                              minLines: 3,
                              prefixGlyph: ShioriGlyphs.manuscriptScroll,
                            ),
                            const SizedBox(height: ShioriSpacing.md + 4.0),
                            ShioriTextField(
                              label: s.t('校验错误示例', 'Validation Error'),
                              placeholder: 'atelier@example.com',
                              prefixGlyph: ShioriGlyphs.warningThorn,
                              errorText: s.t(
                                '请填入完整的温室档案编号',
                                'Please enter a valid conservatory index',
                              ),
                            ),
                            const SizedBox(height: ShioriSpacing.md + 4.0),
                            ShioriSearchField(
                              placeholder: s.t('实时筛选花材标本…', 'Live-filter botanical notes…'),
                              onChanged: (String v) => setState(() => _searchQuery = v),
                              onFilterTap: () => _ping(s, s.t('筛选器', 'Filter')),
                            ),
                            const SizedBox(height: ShioriSpacing.sm + 4.0),
                            Wrap(
                              spacing: ShioriSpacing.sm,
                              runSpacing: ShioriSpacing.sm,
                              children: filteredHerbs.isEmpty
                                  ? <Widget>[
                                      Text(
                                        s.t('暂无匹配花材', 'No matching herbs'),
                                        style: text.captionItalic.copyWith(
                                          color: colors.inkSubtle,
                                        ),
                                      ),
                                    ]
                                  : filteredHerbs
                                      .map(
                                        (String h) => ShioriBadge(
                                          label: h,
                                          variant: ShioriBadgeVariant.neutral,
                                          compact: true,
                                        ),
                                      )
                                      .toList(),
                            ),
                          ],
                        ),

                        // Toggles, Checkboxes, Radios & Slider
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            ShioriSwitch(
                              value: _switchGilding,
                              onChanged: (bool v) => setState(() => _switchGilding = v),
                              label: s.t('启用泥金花边', 'Gilded Borders'),
                              subtitle: s.t('在画框外沿绘制纤细微光边框', 'Draw concentric luminous hairlines'),
                            ),
                            const SizedBox(height: ShioriSpacing.sm + 4.0),
                            ShioriSwitch(
                              value: _switchAutoSeal,
                              onChanged: (bool v) => setState(() => _switchAutoSeal = v),
                              label: s.t('归档自动加印', 'Auto Wax Seal'),
                            ),
                            const SizedBox(height: ShioriSpacing.md),
                            const ShioriWaveDivider(height: 18.0),
                            const SizedBox(height: ShioriSpacing.md),
                            Text(
                              s.t('种子复选框（含三态）', 'Seed Checkboxes (incl. Tristate)'),
                              style: text.rubric.copyWith(color: colors.inkMuted),
                            ),
                            const SizedBox(height: ShioriSpacing.sm),
                            ShioriCheckbox(
                              value: _checkPressed,
                              onChanged: (bool? v) =>
                                  setState(() => _checkPressed = v ?? false),
                              label: s.t('压制鸢尾标本', 'Press iris specimens'),
                            ),
                            const SizedBox(height: ShioriSpacing.xs),
                            ShioriCheckbox(
                              value: _checkTristate,
                              tristate: true,
                              onChanged: (bool? v) =>
                                  setState(() => _checkTristate = v),
                              label: s.t(
                                '三态：待校核（${_tristateText(s, _checkTristate)}）',
                                'Tristate: ${_tristateText(s, _checkTristate)}',
                              ),
                            ),
                            const SizedBox(height: ShioriSpacing.xs),
                            ShioriCheckbox(
                              value: _checkArch,
                              onChanged: (bool? v) =>
                                  setState(() => _checkArch = v ?? false),
                              label: s.t('套用拱门剪影', 'Apply cathedral arch clip'),
                            ),
                            const SizedBox(height: ShioriSpacing.md),
                            Text(
                              s.t('画布基底单选', 'Canvas Stock Radio'),
                              style: text.rubric.copyWith(color: colors.inkMuted),
                            ),
                            const SizedBox(height: ShioriSpacing.sm),
                            Wrap(
                              spacing: ShioriSpacing.lg,
                              runSpacing: ShioriSpacing.xs,
                              children: <Widget>[
                                ShioriRadio<String>(
                                  value: 'cotton',
                                  groupValue: _paperChoice,
                                  onChanged: (String? v) {
                                    if (v != null) setState(() => _paperChoice = v);
                                  },
                                  label: s.t('晨雾画卷', 'Mist Paper'),
                                ),
                                ShioriRadio<String>(
                                  value: 'ivory',
                                  groupValue: _paperChoice,
                                  onChanged: (String? v) {
                                    if (v != null) setState(() => _paperChoice = v);
                                  },
                                  label: s.t('雪白画布', 'Snow Canvas'),
                                ),
                                ShioriRadio<String>(
                                  value: 'opal',
                                  groupValue: _paperChoice,
                                  onChanged: (String? v) {
                                    if (v != null) setState(() => _paperChoice = v);
                                  },
                                  label: s.t('清透琉璃', 'Crystal Glass'),
                                ),
                              ],
                            ),
                            const SizedBox(height: ShioriSpacing.lg),
                            ShioriSlider(
                              value: _sliderValue,
                              divisions: 10,
                              label: s.t('鎏金浓度（花盘滑块）', 'Gilding Intensity'),
                              valueFormatter: (double v) => '${(v * 100).round()}%',
                              onChanged: (double v) =>
                                  setState(() => _sliderValue = v),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  String _segmentLabel(AtelierStrings s, String value) => switch (value) {
    'ink' => s.t('墨稿', 'Ink'),
    'gold' => s.t('泥金', 'Gild'),
    _ => s.t('彩绘', 'Wash'),
  };

  String _tristateText(AtelierStrings s, bool? v) => switch (v) {
    true => s.t('已定稿', 'Done'),
    false => s.t('未开启', 'Off'),
    null => s.t('半选', 'Mixed'),
  };

  void _ping(AtelierStrings s, String label) {
    ShioriToast.show(
      context,
      title: label,
      message: s.t('已触发藤蔓交互反馈。', 'Botanical interaction triggered.'),
      variant: ShioriFeedbackVariant.success,
    );
  }
}
