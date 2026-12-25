import 'package:flutter/widgets.dart';
import 'package:shiori_ui/shiori_ui.dart';

import '../l10n.dart';
import '../widgets/atelier_helpers.dart';

/// 5. 浮层、花窗与有机律动 · Overlays & Motion
class OverlaysMotionPavilion extends StatefulWidget {
  const OverlaysMotionPavilion({
    super.key,
    required this.strings,
  });

  final AtelierStrings strings;

  @override
  State<OverlaysMotionPavilion> createState() => _OverlaysMotionPavilionState();
}

class _OverlaysMotionPavilionState extends State<OverlaysMotionPavilion> {
  double _progress = 0.62;
  bool _indeterminate = false;
  bool _animateSpinner = false;
  bool _animateSkeleton = false;
  bool _showBanner = true;

  @override
  Widget build(BuildContext context) {
    final AtelierStrings s = widget.strings;
    final ShioriColorScheme colors = context.shioriColors;
    final ShioriTypography text = context.shioriText;

    final List<ShioriMenuItem<String>> menuItems = <ShioriMenuItem<String>>[
      ShioriMenuItem<String>(
        value: 'gild',
        label: s.t('润饰金箔边缘', 'Burnish Gilded Rim'),
        subtitle: s.t('强化双层金丝轮廓', 'Accentuate double hairline'),
        glyph: ShioriGlyphs.sunburst,
      ),
      ShioriMenuItem<String>(
        value: 'bookmark',
        label: s.t('夹入栞书签', 'Insert Shiori Bookmark'),
        glyph: ShioriGlyphs.shioriBookmark,
      ),
      ShioriMenuItem<String>(
        value: 'share',
        label: s.t('传阅手稿副本', 'Share Folio Copy'),
        glyph: ShioriGlyphs.shareTendril,
      ),
      const ShioriMenuItem<String>.divider(),
      ShioriMenuItem<String>(
        value: 'prune',
        label: s.t('剪除旧稿枝叶', 'Prune Draft'),
        glyph: ShioriGlyphs.crossedStemsClose,
        destructive: true,
      ),
    ];

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = constraints.maxWidth;
        final bool isCompact = width < 600.0;

        return SingleChildScrollView(
          padding: atelierPagePadding(context, width),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: ShioriSpacing.pageMaxWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  AtelierPavilionHeader(
                    rubric: s.t('第五展馆 · OVERLAYS & MOTION', 'PAVILION V · OVERLAYS'),
                    title: s.t('浮层、花窗与有机律动', 'Overlays & Motion'),
                    subtitle: s.t(
                      '晨雾画卷对话框、抽屉、浮动菜单、丝带提示、花蔓进度与六瓣花轮骨架屏。',
                      'Frosted-canvas dialogs, sheets, popovers, ribbon toasts, growing vine progress, and rosette loaders.',
                    ),
                  ),
                  const SizedBox(height: ShioriSpacing.xl),

                  // Modals, Sheets, Popovers & Context Menu
                  AtelierResponsiveGrid(
                    desktopBreakpoint: 900.0,
                    tabletBreakpoint: 900.0,
                    children: <Widget>[
                      ShioriCard(
                        cornerOrnaments: true,
                        padding: EdgeInsets.all(
                          isCompact ? ShioriSpacing.lg : ShioriSpacing.xl,
                        ),
                        header: AtelierSubHeading(
                          title: s.t('模态卷册与温室抽屉', 'Dialogs & Conservatory Sheets'),
                          caption: s.t(
                            '均搭载柔和模糊遮罩与 Esc 键盘关闭',
                            'Warm blurred scrims with organic rise and Escape dismissal',
                          ),
                        ),
                        child: Wrap(
                          spacing: ShioriSpacing.sm + 4.0,
                          runSpacing: ShioriSpacing.sm + 4.0,
                          children: <Widget>[
                            ShioriButton(
                              label: s.t('打开对话框', 'Open Dialog'),
                              leadingGlyph: ShioriGlyphs.manuscriptScroll,
                              onPressed: () => _openDemoDialog(s),
                            ),
                            ShioriButton(
                              label: s.t('底部卷帘抽屉', 'Bottom Sheet'),
                              variant: ShioriButtonVariant.outline,
                              leadingGlyph: ShioriGlyphs.chevronUp,
                              onPressed: () => _openDemoSheet(s),
                            ),
                            ShioriButton(
                              label: s.t('右侧侧栏抽屉', 'Side Sheet'),
                              variant: ShioriButtonVariant.sage,
                              leadingGlyph: ShioriGlyphs.tendrilArrowLeft,
                              onPressed: () => _openDemoSideSheet(s),
                            ),
                          ],
                        ),
                      ),
                      ShioriCard(
                        padding: EdgeInsets.all(
                          isCompact ? ShioriSpacing.lg : ShioriSpacing.xl,
                        ),
                        header: AtelierSubHeading(
                          title: s.t('浮出菜单、右键菜单与提示囊', 'Popover, Context Menu & Tooltip'),
                          caption: s.t(
                            '点击按钮唤出菜单，右键或长按标本卡体验上下文菜单',
                            'Tap for popover, right-click or long-press the card for context menu',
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
                                ShioriPopover<String>(
                                  items: menuItems,
                                  onSelected: (String value) {
                                    ShioriToast.show(
                                      context,
                                      title: s.t('已择菜单：$value', 'Menu action: $value'),
                                      variant: value == 'prune'
                                          ? ShioriFeedbackVariant.warning
                                          : ShioriFeedbackVariant.gilded,
                                    );
                                  },
                                  child: MouseRegion(
                                    cursor: SystemMouseCursors.click,
                                    child: IgnorePointer(
                                      child: ShioriButton(
                                        label: s.t('唤出浮出菜单', 'Open Popover'),
                                        variant: ShioriButtonVariant.wisteria,
                                        trailingGlyph: ShioriGlyphs.chevronDown,
                                        onPressed: () {},
                                      ),
                                    ),
                                  ),
                                ),
                                ShioriTooltip(
                                  message: s.t(
                                    '这是一枚悬停显现的鎏金胶囊提示。',
                                    'A gilded capsule tooltip hovering softly overhead.',
                                  ),
                                  child: ShioriBadge(
                                    label: s.t('悬停观提示', 'HOVER TOOLTIP'),
                                    variant: ShioriBadgeVariant.gilded,
                                    leadingGlyph: ShioriGlyphs.infoMedallion,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: ShioriSpacing.md),
                            ShioriContextMenu<String>(
                              items: menuItems,
                              onSelected: (String value) {
                                ShioriToast.show(
                                  context,
                                  title: s.t('上下文指令：$value', 'Context action: $value'),
                                  variant: ShioriFeedbackVariant.info,
                                );
                              },
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: colors.surfaceAlcove,
                                  borderRadius: ShioriRadius.petalBorder,
                                  border: Border.all(
                                    color: colors.borderGoldHover,
                                    width: 1.0,
                                  ),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(ShioriSpacing.md),
                                  child: Row(
                                    children: <Widget>[
                                      ShioriGlyphIcon(
                                        ShioriGlyphs.compassRose,
                                        size: 20.0,
                                        color: colors.gold,
                                        stamenColor: colors.primary,
                                      ),
                                      const SizedBox(width: ShioriSpacing.sm + 2.0),
                                      Expanded(
                                        child: Text(
                                          s.t(
                                            '右键点击或长按此处唤出花笺上下文菜单',
                                            'Right-click or long-press here for context menu',
                                          ),
                                          style: text.captionItalic.copyWith(
                                            color: colors.inkMuted,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: ShioriSpacing.xl),

                  // 5 Feedback Variant Toasts + Live Banners
                  ShioriCard(
                    padding: EdgeInsets.all(
                      isCompact ? ShioriSpacing.lg : ShioriSpacing.xl,
                    ),
                    header: AtelierSubHeading(
                      title: s.t('五种丝带提示与横幅', 'Ribbon Toasts & Banners'),
                      caption: s.t(
                        '点击任一语义按钮，底部将升起带收缩金丝进度条的丝带提示',
                        'Trigger any of the 5 semantic ShioriFeedbackVariant toast ribbons',
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Wrap(
                          spacing: ShioriSpacing.sm + 2.0,
                          runSpacing: ShioriSpacing.sm + 2.0,
                          children: <Widget>[
                            ShioriButton(
                              label: s.t('知会 Info', 'Info'),
                              variant: ShioriButtonVariant.wisteria,
                              size: ShioriButtonSize.sm,
                              onPressed: () => _showToast(
                                s,
                                ShioriFeedbackVariant.info,
                                s.t('温室知会', 'Conservatory Note'),
                                s.t('紫藤花廊已完成晨间采光校正。', 'Wisteria pergola lighting calibrated.'),
                              ),
                            ),
                            ShioriButton(
                              label: s.t('喜报 Success', 'Success'),
                              variant: ShioriButtonVariant.sage,
                              size: ShioriButtonSize.sm,
                              onPressed: () => _showToast(
                                s,
                                ShioriFeedbackVariant.success,
                                s.t('归档成功', 'Archived'),
                                s.t('新压制的鸢尾花页已入典藏柜。', 'Pressed iris folio stored safely.'),
                              ),
                            ),
                            ShioriButton(
                              label: s.t('警示 Warning', 'Warning'),
                              variant: ShioriButtonVariant.outline,
                              size: ShioriButtonSize.sm,
                              onPressed: () => _showToast(
                                s,
                                ShioriFeedbackVariant.warning,
                                s.t('墨水将罄', 'Low Ink'),
                                s.t('琥珀松烟墨剩余不足两成。', 'Amber botanical ink below 20%.'),
                              ),
                            ),
                            ShioriButton(
                              label: s.t('荆棘 Error', 'Error'),
                              variant: ShioriButtonVariant.primary,
                              size: ShioriButtonSize.sm,
                              onPressed: () => _showToast(
                                s,
                                ShioriFeedbackVariant.error,
                                s.t('校验未过', 'Validation Thorn'),
                                s.t('无法读取破损的画卷索引。', 'Could not parse damaged canvas index.'),
                              ),
                            ),
                            ShioriButton(
                              label: s.t('鎏金 Gilded', 'Gilded'),
                              variant: ShioriButtonVariant.gilded,
                              size: ShioriButtonSize.sm,
                              onPressed: () => _showToast(
                                s,
                                ShioriFeedbackVariant.gilded,
                                s.t('鎏金嘉奖', 'Gilded Edition'),
                                s.t('手稿已达成全卷泥金润饰标准。', 'Folio meets gilded archive standard.'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: ShioriSpacing.lg),
                        if (_showBanner)
                          ShioriBanner(
                            title: s.t('新艺术温室展讯', 'Conservatory Dispatch'),
                            message: s.t(
                              '点击右侧按钮可收起此条可关闭的藤蔓横幅，并随时恢复展示。',
                              'Dismiss this corner-vine banner to test clean removal and restoration.',
                            ),
                            variant: ShioriFeedbackVariant.gilded,
                            onDismiss: () => setState(() => _showBanner = false),
                          )
                        else
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: ShioriButton(
                              label: s.t('恢复横幅展示', 'Restore Banner'),
                              variant: ShioriButtonVariant.outline,
                              size: ShioriButtonSize.sm,
                              onPressed: () => setState(() => _showBanner = true),
                            ),
                          ),
                        const SizedBox(height: ShioriSpacing.md),
                        ShioriBanner(
                          title: s.t('植物学校验通过', 'Contrast Verified'),
                          message: s.t(
                            '当前色板正文与底色皆满足清晰易读的 WCAG AA 对比度规范。',
                            'Foreground ink and alabaster surfaces honor legible WCAG contrast.',
                          ),
                          variant: ShioriFeedbackVariant.success,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: ShioriSpacing.xl),

                  // Vine Progress, Rosette Spinner, Skeleton & Empty State
                  AtelierResponsiveGrid(
                    desktopBreakpoint: 900.0,
                    tabletBreakpoint: 900.0,
                    children: <Widget>[
                      ShioriCard(
                        padding: EdgeInsets.all(
                          isCompact ? ShioriSpacing.lg : ShioriSpacing.xl,
                        ),
                        header: AtelierSubHeading(
                          title: s.t('花蔓进度条与花轮加载', 'Vine Progress & Rosette Loaders'),
                          caption: s.t(
                            '拖动下方花盘滑块驱动藤蔓伸展与花蕾绽放',
                            'Drag the slider to grow the vine and unfurl the 5-petal blossom tip',
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            ShioriVineProgress(
                              value: _indeterminate ? null : _progress,
                              showPercent: !_indeterminate,
                              label: _indeterminate
                                  ? s.t('不定态流光蔓生', 'Indeterminate Flow')
                                  : s.t('画卷润色进度', 'Canvas Illumination'),
                              height: 24.0,
                            ),
                            const SizedBox(height: ShioriSpacing.md),
                            ShioriSlider(
                              value: _progress,
                              divisions: 10,
                              enabled: !_indeterminate,
                              label: s.t('进度调节', 'Adjust Progress'),
                              valueFormatter: (double v) => '${(v * 100).round()}%',
                              onChanged: (double v) => setState(() => _progress = v),
                            ),
                            const SizedBox(height: ShioriSpacing.md),
                            Wrap(
                              spacing: ShioriSpacing.lg,
                              runSpacing: ShioriSpacing.sm,
                              children: <Widget>[
                                ShioriSwitch(
                                  value: _indeterminate,
                                  onChanged: (bool v) =>
                                      setState(() => _indeterminate = v),
                                  label: s.t('不定态循环', 'Indeterminate'),
                                ),
                                ShioriSwitch(
                                  value: _animateSpinner,
                                  onChanged: (bool v) =>
                                      setState(() => _animateSpinner = v),
                                  label: s.t('花轮旋转', 'Spin Rosettes'),
                                ),
                                ShioriSwitch(
                                  value: _animateSkeleton,
                                  onChanged: (bool v) =>
                                      setState(() => _animateSkeleton = v),
                                  label: s.t('骨架扫光', 'Shimmer Skeleton'),
                                ),
                              ],
                            ),
                            const SizedBox(height: ShioriSpacing.lg),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: <Widget>[
                                ShioriRosetteSpinner(
                                  size: 40.0,
                                  animating: _animateSpinner,
                                ),
                                const SizedBox(width: ShioriSpacing.md),
                                ShioriRosetteSpinner(
                                  size: 32.0,
                                  color: colors.gold,
                                  accentColor: colors.leaf,
                                  animating: _animateSpinner,
                                ),
                                const SizedBox(width: ShioriSpacing.lg),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    children: <Widget>[
                                      ShioriSkeleton(
                                        height: 16.0,
                                        animating: _animateSkeleton,
                                      ),
                                      const SizedBox(height: 8.0),
                                      ShioriSkeleton(
                                        height: 12.0,
                                        animating: _animateSkeleton,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      ShioriCard(
                        padding: EdgeInsets.all(
                          isCompact ? ShioriSpacing.md : ShioriSpacing.lg,
                        ),
                        child: ShioriEmptyState(
                          title: s.t('静谧花廊 · 暂无藏品', 'Quiet Conservatory'),
                          message: s.t(
                            '内置阿尔丰斯·穆夏新月与拱门百合插画，可在空列表或待启卷页中温柔致意。',
                            'Featuring a bespoke procedural crescent moon and arched lily illustration for empty views.',
                          ),
                          action: ShioriButton(
                            label: s.t('栽种首份手稿', 'Seed First Folio'),
                            size: ShioriButtonSize.sm,
                            leadingGlyph: ShioriGlyphs.plusBud,
                            onPressed: () => _showToast(
                              s,
                              ShioriFeedbackVariant.gilded,
                              s.t('新芽已落土', 'Seed Planted'),
                              s.t('已在空状态中播下一卷新稿。', 'A fresh folio has been seeded.'),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showToast(
    AtelierStrings s,
    ShioriFeedbackVariant variant,
    String title,
    String message,
  ) {
    ShioriToast.show(
      context,
      title: title,
      message: message,
      variant: variant,
    );
  }

  void _openDemoDialog(AtelierStrings s) {
    showShioriDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return ShioriDialog(
          title: s.t('晨雾典藏谕令', 'Illuminated Folio Notice'),
          subtitle: s.t('ShioriDialog · 五瓣花冠与四角卷须', 'Crest blossom & four-corner scrollwork'),
          glyph: ShioriGlyphs.waxSeal,
          content: Text(
            s.t(
              '每一枚弹窗皆由清透的晨雾画布、纤细微光边框与柔和模糊幕布承托，支持点击外部或按下 Escape 温柔收起。',
              'Every dialog rests upon crisp frosted canvas framed by slender luminous hairlines and a softly blurred scrim. Press Escape or tap outside to close.',
            ),
          ),
          actions: <Widget>[
            ShioriButton(
              label: s.t('暂缓', 'Cancel'),
              variant: ShioriButtonVariant.ghost,
              size: ShioriButtonSize.sm,
              onPressed: () => Navigator.of(dialogContext).pop(),
            ),
            ShioriButton(
              label: s.t('谨遵封缄', 'Seal & Confirm'),
              size: ShioriButtonSize.sm,
              onPressed: () {
                Navigator.of(dialogContext).pop();
                _showToast(
                  s,
                  ShioriFeedbackVariant.gilded,
                  s.t('已封缄确认', 'Sealed & Confirmed'),
                  s.t('典藏卷册已盖下金印。', 'The archival decree has been stamped.'),
                );
              },
            ),
          ],
        );
      },
    );
  }

  void _openDemoSheet(AtelierStrings s) {
    showShioriSheet<void>(
      context: context,
      builder: (BuildContext sheetContext) {
        return ShioriSheet(
          title: s.t('底部卷帘抽屉', 'Conservatory Bottom Sheet'),
          subtitle: s.t('可向下轻扫或点击遮罩收起', 'Swipe downward or tap scrim to dismiss'),
          glyph: ShioriGlyphs.lily,
          footer: Align(
            alignment: AlignmentDirectional.centerEnd,
            child: ShioriButton(
              label: s.t('收起卷帘', 'Close Sheet'),
              size: ShioriButtonSize.sm,
              onPressed: () => Navigator.of(sheetContext).pop(),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              ShioriListTile(
                leadingGlyph: ShioriGlyphs.palette,
                title: Text(s.t('采选琉璃色板', 'Select Neo-Nouveau Palette')),
                subtitle: Text(s.t('清露新芽 · 星夜鸢尾 · 琉璃晴海', 'Verdant · Iris · Lagoon')),
                dense: true,
              ),
              ShioriListTile(
                leadingGlyph: ShioriGlyphs.quill,
                title: Text(s.t('校验双层字体', 'Inspect Dual Typography')),
                subtitle: Text(s.t('霞鹜新致宋 × 朱雀仿宋', 'LXGW Neo ZhiSong × Zhuque')),
                dense: true,
              ),
            ],
          ),
        );
      },
    );
  }

  void _openDemoSideSheet(AtelierStrings s) {
    showShioriSideSheet<void>(
      context: context,
      side: ShioriSideSheetSide.end,
      builder: (BuildContext sideContext) {
        final ShioriColorScheme colors = sideContext.shioriColors;
        final ShioriTypography text = sideContext.shioriText;
        return Padding(
          padding: const EdgeInsets.all(ShioriSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      s.t('温室侧栏档案', 'Side Conservatory Drawer'),
                      style: text.headingSm.copyWith(color: colors.ink),
                    ),
                  ),
                  ShioriIconButton(
                    glyph: ShioriGlyphs.crossedStemsClose,
                    size: 36.0,
                    onPressed: () => Navigator.of(sideContext).pop(),
                  ),
                ],
              ),
              const SizedBox(height: ShioriSpacing.md),
              const ShioriWaveDivider(blossom: true, height: 22.0),
              const SizedBox(height: ShioriSpacing.lg),
              Text(
                s.t(
                  '侧栏抽屉沿着纵向鎏金藤蔓边框轻盈滑出，适合存放属性检查器、手稿目录与筛选条件。',
                  'Side sheets glide along a vertical gilded vine edge, ideal for inspectors, folio outlines, and filter shelves.',
                ),
                style: text.body.copyWith(color: colors.ink),
              ),
              const Spacer(),
              ShioriButton(
                label: s.t('合上档案', 'Dismiss Drawer'),
                variant: ShioriButtonVariant.outline,
                isExpanded: true,
                onPressed: () => Navigator.of(sideContext).pop(),
              ),
            ],
          ),
        );
      },
    );
  }
}
