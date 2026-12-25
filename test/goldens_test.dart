import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori_ui/shiori_ui.dart';

const Size _gallerySize = Size(1280, 920);

void _configureGallerySurface(WidgetTester tester) {
  tester.view.physicalSize = _gallerySize;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

String _hex(Color color) {
  final int rgb = color.toARGB32() & 0x00FFFFFF;
  return '#${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}';
}

Widget _galleryApp({
  required ShioriColorScheme scheme,
  required Widget child,
}) {
  return ShioriApp(
    themeMode: scheme.isDark ? ShioriThemeMode.dark : ShioriThemeMode.light,
    theme: ShioriThemeData(
      colorScheme: scheme,
      ornamentDensity: ShioriOrnamentDensity.subtle,
      enableShaders: false,
    ),
    darkTheme: ShioriThemeData(
      colorScheme: scheme,
      ornamentDensity: ShioriOrnamentDensity.subtle,
      enableShaders: false,
    ),
    home: MediaQuery(
      data: const MediaQueryData(
        size: _gallerySize,
        disableAnimations: true,
      ),
      child: child,
    ),
  );
}

class _PaletteSwatchRow extends StatelessWidget {
  const _PaletteSwatchRow({
    required this.color,
    required this.role,
    required this.ratio,
    required this.borderColor,
    required this.titleStyle,
    required this.metaStyle,
  });

  final Color color;
  final String role;
  final String ratio;
  final Color borderColor;
  final TextStyle titleStyle;
  final TextStyle metaStyle;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: borderColor, width: 0.9),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(role, style: titleStyle),
        ),
        Text(
          _hex(color),
          style: metaStyle,
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 34,
          child: Text(
            ratio,
            textAlign: TextAlign.right,
            style: metaStyle,
          ),
        ),
      ],
    );
  }
}

void main() {
  testWidgets('Golden: Mucha Garden Daylight', (WidgetTester tester) async {
    _configureGallerySurface(tester);
    final ShioriColorScheme scheme = ShioriColorScheme.verdantSpring();
    final ShioriTypography text = ShioriTypography.standard(
      ink: scheme.ink,
      muted: scheme.inkMuted,
    );

    await tester.pumpWidget(
      _galleryApp(
        scheme: scheme,
        child: ShioriParchmentBackdrop(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 38, vertical: 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                ShioriMuchaFrame(
                  cartoucheTitle: 'Edition I · Celadon Gallery',
                  padding: const EdgeInsets.fromLTRB(36, 26, 36, 28),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: <Widget>[
                      ShioriMuchaHalo(
                        size: 108,
                        animate: false,
                        child: ShioriGlyphIcon(
                          ShioriGlyphs.lily,
                          size: 40,
                          color: scheme.primary,
                          accentColor: scheme.primary.withValues(alpha: 0.24),
                          stamenColor: scheme.gold,
                        ),
                      ),
                      const SizedBox(width: 28),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            const ShioriRubricLabel(
                              label: 'Quiet Neo-Nouveau Design System',
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '栞 · 青瓷现代新艺术组件库',
                              style: text.heading.copyWith(fontSize: 38),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Celadon Daylight · Porcelain Canvas (${_hex(scheme.background)}) × Single Focal Accent (${_hex(scheme.primary)})',
                              style: text.subheading.copyWith(
                                fontSize: 17.5,
                                color: scheme.inkMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 20),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: <Widget>[
                          ShioriButton(
                            label: 'Enter Gallery',
                            variant: ShioriButtonVariant.primary,
                            onPressed: () {},
                          ),
                          const SizedBox(height: 10),
                          ShioriButton(
                            label: 'Documentation',
                            size: ShioriButtonSize.sm,
                            variant: ShioriButtonVariant.outline,
                            onPressed: () {},
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                const ShioriWaveDivider(blossom: true, height: 18),
                const SizedBox(height: 18),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Expanded(
                        flex: 6,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            ShioriCard(
                              padding: const EdgeInsets.all(26),
                              header: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: <Widget>[
                                  Text(
                                    'Actions & Segmentation · 交互按钮',
                                    style: text.title,
                                  ),
                                  const ShioriBadge(
                                    label: '85 / 12 / 3',
                                    variant: ShioriBadgeVariant.neutral,
                                    compact: true,
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Wrap(
                                    spacing: 12,
                                    runSpacing: 12,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: <Widget>[
                                      ShioriButton(
                                        label: 'Primary Action',
                                        variant: ShioriButtonVariant.primary,
                                        onPressed: () {},
                                      ),
                                      ShioriButton(
                                        label: 'Outline',
                                        variant: ShioriButtonVariant.outline,
                                        onPressed: () {},
                                      ),
                                      ShioriButton(
                                        label: 'Read Essay',
                                        variant: ShioriButtonVariant.ghost,
                                        onPressed: () {},
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 18),
                                  Row(
                                    children: <Widget>[
                                      ShioriIconButton(
                                        glyph: ShioriGlyphs.blossomRosette,
                                        selected: true,
                                        variant: ShioriButtonVariant.primary,
                                        onPressed: () {},
                                      ),
                                      const SizedBox(width: 10),
                                      ShioriIconButton(
                                        glyph: ShioriGlyphs.quill,
                                        variant: ShioriButtonVariant.outline,
                                        onPressed: () {},
                                      ),
                                      const SizedBox(width: 10),
                                      ShioriIconButton(
                                        glyph: ShioriGlyphs.bellflower,
                                        variant: ShioriButtonVariant.ghost,
                                        onPressed: () {},
                                      ),
                                      const SizedBox(width: 18),
                                      Expanded(
                                        child: ShioriSegmentedControl<String>(
                                          isExpanded: true,
                                          size: ShioriButtonSize.sm,
                                          value: 'day',
                                          segments: const <
                                            ShioriSegment<String>
                                          >[
                                            ShioriSegment<String>(
                                              value: 'day',
                                              label: 'Daylight',
                                              glyph: ShioriGlyphs.sunburst,
                                            ),
                                            ShioriSegment<String>(
                                              value: 'moon',
                                              label: 'Moonlight',
                                              glyph: ShioriGlyphs.crescentMoon,
                                            ),
                                          ],
                                          onChanged: (_) {},
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),
                            Expanded(
                              child: ShioriCard(
                                padding: const EdgeInsets.all(26),
                                header: Text(
                                  'Sculpted Porcelain Controls · 表单与调控',
                                  style: text.title,
                                ),
                                child: SizedBox(
                                  height: 288,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: <Widget>[
                                      Row(
                                        children: <Widget>[
                                          Expanded(
                                            child: ShioriSwitch(
                                              value: true,
                                              label: 'Ambient Halo · 微光氛围',
                                              onChanged: (_) {},
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          ShioriCheckbox(
                                            value: true,
                                            label: 'Pressed',
                                            onChanged: (_) {},
                                          ),
                                          const SizedBox(width: 14),
                                          ShioriCheckbox(
                                            value: null,
                                            tristate: true,
                                            label: 'Partial',
                                            onChanged: (_) {},
                                          ),
                                        ],
                                      ),
                                      ShioriSlider(
                                        value: 0.68,
                                        divisions: 4,
                                        label: 'Light Exposure · 光照比例',
                                        valueFormatter: (double v) =>
                                            '${(v * 100).round()}%',
                                        onChanged: (_) {},
                                      ),
                                      Row(
                                        children: <Widget>[
                                          ShioriRadio<String>(
                                            value: 'celadon',
                                            groupValue: 'celadon',
                                            label: 'Celadon Stone',
                                            onChanged: (_) {},
                                          ),
                                          const SizedBox(width: 28),
                                          ShioriRadio<String>(
                                            value: 'porcelain',
                                            groupValue: 'celadon',
                                            label: 'Porcelain Mist',
                                            onChanged: (_) {},
                                          ),
                                        ],
                                      ),
                                      const ShioriWaveDivider(height: 14),
                                      const ShioriVineProgress(
                                        value: 0.68,
                                        showPercent: true,
                                        label: 'Conservatory Humidity · 温室湿度',
                                        animating: false,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 24),
                      Expanded(
                        flex: 5,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            ShioriCard(
                              padding: const EdgeInsets.all(26),
                              header: Text(
                                'Crisp Input Wells · 输入栏',
                                style: text.title,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[
                                  const ShioriTextField(
                                    label: 'Botanical Title',
                                    placeholder: 'Iris Germanica · 德国鸢尾',
                                    prefixGlyph: ShioriGlyphs.quill,
                                    helperText:
                                        'Paired with Playfair Display × 霞鹜新致宋',
                                  ),
                                  const SizedBox(height: 16),
                                  ShioriSearchField(
                                    placeholder: 'Search conservatory folio...',
                                    onFilterTap: () {},
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),
                            Expanded(
                              child: ShioriCard(
                                padding: const EdgeInsets.all(26),
                                header: Text(
                                  'Pigment Discipline · 色彩秩序',
                                  style: text.title,
                                ),
                                child: SizedBox(
                                  height: 248,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: <Widget>[
                                      _PaletteSwatchRow(
                                        color: scheme.background,
                                        role: 'Porcelain Ground',
                                        ratio: '85%',
                                        borderColor: scheme.borderGoldHover,
                                        titleStyle: text.bodySm.copyWith(
                                          fontWeight: FontWeight.w600,
                                          color: scheme.ink,
                                        ),
                                        metaStyle: text.captionItalic.copyWith(
                                          fontSize: 12,
                                          color: scheme.inkMuted,
                                        ),
                                      ),
                                      _PaletteSwatchRow(
                                        color: scheme.surfaceAlcove,
                                        role: 'Recessed Alcove',
                                        ratio: '12%',
                                        borderColor: scheme.borderGold,
                                        titleStyle: text.bodySm.copyWith(
                                          fontWeight: FontWeight.w600,
                                          color: scheme.ink,
                                        ),
                                        metaStyle: text.captionItalic.copyWith(
                                          fontSize: 12,
                                          color: scheme.inkMuted,
                                        ),
                                      ),
                                      _PaletteSwatchRow(
                                        color: scheme.primary,
                                        role: 'Celadon Focal',
                                        ratio: '3%',
                                        borderColor: scheme.borderGold,
                                        titleStyle: text.bodySm.copyWith(
                                          fontWeight: FontWeight.w600,
                                          color: scheme.ink,
                                        ),
                                        metaStyle: text.captionItalic.copyWith(
                                          fontSize: 12,
                                          color: scheme.inkMuted,
                                        ),
                                      ),
                                      _PaletteSwatchRow(
                                        color: scheme.gold,
                                        role: 'Brushed Champagne',
                                        ratio: 'Trim',
                                        borderColor: scheme.borderGold,
                                        titleStyle: text.bodySm.copyWith(
                                          fontWeight: FontWeight.w600,
                                          color: scheme.ink,
                                        ),
                                        metaStyle: text.captionItalic.copyWith(
                                          fontSize: 12,
                                          color: scheme.inkMuted,
                                        ),
                                      ),
                                      const ShioriWaveDivider(height: 12),
                                      Row(
                                        children: <Widget>[
                                          const ShioriIconSeal(
                                            size: 46,
                                            glyph: ShioriGlyphs.lily,
                                          ),
                                          const SizedBox(width: 12),
                                          const ShioriIconSeal(
                                            size: 46,
                                            gilded: true,
                                            glyph: ShioriGlyphs.shioriBookmark,
                                          ),
                                          const SizedBox(width: 12),
                                          ShioriAvatar(
                                            initials: '栞',
                                            size: 46,
                                            statusColor: scheme.primary,
                                          ),
                                          const SizedBox(width: 16),
                                          Expanded(
                                            child: Text(
                                              '青瓷留白，于静止处见光影。',
                                              style: text.captionItalic
                                                  .copyWith(
                                                    fontSize: 13.0,
                                                    color: scheme.inkMuted,
                                                  ),
                                            ),
                                          ),
                                        ],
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
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(ShioriApp),
      matchesGoldenFile('goldens/mucha_garden_daylight.png'),
    );
  });

  testWidgets('Golden: Mucha Garden Moonlight', (WidgetTester tester) async {
    _configureGallerySurface(tester);
    final ShioriColorScheme scheme = ShioriColorScheme.irisSakura(
      brightness: Brightness.dark,
    );
    final ShioriTypography text = ShioriTypography.standard(
      ink: scheme.ink,
      muted: scheme.inkMuted,
    );

    await tester.pumpWidget(
      _galleryApp(
        scheme: scheme,
        child: ShioriParchmentBackdrop(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              ShioriAppBar(
                titleText: '月鸢 · Moonlit Iris Dark',
                subtitle:
                    'Obsidian Canvas (${_hex(scheme.background)}) × Iris Focal (${_hex(scheme.primary)}) × Champagne (${_hex(scheme.gold)})',
                ornateCartouche: false,
                showWaveBorder: false,
                frosted: false,
                actions: <Widget>[
                  ShioriIconButton(
                    glyph: ShioriGlyphs.crescentMoon,
                    selected: true,
                    variant: ShioriButtonVariant.outline,
                    onPressed: () {},
                  ),
                ],
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(34, 20, 34, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      ShioriBanner(
                        title: '月鸢暗色舞台已就绪 · Moonlit Iris Focal Contrast',
                        message:
                            '深曜画布 (${_hex(scheme.background)}) 承托层级卡片 (${_hex(scheme.surface)})，单一焦点鸢尾紫 (${_hex(scheme.primary)}) 与香槟沙 (${_hex(scheme.gold)}) 营造静谧景深。',
                        variant: ShioriFeedbackVariant.gilded,
                        action: ShioriButton(
                          label: 'Inspect',
                          size: ShioriButtonSize.sm,
                          variant: ShioriButtonVariant.primary,
                          onPressed: () {},
                        ),
                      ),
                      const SizedBox(height: 18),
                      Expanded(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            Expanded(
                              flex: 7,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[
                                  ShioriTiffanyGlass(
                                    height: 152,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 28,
                                      vertical: 22,
                                    ),
                                    alpha: 0.96,
                                    child: Row(
                                      children: <Widget>[
                                        const ShioriIconSeal(
                                          size: 58,
                                          gilded: true,
                                          glyph: ShioriGlyphs.lotus,
                                        ),
                                        const SizedBox(width: 24),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: <Widget>[
                                              Text(
                                                'ARCHITECTURAL DICHROIC GLASS',
                                                style: text.rubric.copyWith(
                                                  fontSize: 10.5,
                                                  color: scheme.gold,
                                                  letterSpacing: 2.0,
                                                ),
                                              ),
                                              const SizedBox(height: 6),
                                              Text(
                                                '蚀刻二向色晶玻 · Etched Dichroic Glass',
                                                style: text.title.copyWith(
                                                  fontSize: 22,
                                                  color: scheme.ink,
                                                ),
                                              ),
                                              const SizedBox(height: 5),
                                              Text(
                                                'Serene Voronoi glass planes anchored within 12% tonal drift and 0.6px translucent specular hairlines.',
                                                style: text.captionItalic
                                                    .copyWith(
                                                      fontSize: 13.5,
                                                      color: scheme.inkMuted,
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 18),
                                  Expanded(
                                    child: ShioriCard(
                                      padding: const EdgeInsets.all(24),
                                      header: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: <Widget>[
                                          Text(
                                            'Luminosity Curve · 光韵曲线',
                                            style: text.title,
                                          ),
                                          const ShioriBadge(
                                            label: 'Mar–Aug',
                                            variant: ShioriBadgeVariant.neutral,
                                            compact: true,
                                          ),
                                        ],
                                      ),
                                      child: ShioriBotanicalChart(
                                        height: 225,
                                        lineColor: scheme.primary,
                                        fillColor: scheme.primary,
                                        secondaryLineColor: scheme.inkMuted
                                            .withValues(alpha: 0.65),
                                        secondaryFillColor: scheme.inkMuted
                                            .withValues(alpha: 0.25),
                                        primaryLabel: 'Iris Spotlight',
                                        secondaryLabel: 'Ambient Slate',
                                        data: const <ShioriChartPoint>[
                                          ShioriChartPoint(
                                            label: 'Mar',
                                            value: 28,
                                          ),
                                          ShioriChartPoint(
                                            label: 'Apr',
                                            value: 52,
                                          ),
                                          ShioriChartPoint(
                                            label: 'May',
                                            value: 76,
                                          ),
                                          ShioriChartPoint(
                                            label: 'Jun',
                                            value: 68,
                                          ),
                                          ShioriChartPoint(
                                            label: 'Jul',
                                            value: 92,
                                          ),
                                          ShioriChartPoint(
                                            label: 'Aug',
                                            value: 81,
                                          ),
                                        ],
                                        secondaryData: const <ShioriChartPoint>[
                                          ShioriChartPoint(
                                            label: 'Mar',
                                            value: 44,
                                          ),
                                          ShioriChartPoint(
                                            label: 'Apr',
                                            value: 49,
                                          ),
                                          ShioriChartPoint(
                                            label: 'May',
                                            value: 41,
                                          ),
                                          ShioriChartPoint(
                                            label: 'Jun',
                                            value: 56,
                                          ),
                                          ShioriChartPoint(
                                            label: 'Jul',
                                            value: 63,
                                          ),
                                          ShioriChartPoint(
                                            label: 'Aug',
                                            value: 52,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 18),
                                  ShioriCard(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 24,
                                      vertical: 18,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: <Widget>[
                                        Text(
                                          '85 / 12 / 3 Tonal Discipline · 静谧配比',
                                          style: text.label.copyWith(
                                            fontSize: 12.5,
                                            color: scheme.gold,
                                          ),
                                        ),
                                        const SizedBox(height: 12),
                                        ShioriProportionBar(
                                          height: 14,
                                          segments: <ShioriProportionSegment>[
                                            ShioriProportionSegment(
                                              label: 'Obsidian Neutral',
                                              value: 85,
                                              color: scheme.inkSubtle,
                                            ),
                                            ShioriProportionSegment(
                                              label: 'Champagne Trim',
                                              value: 12,
                                              color: scheme.gold,
                                            ),
                                            ShioriProportionSegment(
                                              label: 'Iris Focal',
                                              value: 3,
                                              color: scheme.primary,
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 24),
                            Expanded(
                              flex: 4,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[
                                  ShioriExhibitionCard(
                                    artworkHeight: 112,
                                    title: 'Lune d’Iris',
                                    subtitle: '月下鸢尾 · Nocturne Plate',
                                    badgeText: 'NOCTURNE',
                                    padding: const EdgeInsets.all(16),
                                    body: Text(
                                      'Quiet arched vignette paired with stepped obsidian elevation.',
                                      style: text.captionItalic.copyWith(
                                        fontSize: 13.5,
                                        color: scheme.inkMuted,
                                      ),
                                    ),
                                    footer: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: <Widget>[
                                        ShioriButton(
                                          label: 'Open Folio',
                                          size: ShioriButtonSize.sm,
                                          variant: ShioriButtonVariant.outline,
                                          onPressed: () {},
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 18),
                                  const Expanded(
                                    child: ShioriCard(
                                      padding: EdgeInsets.all(20),
                                      child: ShioriTimeline(
                                        itemSpacing: 32,
                                        stemWidth: 32,
                                        showCards: false,
                                        entries: <ShioriTimelineEntry>[
                                          ShioriTimelineEntry(
                                            timestamp: '1895',
                                            title: 'Gismonda Lithograph',
                                            subtitle: 'Paris premiere',
                                            status:
                                                ShioriTimelineStatus.completed,
                                          ),
                                          ShioriTimelineEntry(
                                            timestamp: '1900',
                                            title: 'Pavilion of Glass',
                                            subtitle: 'Dichroic study',
                                            status: ShioriTimelineStatus.active,
                                          ),
                                          ShioriTimelineEntry(
                                            timestamp: '1902',
                                            title: 'Documents Décoratifs',
                                            subtitle: 'Botanical plate study',
                                            status:
                                                ShioriTimelineStatus.upcoming,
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
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(ShioriApp),
      matchesGoldenFile('goldens/mucha_garden_moonlight.png'),
    );
  });

  testWidgets('Golden: Tiffany Peacock Showcase', (WidgetTester tester) async {
    _configureGallerySurface(tester);
    final ShioriColorScheme scheme = ShioriColorScheme.lagoonCrystal();
    final ShioriTypography text = ShioriTypography.standard(
      ink: scheme.ink,
      muted: scheme.inkMuted,
    );

    await tester.pumpWidget(
      _galleryApp(
        scheme: scheme,
        child: ShioriScaffold(
          useParchmentBackdrop: true,
          appBar: ShioriAppBar(
            titleText: '晴海 · Fjord Glass',
            subtitle:
                'Harbor Mist (${_hex(scheme.background)}) × Fjord Teal (${_hex(scheme.primary)})',
            ornateCartouche: false,
            showWaveBorder: false,
            frosted: false,
            actions: <Widget>[
              ShioriIconButton(
                glyph: ShioriGlyphs.monocleSearch,
                variant: ShioriButtonVariant.outline,
                onPressed: () {},
              ),
              ShioriIconButton(
                glyph: ShioriGlyphs.rosetteSettings,
                variant: ShioriButtonVariant.ghost,
                onPressed: () {},
              ),
            ],
          ),
          sidebar: ShioriSidebar(
            width: 248,
            selectedIndex: 1,
            onSelected: (_) {},
            header: Column(
              children: <Widget>[
                const ShioriIconSeal(
                  size: 46,
                  glyph: ShioriGlyphs.peacockFeather,
                ),
                const SizedBox(height: 10),
                Text('Shiori Atelier', style: text.title.copyWith(fontSize: 18)),
                Text(
                  '晴海琉璃 · 静谧馆藏',
                  style: text.captionItalic.copyWith(
                    fontSize: 12.5,
                    color: scheme.inkMuted,
                  ),
                ),
              ],
            ),
            items: const <ShioriSidebarItem>[
              ShioriSidebarItem(
                label: 'Conservatory',
                glyph: ShioriGlyphs.conservatoryHome,
                section: 'Galleries',
              ),
              ShioriSidebarItem(
                label: 'Fjord Archive',
                glyph: ShioriGlyphs.peacockFeather,
                badgeText: '12',
              ),
              ShioriSidebarItem(
                label: 'Pressed Flora',
                glyph: ShioriGlyphs.lily,
              ),
              ShioriSidebarItem(
                label: 'Manuscripts',
                glyph: ShioriGlyphs.manuscriptScroll,
                section: 'Atelier',
              ),
              ShioriSidebarItem(
                label: 'Pigment Lab',
                glyph: ShioriGlyphs.palette,
              ),
            ],
            footer: Row(
              children: <Widget>[
                ShioriAvatar(
                  initials: 'LT',
                  size: 38,
                  statusColor: scheme.primary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        'Louis Tiffany',
                        style: text.bodySm.copyWith(
                          fontWeight: FontWeight.w700,
                          height: 1.2,
                        ),
                      ),
                      Text(
                        'Master Artisan',
                        style: text.captionItalic.copyWith(
                          fontSize: 11.5,
                          color: scheme.inkMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          body: Padding(
            padding: const EdgeInsets.fromLTRB(32, 20, 32, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                ShioriBreadcrumb(
                  items: <ShioriBreadcrumbItem>[
                    ShioriBreadcrumbItem(
                      label: 'Atelier',
                      glyph: ShioriGlyphs.conservatoryHome,
                      onTap: () {},
                    ),
                    ShioriBreadcrumbItem(
                      label: 'Architectural Glass',
                      onTap: () {},
                    ),
                    const ShioriBreadcrumbItem(
                      label: 'Fjord Studies',
                      glyph: ShioriGlyphs.peacockFeather,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                ShioriTabs(
                  selectedIndex: 0,
                  onChanged: (_) {},
                  tabs: const <ShioriTabItem>[
                    ShioriTabItem(
                      label: 'Ledger & Status',
                      glyph: ShioriGlyphs.shioriBookmark,
                    ),
                    ShioriTabItem(
                      label: 'Dichroic Glass',
                      glyph: ShioriGlyphs.palette,
                      badgeText: 'New',
                    ),
                    ShioriTabItem(
                      label: 'Herbarium Plates',
                      glyph: ShioriGlyphs.lotus,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Expanded(
                        flex: 6,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            ShioriGroupedList(
                              header: const Text('CURATED FOLIOS · 馆藏卷目'),
                              children: <Widget>[
                                ShioriListTile(
                                  dense: true,
                                  leading: ShioriAvatar(
                                    initials: 'F1',
                                    size: 38,
                                    statusColor: scheme.primary,
                                  ),
                                  title: const Text('Fjord Prism · 晴海晶玻'),
                                  subtitle:
                                      const Text('Harbor mist & fjord teal'),
                                  trailing: const ShioriBadge(
                                    label: '新增',
                                    variant: ShioriBadgeVariant.springBud,
                                    compact: true,
                                  ),
                                ),
                                const ShioriListTile(
                                  dense: true,
                                  leadingGlyph: ShioriGlyphs.wisteria,
                                  title: Text('Slate Study · 雾蓝素稿'),
                                  subtitle: Text('Restrained mineral undertone'),
                                  trailing: ShioriBadge(
                                    label: 'Draft',
                                    variant: ShioriBadgeVariant.neutral,
                                    compact: true,
                                  ),
                                ),
                                const ShioriListTile(
                                  dense: true,
                                  leadingGlyph: ShioriGlyphs.compassRose,
                                  title: Text('North Compass · 晴空星盘'),
                                  subtitle: Text('Etched hairline geometry'),
                                  trailing: ShioriBadge(
                                    label: 'Archive',
                                    variant: ShioriBadgeVariant.neutral,
                                    compact: true,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              children: <Widget>[
                                ShioriChip(
                                  label: 'Fjord Teal',
                                  selected: true,
                                  variant: ShioriBadgeVariant.forest,
                                  onSelected: (_) {},
                                ),
                                ShioriChip(
                                  label: 'Porcelain',
                                  variant: ShioriBadgeVariant.neutral,
                                  onSelected: (_) {},
                                ),
                                ShioriChip(
                                  label: 'Archival',
                                  variant: ShioriBadgeVariant.neutral,
                                  onSelected: (_) {},
                                ),
                                ShioriChip(
                                  label: 'Champagne',
                                  variant: ShioriBadgeVariant.gilded,
                                  onSelected: (_) {},
                                  onDeleted: () {},
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            Expanded(
                              child: ShioriCard(
                                padding: const EdgeInsets.all(24),
                                header: Text(
                                  'Progress & Loading · 进度与加载',
                                  style: text.title,
                                ),
                                child: const SizedBox(
                                  height: 236,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: <Widget>[
                                      ShioriVineProgress(
                                        value: 0.72,
                                        showPercent: true,
                                        label: 'Glass Annealing · 退火进度',
                                        animating: false,
                                      ),
                                      ShioriVineProgress(
                                        label: 'Calibrating Plane · 校准中',
                                        animating: false,
                                      ),
                                      Row(
                                        children: <Widget>[
                                          ShioriRosetteSpinner(
                                            size: 38,
                                            animating: false,
                                          ),
                                          SizedBox(width: 18),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.stretch,
                                              children: <Widget>[
                                                ShioriSkeleton(
                                                  height: 12,
                                                  animating: false,
                                                ),
                                                SizedBox(height: 10),
                                                ShioriSkeleton(
                                                  width: 180,
                                                  height: 10,
                                                  animating: false,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 24),
                      const Expanded(
                        flex: 5,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            ShioriAccordion(
                              items: <ShioriAccordionItem>[
                                ShioriAccordionItem(
                                  title: 'Dichroic Etching · 蚀刻工艺',
                                  glyph: ShioriGlyphs.palette,
                                  initiallyExpanded: true,
                                  child: Text(
                                    'Calm frosted planes with subtle 0.6px translucent specular seams and disciplined 12% tonal drift.',
                                  ),
                                ),
                                ShioriAccordionItem(
                                  title: 'Astrolabe Halo · 星环纹饰',
                                  glyph: ShioriGlyphs.sunburst,
                                  child: Text(
                                    'Whisper-thin broken concentric arcs anchor focal emblems without crowding prose.',
                                  ),
                                ),
                                ShioriAccordionItem(
                                  title: 'Surface Contrast · 明晰对比度',
                                  glyph: ShioriGlyphs.eyeIris,
                                  child: Text(
                                    'Every semantic surface preserves WCAG AA legibility across light and dark modes.',
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 18),
                            Expanded(
                              child: ShioriCard(
                                padding: EdgeInsets.all(16),
                                child: SizedBox(
                                  height: 312,
                                  child: Center(
                                    child: ShioriEmptyState(
                                      illustrationSize: 112,
                                      padding: EdgeInsets.all(12),
                                      title: '尚无待校样稿 · Quiet Archive',
                                      message:
                                          'All fjord glass plates have been cataloged and archived.',
                                    ),
                                  ),
                                ),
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
        ),
      ),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(ShioriApp),
      matchesGoldenFile('goldens/tiffany_peacock_showcase.png'),
    );
  });

  testWidgets('Golden: Ornaments, Typography & All 44 Glyphs', (
    WidgetTester tester,
  ) async {
    _configureGallerySurface(tester);
    final ShioriColorScheme scheme = ShioriColorScheme.verdantSpring();
    final ShioriTypography text = ShioriTypography.standard(
      ink: scheme.ink,
      muted: scheme.inkMuted,
    );

    await tester.pumpWidget(
      _galleryApp(
        scheme: scheme,
        child: ShioriParchmentBackdrop(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 34, vertical: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        const ShioriRubricLabel(
                          label: 'Specimen Sheet IV · 字体与纹饰图鉴',
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Bilingual Dual-Layered Typography & Botanical Glyphs',
                          style: text.headingSm.copyWith(fontSize: 28),
                        ),
                      ],
                    ),
                    const ShioriBadge(
                      label: '44 Handcrafted Glyphs',
                      variant: ShioriBadgeVariant.neutral,
                      leadingGlyph: ShioriGlyphs.blossomRosette,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const ShioriWaveDivider(label: 'Typographia & Flora', height: 24),
                const SizedBox(height: 16),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      SizedBox(
                        width: 492,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            ShioriCard(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    'DISPLAY · PLAYFAIR DISPLAY × 霞鹜新致宋',
                                    style: text.rubric.copyWith(
                                      fontSize: 10.5,
                                      color: scheme.inkMuted,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Flora Botanica · 栞画集',
                                    style: text.heading.copyWith(fontSize: 32),
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'EDITORIAL · CORMORANT GARAMOND × 朱雀仿宋',
                                    style: text.rubric.copyWith(
                                      fontSize: 10.5,
                                      color: scheme.inkMuted,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Poised hairline rhythm & literary Songti harmony · 仿宋修长骨相配古雅衬线',
                                    style: text.subheading.copyWith(
                                      fontSize: 18.5,
                                      color: scheme.ink,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    '“Graceful botanical rhythm across every letterform, balanced on quiet porcelain.”',
                                    style: text.captionItalic.copyWith(
                                      fontSize: 14,
                                      color: scheme.inkMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            ShioriCard(
                              padding: const EdgeInsets.all(22),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[
                                  ShioriDropCap(
                                    initial: '新',
                                    dropCapSize: 54,
                                    style: text.bodySm.copyWith(
                                      fontFamily: shioriEditorialFontFamily,
                                      fontFamilyFallback:
                                          shioriEditorialFallback,
                                      fontSize: 14,
                                      height: 1.65,
                                    ),
                                    text:
                                        '艺术运动以自然藤蔓与花卉曲线为骨，借霞鹜新致宋之庄重标题与朱雀仿宋之秀逸正文，令中英文混排清朗通透、舒展有度。',
                                  ),
                                  const SizedBox(height: 14),
                                  ShioriDropCap(
                                    initial: 'A',
                                    dropCapSize: 54,
                                    style: text.bodySm.copyWith(
                                      fontFamily: shioriEditorialFontFamily,
                                      fontFamilyFallback:
                                          shioriEditorialFallback,
                                      fontSize: 14,
                                      height: 1.55,
                                    ),
                                    text:
                                        'lphonse Mucha curves meet quiet porcelain surfaces, broken-arc astrolabe halos, and whisper-thin hairline framing for modern interfaces.',
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            Expanded(
                              child: ShioriCard(
                                padding: const EdgeInsets.fromLTRB(
                                  20,
                                  16,
                                  20,
                                  14,
                                ),
                                child: SizedBox(
                                  height: 196,
                                  child: Column(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceEvenly,
                                    children: <Widget>[
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceAround,
                                        children: <Widget>[
                                          Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: <Widget>[
                                              ShioriMuchaHalo(
                                                size: 68,
                                                animate: false,
                                                child: ShioriGlyphIcon(
                                                  ShioriGlyphs.lily,
                                                  size: 26,
                                                  color: scheme.primary,
                                                  accentColor: scheme.primary
                                                      .withValues(alpha: 0.25),
                                                  stamenColor: scheme.gold,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                'Halo',
                                                style: text.captionItalic
                                                    .copyWith(fontSize: 12),
                                              ),
                                            ],
                                          ),
                                          Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: <Widget>[
                                              const ShioriIconSeal(
                                                size: 54,
                                                glyph: ShioriGlyphs.ivyLeaf,
                                              ),
                                              const SizedBox(height: 10),
                                              Text(
                                                'Cameo Seal',
                                                style: text.captionItalic
                                                    .copyWith(fontSize: 12),
                                              ),
                                            ],
                                          ),
                                          Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: <Widget>[
                                              const ShioriIconSeal(
                                                size: 54,
                                                gilded: true,
                                                glyph: ShioriGlyphs.waxSeal,
                                              ),
                                              const SizedBox(height: 10),
                                              Text(
                                                'Accent Seal',
                                                style: text.captionItalic
                                                    .copyWith(fontSize: 12),
                                              ),
                                            ],
                                          ),
                                          Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: <Widget>[
                                              ShioriBlossomMark(
                                                size: 54,
                                                petals: 5,
                                                color: scheme.inkMuted,
                                              ),
                                              const SizedBox(height: 10),
                                              Text(
                                                'Blossom',
                                                style: text.captionItalic
                                                    .copyWith(fontSize: 12),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                      const ShioriWaveDivider(
                                        blossom: true,
                                        height: 16,
                                      ),
                                      Text(
                                        'Broken-arc astrolabe · Double-oval cameo · 5px diamond wave',
                                        textAlign: TextAlign.center,
                                        style: text.captionItalic.copyWith(
                                          fontSize: 11.5,
                                          color: scheme.inkMuted,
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
                      const SizedBox(width: 24),
                      Expanded(
                        child: ShioriCard(
                          padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
                          header: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: <Widget>[
                              Text(
                                'ShioriGlyphs Catalog · 全部 44 枚植物纹样图标',
                                style: text.title.copyWith(fontSize: 18),
                              ),
                              Text(
                                '24×24 viewBox',
                                style: text.captionItalic.copyWith(
                                  fontSize: 12,
                                  color: scheme.inkMuted,
                                ),
                              ),
                            ],
                          ),
                          child: GridView.builder(
                            physics: const NeverScrollableScrollPhysics(),
                            shrinkWrap: true,
                            itemCount: ShioriGlyphs.all.length,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 6,
                                  mainAxisSpacing: 8,
                                  crossAxisSpacing: 8,
                                  childAspectRatio: 1.38,
                                ),
                            itemBuilder: (BuildContext context, int index) {
                              final ShioriGlyph glyph = ShioriGlyphs.all[index];
                              return DecoratedBox(
                                decoration: BoxDecoration(
                                  color: scheme.background,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: scheme.borderGold,
                                    width: 0.85,
                                  ),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                    vertical: 6,
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: <Widget>[
                                      ShioriGlyphIcon(
                                        glyph,
                                        size: 25,
                                        color: scheme.ink,
                                        accentColor: scheme.primary.withValues(
                                          alpha: 0.42,
                                        ),
                                        stamenColor: scheme.primary,
                                      ),
                                      const SizedBox(height: 5),
                                      Text(
                                        glyph.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        textAlign: TextAlign.center,
                                        style: text.bodySm.copyWith(
                                          fontSize: 8.6,
                                          height: 1.1,
                                          color: scheme.inkMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(ShioriApp),
      matchesGoldenFile('goldens/ornaments_typography_glyphs.png'),
    );
  });
}
