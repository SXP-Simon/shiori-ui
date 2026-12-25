import 'package:flutter/widgets.dart';
import 'package:shiori_ui/shiori_ui.dart';

import '../showcase_data.dart';

/// View 0 — `扉页 · 美学画廊` (Editorial hero, 6-preset switcher, seed studio,
/// paper/glass toggles, and countdown banner).
class HeroStudioView extends StatelessWidget {
  const HeroStudioView({
    super.key,
    required this.preset,
    required this.seedColor,
    required this.colorStyle,
    required this.useCustomSeed,
    required this.usePaperGrain,
    required this.useGlassChrome,
    required this.onSelectPreset,
    required this.onSelectSeedColor,
    required this.onSelectColorStyle,
    required this.onResetToPreset,
    required this.onTogglePaperGrain,
    required this.onToggleGlassChrome,
    required this.onNavigate,
    required this.onOpenPalette,
  });

  final ShioriThemePreset preset;
  final Color seedColor;
  final ShioriColorStyle colorStyle;
  final bool useCustomSeed;
  final bool usePaperGrain;
  final bool useGlassChrome;
  final void Function(ShioriThemePreset preset, {Offset? origin}) onSelectPreset;
  final void Function(Color color, {Offset? origin}) onSelectSeedColor;
  final ValueChanged<ShioriColorStyle> onSelectColorStyle;
  final VoidCallback onResetToPreset;
  final ValueChanged<bool> onTogglePaperGrain;
  final ValueChanged<bool> onToggleGlassChrome;
  final ValueChanged<int> onNavigate;
  final VoidCallback onOpenPalette;

  void _openTopicPreview(BuildContext context) {
    final topic = ShowcaseData.topics.first;
    showShioriDialog<void>(
      context,
      builder: (BuildContext dialogContext) {
        return ShioriDialog(
          icon: ShioriIcons.bookmark,
          title: topic.title,
          subtitle: '${topic.tag} · ${topic.peakWindow} · ${topic.participants} 位群友参与',
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(topic.summary),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  ShioriBadge(label: topic.heat, tone: topic.tone, dot: true),
                  const ShioriBadge(
                    label: '已加书签',
                    icon: ShioriIcons.bookmark,
                    tone: ShioriBadgeTone.neutral,
                  ),
                ],
              ),
            ],
          ),
          actions: <Widget>[
            ShioriButton(
              label: '关闭',
              variant: ShioriButtonVariant.ghost,
              onPressed: () => Navigator.of(dialogContext).maybePop(),
            ),
            ShioriButton(
              label: '前往控制台',
              variant: ShioriButtonVariant.primary,
              trailingIcon: ShioriIcons.arrowRight,
              onPressed: () {
                Navigator.of(dialogContext).maybePop();
                onNavigate(1);
              },
            ),
          ],
        );
      },
    );
  }

  void _openQuotePreview(BuildContext context) {
    final quote = ShowcaseData.quotes.first;
    showShioriBottomSheet<void>(
      context,
      title: '每日金句预览',
      builder: (BuildContext sheetContext) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              ShioriQuoteCard(
                quote: quote.quote,
                author: quote.author,
                role: quote.role,
                timestamp: quote.timestamp,
                commentary: quote.commentary,
                stampLabel: quote.stampLabel,
                showBookmark: true,
                bookmarked: true,
              ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerRight,
                child: ShioriButton(
                  label: '查看全部日报',
                  variant: ShioriButtonVariant.editorial,
                  trailingIcon: ShioriIcons.arrowUpRight,
                  onPressed: () {
                    Navigator.of(sheetContext).maybePop();
                    onNavigate(1);
                  },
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
        // Editorial Hero
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final isWide = constraints.maxWidth >= 900;
            final headlineSize = isWide
                ? 50.0
                : (constraints.maxWidth >= 520 ? 42.0 : 34.0);

            final copy = _HeroCopy(
              headlineSize: headlineSize,
              onNavigate: onNavigate,
              onOpenPalette: onOpenPalette,
            );

            final art = _HeroArtCanvas(
              preset: preset,
              compact: !isWide && constraints.maxWidth < 460,
              onOpenTopic: () => _openTopicPreview(context),
              onOpenQuote: () => _openQuotePreview(context),
            );

            if (isWide) {
              return Padding(
                padding: const EdgeInsets.only(top: 12, bottom: 20),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    Expanded(flex: 6, child: copy),
                    const SizedBox(width: 40),
                    Expanded(flex: 5, child: art),
                  ],
                ),
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                copy,
                const SizedBox(height: 28),
                art,
              ],
            );
          },
        ),

        const SizedBox(height: 52),

        // 01: 6-Preset Cover Switcher
        ShioriSectionHeader(
          index: '01',
          title: '六套文学封面主题',
          subtitle: '点击任意封面卡片，从指尖绽开圆形虹膜转场并切换全站宣纸与墨色气质。',
          trailing: ShioriBadge(
            label: useCustomSeed ? '当前：自定义种子色' : '当前：${preset.label}',
            tone: useCustomSeed ? ShioriBadgeTone.info : ShioriBadgeTone.secondary,
            dot: true,
          ),
        ),
        const SizedBox(height: 20),
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final cols = constraints.maxWidth >= 900
                ? 3
                : (constraints.maxWidth >= 360 ? 2 : 1);
            const presets = ShioriThemePreset.values;
            return _ResponsiveGrid(
              columns: cols,
              spacing: 14,
              runSpacing: 14,
              children: <Widget>[
                for (final item in presets)
                  _PresetCoverCard(
                    preset: item,
                    selected: !useCustomSeed && item == preset,
                    onTap: (Offset origin) {
                      onSelectPreset(item, origin: origin);
                      ShioriToast.show(
                        context,
                        message: '封面已切换 · ${item.label}',
                        tone: ShioriToastTone.neutral,
                        icon: ShioriIcons.palette,
                      );
                    },
                  ),
              ],
            );
          },
        ),

        const SizedBox(height: 52),

        // 02: Seed Color & Material Studio
        const ShioriSectionHeader(
          index: '02',
          title: '种子色与材质工坊',
          subtitle: '从八枚传统色出发实时推导语义色阶，并调节和纸纤维纹理与光学毛玻璃。',
        ),
        const SizedBox(height: 20),
        _SeedStudioPanel(
          preset: preset,
          seedColor: seedColor,
          colorStyle: colorStyle,
          useCustomSeed: useCustomSeed,
          usePaperGrain: usePaperGrain,
          useGlassChrome: useGlassChrome,
          onSelectSeedColor: onSelectSeedColor,
          onSelectColorStyle: onSelectColorStyle,
          onResetToPreset: onResetToPreset,
          onTogglePaperGrain: onTogglePaperGrain,
          onToggleGlassChrome: onToggleGlassChrome,
        ),

        const SizedBox(height: 44),

        // Poetic Countdown Banner
        ShioriCountdownBanner(
          label: '世界の終わりまで',
          footnote: '※ 预言是假的。明天也会到来。',
          accentColor: colors.secondary,
        ),
      ],
    );
  }
}

class _HeroCopy extends StatelessWidget {
  const _HeroCopy({
    required this.headlineSize,
    required this.onNavigate,
    required this.onOpenPalette,
  });

  final double headlineSize;
  final ValueChanged<int> onNavigate;
  final VoidCallback onOpenPalette;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.shioriText;
    final headlineStyle = text.displayLarge.copyWith(
      fontSize: headlineSize,
      height: 1.18,
      letterSpacing: -headlineSize * 0.025,
      color: colors.foreground,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Wrap(
          spacing: 10,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            DecoratedBox(
              decoration: ShapeDecoration(
                color: colors.card,
                shape: ShioriShape.pill(
                  side: BorderSide(color: colors.border, width: 0.9),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: colors.secondary,
                      ),
                      child: const SizedBox.square(dimension: 6),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '栞 · SHIORI UI v0.1',
                      style: text.monoSmall.copyWith(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.8,
                        color: colors.foreground,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const ShioriStampBadge(label: '样张 01', compact: true, angle: -0.06),
          ],
        ),
        const SizedBox(height: 24),
        Text('一页纸墨，', style: headlineStyle),
        const SizedBox(height: 2),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.end,
          children: <Widget>[
            Text('一眼', style: headlineStyle),
            ShioriBrushText(
              '看懂',
              style: headlineStyle,
              underlineColor: colors.secondary.withValues(
                alpha: colors.isDark ? 0.65 : 0.48,
              ),
              underlineHeight: headlineSize >= 44 ? 14 : 11,
            ),
            Text('。', style: headlineStyle),
          ],
        ),
        const SizedBox(height: 20),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Text(
            '融合和纸墨韵、文学排版与弹簧阻尼物理的现代 Flutter UI 组件库。'
            '纯自绘渲染与零 Material 依赖，为桌面、网页与移动端而雕琢。',
            style: text.bodyLarge.copyWith(
              color: colors.mutedForeground,
              height: 1.72,
            ),
          ),
        ),
        const SizedBox(height: 28),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            ShioriButton(
              label: '探索群聊控制台',
              variant: ShioriButtonVariant.primary,
              size: ShioriButtonSize.lg,
              trailingIcon: ShioriIcons.arrowRight,
              onPressed: () => onNavigate(1),
            ),
            ShioriButton(
              label: '打开组件工坊',
              variant: ShioriButtonVariant.editorial,
              size: ShioriButtonSize.lg,
              trailingIcon: ShioriIcons.sliders,
              onPressed: () => onNavigate(3),
            ),
            ShioriPressSurface(
              onPressed: onOpenPalette,
              borderRadius: ShioriRadius.sm,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              semanticLabel: '打开命令面板',
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  ShioriKbd(keys: const <String>['⌘', 'K'], compact: true),
                  const SizedBox(width: 6),
                  Text(
                    '快捷跳转',
                    style: text.labelSmall.copyWith(
                      color: colors.mutedForeground,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 28),
        const Wrap(
          spacing: 18,
          runSpacing: 8,
          children: <Widget>[
            _MetaFact(label: '纯自绘组件', value: '30+'),
            _MetaFact(label: '文学封面', value: '6 套'),
            _MetaFact(label: 'Material 依赖', value: '0'),
            _MetaFact(label: '圆角几何', value: 'G2 超椭圆'),
          ],
        ),
      ],
    );
  }
}

class _MetaFact extends StatelessWidget {
  const _MetaFact({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.shioriText;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          value,
          style: text.monoSmall.copyWith(
            fontWeight: FontWeight.w600,
            color: colors.foreground,
          ),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: text.labelSmall.copyWith(color: colors.faintForeground),
        ),
      ],
    );
  }
}

class _HeroArtCanvas extends StatelessWidget {
  const _HeroArtCanvas({
    required this.preset,
    required this.compact,
    required this.onOpenTopic,
    required this.onOpenQuote,
  });

  final ShioriThemePreset preset;
  final bool compact;
  final VoidCallback onOpenTopic;
  final VoidCallback onOpenQuote;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.shioriText;
    final canvasHeight = compact ? 310.0 : 390.0;
    final isHimawari = preset == ShioriThemePreset.himawari;

    return ShioriSurface(
      borderRadius: ShioriRadius.xxl,
      level: ShioriSurfaceLevel.card,
      showShadow: true,
      showBorder: true,
      color: colors.card,
      height: canvasHeight,
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          // Soft atmospheric wash
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0.05, -0.15),
                radius: 0.92,
                colors: <Color>[
                  colors.secondarySoft.withValues(alpha: colors.isDark ? 0.65 : 0.85),
                  colors.primarySoft.withValues(alpha: colors.isDark ? 0.42 : 0.55),
                  colors.backgroundSecondary.withValues(
                    alpha: colors.isDark ? 0.35 : 0.6,
                  ),
                ],
                stops: const <double>[0.0, 0.55, 1.0],
              ),
            ),
          ),
          // Subtle editorial dot grid
          ShioriDotGrid(
            spacing: 22,
            dotRadius: 0.95,
            color: colors.foreground.withValues(alpha: colors.isDark ? 0.09 : 0.07),
          ),
          // Sparkles layer
          Positioned.fill(
            child: IgnorePointer(
              child: Center(
                child: ShioriSparkles(
                  size: Size(compact ? 280 : 360, compact ? 220 : 280),
                  color: colors.secondary,
                ),
              ),
            ),
          ),
          // Dynamic hero centerpiece illustration
          Center(
            child: AnimatedSwitcher(
              duration: context.motionDuration(const Duration(milliseconds: 420)),
              switchInCurve: ShioriEasing.emphasizedDecelerate,
              switchOutCurve: ShioriEasing.standardAccelerate,
              transitionBuilder: (Widget child, Animation<double> animation) {
                return FadeTransition(
                  opacity: animation,
                  child: ScaleTransition(
                    scale: Tween<double>(begin: 0.88, end: 1.0).animate(animation),
                    child: child,
                  ),
                );
              },
              child: isHimawari
                  ? ShioriSunflowerConstellation(
                      key: const ValueKey<String>('sunflower'),
                      size: compact ? 186 : 232,
                    )
                  : ShioriPlanetIllustration(
                      key: const ValueKey<String>('planet'),
                      size: compact ? 176 : 220,
                    ),
            ),
          ),
          // Bottom-left caption tag
          Positioned(
            left: compact ? 14 : 20,
            bottom: compact ? 14 : 18,
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: colors.card.withValues(alpha: colors.isDark ? 0.72 : 0.85),
                shape: ShioriShape.pill(
                  side: BorderSide(
                    color: colors.border.withValues(alpha: 0.8),
                    width: 0.75,
                  ),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4.5),
                child: Text(
                  isHimawari ? '✦ 夜晚的向日葵星座' : '◯ 轨道行星插画',
                  style: text.labelSmall.copyWith(
                    color: colors.mutedForeground,
                    fontSize: 10.5,
                  ),
                ),
              ),
            ),
          ),
          // Floating tilted mini preview card 1: 话题总结 ↗
          Positioned(
            top: compact ? 14 : 22,
            left: compact ? 14 : 22,
            child: Transform.rotate(
              angle: -0.055,
              child: _FloatingPreviewCard(
                icon: ShioriIcons.bookmark,
                label: '话题总结',
                detail: '9 个聚类 · 1,428 条',
                accent: colors.primary,
                compact: compact,
                onTap: onOpenTopic,
              ),
            ),
          ),
          // Floating tilted mini preview card 2: 群聊锐评 ↗
          Positioned(
            bottom: compact ? 48 : 34,
            right: compact ? 14 : 22,
            child: Transform.rotate(
              angle: 0.045,
              child: _FloatingPreviewCard(
                icon: ShioriIcons.quote,
                label: '群聊锐评',
                detail: '「安静，才有余韵」',
                accent: colors.secondary,
                compact: compact,
                onTap: onOpenQuote,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FloatingPreviewCard extends StatelessWidget {
  const _FloatingPreviewCard({
    required this.icon,
    required this.label,
    required this.detail,
    required this.accent,
    required this.compact,
    required this.onTap,
  });

  final ShioriIcons icon;
  final String label;
  final String detail;
  final Color accent;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.shioriText;

    return ShioriPressSurface(
      onPressed: onTap,
      borderRadius: ShioriRadius.md,
      look: ShioriPressLook.subtle,
      semanticLabel: '$label 预览',
      child: ShioriGlassSurface(
        borderRadius: ShioriRadius.md,
        blur: 14,
        opacity: colors.isDark ? 0.72 : 0.84,
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 11 : 14,
          vertical: compact ? 8 : 10,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                ShioriIcon(icon, size: 13, color: accent),
                const SizedBox(width: 5),
                Text(
                  label,
                  style: text.labelMedium.copyWith(
                    color: colors.foreground,
                    fontWeight: FontWeight.w600,
                    fontSize: compact ? 11.5 : 12.5,
                  ),
                ),
                const SizedBox(width: 6),
                ShioriIcon(
                  ShioriIcons.arrowUpRight,
                  size: 12,
                  color: colors.mutedForeground,
                ),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              detail,
              style: text.bodySmall.copyWith(
                fontSize: compact ? 10.5 : 11.5,
                color: colors.mutedForeground,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PresetCoverCard extends StatelessWidget {
  const _PresetCoverCard({
    required this.preset,
    required this.selected,
    required this.onTap,
  });

  final ShioriThemePreset preset;
  final bool selected;
  final ValueChanged<Offset> onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.shioriText;
    final accent = preset.accentPreview;
    final secondary = preset.secondaryPreview;
    final isDarkPreview = secondary.computeLuminance() < 0.25;
    final previewInk = isDarkPreview
        ? const Color(0xFFEAECEF)
        : const Color(0xFF202124);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapUp: (TapUpDetails details) => onTap(details.globalPosition),
      child: AnimatedContainer(
        duration: context.motionDuration(const Duration(milliseconds: 200)),
        curve: ShioriEasing.standard,
        decoration: ShapeDecoration(
          color: colors.card,
          shape: ShioriShape.lg(
            side: BorderSide(
              color: selected ? accent : colors.border,
              width: selected ? 1.6 : 0.9,
            ),
          ),
          shadows: selected
              ? <BoxShadow>[
                  BoxShadow(
                    color: accent.withValues(alpha: colors.isDark ? 0.30 : 0.16),
                    blurRadius: 18,
                    spreadRadius: -2,
                    offset: const Offset(0, 6),
                  ),
                ]
              : ShioriShadows.card(colors),
        ),
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(15, 14, 15, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                // Mini book cover swatch preview strip
                SizedBox(
                  height: 54,
                  width: double.infinity,
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      color: secondary,
                      shape: ShioriShape.sm(
                        side: BorderSide(
                          color: previewInk.withValues(alpha: 0.12),
                          width: 0.8,
                        ),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      child: Row(
                        children: <Widget>[
                          Container(
                            width: 6,
                            height: double.infinity,
                            decoration: ShapeDecoration(
                              color: accent,
                              shape: ShioriShape.pill(),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: <Widget>[
                                Container(
                                  height: 6,
                                  width: 48,
                                  decoration: ShapeDecoration(
                                    color: previewInk.withValues(alpha: 0.72),
                                    shape: ShioriShape.pill(),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Container(
                                  height: 4,
                                  width: 78,
                                  decoration: ShapeDecoration(
                                    color: previewInk.withValues(alpha: 0.25),
                                    shape: ShioriShape.pill(),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: 18,
                            height: 18,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: accent,
                              border: Border.all(
                                color: const Color(0xFFFFFFFF).withValues(alpha: 0.65),
                                width: 1.5,
                              ),
                            ),
                            child: selected
                                ? Center(
                                    child: ShioriIcon(
                                      ShioriIcons.check,
                                      size: 10,
                                      color: accent.computeLuminance() > 0.46
                                          ? const Color(0xFF141416)
                                          : const Color(0xFFFFFFFF),
                                      strokeWidth: 2.5,
                                    ),
                                  )
                                : null,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 24),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          preset.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.headlineSmall.copyWith(
                            fontSize: 16,
                            color: colors.foreground,
                          ),
                        ),
                      ),
                      if (selected)
                        const ShioriBadge(
                          label: '当前',
                          tone: ShioriBadgeTone.primary,
                          compact: true,
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  preset.subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodySmall.copyWith(
                    color: colors.mutedForeground,
                    height: 1.48,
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

class _SeedStudioPanel extends StatelessWidget {
  const _SeedStudioPanel({
    required this.preset,
    required this.seedColor,
    required this.colorStyle,
    required this.useCustomSeed,
    required this.usePaperGrain,
    required this.useGlassChrome,
    required this.onSelectSeedColor,
    required this.onSelectColorStyle,
    required this.onResetToPreset,
    required this.onTogglePaperGrain,
    required this.onToggleGlassChrome,
  });

  final ShioriThemePreset preset;
  final Color seedColor;
  final ShioriColorStyle colorStyle;
  final bool useCustomSeed;
  final bool usePaperGrain;
  final bool useGlassChrome;
  final void Function(Color color, {Offset? origin}) onSelectSeedColor;
  final ValueChanged<ShioriColorStyle> onSelectColorStyle;
  final VoidCallback onResetToPreset;
  final ValueChanged<bool> onTogglePaperGrain;
  final ValueChanged<bool> onToggleGlassChrome;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.shioriText;

    return ShioriCard(
      padding: const EdgeInsets.all(22),
      header: Wrap(
        spacing: 12,
        runSpacing: 8,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: <Widget>[
          Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ShioriIcon(ShioriIcons.palette, size: 17, color: colors.primary),
              const SizedBox(width: 8),
              Text(
                '八色传统色盘 · Color Style',
                style: text.titleSmall.copyWith(color: colors.foreground),
              ),
            ],
          ),
          if (useCustomSeed)
            ShioriButton(
              label: '恢复 ${preset.label}',
              size: ShioriButtonSize.sm,
              variant: ShioriButtonVariant.outline,
              leadingIcon: ShioriIcons.refresh,
              onPressed: onResetToPreset,
            )
          else
            const ShioriBadge(
              label: '点击色块启用种子推导',
              tone: ShioriBadgeTone.neutral,
              compact: true,
            ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          // 8 curated artistic color swatches
          Wrap(
            spacing: 10,
            runSpacing: 12,
            children: <Widget>[
              for (final swatch in ShowcaseData.seedSwatches)
                _SeedSwatchButton(
                  swatch: swatch,
                  selected:
                      useCustomSeed &&
                      seedColor.toARGB32() == swatch.color.toARGB32(),
                  onTap: (Offset origin) =>
                      onSelectSeedColor(swatch.color, origin: origin),
                ),
            ],
          ),
          const SizedBox(height: 24),
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final isWide = constraints.maxWidth >= 780;
              final styleControl = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    '着色风格 (ShioriColorStyle)',
                    style: text.labelMedium.copyWith(
                      color: colors.mutedForeground,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ShioriSegmentedControl<ShioriColorStyle>(
                    expand: !isWide,
                    value: colorStyle,
                    onChanged: onSelectColorStyle,
                    segments: const <ShioriSegment<ShioriColorStyle>>[
                      ShioriSegment<ShioriColorStyle>(
                        value: ShioriColorStyle.editorial,
                        label: '宣纸',
                      ),
                      ShioriSegment<ShioriColorStyle>(
                        value: ShioriColorStyle.tinted,
                        label: '染纸',
                      ),
                      ShioriSegment<ShioriColorStyle>(
                        value: ShioriColorStyle.vivid,
                        label: '鲜明',
                      ),
                      ShioriSegment<ShioriColorStyle>(
                        value: ShioriColorStyle.monochrome,
                        label: '水墨',
                      ),
                    ],
                  ),
                ],
              );

              final materialToggles = Wrap(
                spacing: 24,
                runSpacing: 14,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  _MaterialSwitchTile(
                    label: '和纸纹理',
                    caption: 'Paper Grain',
                    value: usePaperGrain,
                    onChanged: onTogglePaperGrain,
                  ),
                  _MaterialSwitchTile(
                    label: '毛玻璃',
                    caption: 'Chrome Glass',
                    value: useGlassChrome,
                    onChanged: onToggleGlassChrome,
                  ),
                ],
              );

              if (isWide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    Expanded(child: styleControl),
                    const SizedBox(width: 24),
                    materialToggles,
                  ],
                );
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  styleControl,
                  const SizedBox(height: 20),
                  materialToggles,
                ],
              );
            },
          ),
          const SizedBox(height: 22),
          // Live derived token strip
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              _TokenChip(label: 'primary', color: colors.primary),
              _TokenChip(label: 'secondary', color: colors.secondary),
              _TokenChip(label: 'background', color: colors.background),
              _TokenChip(label: 'card', color: colors.card),
              _TokenChip(label: 'muted', color: colors.muted),
              _TokenChip(label: 'inset', color: colors.inset),
            ],
          ),
        ],
      ),
    );
  }
}

class _SeedSwatchButton extends StatelessWidget {
  const _SeedSwatchButton({
    required this.swatch,
    required this.selected,
    required this.onTap,
  });

  final ShowcaseSeedSwatch swatch;
  final bool selected;
  final ValueChanged<Offset> onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.shioriText;
    final fg = swatch.color.computeLuminance() > 0.46
        ? const Color(0xFF141416)
        : const Color(0xFFFFFFFF);

    return ShioriTooltip(
      message: '${swatch.name} ${swatch.hex} · ${swatch.note}',
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: (TapUpDetails details) => onTap(details.globalPosition),
          child: SizedBox(
            width: 66,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                AnimatedContainer(
                  duration: context.motionDuration(
                    const Duration(milliseconds: 180),
                  ),
                  width: 44,
                  height: 44,
                  decoration: ShapeDecoration(
                    color: swatch.color,
                    shape: ShioriShape.md(
                      side: BorderSide(
                        color: selected
                            ? colors.foreground
                            : colors.border.withValues(alpha: 0.4),
                        width: selected ? 2.2 : 1.0,
                      ),
                    ),
                    shadows: selected
                        ? <BoxShadow>[
                            BoxShadow(
                              color: swatch.color.withValues(alpha: 0.36),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ]
                        : null,
                  ),
                  child: selected
                      ? Center(
                          child: ShioriIcon(
                            ShioriIcons.check,
                            size: 18,
                            color: fg,
                            strokeWidth: 2.3,
                          ),
                        )
                      : null,
                ),
                const SizedBox(height: 6),
                Text(
                  swatch.name,
                  maxLines: 1,
                  style: text.labelSmall.copyWith(
                    color: selected ? colors.foreground : colors.mutedForeground,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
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

class _MaterialSwitchTile extends StatelessWidget {
  const _MaterialSwitchTile({
    required this.label,
    required this.caption,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final String caption;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.shioriText;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        ShioriSwitch(
          value: value,
          onChanged: onChanged,
          semanticLabel: label,
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              label,
              style: text.labelMedium.copyWith(
                color: colors.foreground,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              caption,
              style: text.monoSmall.copyWith(
                fontSize: 10,
                color: colors.faintForeground,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _TokenChip extends StatelessWidget {
  const _TokenChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.shioriText;
    final hex = (color.toARGB32() & 0xFFFFFF)
        .toRadixString(16)
        .toUpperCase()
        .padLeft(6, '0');
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: colors.muted,
        shape: ShioriShape.pill(
          side: BorderSide(color: colors.border.withValues(alpha: 0.7), width: 0.7),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(5, 4, 10, 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(
                  color: colors.foreground.withValues(alpha: 0.16),
                  width: 0.8,
                ),
              ),
            ),
            const SizedBox(width: 6),
            Text(
              '$label #$hex',
              style: text.monoSmall.copyWith(
                fontSize: 10.5,
                color: colors.mutedForeground,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResponsiveGrid extends StatelessWidget {
  const _ResponsiveGrid({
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
