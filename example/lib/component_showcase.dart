import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:shiori_ui/shiori_ui.dart';

import 'control_catalog.dart';
import 'sample_data.dart';

/// A local, interactive example. The editor, picker, dialogs and feedback
/// share one preview environment without changing the surrounding showcase.
class ComponentShowcase extends StatefulWidget {
  const ComponentShowcase({super.key});

  @override
  State<ComponentShowcase> createState() => _ComponentShowcaseState();
}

class _ComponentShowcaseState extends State<ComponentShowcase> {
  final _navigator = GlobalKey<NavigatorState>();
  BotanicalPalette? _palette;
  Brightness? _brightness;
  bool _english = false;
  bool _large = false;
  bool _compact = false;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final metrics = _compact
        ? const NouveauMetrics(
            controlSize: NouveauControlSize.compact,
            fieldRadius: 10,
            progressHeight: 3,
          )
        : const NouveauMetrics();
    final brightness = _brightness ?? Theme.of(context).brightness;
    final kind = _palette ?? context.nouveauKind;
    // A local navigator keeps sheets and dialogs at the chosen scale.
    return Localizations.override(
      context: context,
      locale: Locale(_english ? 'en' : 'zh'),
      child: MediaQuery(
        data: _large
            ? media.copyWith(
                textScaler: media.textScaler.clamp(minScaleFactor: 1.8),
              )
            : media,
        child: Theme(
          data: buildNouveauTheme(kind, brightness, metrics: metrics),
          child: NavigatorPopHandler<void>(
            onPopWithResult: (_) => _navigator.currentState!.pop(),
            child: Navigator(
              key: _navigator,
              pages: [
                MaterialPage<void>(
                  child: _BookmarkEditor(
                    english: _english,
                    large: _large,
                    compact: _compact,
                    onBack: () => Navigator.of(context).maybePop(),
                    onEnglish: (value) => setState(() => _english = value),
                    onLarge: () => setState(() => _large = !_large),
                    onCompact: () => setState(() => _compact = !_compact),
                    onBrightness: () => setState(() {
                      _brightness = brightness == Brightness.light
                          ? Brightness.dark
                          : Brightness.light;
                    }),
                    onPalette: (value) => setState(() => _palette = value),
                  ),
                ),
              ],
              onDidRemovePage: (_) => Navigator.of(context).maybePop(),
            ),
          ),
        ),
      ),
    );
  }
}

class _BookmarkEditor extends StatefulWidget {
  const _BookmarkEditor({
    required this.english,
    required this.large,
    required this.compact,
    required this.onBack,
    required this.onEnglish,
    required this.onLarge,
    required this.onCompact,
    required this.onBrightness,
    required this.onPalette,
  });

  final bool english, large, compact;
  final VoidCallback onBack, onLarge, onCompact, onBrightness;
  final ValueChanged<bool> onEnglish;
  final ValueChanged<BotanicalPalette> onPalette;

  @override
  State<_BookmarkEditor> createState() => _BookmarkEditorState();
}

class _BookmarkEditorState extends State<_BookmarkEditor> {
  final _title = TextEditingController(text: kSampleShows.first.enTitle);
  int _episode = 4;
  int _total = 12;
  bool _artwork = true;
  String? _pinned;

  String _tr(String zh, String en) => widget.english ? en : zh;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _reset() async {
    final reset = await showNouveauConfirmation(
      context: context,
      useRootNavigator: false,
      title: _tr('重置书签？', 'Reset bookmark?'),
      message: _tr(
        '恢复示例片名、进度和封面。',
        'Restore the sample title, progress and artwork.',
      ),
      confirmLabel: _tr('重置', 'Reset'),
      icon: Icons.restart_alt_rounded,
    );
    if (!reset || !mounted) return;
    setState(() {
      _title.text = kSampleShows.first.enTitle;
      _episode = 4;
      _total = 12;
      _artwork = true;
    });
    showNouveauToast(
      context,
      _tr('已恢复示例', 'Sample restored'),
      useRootOverlay: false,
    );
  }

  Future<void> _preview(NouveauShareContent content) async {
    final pin = await showNouveauDialog<bool>(
      context: context,
      useRootNavigator: false,
      builder: (dialog) => NouveauShareDialog(
        dismissLabel: _tr('关闭', 'Close'),
        onDismiss: () => Navigator.pop(dialog, false),
        actionLabel: _tr('固定到本页', 'Pin to this page'),
        actionIcon: Icons.push_pin_outlined,
        onAction: () => Navigator.pop(dialog, true),
        child: NouveauShareCard(
          content: content,
          cover: _artwork ? BotanicalPosterArt(show: kSampleShows.first) : null,
          backdrop: _artwork
              ? BotanicalPosterArt(show: kSampleShows.first, landscape: true)
              : null,
        ),
      ),
    );
    if (!mounted || pin != true) return;
    final previous = _pinned;
    setState(() => _pinned = '${content.title} · $_episode / $_total');
    showNouveauToast(
      context,
      _tr('书签已固定', 'Bookmark pinned'),
      tone: NouveauToastTone.success,
      useRootOverlay: false,
      action: (
        label: _tr('撤销', 'Undo'),
        onTap: () {
          if (mounted) setState(() => _pinned = previous);
        },
      ),
    );
  }

  Future<void> _components() => showNouveauDialog<void>(
    context: context,
    useRootNavigator: false,
    builder: (dialog) => NouveauDialog(
      title: Text(_tr('本页使用的组件', 'Components on this page')),
      content: const NouveauSelectableText(
        'NouveauMetrics · NouveauTabs · NouveauOptionPicker\n\n'
        'NouveauTextField · NouveauDropdown · NouveauProgressBar\n\n'
        'NouveauIconButton · NouveauButton · NouveauChoiceCard\n\n'
        'NouveauSharePanel · NouveauSharePreview · NouveauShareDialog · NouveauShareCard\n\n'
        'showNouveauConfirmation · showNouveauToast',
      ),
      actions: [
        NouveauButton(
          label: Text(_tr('关闭', 'Close')),
          variant: NouveauButtonVariant.text,
          onPressed: () => Navigator.pop(dialog),
        ),
      ],
    ),
  );

  Widget _header() {
    final type = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: [
          NouveauIconButton(
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: widget.onBack,
          ),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(_tr('组件体验', 'Components'), style: type.titleLarge),
            ),
          ),
          NouveauIconButton(
            tooltip: _tr('查找与试用组件', 'Try controls'),
            icon: const Icon(Icons.widgets_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const ControlCatalog()),
            ),
          ),
          NouveauIconButton(
            tooltip: _tr('查看组件名', 'View component names'),
            icon: const Icon(Icons.code_rounded),
            onPressed: _components,
          ),
        ],
      ),
    );
  }

  Widget _environment() {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final selectors = Wrap(
      alignment: WrapAlignment.spaceBetween,
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        NouveauTabs<bool>.segmented(
          options: const {false: '中文', true: 'English'},
          selected: widget.english,
          onSelect: widget.onEnglish,
        ),
        NouveauOptionPicker<BotanicalPalette>(
          title: _tr('配色', 'Palette'),
          options: {
            for (final p in BotanicalPalette.values)
              p: _tr(p.displayLabelZh, p.displayLabelEn),
          },
          selected: context.nouveauKind,
          icon: Icons.palette_outlined,
          onSelect: widget.onPalette,
        ),
      ],
    );
    // Keep all three display controls together when the selectors wrap.
    final display = Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        NouveauIconButton(
          tooltip: _tr('深色主题', 'Dark theme'),
          selected: dark,
          icon: const Icon(Icons.dark_mode_outlined),
          selectedIcon: const Icon(Icons.dark_mode_rounded),
          tonal: dark,
          onPressed: widget.onBrightness,
        ),
        NouveauIconButton(
          tooltip: _tr('大字号', 'Large text'),
          selected: widget.large,
          icon: const Icon(Icons.text_increase_rounded),
          tonal: widget.large,
          onPressed: widget.onLarge,
        ),
        NouveauIconButton(
          tooltip: _tr('紧凑控件', 'Compact controls'),
          selected: widget.compact,
          icon: const Icon(Icons.density_small_rounded),
          tonal: widget.compact,
          onPressed: widget.onCompact,
        ),
      ],
    );
    return LayoutBuilder(
      builder: (context, bounds) {
        if (bounds.maxWidth >=
            200 + MediaQuery.textScalerOf(context).scale(14) * 19) {
          return Row(
            children: [
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: selectors,
                ),
              ),
              display,
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            selectors,
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              children: [
                Text(
                  _tr('显示选项', 'Display'),
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                display,
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _editor(NouveauShareContent content) {
    final name = content.title;
    final progress = content.metadata;
    return NouveauVineCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PrismSectionHeader(
            title: _tr('编辑书签', 'Edit bookmark'),
            icon: Icons.bookmark_outline_rounded,
            trailing: NouveauButton(
              label: Text(_tr('重置', 'Reset')),
              variant: NouveauButtonVariant.text,
              onPressed: _reset,
            ),
          ),
          const SizedBox(height: 16),
          NouveauTextField(
            controller: _title,
            label: _tr('片名', 'Title'),
            maxLength: 64,
            showCounter: false,
            error: name.isEmpty ? _tr('请输入片名', 'Enter a title') : null,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          NouveauDropdown<int>(
            label: _tr('总集数', 'Season length'),
            selected: _total,
            options: {
              for (final n in [6, 12, 24]) n: _tr('$n 集', '$n episodes'),
            },
            onSelect: (total) => setState(() {
              _total = total;
              _episode = math.min(_episode, total);
            }),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              NouveauIconButton(
                tooltip: _tr('减少一集', 'One fewer episode'),
                icon: const Icon(Icons.remove_rounded),
                onPressed: _episode > 0
                    ? () => setState(() => _episode--)
                    : null,
              ),
              Expanded(
                child: ExcludeSemantics(
                  child: Text(progress, textAlign: TextAlign.center),
                ),
              ),
              NouveauIconButton(
                tooltip: _tr('增加一集', 'One more episode'),
                icon: const Icon(Icons.add_rounded),
                onPressed: _episode < _total
                    ? () => setState(() => _episode++)
                    : null,
              ),
            ],
          ),
          Semantics(
            liveRegion: true,
            child: NouveauProgressBar(
              value: _episode / _total,
              semanticsLabel: progress,
            ),
          ),
        ],
      ),
    );
  }

  Widget _styles() => LayoutBuilder(
    builder: (context, bounds) {
      final paired =
          bounds.maxWidth >= MediaQuery.textScalerOf(context).scale(14) * 24;
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final art in [true, false])
            SizedBox(
              width: paired ? (bounds.maxWidth - 8) / 2 : bounds.maxWidth,
              child: NouveauChoiceCard(
                title: art
                    ? _tr('带封面', 'With artwork')
                    : _tr('纯文字', 'Text only'),
                leading: Icon(art ? Icons.image_outlined : Icons.notes_rounded),
                selected: _artwork == art,
                onTap: () => setState(() => _artwork = art),
              ),
            ),
        ],
      );
    },
  );

  @override
  Widget build(BuildContext context) {
    final name = _title.text.trim();
    final content = NouveauShareContent(
      title: name,
      metadata: _tr('已看 $_episode / $_total 集', '$_episode of $_total watched'),
      coverBadge: 'EP $_episode',
      subtitle: _tr('我的书签', 'My bookmark'),
    );
    final form = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _environment(),
        const SizedBox(height: 16),
        _editor(content),
        const SizedBox(height: 20),
        PrismSectionHeader(
          title: _tr('分享样式', 'Card style'),
          icon: Icons.ios_share_rounded,
        ),
        const SizedBox(height: 10),
        _styles(),
        const SizedBox(height: 12),
        NouveauSharePanel(
          preview: name.isEmpty
              ? null
              : NouveauSharePreview(
                  content: content,
                  thumbnail: _artwork
                      ? BotanicalPosterArt(show: kSampleShows.first)
                      : null,
                ),
          actions: [
            NouveauShareAction(
              label: _tr('预览图卡', 'Preview card'),
              icon: Icons.preview_outlined,
              primary: true,
              onPressed: name.isEmpty ? null : () => _preview(content),
            ),
          ],
          hint: _tr(
            '仅在本页预览，退出时清空。',
            'This local preview clears when you leave.',
          ),
          hintIcon: Icons.info_outline_rounded,
        ),
        if (_pinned != null) ...[
          const SizedBox(height: 12),
          NouveauMetadataLine(
            icon: Icons.push_pin_rounded,
            label: _pinned!,
            highlighted: true,
          ),
        ],
      ],
    );
    return NouveauPage(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              children: [
                _header(),
                Expanded(
                  child: SingleChildScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
                    child: form,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
