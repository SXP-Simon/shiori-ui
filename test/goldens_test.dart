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
      ornamentDensity: ShioriOrnamentDensity.balanced,
      enableShaders: false,
    ),
    darkTheme: ShioriThemeData(
      colorScheme: scheme,
      ornamentDensity: ShioriOrnamentDensity.balanced,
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
            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                ShioriMuchaFrame(
                  cartoucheTitle: 'Edition I · Modern Neo-Nouveau',
                  padding: const EdgeInsets.fromLTRB(32, 24, 32, 24),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: <Widget>[
                      ShioriMuchaHalo(
                        size: 118,
                        animate: false,
                        child: ShioriGlyphIcon(
                          ShioriGlyphs.lily,
                          size: 46,
                          color: scheme.primary,
                          accentColor: scheme.wisteria,
                          stamenColor: scheme.gold,
                        ),
                      ),
                      const SizedBox(width: 28),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            const Row(
                              children: <Widget>[
                                ShioriRubricLabel(
                                  label: 'Modern Neo-Nouveau Design System',
                                ),
                                SizedBox(width: 14),
                                ShioriBadge(
                                  label: '清露新芽',
                                  variant: ShioriBadgeVariant.springBud,
                                  leadingGlyph: ShioriGlyphs.sprout,
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '栞 · 现代新艺术 UI 组件库',
                              style: text.heading.copyWith(fontSize: 38),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Shiori UI — Verdant Spring · Snow Alabaster × Emerald × Botanical Curves',
                              style: text.subheading.copyWith(fontSize: 19),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      ShioriFloatingSealButton(
                        glyph: ShioriGlyphs.waxSeal,
                        label: 'Enter Salon',
                        onPressed: () {},
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                const ShioriWaveDivider(blossom: true, height: 28),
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
                            ShioriCard(
                              cornerOrnaments: true,
                              padding: const EdgeInsets.all(24),
                              header: Padding(
                                padding: const EdgeInsets.only(left: 34),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: <Widget>[
                                    Text(
                                      'Vine & Seal Controls · 交互按钮',
                                      style: text.title,
                                    ),
                                    const ShioriBadge(
                                      label: '6 Variants',
                                      variant: ShioriBadgeVariant.gilded,
                                    ),
                                  ],
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Wrap(
                                    spacing: 12,
                                    runSpacing: 12,
                                    children: <Widget>[
                                      ShioriButton(
                                        label: 'Primary Vine',
                                        variant: ShioriButtonVariant.primary,
                                        showTrailingTendril: true,
                                        onPressed: () {},
                                      ),
                                      ShioriButton(
                                        label: 'Gilded Leaf',
                                        variant: ShioriButtonVariant.gilded,
                                        leadingGlyph: ShioriGlyphs.sparkleDew,
                                        onPressed: () {},
                                      ),
                                      ShioriButton(
                                        label: 'Wisteria',
                                        variant: ShioriButtonVariant.wisteria,
                                        leadingGlyph: ShioriGlyphs.wisteria,
                                        onPressed: () {},
                                      ),
                                      ShioriButton(
                                        label: 'Sage Wash',
                                        variant: ShioriButtonVariant.sage,
                                        leadingGlyph: ShioriGlyphs.ivyLeaf,
                                        onPressed: () {},
                                      ),
                                      ShioriButton(
                                        label: 'Outline',
                                        variant: ShioriButtonVariant.outline,
                                        onPressed: () {},
                                      ),
                                      ShioriButton(
                                        label: 'Ghost Serif',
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
                                        variant: ShioriButtonVariant.gilded,
                                        onPressed: () {},
                                      ),
                                      const SizedBox(width: 10),
                                      ShioriIconButton(
                                        glyph: ShioriGlyphs.bellflower,
                                        variant: ShioriButtonVariant.outline,
                                        onPressed: () {},
                                      ),
                                      const SizedBox(width: 16),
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
                                showVine: false,
                                cornerOrnaments: true,
                                padding: const EdgeInsets.all(24),
                                header: Text(
                                  'Tactile Botanical Inputs · 表单与调控',
                                  style: text.title,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: <Widget>[
                                    Row(
                                      children: <Widget>[
                                        Expanded(
                                          child: ShioriSwitch(
                                            value: true,
                                            label: 'Luminous Aura · 清露微光',
                                            onChanged: (_) {},
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        ShioriCheckbox(
                                          value: true,
                                          label: 'Pressed',
                                          onChanged: (_) {},
                                        ),
                                        const SizedBox(width: 12),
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
                                      label: 'Sunlight Exposure · 光照强度',
                                      valueFormatter: (double v) =>
                                          '${(v * 100).round()}%',
                                      onChanged: (_) {},
                                    ),
                                    Row(
                                      children: <Widget>[
                                        ShioriRadio<String>(
                                          value: 'iris',
                                          groupValue: 'iris',
                                          label: 'Iris Wisteria',
                                          onChanged: (_) {},
                                        ),
                                        const SizedBox(width: 24),
                                        ShioriRadio<String>(
                                          value: 'lily',
                                          groupValue: 'iris',
                                          label: 'Conservatory Lily',
                                          onChanged: (_) {},
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 18),
                                    const ShioriWaveDivider(
                                      height: 18,
                                      amplitude: 4,
                                    ),
                                    const SizedBox(height: 14),
                                    const ShioriVineProgress(
                                      value: 0.68,
                                      showPercent: true,
                                      label: 'Botanical Hydration · 温室湿度',
                                      animating: false,
                                    ),
                                  ],
                                ),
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
                            ShioriCard(
                              showVine: false,
                              cornerOrnaments: true,
                              padding: const EdgeInsets.all(24),
                              header: Text(
                                'Illuminated Fields · 输入栏',
                                style: text.title,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[
                                  const ShioriTextField(
                                    label: 'Botanical Title',
                                    placeholder: 'Iris Germanica · 德国鸢尾',
                                    prefixGlyph: ShioriGlyphs.quill,
                                    helperText: 'Paired with Playfair × 霞鹜新致宋',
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
                                showVine: false,
                                cornerOrnaments: true,
                                padding: const EdgeInsets.all(24),
                                header: Text(
                                  'Pigment Tokens · 色谱徽记',
                                  style: text.title,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: <Widget>[
                                    const Wrap(
                                      spacing: 10,
                                      runSpacing: 10,
                                      children: <Widget>[
                                        ShioriBadge(
                                          label: 'Emerald',
                                          variant: ShioriBadgeVariant.forest,
                                          showDot: true,
                                        ),
                                        ShioriBadge(
                                          label: 'Amber',
                                          variant: ShioriBadgeVariant.gilded,
                                          showDot: true,
                                        ),
                                        ShioriBadge(
                                          label: 'Iris',
                                          variant: ShioriBadgeVariant.wisteria,
                                          showDot: true,
                                        ),
                                        ShioriBadge(
                                          label: '清露新芽',
                                          variant: ShioriBadgeVariant.springBud,
                                          leadingGlyph: ShioriGlyphs.sprout,
                                        ),
                                        ShioriBadge(
                                          label: 'Rose',
                                          variant: ShioriBadgeVariant.berry,
                                          showDot: true,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 16),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceAround,
                                      children: <Widget>[
                                        const ShioriBlossomMark(size: 50),
                                        const ShioriIconSeal(
                                          size: 50,
                                          glyph: ShioriGlyphs.lily,
                                        ),
                                        const ShioriIconSeal(
                                          size: 50,
                                          gilded: true,
                                          glyph: ShioriGlyphs.peacockFeather,
                                        ),
                                        ShioriAvatar(
                                          initials: '栞',
                                          size: 52,
                                          statusColor: scheme.springBud,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 14),
                                    const ShioriWaveDivider(
                                      height: 16,
                                      amplitude: 3.5,
                                    ),
                                    const SizedBox(height: 12),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: <Widget>[
                                        for (final Color swatch in <Color>[
                                          scheme.background,
                                          scheme.primary,
                                          scheme.gold,
                                          scheme.wisteria,
                                        ])
                                          Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: <Widget>[
                                              Container(
                                                width: 14,
                                                height: 14,
                                                decoration: BoxDecoration(
                                                  color: swatch,
                                                  shape: BoxShape.circle,
                                                  border: Border.all(
                                                    color: scheme.borderGoldHover,
                                                    width: 0.9,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 5),
                                              Text(
                                                _hex(swatch),
                                                style: text.captionItalic
                                                    .copyWith(fontSize: 11.0),
                                              ),
                                            ],
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      '霜白画布与翠韵新芽织就通透清朗的现代新艺术肌理。',
                                      style: text.captionItalic.copyWith(
                                        fontSize: 13.0,
                                      ),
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
    final ShioriColorScheme scheme = ShioriColorScheme.verdantSpring(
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
                titleText: '星露夜庭 · Verdant Spring Dark',
                subtitle: 'Midnight Slate & Iridescent Crystal Glass',
                ornateCartouche: true,
                frosted: false,
                actions: <Widget>[
                  ShioriIconButton(
                    glyph: ShioriGlyphs.crescentMoon,
                    selected: true,
                    variant: ShioriButtonVariant.gilded,
                    onPressed: () {},
                  ),
                ],
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(28, 18, 28, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      ShioriBanner(
                        title: '月夜晶幕已点亮 · Nocturnal Aurora Ready',
                        message:
                            '深海夜蓝 (${_hex(scheme.background)}) 与翡翠微光 (${_hex(scheme.primary)})、香槟金 (${_hex(scheme.gold)}) 交织柔和极光。',
                        variant: ShioriFeedbackVariant.gilded,
                        action: ShioriButton(
                          label: 'Inspect',
                          size: ShioriButtonSize.sm,
                          variant: ShioriButtonVariant.gilded,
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
                                    height: 158,
                                    padding: const EdgeInsets.all(26),
                                    alpha: 0.96,
                                    child: Row(
                                      children: <Widget>[
                                        const ShioriIconSeal(
                                          size: 64,
                                          gilded: true,
                                          glyph: ShioriGlyphs.lotus,
                                        ),
                                        const SizedBox(width: 22),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: <Widget>[
                                              const ShioriBadge(
                                                label: 'Crystal Prism',
                                                variant:
                                                    ShioriBadgeVariant.gilded,
                                                compact: true,
                                              ),
                                              const SizedBox(height: 8),
                                              Text(
                                                '虹彩晶玻 · Iridescent Prism Glass',
                                                style: text.title.copyWith(
                                                  fontSize: 22,
                                                  color: scheme.ink,
                                                  shadows: <Shadow>[
                                                    Shadow(
                                                      color: scheme.background
                                                          .withValues(
                                                            alpha: 0.55,
                                                          ),
                                                      blurRadius: 10,
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                'Procedural Voronoi crystal facets with champagne-pearl hairline seams.',
                                                style: text.captionItalic
                                                    .copyWith(
                                                      fontSize: 13.5,
                                                      color: scheme.ink
                                                          .withValues(
                                                            alpha: 0.94,
                                                          ),
                                                      shadows: <Shadow>[
                                                        Shadow(
                                                          color: scheme
                                                              .background
                                                              .withValues(
                                                                alpha: 0.55,
                                                              ),
                                                          blurRadius: 8,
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
                                  const SizedBox(height: 18),
                                  Expanded(
                                    child: ShioriCard(
                                      showVine: false,
                                      cornerOrnaments: true,
                                      padding: const EdgeInsets.all(22),
                                      header: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: <Widget>[
                                          Text(
                                            'Botanical Bloom Curve · 花期曲线',
                                            style: text.title,
                                          ),
                                          const ShioriBadge(
                                            label: 'Spring–Autumn',
                                            variant:
                                                ShioriBadgeVariant.wisteria,
                                          ),
                                        ],
                                      ),
                                      child: const ShioriBotanicalChart(
                                        height: 215,
                                        primaryLabel: 'Luminosity',
                                        secondaryLabel: 'Humidity',
                                        data: <ShioriChartPoint>[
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
                                        secondaryData: <ShioriChartPoint>[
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
                                    showVine: false,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 24,
                                      vertical: 18,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: <Widget>[
                                        Text(
                                          'Crystal Pigment Balance · 晶韵比例',
                                          style: text.label.copyWith(
                                            fontSize: 13,
                                            color: scheme.gold,
                                          ),
                                        ),
                                        const SizedBox(height: 12),
                                        ShioriProportionBar(
                                          height: 18,
                                          segments: <ShioriProportionSegment>[
                                            ShioriProportionSegment(
                                              label: 'Mint Teal',
                                              value: 42,
                                              color: scheme.leaf,
                                            ),
                                            ShioriProportionSegment(
                                              label: 'Moon Iris',
                                              value: 33,
                                              color: scheme.wisteria,
                                            ),
                                            ShioriProportionSegment(
                                              label: 'Champagne',
                                              value: 25,
                                              color: scheme.gold,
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
                                    artworkHeight: 118,
                                    title: 'Lune d’Iris',
                                    subtitle: '月下鸢尾 · 1900',
                                    badgeText: 'NOCTURNE',
                                    padding: const EdgeInsets.all(14),
                                    body: Text(
                                      'Arched cathedral vignette with luminous prism framing.',
                                      style: text.captionItalic.copyWith(
                                        fontSize: 13.5,
                                      ),
                                    ),
                                    footer: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: <Widget>[
                                        ShioriButton(
                                          label: 'Open Folio',
                                          size: ShioriButtonSize.sm,
                                          variant: ShioriButtonVariant.gilded,
                                          onPressed: () {},
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  const Expanded(
                                    child: ShioriCard(
                                      showVine: false,
                                      padding: EdgeInsets.all(16),
                                      child: ShioriTimeline(
                                        itemSpacing: 8,
                                        stemWidth: 34,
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
                                            subtitle: 'Favrile & Mucha halo',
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
            titleText: '琉璃晴海 · Lagoon Crystal',
            subtitle:
                'Ice-Mist Canvas (${_hex(scheme.background)}) × Lagoon Cyan (${_hex(scheme.primary)})',
            ornateCartouche: true,
            frosted: false,
            actions: <Widget>[
              ShioriIconButton(
                glyph: ShioriGlyphs.monocleSearch,
                variant: ShioriButtonVariant.outline,
                onPressed: () {},
              ),
              ShioriIconButton(
                glyph: ShioriGlyphs.rosetteSettings,
                variant: ShioriButtonVariant.gilded,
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
                  size: 48,
                  gilded: true,
                  glyph: ShioriGlyphs.peacockFeather,
                ),
                const SizedBox(height: 8),
                Text('Shiori Atelier', style: text.title.copyWith(fontSize: 18)),
                Text(
                  '琉璃晴海 · 晶透典藏',
                  style: text.captionItalic.copyWith(fontSize: 12.5),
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
                label: 'Favrile Archive',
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
                  size: 40,
                  statusColor: scheme.springBud,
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
                        style: text.captionItalic.copyWith(fontSize: 11.5),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          body: Padding(
            padding: const EdgeInsets.fromLTRB(26, 18, 26, 22),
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
                      label: 'Favrile Glass',
                      onTap: () {},
                    ),
                    const ShioriBreadcrumbItem(
                      label: 'Lagoon Studies',
                      glyph: ShioriGlyphs.peacockFeather,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ShioriTabs(
                  selectedIndex: 0,
                  onChanged: (_) {},
                  tabs: const <ShioriTabItem>[
                    ShioriTabItem(
                      label: 'Ledger & Status',
                      glyph: ShioriGlyphs.shioriBookmark,
                    ),
                    ShioriTabItem(
                      label: 'Crystal Glass',
                      glyph: ShioriGlyphs.palette,
                      badgeText: 'New',
                    ),
                    ShioriTabItem(
                      label: 'Herbarium Plates',
                      glyph: ShioriGlyphs.lotus,
                    ),
                  ],
                ),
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
                            ShioriGroupedList(
                              header: const Text('CURATED FOLIOS · 馆藏卷目'),
                              cornerOrnaments: true,
                              children: <Widget>[
                                ShioriListTile(
                                  dense: true,
                                  leading: ShioriAvatar(
                                    initials: 'L1',
                                    size: 40,
                                    statusColor: scheme.springBud,
                                  ),
                                  title: const Text('Lagoon Prism · 晴海琉璃'),
                                  subtitle: const Text('Ice mist & lagoon cyan'),
                                  trailing: const ShioriBadge(
                                    label: '新增',
                                    variant: ShioriBadgeVariant.springBud,
                                    compact: true,
                                  ),
                                ),
                                const ShioriListTile(
                                  dense: true,
                                  leadingGlyph: ShioriGlyphs.wisteria,
                                  title: Text('Iris Pendant · 鸢尾晶灯'),
                                  subtitle: Text('Opalescent periwinkle glow'),
                                  trailing: ShioriBadge(
                                    label: 'Amber',
                                    variant: ShioriBadgeVariant.gilded,
                                    compact: true,
                                  ),
                                ),
                                const ShioriListTile(
                                  dense: true,
                                  leadingGlyph: ShioriGlyphs.compassRose,
                                  title: Text('Sky Compass · 晴空星盘'),
                                  subtitle: Text('Crystal violet refraction'),
                                  trailing: ShioriBadge(
                                    label: 'Archive',
                                    variant: ShioriBadgeVariant.wisteria,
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
                                  label: 'Lagoon Cyan',
                                  selected: true,
                                  variant: ShioriBadgeVariant.forest,
                                  onSelected: (_) {},
                                ),
                                ShioriChip(
                                  label: 'Honey Amber',
                                  leadingGlyph: ShioriGlyphs.sparkleDew,
                                  variant: ShioriBadgeVariant.gilded,
                                  onSelected: (_) {},
                                ),
                                ShioriChip(
                                  label: 'Periwinkle',
                                  leadingGlyph: ShioriGlyphs.lily,
                                  variant: ShioriBadgeVariant.wisteria,
                                  onSelected: (_) {},
                                ),
                                ShioriChip(
                                  label: 'Spring Bud',
                                  variant: ShioriBadgeVariant.springBud,
                                  onSelected: (_) {},
                                  onDeleted: () {},
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            Expanded(
                              child: ShioriCard(
                                showVine: false,
                                padding: const EdgeInsets.all(22),
                                header: Text(
                                  'Progress & Loading · 进度与加载',
                                  style: text.title,
                                ),
                                child: const Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceAround,
                                  children: <Widget>[
                                    ShioriVineProgress(
                                      value: 0.72,
                                      showPercent: true,
                                      label: 'Kiln Annealing · 窑炉退火',
                                      animating: false,
                                    ),
                                    ShioriVineProgress(
                                      label: 'Indeterminate Vine · 生长中',
                                      animating: false,
                                    ),
                                    Row(
                                      children: <Widget>[
                                        ShioriRosetteSpinner(
                                          size: 42,
                                          animating: false,
                                        ),
                                        SizedBox(width: 18),
                                        Expanded(
                                          child: ShioriSkeleton(
                                            height: 22,
                                            animating: false,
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
                      const SizedBox(width: 22),
                      const Expanded(
                        flex: 5,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            ShioriAccordion(
                              cornerOrnaments: true,
                              items: <ShioriAccordionItem>[
                                ShioriAccordionItem(
                                  title: 'Prism Facet Technique · 晶面工艺',
                                  glyph: ShioriGlyphs.palette,
                                  initiallyExpanded: true,
                                  child: Text(
                                    'Iridescent crystal facets blend airy cyan washes with ultra-fine champagne-pearl seams.',
                                  ),
                                ),
                                ShioriAccordionItem(
                                  title: 'Zodiac Halo Motif · 星环纹饰',
                                  glyph: ShioriGlyphs.sunburst,
                                  child: Text(
                                    'Concentric beaded rims and radiating lilies establish focal poise.',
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
                                showVine: false,
                                padding: EdgeInsets.all(14),
                                child: Center(
                                  child: ShioriEmptyState(
                                    illustrationSize: 108,
                                    padding: EdgeInsets.all(12),
                                    title: '尚无待校样稿 · Quiet Conservatory',
                                    message:
                                        'All crystal plates have been cataloged and archived.',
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
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 22),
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
                      variant: ShioriBadgeVariant.gilded,
                      leadingGlyph: ShioriGlyphs.blossomRosette,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const ShioriWaveDivider(label: 'Typographia & Flora', height: 26),
                const SizedBox(height: 14),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      SizedBox(
                        width: 500,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            ShioriCard(
                              showVine: true,
                              cornerOrnaments: true,
                              padding: const EdgeInsets.fromLTRB(48, 22, 24, 20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    'DISPLAY · PLAYFAIR DISPLAY × 霞鹜新致宋',
                                    style: text.rubric.copyWith(
                                      fontSize: 10.5,
                                      color: scheme.gold,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Flora Botanica · 栞画集',
                                    style: text.heading.copyWith(fontSize: 32),
                                  ),
                                  const SizedBox(height: 14),
                                  Text(
                                    'EDITORIAL · CORMORANT GARAMOND × 朱雀仿宋',
                                    style: text.rubric.copyWith(
                                      fontSize: 10.5,
                                      color: scheme.gold,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Poised whiplash curves & literary Songti harmony · 仿宋修长骨相配古雅衬线',
                                    style: text.subheading.copyWith(fontSize: 19),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    '“Graceful botanical rhythm across every letterform, balanced on airy snow alabaster.”',
                                    style: text.captionItalic.copyWith(
                                      fontSize: 14.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            ShioriCard(
                              showVine: false,
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[
                                  ShioriDropCap(
                                    initial: '新',
                                    dropCapSize: 56,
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
                                    dropCapSize: 56,
                                    style: text.bodySm.copyWith(
                                      fontFamily: shioriEditorialFontFamily,
                                      fontFamilyFallback:
                                          shioriEditorialFallback,
                                      fontSize: 14,
                                      height: 1.55,
                                    ),
                                    text:
                                        'lphonse Mucha curves meet airy snow-alabaster surfaces, luminous botanical halos, and delicate hairline framing for modern interfaces.',
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            Expanded(
                              child: ShioriCornerVineFrame(
                                size: 44,
                                inset: 6,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: scheme.surface,
                                    borderRadius: ShioriRadius.cardBorder,
                                    border: Border.all(color: scheme.borderGold),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 24,
                                      vertical: 16,
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceAround,
                                      children: <Widget>[
                                        const Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: <Widget>[
                                            ShioriBlossomMark(
                                              size: 56,
                                              petals: 5,
                                            ),
                                            SizedBox(height: 6),
                                            Text('5-Petal'),
                                          ],
                                        ),
                                        Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: <Widget>[
                                            ShioriBlossomMark(
                                              size: 56,
                                              petals: 6,
                                              color: scheme.primary,
                                            ),
                                            const SizedBox(height: 6),
                                            const Text('6-Petal'),
                                          ],
                                        ),
                                        const Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: <Widget>[
                                            ShioriIconSeal(
                                              size: 56,
                                              glyph: ShioriGlyphs.ivyLeaf,
                                            ),
                                            SizedBox(height: 6),
                                            Text('Sage Seal'),
                                          ],
                                        ),
                                        const Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: <Widget>[
                                            ShioriIconSeal(
                                              size: 56,
                                              gilded: true,
                                              glyph: ShioriGlyphs.waxSeal,
                                            ),
                                            SizedBox(height: 6),
                                            Text('Gilded Seal'),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 22),
                      Expanded(
                        child: ShioriCard(
                          showVine: false,
                          cornerOrnaments: true,
                          padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
                          header: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: <Widget>[
                              Text(
                                'ShioriGlyphs Catalog · 全部 44 枚植物纹样图标',
                                style: text.title.copyWith(fontSize: 18),
                              ),
                              Text(
                                '24×24 viewBox',
                                style: text.captionItalic.copyWith(fontSize: 12),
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
                                  mainAxisSpacing: 6,
                                  crossAxisSpacing: 6,
                                  childAspectRatio: 1.42,
                                ),
                            itemBuilder: (BuildContext context, int index) {
                              final ShioriGlyph glyph = ShioriGlyphs.all[index];
                              return DecoratedBox(
                                decoration: BoxDecoration(
                                  color: scheme.surfaceElevated,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: scheme.borderGold.withValues(
                                      alpha: 0.55,
                                    ),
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
                                        size: 26,
                                        color: scheme.primary,
                                        accentColor: scheme.wisteria,
                                        stamenColor: scheme.gold,
                                      ),
                                      const SizedBox(height: 5),
                                      Text(
                                        glyph.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        textAlign: TextAlign.center,
                                        style: text.bodySm.copyWith(
                                          fontSize: 8.8,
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
