import 'package:flutter/widgets.dart';
import 'package:shiori_ui/shiori_ui.dart';

import '../showcase_data.dart';

/// View 2 — `数字花园 · 排版全景` (HelianNuits literary blog homage with
/// Roman chapters, all 5 admonitions, Dart & Diff code blocks, vinyl audio card,
/// and FAQ accordion).
class GardenView extends StatelessWidget {
  const GardenView({super.key});

  void _openChapterSheet(BuildContext context, ShowcaseChapter chapter) {
    showShioriBottomSheet<void>(
      context,
      title: '${chapter.numeral} · ${chapter.title}',
      builder: (BuildContext sheetContext) {
        final colors = sheetContext.colors;
        final text = sheetContext.shioriText;
        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Wrap(
                spacing: 10,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  ShioriStampBadge(label: chapter.tag, compact: true),
                  Text(
                    '${chapter.date} · 约 ${chapter.readingTime}',
                    style: text.monoSmall.copyWith(color: colors.faintForeground),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                chapter.subtitle,
                style: text.quote.copyWith(color: colors.foreground),
              ),
              const SizedBox(height: 16),
              ShioriSurface(
                level: ShioriSurfaceLevel.block,
                borderRadius: ShioriRadius.md,
                padding: const EdgeInsets.all(18),
                child: Text(
                  chapter.excerpt,
                  style: text.bodyLarge.copyWith(
                    color: colors.mutedForeground,
                    height: 1.82,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Align(
                alignment: Alignment.centerRight,
                child: ShioriButton(
                  label: '合上书页',
                  variant: ShioriButtonVariant.editorial,
                  onPressed: () => Navigator.of(sheetContext).maybePop(),
                ),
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
          title: '数字花园与文学排版',
          subtitle: '致敬 HelianNuits 的罗马数字卷首节奏、五种语义批注、高亮代码块与随笔音记。',
          trailing: ShioriStampBadge(label: '随笔集', compact: true),
        ),
        const SizedBox(height: 20),

        // I–V Roman Numeral Chapter Strip Cards
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final cols = constraints.maxWidth >= 1060
                ? 5
                : (constraints.maxWidth >= 680
                    ? 3
                    : (constraints.maxWidth >= 360 ? 2 : 1));
            return _GardenGrid(
              columns: cols,
              spacing: 12,
              runSpacing: 12,
              children: <Widget>[
                for (final chapter in ShowcaseData.chapters)
                  _ChapterCard(
                    chapter: chapter,
                    onTap: () => _openChapterSheet(context, chapter),
                  ),
              ],
            );
          },
        ),

        const SizedBox(height: 48),

        // All 5 Callout Admonitions
        const ShioriSectionHeader(
          index: '02',
          title: '五式语义批注',
          subtitle: '覆盖 note / tip / important / warning / caution；重要与谨慎批注支持点击折叠。',
        ),
        const SizedBox(height: 18),
        const ShioriCallout(
          type: ShioriCalloutType.note,
          title: 'NOTE · 纸面说明',
          body: '和纸宣纸主题采用低饱和暖白 (#FAFBF7) 与松烟墨色 (#202124)，降低长文阅读时的眩光疲劳。',
        ),
        const SizedBox(height: 12),
        const ShioriCallout(
          type: ShioriCalloutType.tip,
          title: 'TIP · 排版建议',
          body: '在数字指标、版本号与代码行号处统一启用 tabular figures，避免内容变化时产生横向抖动。',
        ),
        const SizedBox(height: 12),
        const ShioriCallout(
          type: ShioriCalloutType.important,
          title: 'IMPORTANT · 核心约束（点击折叠）',
          collapsible: true,
          initiallyExpanded: true,
          body: 'Shiori UI 完全独立于 Material 设计系统。如需弹出对话层或命令面板，请确保 BuildContext 位于 ShioriApp 的 Navigator 之下。',
        ),
        const SizedBox(height: 12),
        const ShioriCallout(
          type: ShioriCalloutType.warning,
          title: 'WARNING · 光学提醒',
          body: '大面积叠加多层 BackdropFilter 会增加 GPU 合成开销；可在低性能设备上通过 ShioriGlassScope 一键降级为实色纸面。',
        ),
        const SizedBox(height: 12),
        const ShioriCallout(
          type: ShioriCalloutType.caution,
          title: 'CAUTION · 动效礼仪（点击展开）',
          collapsible: true,
          initiallyExpanded: false,
          body: '当用户开启系统级「减少动态效果」时，ShioriMotionContext 会自动将时长归零并停止无限循环微动，请勿绕过该判断强制播放高幅度动画。',
        ),

        const SizedBox(height: 48),

        // Shiki-inspired Code Blocks
        const ShioriSectionHeader(
          index: '03',
          title: '代码与差异高亮',
          subtitle: '内置正则语法着色、行号槽、重点行强调与 Diff 红绿浸染，点击复制按钮即时弹出浮窗提示。',
        ),
        const SizedBox(height: 18),
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final isWide = constraints.maxWidth >= 1060;
            final dartBlock = ShioriCodeBlock(
              code: ShowcaseData.dartSampleCode,
              language: 'dart',
              filename: 'example/lib/main.dart',
              highlightedLines: const <int>{9, 10, 12, 13, 19, 20},
              onCopied: () => ShioriToast.show(
                context,
                message: '已复制 Dart 示例代码',
                tone: ShioriToastTone.success,
              ),
            );
            final diffBlock = ShioriCodeBlock(
              code: ShowcaseData.diffSampleCode,
              language: 'diff',
              filename: 'theme_migration.diff',
              enableDiff: true,
              onCopied: () => ShioriToast.show(
                context,
                message: '已复制 Diff 迁移补丁',
                tone: ShioriToastTone.info,
              ),
            );

            if (isWide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(child: dartBlock),
                  const SizedBox(width: 16),
                  Expanded(child: diffBlock),
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                dartBlock,
                const SizedBox(height: 16),
                diffBlock,
              ],
            );
          },
        ),

        const SizedBox(height: 48),

        // Vinyl Audio Card & Liner Notes
        const ShioriSectionHeader(
          index: '04',
          title: '随笔音记',
          subtitle: '旋转黑胶唱片与可拖拽的 28 柱声波进度条，点击播放按钮感受独立演播状态。',
        ),
        const SizedBox(height: 18),
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final isWide = constraints.maxWidth >= 860;
            final player = ShioriAudioCard(
              title: '所以我回归了天空 · 夜想曲',
              artist: '夜行观测站',
              album: '深夜散文集 · SIDE A',
              duration: const Duration(minutes: 3, seconds: 42),
              waveform: ShowcaseData.audioWaveform,
              accentColor: colors.secondary,
            );
            final notes = ShioriCard(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      ShioriIcon(
                        ShioriIcons.music,
                        size: 16,
                        color: colors.secondary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '唱片附注 · Liner Notes',
                        style: text.titleSmall.copyWith(color: colors.foreground),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '“写完最后一个括号的时候，窗外刚好起风。把唱针落回第一圈细纹，'
                    '让慢速钢琴和宣纸纤维一起陪屏幕再亮十分钟。”',
                    style: text.quote.copyWith(
                      fontSize: 15.5,
                      color: colors.foreground,
                      height: 1.75,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      ShioriBadge(
                        label: '独立播放模式',
                        tone: ShioriBadgeTone.secondary,
                        compact: true,
                      ),
                      ShioriBadge(
                        label: '支持拖拽声波定位',
                        tone: ShioriBadgeTone.neutral,
                        compact: true,
                      ),
                    ],
                  ),
                ],
              ),
            );

            if (isWide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(flex: 6, child: player),
                  const SizedBox(width: 16),
                  Expanded(flex: 5, child: notes),
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                player,
                const SizedBox(height: 14),
                notes,
              ],
            );
          },
        ),

        const SizedBox(height: 48),

        // FAQ Accordion
        const ShioriSectionHeader(
          index: '05',
          title: '开始前的几个问题',
          subtitle: '展开手风琴条目，查看关于无 Material 架构、表面层级与渲染性能的说明。',
        ),
        const SizedBox(height: 18),
        for (var i = 0; i < ShowcaseData.faqs.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(height: 12),
          ShioriCollapsible(
            index: ShowcaseData.faqs[i].index,
            title: ShowcaseData.faqs[i].question,
            subtitle: ShowcaseData.faqs[i].subtitle,
            initiallyExpanded: i == 0,
            child: Text(ShowcaseData.faqs[i].answer),
          ),
        ],
      ],
    );
  }
}

class _ChapterCard extends StatelessWidget {
  const _ChapterCard({
    required this.chapter,
    required this.onTap,
  });

  final ShowcaseChapter chapter;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.shioriText;

    return ShioriCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text(
                chapter.numeral,
                style: text.displayMedium.copyWith(
                  fontSize: 28,
                  height: 1.0,
                  color: colors.secondary,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  chapter.date,
                  textAlign: TextAlign.right,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.monoSmall.copyWith(
                    fontSize: 10.5,
                    color: colors.faintForeground,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          DecoratedBox(
            decoration: BoxDecoration(
              color: colors.border.withValues(alpha: 0.7),
            ),
            child: const SizedBox(width: 24, height: 1),
          ),
          const SizedBox(height: 12),
          Text(
            chapter.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: text.headlineSmall.copyWith(
              fontSize: 15.5,
              color: colors.foreground,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            chapter.subtitle,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: text.bodySmall.copyWith(
              color: colors.mutedForeground,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              Flexible(
                child: ShioriBadge(
                  label: chapter.tag,
                  tone: ShioriBadgeTone.neutral,
                  compact: true,
                ),
              ),
              const SizedBox(width: 6),
              ShioriIcon(
                ShioriIcons.arrowUpRight,
                size: 13.5,
                color: colors.faintForeground,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GardenGrid extends StatelessWidget {
  const _GardenGrid({
    required this.columns,
    required this.spacing,
    required this.runSpacing,
    required this.children,
  });

  final int columns;
  final double spacing;
  final double runSpacing;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i += columns) {
      final slice = children.sublist(
        i,
        (i + columns).clamp(0, children.length),
      );
      if (i > 0) {
        rows.add(SizedBox(height: runSpacing));
      }
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              for (var j = 0; j < columns; j++) ...<Widget>[
                if (j > 0) SizedBox(width: spacing),
                Expanded(
                  child: j < slice.length ? slice[j] : const SizedBox.shrink(),
                ),
              ],
            ],
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    );
  }
}
