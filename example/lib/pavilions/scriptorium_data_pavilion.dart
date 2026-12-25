import 'package:flutter/widgets.dart';
import 'package:shiori_ui/shiori_ui.dart';

import '../l10n.dart';
import '../widgets/atelier_helpers.dart';

/// 4. 手稿工坊与数据植物学 · Panache Scriptorium & Data
class ScriptoriumDataPavilion extends StatefulWidget {
  const ScriptoriumDataPavilion({
    super.key,
    required this.strings,
  });

  final AtelierStrings strings;

  @override
  State<ScriptoriumDataPavilion> createState() =>
      _ScriptoriumDataPavilionState();
}

class _ScriptoriumDataPavilionState extends State<ScriptoriumDataPavilion> {
  final Set<String> _activeTags = <String>{'calligraphy', 'gilding'};
  int _selectedManuscript = 0;

  @override
  Widget build(BuildContext context) {
    final AtelierStrings s = widget.strings;
    final ShioriColorScheme colors = context.shioriColors;
    final ShioriTypography text = context.shioriText;

    final List<ShioriChartPoint> inkSeries = s.isZh
        ? const <ShioriChartPoint>[
            ShioriChartPoint(label: '一月', value: 18, detail: '序章草稿'),
            ShioriChartPoint(label: '二月', value: 26, detail: '鸢尾描线'),
            ShioriChartPoint(label: '三月', value: 22, detail: '纸纹试印'),
            ShioriChartPoint(label: '四月', value: 38, detail: '彩绘定稿'),
            ShioriChartPoint(label: '五月', value: 34, detail: '金箔润饰'),
            ShioriChartPoint(label: '六月', value: 49, detail: '全卷装订'),
          ]
        : const <ShioriChartPoint>[
            ShioriChartPoint(label: 'Jan', value: 18, detail: 'Prologue draft'),
            ShioriChartPoint(label: 'Feb', value: 26, detail: 'Iris linework'),
            ShioriChartPoint(label: 'Mar', value: 22, detail: 'Vellum proof'),
            ShioriChartPoint(label: 'Apr', value: 38, detail: 'Wash completion'),
            ShioriChartPoint(label: 'May', value: 34, detail: 'Gold leafing'),
            ShioriChartPoint(label: 'Jun', value: 49, detail: 'Full binding'),
          ];

    final List<ShioriChartPoint> draftSeries = s.isZh
        ? const <ShioriChartPoint>[
            ShioriChartPoint(label: '一月', value: 12),
            ShioriChartPoint(label: '二月', value: 19),
            ShioriChartPoint(label: '三月', value: 21),
            ShioriChartPoint(label: '四月', value: 28),
            ShioriChartPoint(label: '五月', value: 31),
            ShioriChartPoint(label: '六月', value: 36),
          ]
        : const <ShioriChartPoint>[
            ShioriChartPoint(label: 'Jan', value: 12),
            ShioriChartPoint(label: 'Feb', value: 19),
            ShioriChartPoint(label: 'Mar', value: 21),
            ShioriChartPoint(label: 'Apr', value: 28),
            ShioriChartPoint(label: 'May', value: 31),
            ShioriChartPoint(label: 'Jun', value: 36),
          ];

    final List<({String id, String label, ShioriGlyph glyph})> tagDefs =
        <({String id, String label, ShioriGlyph glyph})>[
          (id: 'calligraphy', label: s.t('手稿书法', 'Calligraphy'), glyph: ShioriGlyphs.quill),
          (id: 'gilding', label: s.t('泥金贴箔', 'Gilding'), glyph: ShioriGlyphs.sunburst),
          (id: 'pressed', label: s.t('压花标本', 'Herbarium'), glyph: ShioriGlyphs.lily),
          (id: 'stained', label: s.t('花窗配稿', 'Glasswork'), glyph: ShioriGlyphs.sparkleDew),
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
                    rubric: s.t('第四展馆 · PANACHE SCRIPTORIUM', 'PAVILION IV · SCRIPTORIUM'),
                    title: s.t('手稿工坊与数据植物学', 'Panache Scriptorium & Data'),
                    subtitle: s.t(
                      '致敬 SXP-Simon/Panache 写意手稿工坊——让曲线图表、比例条与时间轴如藤蔓般生长。',
                      'An homage to SXP-Simon/Panache — charts, proportion bars, and timelines crafted as living botanical plates.',
                    ),
                  ),
                  const SizedBox(height: ShioriSpacing.xl),

                  // Badges, Chips & Wreath Avatars Strip
                  ShioriCard(
                    padding: EdgeInsets.all(
                      isCompact ? ShioriSpacing.lg : ShioriSpacing.xl,
                    ),
                    header: AtelierSubHeading(
                      title: s.t('徽章、可筛选叶签与月桂肖像', 'Badges, Chips & Wreath Portraits'),
                      caption: s.t(
                        '嫩芽绿 #4BC542 仅点缀于紧凑新芽徽记之上',
                        'Fresh shoot green (#4BC542) is reserved strictly for compact springBud tags',
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Wrap(
                          spacing: ShioriSpacing.sm + 2.0,
                          runSpacing: ShioriSpacing.sm,
                          children: <Widget>[
                            ShioriBadge(
                              label: s.t('新增 · 新芽', 'NEW'),
                              variant: ShioriBadgeVariant.springBud,
                              leadingGlyph: ShioriGlyphs.sprout,
                              showDot: true,
                            ),
                            ShioriBadge(
                              label: s.t('泥金典藏', 'GILDED'),
                              variant: ShioriBadgeVariant.gilded,
                              leadingGlyph: ShioriGlyphs.starlight,
                            ),
                            ShioriBadge(
                              label: s.t('紫藤手注', 'WISTERIA'),
                              variant: ShioriBadgeVariant.wisteria,
                            ),
                            ShioriBadge(
                              label: s.t('森绿校注', 'FOREST'),
                              variant: ShioriBadgeVariant.forest,
                            ),
                            ShioriBadge(
                              label: s.t('莓果勘误', 'ERRATA'),
                              variant: ShioriBadgeVariant.berry,
                              showDot: true,
                            ),
                            ShioriBadge(
                              label: s.t('羊皮素签', 'VELLUM'),
                              variant: ShioriBadgeVariant.neutral,
                            ),
                          ],
                        ),
                        const SizedBox(height: ShioriSpacing.md + 4.0),
                        Wrap(
                          spacing: ShioriSpacing.sm,
                          runSpacing: ShioriSpacing.sm,
                          children: tagDefs.map((tag) {
                            final bool selected = _activeTags.contains(tag.id);
                            return ShioriChip(
                              label: tag.label,
                              leadingGlyph: tag.glyph,
                              selected: selected,
                              variant: tag.id == 'gilding'
                                  ? ShioriBadgeVariant.gilded
                                  : ShioriBadgeVariant.forest,
                              onSelected: (bool next) {
                                setState(() {
                                  if (next) {
                                    _activeTags.add(tag.id);
                                  } else {
                                    _activeTags.remove(tag.id);
                                  }
                                });
                              },
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: ShioriSpacing.lg),
                        const ShioriWaveDivider(height: 18.0),
                        const SizedBox(height: ShioriSpacing.md),
                        Wrap(
                          spacing: ShioriSpacing.lg,
                          runSpacing: ShioriSpacing.md,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: <Widget>[
                            ShioriAvatar(
                              initials: s.t('穆', 'AM'),
                              size: 56.0,
                              statusColor: ShioriGardenTokens.springShoot,
                              semanticLabel: 'Alphonse Mucha',
                            ),
                            ShioriAvatar(
                              initials: s.t('栞', 'SH'),
                              size: 52.0,
                              backgroundColor: colors.goldContainer,
                              statusColor: colors.gold,
                              semanticLabel: 'Shiori Atelier',
                            ),
                            ShioriAvatar(
                              glyph: ShioriGlyphs.peacockFeather,
                              size: 52.0,
                              backgroundColor: colors.leafContainer,
                              semanticLabel: 'Tiffany Glass Studio',
                            ),
                            ShioriAvatar(
                              initials: s.t('羽', 'PN'),
                              size: 48.0,
                              showWreath: false,
                              backgroundColor: colors.primaryContainer,
                              semanticLabel: 'Panache Scriptorium',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: ShioriSpacing.xl),

                  // Botanical Chart + Proportion Bar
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
                          title: s.t('墨迹韵律与成稿曲线', 'Ink Cadence & Folio Output'),
                          caption: s.t(
                            '悬停或点击节点唤起花瓣气泡详情',
                            'Hover or tap data nodes for blooming parchment callouts',
                          ),
                        ),
                        child: ShioriBotanicalChart(
                          data: inkSeries,
                          secondaryData: draftSeries,
                          height: 248.0,
                          primaryLabel: s.t('精绘成稿（页）', 'Illuminated Folios'),
                          secondaryLabel: s.t('线稿初胚（页）', 'Botanical Drafts'),
                          valueFormatter: (double v) => v.round().toString(),
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          ShioriCard(
                            padding: EdgeInsets.all(
                              isCompact ? ShioriSpacing.lg : ShioriSpacing.xl,
                            ),
                            header: AtelierSubHeading(
                              title: s.t('手稿材质构成', 'Folio Material Composition'),
                              caption: s.t(
                                '花窗琉璃胶囊比例条',
                                'Stained-glass capsule proportion bar',
                              ),
                            ),
                            child: ShioriProportionBar(
                              height: 20.0,
                              segments: <ShioriProportionSegment>[
                                ShioriProportionSegment(
                                  label: s.t('棉浆纸页', 'Cotton Vellum'),
                                  value: 44,
                                  color: colors.leaf,
                                ),
                                ShioriProportionSegment(
                                  label: s.t('松烟彩墨', 'Botanical Ink'),
                                  value: 28,
                                  color: colors.wisteria,
                                ),
                                ShioriProportionSegment(
                                  label: s.t('泥金贴饰', 'Gold Leaf'),
                                  value: 18,
                                  color: colors.gold,
                                ),
                                ShioriProportionSegment(
                                  label: s.t('火漆丝带', 'Wax & Ribbon'),
                                  value: 10,
                                  color: colors.error,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: ShioriSpacing.lg),
                          ShioriGroupedList(
                            header: Text(s.t('工坊近期卷册', 'Recent Scriptorium Folios')),
                            footer: Text(
                              s.t('点击条目切换选中状态', 'Tap an entry to mark it active'),
                            ),
                            cornerOrnaments: true,
                            children: <Widget>[
                              ShioriListTile(
                                leadingGlyph: ShioriGlyphs.manuscriptScroll,
                                title: Text(s.t('《鸢尾花序谱》', 'Iris Herbarium Vol. I')),
                                subtitle: Text(s.t('49 页 · 已敷泥金', '49 folios · Gilded')),
                                trailing: ShioriBadge(
                                  label: s.t('定稿', 'DONE'),
                                  variant: ShioriBadgeVariant.forest,
                                  compact: true,
                                ),
                                selected: _selectedManuscript == 0,
                                onTap: () => setState(() => _selectedManuscript = 0),
                              ),
                              ShioriListTile(
                                leadingGlyph: ShioriGlyphs.inkwell,
                                title: Text(s.t('《暮色紫藤吟》', 'Twilight Wisteria Notes')),
                                subtitle: Text(s.t('32 页 · 校样中', '32 folios · Proofing')),
                                trailing: ShioriBadge(
                                  label: s.t('新稿', 'NEW'),
                                  variant: ShioriBadgeVariant.springBud,
                                  compact: true,
                                ),
                                selected: _selectedManuscript == 1,
                                onTap: () => setState(() => _selectedManuscript = 1),
                              ),
                              ShioriListTile(
                                leadingGlyph: ShioriGlyphs.peacockFeather,
                                title: Text(s.t('《琉璃蜻蜓图稿》', 'Dragonfly Cameo Study')),
                                subtitle: Text(s.t('18 页 · 勾勒线稿', '18 folios · Linework')),
                                trailing: ShioriBadge(
                                  label: s.t('草绘', 'DRAFT'),
                                  variant: ShioriBadgeVariant.wisteria,
                                  compact: true,
                                ),
                                selected: _selectedManuscript == 2,
                                onTap: () => setState(() => _selectedManuscript = 2),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: ShioriSpacing.xl),

                  // Timeline + Accordion
                  AtelierResponsiveGrid(
                    desktopBreakpoint: 900.0,
                    tabletBreakpoint: 900.0,
                    children: <Widget>[
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          AtelierSubHeading(
                            title: s.t('卷册生长时间轴', 'Illuminated Timeline'),
                            caption: s.t(
                              '起伏纵向藤茎串联已完成、进行中与未来里程碑',
                              'Undulating vertical vine stem connecting manuscript milestones',
                            ),
                          ),
                          const SizedBox(height: ShioriSpacing.lg),
                          ShioriTimeline(
                            onEntryTap: (int idx) {
                              ShioriToast.show(
                                context,
                                title: s.t('里程碑 #${idx + 1}', 'Milestone #${idx + 1}'),
                                message: s.t(
                                  '正在查阅手稿工坊进度记录。',
                                  'Inspecting scriptorium milestone entry.',
                                ),
                                variant: ShioriFeedbackVariant.info,
                              );
                            },
                            entries: <ShioriTimelineEntry>[
                              ShioriTimelineEntry(
                                timestamp: s.t('三月 · 立春', 'MARCH · SPROUT'),
                                title: s.t('采摘纸纹与色板奠基', 'Pigments & Parchment Ground'),
                                subtitle: s.t('四套昼夜新艺术色系确立', 'Four daylight & moonlight schemes'),
                                description: s.t(
                                  '完成穆夏花园、暮色紫藤、蒂芙尼孔雀与金秋莎拉全套对比度校验。',
                                  'Verified WCAG contrast across Mucha Garden, Twilight Wisteria, Tiffany Peacock, and Autumn Sarah.',
                                ),
                                glyph: ShioriGlyphs.sprout,
                                status: ShioriTimelineStatus.completed,
                              ),
                              ShioriTimelineEntry(
                                timestamp: s.t('五月 · 小满', 'MAY · BLOOM'),
                                title: s.t('四十四枚纹章与双层中文字体', '44 Glyphs & Dual CJK Serifs'),
                                subtitle: s.t('霞鹜新致宋 × 朱雀仿宋 内嵌完成', 'LXGW Neo ZhiSong × Zhuque Fangsong'),
                                description: s.t(
                                  '无需外部网络 CDN，开箱即享东西方衬线混排韵律。',
                                  'Zero network CDN dependency — shipped directly inside the package assets.',
                                ),
                                glyph: ShioriGlyphs.blossomRosette,
                                status: ShioriTimelineStatus.active,
                                trailing: ShioriBadge(
                                  label: s.t('盛放中', 'BLOOMING'),
                                  variant: ShioriBadgeVariant.springBud,
                                  compact: true,
                                ),
                              ),
                              ShioriTimelineEntry(
                                timestamp: s.t('七月 · 待启', 'JULY · UPCOMING'),
                                title: s.t('金箔装订与典藏展刊', 'Gilded Folio Publication'),
                                subtitle: s.t('v1.0 温室全集发布', 'Conservatory v1.0 edition'),
                                description: s.t(
                                  '增补更多交互图表与可打印标本排版模板。',
                                  'Additional botanical chart variants and archival layout specimens.',
                                ),
                                glyph: ShioriGlyphs.waxSeal,
                                status: ShioriTimelineStatus.upcoming,
                              ),
                            ],
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          AtelierSubHeading(
                            title: s.t('植物学问答卷', 'Conservatory Accordion'),
                            caption: s.t(
                              '点击展开查看设计原则与字体配方',
                              'Expand each gilded panel to inspect craft notes',
                            ),
                          ),
                          const SizedBox(height: ShioriSpacing.lg),
                          ShioriAccordion(
                            cornerOrnaments: true,
                            items: <ShioriAccordionItem>[
                              ShioriAccordionItem(
                                id: 'pure',
                                initiallyExpanded: true,
                                glyph: ShioriGlyphs.ivyLeaf,
                                title: s.t('为何零 Material / Cupertino？', 'Why zero Material / Cupertino?'),
                                subtitle: s.t('纯粹 widgets 层的意义', 'Built strictly on widgets.dart'),
                                child: Text(
                                  s.t(
                                    '剥离固有材质阴影与硬朗涟漪，让每一处交互都遵循 550ms–700ms 植物绽放曲线与手工贝塞尔轮廓。',
                                    'Free from Material ripples and Cupertino chrome, every control follows 550–700ms botanical motion and custom Bézier geometry.',
                                  ),
                                  style: text.bodySm.copyWith(color: colors.ink),
                                ),
                              ),
                              ShioriAccordionItem(
                                id: 'type',
                                glyph: ShioriGlyphs.quill,
                                title: s.t('双层中文排印如何搭配？', 'How is dual CJK typography paired?'),
                                subtitle: s.t('新致宋标题 × 朱雀仿宋正文', 'Neo ZhiSong titles × Zhuque prose'),
                                child: Text(
                                  s.t(
                                    '标题、导航与铭牌采用 Playfair Display × 霞鹜新致宋 彰显高对比雕刻感；副标、长文与斜注采用 Cormorant Garamond × 朱雀仿宋 传递书卷气。',
                                    'Headings, titles, and rubrics pair Playfair Display with LXGW Neo ZhiSong; prose and captions pair Cormorant Garamond with Zhuque Fangsong.',
                                  ),
                                  style: text.bodySm.copyWith(color: colors.ink),
                                ),
                              ),
                              ShioriAccordionItem(
                                id: 'shader',
                                glyph: ShioriGlyphs.sparkleDew,
                                title: s.t('没有着色器支持时怎么办？', 'What if GLSL shaders are disabled?'),
                                subtitle: s.t('优雅的 Voronoi 与纸纹回退', 'Procedural Voronoi fallback'),
                                child: Text(
                                  s.t(
                                    'TiffanyGlass 与 ParchmentBackdrop 均内置精绘 Canvas 回退方案，可在花园法则展馆随时切换对比。',
                                    'Both TiffanyGlass and parchment backdrop ship rich procedural Canvas fallbacks — toggle GLSL shaders live inside Garden Laws.',
                                  ),
                                  style: text.bodySm.copyWith(color: colors.ink),
                                ),
                              ),
                            ],
                          ),
                        ],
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
}
