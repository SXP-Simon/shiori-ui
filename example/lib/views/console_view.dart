import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:shiori_ui/shiori_ui.dart';

import '../showcase_data.dart';

/// View 1 — `群聊日报 · 控制台` (AstrBot Demo Console recreated in pure `shiori_ui`).
class ConsoleView extends StatefulWidget {
  const ConsoleView({super.key});

  @override
  State<ConsoleView> createState() => _ConsoleViewState();
}

class _ConsoleViewState extends State<ConsoleView> {
  final Set<String> _bookmarkedTopicIds = <String>{'t1', 't3'};
  final Set<String> _bookmarkedQuoteIds = <String>{'q1'};

  Timer? _pipelineTimer;
  bool _isRunning = false;
  int _activeStep = 4; // 0..3 while running, 4 when all completed.
  double _stepProgress = 1.0;

  @override
  void dispose() {
    _pipelineTimer?.cancel();
    super.dispose();
  }

  void _startSimulatedAnalysis() {
    if (_isRunning) return;
    _pipelineTimer?.cancel();
    setState(() {
      _isRunning = true;
      _activeStep = 0;
      _stepProgress = 0.25;
    });

    _pipelineTimer = Timer.periodic(const Duration(milliseconds: 400), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _stepProgress += 0.38;
        if (_stepProgress >= 1.0) {
          _activeStep += 1;
          _stepProgress = 0.22;
        }
        if (_activeStep >= ShowcaseData.completedPipelineStages.length) {
          timer.cancel();
          _pipelineTimer = null;
          _isRunning = false;
          _activeStep = ShowcaseData.completedPipelineStages.length;
          _stepProgress = 1.0;
          ShioriToast.show(
            context,
            message: '日报渲染完成 · 耗时 3.2s',
            tone: ShioriToastTone.success,
          );
        }
      });
    });
  }

  List<ShioriPipelineStage> _currentStages() {
    const base = ShowcaseData.completedPipelineStages;
    final list = <ShioriPipelineStage>[];
    for (var i = 0; i < base.length; i++) {
      final template = base[i];
      if (!_isRunning || i < _activeStep) {
        list.add(template);
      } else if (i == _activeStep) {
        list.add(
          ShioriPipelineStage(
            id: template.id,
            title: template.title,
            subtitle: template.subtitle,
            status: ShioriStageStatus.running,
            durationLabel: '进行中',
            tokenLabel: template.tokenLabel,
            progress: _stepProgress.clamp(0.12, 0.96),
            logs: template.logs.take(2).toList(),
          ),
        );
      } else {
        list.add(
          ShioriPipelineStage(
            id: template.id,
            title: template.title,
            subtitle: '等待上一阶段完成后启动。',
            status: ShioriStageStatus.pending,
          ),
        );
      }
    }
    return list;
  }

  void _openFullReport() {
    showShioriSideSheet<void>(
      context,
      title: '星屑茶话会 · 每日日报',
      subtitle: '2026年12月25日 · 样本 1,428 条消息 · 耗时 3.2s',
      builder: (BuildContext sheetContext) {
        final colors = sheetContext.colors;
        final text = sheetContext.shioriText;
        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const Wrap(
                spacing: 10,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  ShioriStampBadge(label: '已定稿', compact: true),
                  ShioriBadge(
                    label: '9 个话题聚类',
                    tone: ShioriBadgeTone.primary,
                  ),
                  ShioriBadge(
                    label: '64 位活跃群友',
                    tone: ShioriBadgeTone.success,
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                '今日综述',
                style: text.headlineSmall.copyWith(color: colors.foreground),
              ),
              const SizedBox(height: 8),
              Text(
                '今天群聊在午休与晚间 20:00–22:30 迎来两个清晰高峰。讨论主线围绕纯自绘 Flutter 动效、'
                '弹簧阻尼手感以及中日混排的衬线字体美学展开；深夜段落则转为安静的读后感交换。',
                style: text.bodyMedium.copyWith(
                  color: colors.mutedForeground,
                  height: 1.72,
                ),
              ),
              const SizedBox(height: 22),
              const ShioriProportionBar(
                title: '话题分布',
                segments: ShowcaseData.topicDistribution,
              ),
              const SizedBox(height: 24),
              for (final topic in ShowcaseData.topics.take(3)) ...<Widget>[
                ShioriCard(
                  padding: const EdgeInsets.all(16),
                  showShadow: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          ShioriBadge(
                            label: topic.tag,
                            tone: topic.tone,
                            compact: true,
                          ),
                          const Spacer(),
                          Text(
                            topic.peakWindow,
                            style: text.monoSmall.copyWith(
                              color: colors.faintForeground,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        topic.title,
                        style: text.titleSmall.copyWith(color: colors.foreground),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        topic.summary,
                        style: text.bodySmall.copyWith(
                          color: colors.mutedForeground,
                          height: 1.6,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],
              const SizedBox(height: 10),
              ShioriQuoteCard(
                quote: ShowcaseData.quotes.first.quote,
                author: ShowcaseData.quotes.first.author,
                role: ShowcaseData.quotes.first.role,
                timestamp: ShowcaseData.quotes.first.timestamp,
                commentary: ShowcaseData.quotes.first.commentary,
                stampLabel: '精选',
              ),
              const SizedBox(height: 20),
              Align(
                alignment: Alignment.centerRight,
                child: ShioriButton(
                  label: '关闭阅读抽屉',
                  variant: ShioriButtonVariant.outline,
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        ShioriSectionHeader(
          index: '01',
          title: '群日常分析控制台',
          subtitle: '以 AstrBot Demo 控制台为灵感构建的群聊分析工作台，演示实时管线、双序列曲线与画像卡片。',
          trailing: ShioriBadge(
            label: _isRunning ? '管线执行中' : '模拟群组 · 星屑茶话会',
            tone: _isRunning ? ShioriBadgeTone.info : ShioriBadgeTone.success,
            dot: true,
          ),
        ),
        const SizedBox(height: 18),

        // Action Bar
        Wrap(
          spacing: 10,
          runSpacing: 10,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            ShioriButton(
              label: _isRunning ? '分析中…' : '发起模拟分析',
              variant: ShioriButtonVariant.primary,
              leadingIcon: _isRunning ? null : ShioriIcons.sparkle,
              loading: _isRunning,
              onPressed: _isRunning ? null : _startSimulatedAnalysis,
            ),
            ShioriButton(
              label: '展开完整报告',
              variant: ShioriButtonVariant.editorial,
              trailingIcon: ShioriIcons.arrowUpRight,
              onPressed: _openFullReport,
            ),
            const ShioriKbd(label: '2026-12-25'),
          ],
        ),

        const SizedBox(height: 26),

        // KPI Row
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final cols = constraints.maxWidth >= 1040
                ? 4
                : (constraints.maxWidth >= 520 ? 2 : 1);
            return _ConsoleGrid(
              columns: cols,
              spacing: 14,
              runSpacing: 14,
              children: <Widget>[
                ShioriStatCard(
                  label: '今日消息',
                  value: '1,428',
                  delta: '+24.6%',
                  deltaPositive: true,
                  caption: '较昨日多出 282 条',
                  icon: ShioriIcons.fileText,
                  sparkline: const <double>[64, 78, 72, 95, 118, 108, 142, 168],
                  onTap: () => ShioriToast.show(
                    context,
                    message: '晚间 20:00 达到峰值 168 条/时',
                    tone: ShioriToastTone.info,
                  ),
                ),
                ShioriStatCard(
                  label: '活跃群友',
                  value: '64',
                  delta: '+12.3%',
                  deltaPositive: true,
                  caption: '核心讨论者 18 人',
                  icon: ShioriIcons.user,
                  accentColor: colors.info,
                  sparkline: const <double>[32, 38, 41, 46, 52, 49, 59, 64],
                  onTap: () => ShioriToast.show(
                    context,
                    message: '连续 7 天活跃成员 29 人',
                    tone: ShioriToastTone.info,
                  ),
                ),
                ShioriStatCard(
                  label: '话题聚类',
                  value: '9',
                  delta: '+2',
                  deltaPositive: true,
                  caption: '3 个话题持续超 3 小时',
                  icon: ShioriIcons.hash,
                  accentColor: colors.secondary,
                  sparkline: const <double>[4, 5, 6, 5, 7, 8, 7, 9],
                  onTap: () => ShioriToast.show(
                    context,
                    message: '聚类轮廓系数 0.71（高聚合）',
                    tone: ShioriToastTone.success,
                  ),
                ),
                ShioriStatCard(
                  label: 'Token 消耗',
                  value: '18.4k',
                  delta: '-8.1%',
                  deltaPositive: false,
                  caption: '较上周均值节省 1.6k',
                  icon: ShioriIcons.terminal,
                  accentColor: colors.warning,
                  sparkline: const <double>[22, 24, 21, 20, 19.5, 19.1, 18.8, 18.4],
                  onTap: () => ShioriToast.show(
                    context,
                    message: '已启用语义去重与短窗口压缩',
                    tone: ShioriToastTone.warning,
                  ),
                ),
              ],
            );
          },
        ),

        const SizedBox(height: 22),

        // 2-Column Analytics: Line Chart + Proportion Bars
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final isWide = constraints.maxWidth >= 960;

            final chartCard = ShioriCard(
              padding: const EdgeInsets.all(20),
              child: ShioriLineChart(
                title: '24 小时消息与 Token 趋势',
                subtitle: '移动鼠标查看十字准星读数，点击图例可单独聚焦某条序列。',
                labels: ShowcaseData.chartLabels,
                height: 240,
                valueFormatter: (double v) => v.round().toString(),
                series: <ShioriChartSeries>[
                  ShioriChartSeries(
                    name: '消息活跃度',
                    values: ShowcaseData.messageTrend,
                    color: colors.primary,
                    fillArea: true,
                  ),
                  ShioriChartSeries(
                    name: 'Token (×100)',
                    values: ShowcaseData.tokenTrendHundreds,
                    color: colors.secondary,
                    fillArea: false,
                    dashed: true,
                  ),
                ],
              ),
            );

            final proportionCard = ShioriCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const ShioriProportionBar(
                    title: '话题分布占比',
                    segments: ShowcaseData.topicDistribution,
                  ),
                  const SizedBox(height: 24),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.border.withValues(alpha: 0.65),
                    ),
                    child: const SizedBox(height: 0.75),
                  ),
                  const SizedBox(height: 22),
                  const ShioriProportionBar(
                    title: '模型调用占比',
                    segments: ShowcaseData.modelUsage,
                  ),
                ],
              ),
            );

            if (isWide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(flex: 7, child: chartCard),
                  const SizedBox(width: 16),
                  Expanded(flex: 5, child: proportionCard),
                ],
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                chartCard,
                const SizedBox(height: 16),
                proportionCard,
              ],
            );
          },
        ),

        const SizedBox(height: 20),

        // Pipeline Tracker
        ShioriPipelineTracker(
          title: '分析执行管线',
          subtitle: '点击任一阶段展开等宽日志抽屉',
          initiallyExpandedStageId: 'cluster',
          stages: _currentStages(),
          trailing: _isRunning
              ? const ShioriLoading(size: 18, strokeWidth: 2.0)
              : const ShioriBadge(
                  label: '3.2s',
                  tone: ShioriBadgeTone.success,
                  icon: ShioriIcons.clock,
                  compact: true,
                ),
        ),

        const SizedBox(height: 48),

        // 02: Topic Summaries with Bookmarks
        const ShioriSectionHeader(
          index: '02',
          title: '话题总结',
          subtitle: '点击卡片右上角的「栞」丝带书签，感受弹性垂落物理反馈。',
        ),
        const SizedBox(height: 18),
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final cols = constraints.maxWidth >= 760 ? 2 : 1;
            return _ConsoleGrid(
              columns: cols,
              spacing: 14,
              runSpacing: 14,
              children: <Widget>[
                for (final topic in ShowcaseData.topics)
                  _TopicSummaryCard(
                    topic: topic,
                    bookmarked: _bookmarkedTopicIds.contains(topic.id),
                    onToggleBookmark: () {
                      final added = !_bookmarkedTopicIds.contains(topic.id);
                      setState(() {
                        if (added) {
                          _bookmarkedTopicIds.add(topic.id);
                        } else {
                          _bookmarkedTopicIds.remove(topic.id);
                        }
                      });
                      ShioriToast.show(
                        context,
                        message: added ? '已夹入书签：${topic.tag}' : '已取下书签',
                        tone: ShioriToastTone.neutral,
                        icon: ShioriIcons.bookmark,
                      );
                    },
                  ),
              ],
            );
          },
        ),

        const SizedBox(height: 48),

        // 03: Persona Cards
        const ShioriSectionHeader(
          index: '03',
          title: '群友画像',
          subtitle: '由几何光环徽章、授称号、24 小时发言节律与性格标签构成的人物速写。',
        ),
        const SizedBox(height: 18),
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final cols = constraints.maxWidth >= 960
                ? 3
                : (constraints.maxWidth >= 620 ? 2 : 1);
            return _ConsoleGrid(
              columns: cols,
              spacing: 14,
              runSpacing: 14,
              children: <Widget>[
                for (final p in ShowcaseData.personas)
                  ShioriPersonaCard(
                    name: p.name,
                    title: p.title,
                    summary: p.summary,
                    traits: p.traits,
                    activityBars: p.activityBars,
                    messageCount: p.messageCount,
                    rank: p.rank,
                    onTap: () => ShioriToast.show(
                      context,
                      message: '${p.name} · ${p.title}（${p.messageCount} 条发言）',
                      tone: ShioriToastTone.info,
                    ),
                  ),
              ],
            );
          },
        ),

        const SizedBox(height: 48),

        // 04: Daily Quotes
        const ShioriSectionHeader(
          index: '04',
          title: '每日金句',
          subtitle: '明朝体角括号「」、朱砂篆刻小印与群聊锐评注脚。',
        ),
        const SizedBox(height: 18),
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final cols = constraints.maxWidth >= 820 ? 2 : 1;
            return _ConsoleGrid(
              columns: cols,
              spacing: 14,
              runSpacing: 14,
              equalHeight: false,
              children: <Widget>[
                for (final q in ShowcaseData.quotes)
                  ShioriQuoteCard(
                    quote: q.quote,
                    author: q.author,
                    role: q.role,
                    timestamp: q.timestamp,
                    commentary: q.commentary,
                    stampLabel: q.stampLabel,
                    showBookmark: true,
                    bookmarked: _bookmarkedQuoteIds.contains(q.id),
                    onBookmarkToggle: () {
                      setState(() {
                        if (!_bookmarkedQuoteIds.add(q.id)) {
                          _bookmarkedQuoteIds.remove(q.id);
                        }
                      });
                    },
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _TopicSummaryCard extends StatelessWidget {
  const _TopicSummaryCard({
    required this.topic,
    required this.bookmarked,
    required this.onToggleBookmark,
  });

  final ShowcaseTopic topic;
  final bool bookmarked;
  final VoidCallback onToggleBookmark;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.shioriText;
    return ShioriCard(
      showBookmark: true,
      bookmarked: bookmarked,
      onBookmarkToggle: onToggleBookmark,
      padding: const EdgeInsets.all(20),
      header: Wrap(
        spacing: 8,
        runSpacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: <Widget>[
          ShioriBadge(label: topic.tag, tone: topic.tone, compact: true),
          Text(
            topic.peakWindow,
            style: text.monoSmall.copyWith(
              fontSize: 11,
              color: colors.faintForeground,
            ),
          ),
        ],
      ),
      footer: Row(
        children: <Widget>[
          Text(
            topic.heat,
            style: text.labelSmall.copyWith(color: colors.mutedForeground),
          ),
          const Spacer(),
          Text(
            '${topic.participants} 人参与',
            style: text.monoSmall.copyWith(
              fontSize: 11,
              color: colors.faintForeground,
            ),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            topic.title,
            style: text.headlineSmall.copyWith(
              fontSize: 17,
              color: colors.foreground,
              height: 1.38,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            topic.summary,
            style: text.bodyMedium.copyWith(
              color: colors.mutedForeground,
              height: 1.66,
            ),
          ),
        ],
      ),
    );
  }
}

class _ConsoleGrid extends StatelessWidget {
  const _ConsoleGrid({
    required this.columns,
    required this.spacing,
    required this.runSpacing,
    required this.children,
    this.equalHeight = true,
  });

  final int columns;
  final double spacing;
  final double runSpacing;
  final List<Widget> children;
  final bool equalHeight;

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
      final row = Row(
        crossAxisAlignment:
            equalHeight ? CrossAxisAlignment.stretch : CrossAxisAlignment.start,
        children: <Widget>[
          for (var j = 0; j < columns; j++) ...<Widget>[
            if (j > 0) SizedBox(width: spacing),
            Expanded(
              child: j < slice.length ? slice[j] : const SizedBox.shrink(),
            ),
          ],
        ],
      );
      rows.add(equalHeight ? IntrinsicHeight(child: row) : row);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    );
  }
}
