import 'package:flutter/material.dart';
import 'package:shiori_ui/shiori_ui.dart';

/// Interactive, offline examples with local state. The surrounding showcase
/// supplies the active palette, locale, density and text scale.
class ControlCatalog extends StatefulWidget {
  const ControlCatalog({super.key});

  @override
  State<ControlCatalog> createState() => _ControlCatalogState();
}

enum _ButtonState { normal, disabled, busy }

class _ControlCatalogState extends State<ControlCatalog> {
  final _query = TextEditingController();
  final _name = TextEditingController(text: 'Shiori');
  final _scroll = ScrollController();
  var _state = _ButtonState.normal;
  var _progress = .4;
  var _failure = true;
  var _saved = false;
  var _sensitive = false;
  var _removable = true;
  var _allowChanges = true;
  var _season = 0;
  var _pinned = false;
  var _boosted = true;
  var _snoozed = false;

  String _tr(String zh, String en) =>
      Localizations.localeOf(context).languageCode == 'zh' ? zh : en;

  @override
  void dispose() {
    _scroll.dispose();
    _query.dispose();
    _name.dispose();
    super.dispose();
  }

  void _filter(String _) {
    if (_scroll.hasClients) _scroll.jumpTo(0);
    setState(() {});
  }

  void _remove() {
    setState(() => _removable = false);
    showNouveauToast(
      context,
      _tr('已移除标签', 'Tag removed'),
      useRootOverlay: false,
      tone: NouveauToastTone.success,
      action: (
        label: _tr('撤销', 'Undo'),
        onTap: () {
          if (mounted) setState(() => _removable = true);
        },
      ),
    );
  }

  Widget _buttons() => Wrap(
    spacing: 8,
    runSpacing: 10,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      for (final mode in _ButtonState.values)
        NouveauChip.choice(
          label: Text(switch (mode) {
            _ButtonState.normal => _tr('可用', 'Enabled'),
            _ButtonState.disabled => _tr('禁用', 'Disabled'),
            _ButtonState.busy => _tr('忙碌', 'Busy'),
          }),
          selected: _state == mode,
          onSelected: (_) => setState(() => _state = mode),
        ),
      const SizedBox(width: double.infinity),
      for (final variant in NouveauButtonVariant.values)
        NouveauButton(
          label: Text(variant.name),
          variant: variant,
          loading: _state == _ButtonState.busy,
          loadingLabel: _tr('处理中', 'Working'),
          onPressed: _state == _ButtonState.normal
              ? () => showNouveauToast(
                  context,
                  variant.name,
                  useRootOverlay: false,
                )
              : null,
        ),
    ],
  );

  Widget _segments() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      NouveauSwitchTile(
        title: Text(_tr('允许切换', 'Allow changes')),
        value: _allowChanges,
        onChanged: (value) => setState(() => _allowChanges = value),
      ),
      const SizedBox(height: 8),
      PrismSegmentedPill<int>(
        enabled: _allowChanges,
        adaptToWidth: true,
        selected: _season,
        options: [
          PillOption(value: 0, label: _tr('春季', 'Spring')),
          PillOption(value: 1, label: _tr('夏季', 'Summer')),
          PillOption(value: 2, label: _tr('秋季', 'Autumn')),
          PillOption(value: 3, label: _tr('冬季', 'Winter')),
        ],
        onChanged: (value) => setState(() => _season = value),
      ),
    ],
  );

  Widget _poster() {
    final title = _tr('海边来信', 'A Coastal Letter');
    final action = _pinned ? _tr('取消置顶', 'Unpin') : _tr('置顶海报', 'Pin poster');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _tr(
            '长按、右键或按 Shift+F10 试试置顶。',
            'Long press, right-click or press Shift+F10 to pin.',
          ),
          style: Theme.of(context).textTheme.helpParagraph,
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: 136,
          child: NouveauPosterCard(
            title: title,
            placeholder: const NouveauBotanicalPlaceholder(),
            badgeFallback: _pinned ? _tr('已置顶', 'Pinned') : null,
            onTap: () =>
                showNouveauToast(context, title, useRootOverlay: false),
            secondaryActionLabel: action,
            onSecondaryAction: () async {
              final confirmed = await showNouveauConfirmation(
                context: context,
                title: action,
                message: title,
                confirmLabel: action,
              );
              if (confirmed && mounted) setState(() => _pinned = !_pinned);
            },
          ),
        ),
      ],
    );
  }

  Widget _editor() {
    final empty = _name.text.trim().isEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NouveauTextField(
          key: ValueKey(_sensitive),
          controller: _name,
          sensitive: _sensitive,
          keyboardType: TextInputType.text,
          label: _tr('名称', 'Name'),
          error: empty ? _tr('请输入名称', 'Enter a name') : null,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        NouveauSwitchTile(
          title: Text(_tr('关闭键盘学习', 'Disable keyboard learning')),
          value: _sensitive,
          onChanged: (value) => setState(() => _sensitive = value),
        ),
        NouveauSwitchTile(
          title: Text(_tr('保留这项选择', 'Keep this choice')),
          value: _saved,
          onChanged: empty ? null : (value) => setState(() => _saved = value),
        ),
      ],
    );
  }

  Widget _feedback() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      NouveauNoticeBanner(
        message: _failure
            ? _tr('加载失败，点此重试', 'Could not load. Tap to retry.')
            : _tr('加载成功，点此模拟失败', 'Ready. Tap to simulate a failure.'),
        icon: _failure ? Icons.cloud_off_rounded : Icons.cloud_done_rounded,
        actionTooltip: _failure
            ? _tr('重试', 'Retry')
            : _tr('模拟失败', 'Simulate failure'),
        onTap: () => setState(() => _failure = !_failure),
      ),
      const SizedBox(height: 10),
      if (_removable)
        NouveauChip.input(
          label: Text(_tr('试着移除我', 'Remove me')),
          deleteTooltip: _tr('移除标签', 'Remove tag'),
          onDeleted: _remove,
        )
      else
        NouveauButton(
          variant: NouveauButtonVariant.text,
          label: Text(_tr('重新添加标签', 'Add tag again')),
          onPressed: () {
            dismissNouveauToast(context, useRootOverlay: false);
            setState(() => _removable = true);
          },
        ),
    ],
  );

  Widget _slider() {
    final percent = '${(_progress * 100).round()}%';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(percent),
        NouveauSlider(
          value: _progress,
          divisions: 10,
          label: percent,
          onChanged: (next) => setState(() => _progress = next),
        ),
        NouveauProgressBar(
          value: _progress,
          semanticsLabel: _tr('进度', 'Progress'),
        ),
      ],
    );
  }

  Widget _sorting() => NouveauButton(
    variant: NouveauButtonVariant.outlined,
    label: Text(_tr('试用排序与刷新', 'Try reordering and refresh')),
    icon: const Icon(Icons.reorder_rounded),
    onPressed: () => Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => const _SortExample()),
    ),
  );

  Widget _portrait() {
    final scheme = context.nouveau.scheme;
    final slices = [
      NouveauCompositionSlice(
        label: _tr('常看', 'Core'),
        fraction: 0.42,
        color: scheme.primary,
        valueLabel: '42%',
      ),
      NouveauCompositionSlice(
        label: _tr('近期', 'Recent'),
        fraction: 0.24,
        color: scheme.tertiary,
        valueLabel: '24%',
      ),
      NouveauCompositionSlice(
        label: _tr('口碑', 'Acclaim'),
        fraction: 0.20,
        color: scheme.secondary,
        valueLabel: '20%',
      ),
      NouveauCompositionSlice(
        label: _tr('尝鲜', 'Fresh'),
        fraction: 0.14,
        color: scheme.outline,
        valueLabel: '14%',
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NouveauTasteStrip(
          title: _tr('常看科幻与悬疑', 'Sci-Fi & Mystery'),
          subtitle: _tr(
            '最近也常点开轻松日常',
            'Lately leaning into cozy everyday picks',
          ),
          recipeLabel: _tr('均衡', 'Balanced'),
          actionLabel: _tr('分享海报', 'Share poster'),
          onTap: () => showNouveauToast(
            context,
            _tr('打开追番口味', 'Open watching taste'),
            useRootOverlay: false,
          ),
          onAction: () => showNouveauDialog<void>(
            context: context,
            builder: (dialogCtx) => NouveauShareDialog(
              dismissLabel: _tr('返回', 'Back'),
              onDismiss: () => Navigator.of(dialogCtx).pop(),
              actionLabel: _tr('完成', 'Done'),
              onAction: () => Navigator.of(dialogCtx).pop(),
              child: NouveauTasteShareCard(
                title: _tr('常看科幻与悬疑', 'Sci-Fi & Mystery'),
                slices: slices,
                facets: [
                  NouveauTasteFacetSummary(
                    label: _tr('科幻', 'Sci-Fi'),
                    stageLabel: _tr('常看', 'Core'),
                    tone: NouveauVitalityTone.core,
                    strength: 0.86,
                  ),
                  NouveauTasteFacetSummary(
                    label: _tr('日常', 'Slice of Life'),
                    stageLabel: _tr('最近', 'Recent'),
                    tone: NouveauVitalityTone.rising,
                    strength: 0.68,
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        NouveauTastePersonaCard(
          title: _tr('常看科幻与悬疑', 'Sci-Fi & Mystery'),
          narrative: _tr(
            '平时爱看节奏紧凑的科幻和推理，偶尔换换轻松日常。',
            'Mostly drawn to sci-fi and mystery, with cozy breaks in between.',
          ),
          badges: [_tr('均衡', 'Balanced')],
          shareLabel: _tr('分享海报', 'Share poster'),
          onShare: () => showNouveauToast(
            context,
            _tr('生成海报预览', 'Poster ready'),
            useRootOverlay: false,
          ),
        ),
        const SizedBox(height: 12),
        NouveauTasteGuideBanner(
          icon: Icons.spa_outlined,
          title: _tr('挑几个常看的题材', 'Pick a few genres'),
          message: _tr(
            '选好后首页推荐会马上按你的口味排序。',
            'Home picks will adjust to your taste right away.',
          ),
          seeds: [
            NouveauTasteSeedOption(
              label: _tr('科幻', 'Sci-Fi'),
              selected: _boosted,
              onTap: () => setState(() => _boosted = !_boosted),
            ),
            NouveauTasteSeedOption(
              label: _tr('悬疑', 'Mystery'),
              selected: _snoozed,
              onTap: () => setState(() => _snoozed = !_snoozed),
            ),
          ],
        ),
        const SizedBox(height: 12),
        NouveauCompositionMeter(
          semanticsLabel: _tr('推荐比例', 'Pick mix'),
          slices: slices,
        ),
        const SizedBox(height: 12),
        NouveauVitalityRow(
          label: _tr('科幻', 'Sci-Fi'),
          stageLabel: _tr('常看', 'Core'),
          tone: NouveauVitalityTone.core,
          strength: _boosted ? 0.82 : 0.62,
          boosted: _boosted,
          boostTooltip: _tr('多推一点', 'Show more'),
          onBoost: () => setState(() => _boosted = !_boosted),
        ),
        NouveauVitalityRow(
          label: _tr('机战', 'Mecha'),
          stageLabel: _snoozed ? _tr('少推', 'Less') : _tr('重温', 'Revisit'),
          tone: _snoozed
              ? NouveauVitalityTone.cooling
              : NouveauVitalityTone.reviving,
          strength: _snoozed ? 0.24 : 0.56,
          snoozed: _snoozed,
          snoozeTooltip: _tr('少推一点', 'Show less'),
          onSnooze: () => setState(() => _snoozed = !_snoozed),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final entries = [
      (
        name: _tr('按钮与状态', 'Button states'),
        types: 'NouveauButton · NouveauButtonVariant · NouveauChip.choice',
        preview: _buttons,
        sample: '''NouveauButton(
  label: const Text('Save'),
  variant: NouveauButtonVariant.tonal,
  loading: saving,
  onPressed: saving ? null : save,
)''',
      ),
      (
        name: _tr('输入与校验', 'Input and validation'),
        types: 'NouveauTextField.sensitive · NouveauSwitchTile',
        preview: _editor,
        sample: '''NouveauTextField(
  key: ValueKey(sensitive),
  controller: name,
  sensitive: sensitive,
  keyboardType: TextInputType.text,
  label: 'Name',
  error: empty ? 'Enter a name' : null,
  onChanged: (_) => setState(() {}),
)''',
      ),
      (
        name: _tr('反馈与撤销', 'Feedback and undo'),
        types: 'NouveauNoticeBanner · NouveauChip.input · showNouveauToast',
        preview: _feedback,
        sample: '''showNouveauToast(
  context,
  'Removed',
  tone: NouveauToastTone.success,
  action: (label: 'Undo', onTap: undo),
);''',
      ),
      (
        name: _tr('滑块与进度', 'Slider and progress'),
        types: 'NouveauSlider · NouveauProgressBar',
        preview: _slider,
        sample: '''NouveauProgressBar(
  value: fraction,
  semanticsLabel: 'Progress',
)''',
      ),
      (
        name: _tr('跨段选择', 'Paragraph selection'),
        types: 'NouveauSelectionArea · NouveauSelectableText',
        preview: () => NouveauSelectionArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_tr('试试长按并拖动，跨段落选择。', 'Press and drag across paragraphs.')),
              Text(
                _tr('也可以用键盘全选。', 'You can also select all with the keyboard.'),
              ),
            ],
          ),
        ),
        sample: '''const NouveauSelectionArea(
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [Text('First'), Text('Second')],
  ),
)''',
      ),
      (
        name: _tr('列表排序与刷新', 'Reorder and refresh'),
        types:
            'NouveauReorderableList · NouveauReorderableRow · NouveauRefreshIndicator',
        preview: _sorting,
        sample: '''NouveauReorderableList(
  itemCount: items.length,
  onMove: (from, to) => setState(() {
    items.insert(to, items.removeAt(from));
  }),
  itemBuilder: (_, i) => NouveauReorderableRow(
    key: ValueKey(items[i]),
    title: items[i],
  ),
)''',
      ),
      (
        name: _tr('分段选择与禁用', 'Segmented selection'),
        types: 'PrismSegmentedPill · PillOption · NouveauSelectablePill',
        preview: _segments,
        sample: '''PrismSegmentedPill<int>(
  options: options,
  selected: season,
  enabled: !saving,
  adaptToWidth: true,
  onChanged: (value) => setState(() => season = value),
)''',
      ),
      (
        name: _tr('海报与快捷操作', 'Poster actions'),
        types: 'NouveauPosterCard · NouveauPosterLayout',
        preview: _poster,
        sample: '''NouveauPosterCard(
  title: title,
  posterUrl: image,
  onTap: open,
  secondaryActionLabel: 'Pin poster',
  onSecondaryAction: confirmPin,
)''',
      ),
      (
        name: _tr('口味画像与成分', 'Taste portrait'),
        types: 'NouveauCompositionMeter · NouveauVitalityRow',
        preview: _portrait,
        sample: '''NouveauVitalityRow(
  label: 'Sci-Fi',
  stageLabel: 'Rising',
  tone: NouveauVitalityTone.rising,
  strength: 0.78,
  metricsLabel: '24 shown · 6 clicks',
  onBoost: toggleBoost,
)''',
      ),
    ];
    final key = _query.text.trim().toLowerCase();
    final results = entries
        .where(
          (item) => '${item.name} ${item.types}'.toLowerCase().contains(key),
        )
        .toList();
    final theme = Theme.of(context);
    return NouveauPage.settings(
      appBar: NouveauAppBar(title: Text(_tr('查找与试用组件', 'Try controls'))),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: NouveauSearchBar(
                controller: _query,
                hintText: _tr('按名称或用途查找', 'Search by name or use'),
                onChanged: _filter,
              ),
            ),
            Expanded(
              child: ListView(
                controller: _scroll,
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
                children: [
                  if (results.isEmpty)
                    NouveauNoticeBanner(
                      message: _tr(
                        '没有匹配的组件，试试 Button 或 Toast。',
                        'No matches. Try Button or Toast.',
                      ),
                    ),
                  for (final item in results)
                    Padding(
                      key: ValueKey(item.types),
                      padding: const EdgeInsets.only(bottom: 14),
                      child: NouveauCard(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Semantics(
                              header: true,
                              child: Text(
                                item.name,
                                style: theme.textTheme.sectionHeading,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              item.types,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 16),
                            item.preview(),
                            const SizedBox(height: 12),
                            NouveauExpansionTile(
                              tilePadding: EdgeInsets.zero,
                              title: Text(_tr('查看用法', 'Show usage')),
                              leading: const Icon(Icons.code_rounded),
                              children: [
                                NouveauCodeBlock(
                                  child: NouveauSelectableText(
                                    item.sample,
                                    role: NouveauTextRole.code,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SortExample extends StatefulWidget {
  const _SortExample();

  @override
  State<_SortExample> createState() => _SortExampleState();
}

class _SortExampleState extends State<_SortExample> {
  final _items = [1, 2, 3, 4];

  @override
  Widget build(BuildContext context) {
    final zh = Localizations.localeOf(context).languageCode == 'zh';
    return NouveauPage.settings(
      appBar: NouveauAppBar(title: Text(zh ? '调整顺序' : 'Reorder')),
      body: SafeArea(
        child: NouveauRefreshIndicator(
          onRefresh: () async {
            await Future<void>.delayed(const Duration(milliseconds: 420));
            if (mounted) setState(() => _items.sort());
          },
          child: NouveauReorderableList(
            physics: const AlwaysScrollableScrollPhysics(),
            description: zh
                ? '用手柄或箭头调整顺序，下拉刷新可恢复原顺序。'
                : 'Use the handles or arrows. Pull to refresh to restore the original order.',
            itemCount: _items.length,
            onMove: (from, to) => setState(() {
              _items.insert(to, _items.removeAt(from));
            }),
            itemBuilder: (_, i) {
              final id = _items[i];
              return NouveauReorderableRow(
                key: ValueKey(id),
                title: zh ? '第 $id 集' : 'Episode $id',
              );
            },
          ),
        ),
      ),
    );
  }
}
