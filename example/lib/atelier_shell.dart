import 'package:flutter/widgets.dart';
import 'package:shiori_ui/shiori_ui.dart';

import 'l10n.dart';
import 'pavilions/cards_glyphs_pavilion.dart';
import 'pavilions/controls_pavilion.dart';
import 'pavilions/grand_salon_pavilion.dart';
import 'pavilions/laws_tokens_pavilion.dart';
import 'pavilions/overlays_motion_pavilion.dart';
import 'pavilions/scriptorium_data_pavilion.dart';
import 'widgets/atelier_helpers.dart';

/// Root showcase application for `shiori_ui`, built purely on
/// `package:flutter/widgets.dart` and `package:shiori_ui/shiori_ui.dart`.
class ShioriAtelierApp extends StatefulWidget {
  const ShioriAtelierApp({super.key});

  @override
  State<ShioriAtelierApp> createState() => _ShioriAtelierAppState();
}

class _ShioriAtelierAppState extends State<ShioriAtelierApp> {
  int _currentIndex = 0;
  bool _isZh = true;
  bool _isDark = false;
  AtelierPalettePreset _palette = AtelierPalettePreset.verdantSpring;
  ShioriOrnamentDensity _density = ShioriOrnamentDensity.subtle;
  bool _enableShaders = true;

  ShioriThemeData _buildTheme(Brightness brightness) {
    return ShioriThemeData(
      colorScheme: _palette.scheme(brightness),
      ornamentDensity: _density,
      enableShaders: _enableShaders,
    );
  }

  void _toggleLang() {
    setState(() => _isZh = !_isZh);
  }

  void _toggleDark() {
    setState(() => _isDark = !_isDark);
  }

  void _setPalette(AtelierPalettePreset preset) {
    setState(() => _palette = preset);
  }

  void _setDensity(ShioriOrnamentDensity density) {
    setState(() => _density = density);
  }

  void _setEnableShaders(bool value) {
    setState(() => _enableShaders = value);
  }

  void _selectPavilion(int index) {
    if (index == _currentIndex) return;
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final AtelierStrings strings = AtelierStrings(isZh: _isZh);
    final ShioriThemeData lightTheme = _buildTheme(Brightness.light);
    final ShioriThemeData darkTheme = _buildTheme(Brightness.dark);

    return ShioriApp(
      title: strings.appTitle,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: _isDark ? ShioriThemeMode.dark : ShioriThemeMode.light,
      locale: Locale(_isZh ? 'zh' : 'en'),
      localizations: _isZh ? ShioriLocalizations.zh() : ShioriLocalizations.en(),
      home: _AtelierShellHome(
        strings: strings,
        currentIndex: _currentIndex,
        isDark: _isDark,
        palette: _palette,
        density: _density,
        enableShaders: _enableShaders,
        onSelectPavilion: _selectPavilion,
        onToggleLang: _toggleLang,
        onToggleDark: _toggleDark,
        onSelectPalette: _setPalette,
        onDensityChanged: _setDensity,
        onEnableShadersChanged: _setEnableShaders,
      ),
    );
  }
}

class _AtelierShellHome extends StatelessWidget {
  const _AtelierShellHome({
    required this.strings,
    required this.currentIndex,
    required this.isDark,
    required this.palette,
    required this.density,
    required this.enableShaders,
    required this.onSelectPavilion,
    required this.onToggleLang,
    required this.onToggleDark,
    required this.onSelectPalette,
    required this.onDensityChanged,
    required this.onEnableShadersChanged,
  });

  final AtelierStrings strings;
  final int currentIndex;
  final bool isDark;
  final AtelierPalettePreset palette;
  final ShioriOrnamentDensity density;
  final bool enableShaders;
  final ValueChanged<int> onSelectPavilion;
  final VoidCallback onToggleLang;
  final VoidCallback onToggleDark;
  final ValueChanged<AtelierPalettePreset> onSelectPalette;
  final ValueChanged<ShioriOrnamentDensity> onDensityChanged;
  final ValueChanged<bool> onEnableShadersChanged;

  static const List<ShioriGlyph> _navGlyphs = <ShioriGlyph>[
    ShioriGlyphs.lily,
    ShioriGlyphs.quill,
    ShioriGlyphs.blossomRosette,
    ShioriGlyphs.manuscriptScroll,
    ShioriGlyphs.sparkleDew,
    ShioriGlyphs.compassRose,
  ];

  @override
  Widget build(BuildContext context) {
    final ShioriColorScheme colors = context.shioriColors;
    final ShioriTypography text = context.shioriText;
    final bool isWide = MediaQuery.sizeOf(context).width >= 600.0;
    final List<String> sideLabels = strings.pavilionLabels;
    final List<String> dockLabels = strings.dockLabels;

    final List<ShioriSidebarItem> sidebarItems = <ShioriSidebarItem>[
      ShioriSidebarItem(
        section: strings.sectionPavilions,
        label: sideLabels[0],
        glyph: _navGlyphs[0],
      ),
      ShioriSidebarItem(
        section: strings.sectionPavilions,
        label: sideLabels[1],
        glyph: _navGlyphs[1],
      ),
      ShioriSidebarItem(
        section: strings.sectionPavilions,
        label: sideLabels[2],
        glyph: _navGlyphs[2],
        badgeText: '44',
      ),
      ShioriSidebarItem(
        section: strings.sectionAtelier,
        label: sideLabels[3],
        glyph: _navGlyphs[3],
      ),
      ShioriSidebarItem(
        section: strings.sectionAtelier,
        label: sideLabels[4],
        glyph: _navGlyphs[4],
      ),
      ShioriSidebarItem(
        section: strings.sectionAtelier,
        label: sideLabels[5],
        glyph: _navGlyphs[5],
      ),
    ];

    final List<ShioriNavItem> dockItems = List<ShioriNavItem>.generate(
      dockLabels.length,
      (int i) => ShioriNavItem(
        label: dockLabels[i],
        glyph: _navGlyphs[i],
        badgeText: i == 2 ? '44' : null,
      ),
    );

    final Widget activePavilion = switch (currentIndex) {
      0 => GrandSalonPavilion(
        key: const ValueKey<String>('salon'),
        strings: strings,
        density: density,
        onDensityChanged: onDensityChanged,
        isDark: isDark,
        onToggleDark: onToggleDark,
        onNavigate: onSelectPavilion,
      ),
      1 => ControlsPavilion(
        key: const ValueKey<String>('controls'),
        strings: strings,
      ),
      2 => CardsGlyphsPavilion(
        key: const ValueKey<String>('cards_glyphs'),
        strings: strings,
      ),
      3 => ScriptoriumDataPavilion(
        key: const ValueKey<String>('scriptorium'),
        strings: strings,
      ),
      4 => OverlaysMotionPavilion(
        key: const ValueKey<String>('overlays'),
        strings: strings,
      ),
      _ => LawsTokensPavilion(
        key: const ValueKey<String>('laws'),
        strings: strings,
        density: density,
        onDensityChanged: onDensityChanged,
        enableShaders: enableShaders,
        onEnableShadersChanged: onEnableShadersChanged,
        onNavigate: onSelectPavilion,
      ),
    };

    return ShioriScaffold(
      appBar: ShioriAppBar(
        centerTitle: isWide,
        ornateCartouche: false,
        showWaveBorder: false,
        titleText: isWide ? strings.appTitle : strings.appTitleCompact,
        subtitle: isWide ? strings.appSubtitle : null,
        leading: isWide
            ? null
            : Padding(
                padding: const EdgeInsets.only(right: 4.0),
                child: ShioriGlyphIcon(
                  ShioriGlyphs.shioriBookmark,
                  size: 20.0,
                  color: colors.ink,
                  accentColor: colors.ink,
                  stamenColor: colors.ink,
                ),
              ),
        actions: <Widget>[
          AtelierPillToggle(
            label: strings.toggleLangLabel,
            tooltip: strings.toggleLangTooltip,
            onPressed: onToggleLang,
          ),
          ShioriIconButton(
            glyph: isDark ? ShioriGlyphs.sunburst : ShioriGlyphs.crescentMoon,
            size: 38.0,
            variant: ShioriButtonVariant.outline,
            tooltip: strings.toggleModeTooltip,
            onPressed: onToggleDark,
          ),
        ],
      ),
      sidebar: ShioriSidebar(
        selectedIndex: currentIndex,
        onSelected: onSelectPavilion,
        items: sidebarItems,
        header: Column(
          children: <Widget>[
            ShioriGlyphIcon(
              ShioriGlyphs.shioriBookmark,
              size: 26.0,
              color: colors.ink,
              accentColor: colors.inkMuted,
              stamenColor: colors.ink,
            ),
            const SizedBox(height: ShioriSpacing.sm + 4.0),
            Text(
              strings.sidebarBrandTitle,
              style: text.title.copyWith(
                color: colors.ink,
                fontSize: 20.0,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 4.0),
            Text(
              strings.sidebarBrandSub,
              textAlign: TextAlign.center,
              style: text.captionItalic.copyWith(
                fontSize: 11.5,
                color: colors.inkSubtle,
              ),
            ),
          ],
        ),
        footer: _SidebarPaletteFooter(
          strings: strings,
          palette: palette,
          isDark: isDark,
          onSelectPalette: onSelectPalette,
          onToggleDark: onToggleDark,
        ),
      ),
      bottomDock: ShioriNavigationDock(
        items: dockItems,
        currentIndex: currentIndex,
        onChanged: onSelectPavilion,
      ),
      body: AnimatedSwitcher(
        duration: ShioriMotion.resolveDuration(
          context,
          ShioriMotion.unfurlDuration,
        ),
        switchInCurve: ShioriMotion.unfurlCurve,
        switchOutCurve: ShioriMotion.bloomCurve,
        transitionBuilder: (Widget child, Animation<double> animation) {
          return FadeTransition(
            opacity: animation,
            child: child,
          );
        },
        child: activePavilion,
      ),
    );
  }
}

class _SidebarPaletteFooter extends StatelessWidget {
  const _SidebarPaletteFooter({
    required this.strings,
    required this.palette,
    required this.isDark,
    required this.onSelectPalette,
    required this.onToggleDark,
  });

  final AtelierStrings strings;
  final AtelierPalettePreset palette;
  final bool isDark;
  final ValueChanged<AtelierPalettePreset> onSelectPalette;
  final VoidCallback onToggleDark;

  @override
  Widget build(BuildContext context) {
    final ShioriColorScheme colors = context.shioriColors;
    final ShioriTypography text = context.shioriText;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                strings.paletteHeading,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.rubric.copyWith(
                  fontSize: 10.0,
                  color: colors.inkMuted,
                ),
              ),
            ),
            Text(
              palette.label(strings.isZh),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.captionItalic.copyWith(
                fontSize: 11.5,
                color: colors.inkSubtle,
              ),
            ),
          ],
        ),
        const SizedBox(height: ShioriSpacing.sm + 2.0),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: AtelierPalettePreset.values.map((AtelierPalettePreset p) {
            final bool selected = p == palette;
            final Brightness brightness =
                isDark ? Brightness.dark : Brightness.light;
            final Color pigment = p.swatchPrimary(brightness);
            return ShioriTooltip(
              message: '${p.label(strings.isZh)} · ${p.description(strings.isZh)}',
              child: ShioriPressable(
                onPressed: () => onSelectPalette(p),
                selected: selected,
                semanticLabel: p.label(strings.isZh),
                focusRingBorderRadius: ShioriRadius.pillBorder,
                builder: (BuildContext context, ShioriPressableState state) {
                  final double hover = state.hoverProgress;
                  final Color ringColor = selected
                      ? pigment
                      : Color.lerp(
                          colors.borderGold,
                          colors.inkMuted.withValues(alpha: 0.45),
                          hover,
                        )!;
                  return DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: ringColor,
                        width: selected ? 1.5 : 1.0,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(3.5),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: pigment.withValues(
                            alpha: selected ? 1.0 : 0.86 + hover * 0.14,
                          ),
                        ),
                        child: const SizedBox.square(dimension: 20.0),
                      ),
                    ),
                  );
                },
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: ShioriSpacing.sm + 4.0),
        ShioriSegmentedControl<bool>(
          isExpanded: true,
          size: ShioriButtonSize.sm,
          value: isDark,
          onChanged: (bool nextDark) {
            if (nextDark != isDark) onToggleDark();
          },
          segments: <ShioriSegment<bool>>[
            ShioriSegment<bool>(
              value: false,
              label: strings.daylight,
              glyph: ShioriGlyphs.sunburst,
            ),
            ShioriSegment<bool>(
              value: true,
              label: strings.moonlight,
              glyph: ShioriGlyphs.crescentMoon,
            ),
          ],
        ),
      ],
    );
  }
}
