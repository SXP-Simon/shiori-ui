import 'package:flutter/material.dart';

import '../primitives/nouveau_button.dart';
import '../primitives/nouveau_pills.dart';
import '../primitives/prism_press.dart';
import 'nouveau_labels.dart';
import 'nouveau_metrics.dart';
import 'nouveau_oklch.dart';
import 'nouveau_palette.dart';
import 'nouveau_theme.dart';

/// Which token slot is currently being edited inside [NouveauDualTokenEditor].
enum NouveauTokenSlot { primary, secondary }

/// Compact overlapping twin-dot swatch previewing a primary × secondary color
/// pair inside settings rows or theme badges.
class NouveauDualTokenSwatch extends StatelessWidget {
  const NouveauDualTokenSwatch({
    super.key,
    required this.primary,
    required this.secondary,
    this.dotSize = 18,
  }) : assert(dotSize > 0);

  final Color primary;
  final Color secondary;
  final double dotSize;

  @override
  Widget build(BuildContext context) {
    final border = Theme.of(context).colorScheme.surface;
    final overlap = dotSize * 0.66;
    return SizedBox(
      width: dotSize + overlap,
      height: dotSize,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: 0,
            child: Container(
              width: dotSize,
              height: dotSize,
              decoration: BoxDecoration(
                color: primary,
                shape: BoxShape.circle,
                border: Border.all(color: border, width: 1.5),
              ),
            ),
          ),
          Positioned(
            left: overlap,
            top: 0,
            child: Container(
              width: dotSize,
              height: dotSize,
              decoration: BoxDecoration(
                color: secondary,
                shape: BoxShape.circle,
                border: Border.all(color: border, width: 1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Interactive OKLCH dual-token brand color editor allowing users to customize
/// both the **Primary** (core actions & focus) and **Secondary** (filters,
/// exploration links, and companion data hints) brand seeds with live WCAG-safe
/// functional previews.
class NouveauDualTokenEditor extends StatefulWidget {
  const NouveauDualTokenEditor({
    super.key,
    required this.primary,
    required this.secondary,
    required this.onChanged,
    this.onReset,
    this.isCustom = false,
    this.swatches = defaultSwatches,
  });

  /// Current primary seed color.
  final Color primary;

  /// Current secondary (companion) seed color.
  final Color secondary;

  /// Called whenever either [primary] or [secondary] changes.
  final void Function(Color primary, Color secondary) onChanged;

  /// Optional reset callback (for example, returning to the active preset pair).
  final VoidCallback? onReset;

  /// Whether the active pair differs from the preset default.
  final bool isCustom;

  /// Quick-pick mineral & botanical seed swatches.
  final List<Color> swatches;

  /// Curated mineral & botanical quick-pick seeds spanning the hue wheel.
  static const List<Color> defaultSwatches = <Color>[
    Color(0xFF337461), // 青瓷深翠
    Color(0xFF31878C), // 青岚浅碧
    Color(0xFF356EA8), // 天青钴蓝
    Color(0xFF5272B4), // 矢车菊蓝
    Color(0xFF745B9B), // 紫藤鸢尾
    Color(0xFF934E80), // 蔷薇梅紫
    Color(0xFFA45067), // 珊瑚玫瑰
    Color(0xFFC45C56), // 绯红山茶
    Color(0xFFC47A38), // 琥珀暖金
    Color(0xFF9C8438), // 橄榄古金
    Color(0xFF4F7D4E), // 苔藓松绿
    Color(0xFF59636E), // 烟灰石板
  ];

  @override
  State<NouveauDualTokenEditor> createState() => _NouveauDualTokenEditorState();
}

class _NouveauDualTokenEditorState extends State<NouveauDualTokenEditor> {
  NouveauTokenSlot _activeSlot = NouveauTokenSlot.primary;
  late TextEditingController _hexController;
  bool _hexError = false;

  Color get _activeColor => _activeSlot == NouveauTokenSlot.primary
      ? widget.primary
      : widget.secondary;

  @override
  void initState() {
    super.initState();
    _hexController = TextEditingController(text: _formatHex(_activeColor));
  }

  @override
  void didUpdateWidget(covariant NouveauDualTokenEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    final nextHex = _formatHex(_activeColor);
    if (_hexController.text.toUpperCase() != nextHex && !_hexError) {
      _hexController.value = TextEditingValue(
        text: nextHex,
        selection: TextSelection.collapsed(offset: nextHex.length),
      );
    }
  }

  @override
  void dispose() {
    _hexController.dispose();
    super.dispose();
  }

  static String _formatHex(Color c) {
    final r = (c.r * 255)
        .round()
        .clamp(0, 255)
        .toRadixString(16)
        .padLeft(2, '0');
    final g = (c.g * 255)
        .round()
        .clamp(0, 255)
        .toRadixString(16)
        .padLeft(2, '0');
    final b = (c.b * 255)
        .round()
        .clamp(0, 255)
        .toRadixString(16)
        .padLeft(2, '0');
    return '#$r$g$b'.toUpperCase();
  }

  static Color? _parseHex(String raw) {
    var cleaned = raw.trim().replaceFirst('#', '');
    if (cleaned.length == 3) {
      cleaned = cleaned.split('').map((c) => '$c$c').join();
    }
    if (cleaned.length != 6) return null;
    final value = int.tryParse(cleaned, radix: 16);
    if (value == null) return null;
    return Color(0xFF000000 | value);
  }

  void _selectSlot(NouveauTokenSlot slot) {
    if (_activeSlot == slot) return;
    setState(() {
      _activeSlot = slot;
      _hexError = false;
      final hex = _formatHex(_activeColor);
      _hexController.value = TextEditingValue(
        text: hex,
        selection: TextSelection.collapsed(offset: hex.length),
      );
    });
  }

  void _updateActiveColor(Color color) {
    setState(() => _hexError = false);
    final hex = _formatHex(color);
    if (_hexController.text.toUpperCase() != hex) {
      _hexController.value = TextEditingValue(
        text: hex,
        selection: TextSelection.collapsed(offset: hex.length),
      );
    }
    if (_activeSlot == NouveauTokenSlot.primary) {
      widget.onChanged(color, widget.secondary);
    } else {
      widget.onChanged(widget.primary, color);
    }
  }

  void _swapSeeds() {
    widget.onChanged(widget.secondary, widget.primary);
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final previewTheme = buildNouveauThemeFromSeeds(
      primary: widget.primary,
      secondary: widget.secondary,
      brightness: brightness,
      kind: context.nouveauKind,
    );
    final previewPalette = previewTheme
        .extension<NouveauThemeExtension>()!
        .palette;
    final dark = brightness == Brightness.dark;
    final text = Theme.of(context).textTheme;
    final activeOklch = NouveauOklch.fromColor(_activeColor);

    return Theme(
      data: previewTheme,
      child: Builder(
        builder: (context) {
          final palette = context.nouveau;
          final scheme = palette.scheme;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              // 1. Live functional role preview card
              _FunctionalPreviewCard(palette: previewPalette, dark: dark),
              const SizedBox(height: 16),

              // 2. Primary vs Secondary slot selector + swap/reset
              Row(
                children: [
                  Expanded(
                    child: _TokenSlotChip(
                      title: context.nouveauText('主色', 'Primary'),
                      subtitle: context.nouveauText(
                        '核心操作 · 聚焦',
                        'Core actions',
                      ),
                      color: widget.primary,
                      hex: _formatHex(widget.primary),
                      selected: _activeSlot == NouveauTokenSlot.primary,
                      onTap: () => _selectSlot(NouveauTokenSlot.primary),
                    ),
                  ),
                  const SizedBox(width: 8),
                  NouveauIconButton(
                    tooltip: context.nouveauText('对调主色与辅助色', 'Swap colors'),
                    onPressed: _swapSeeds,
                    size: NouveauControlSize.compact,
                    icon: const Icon(Icons.swap_horiz_rounded, size: 20),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _TokenSlotChip(
                      title: context.nouveauText('辅助色', 'Secondary'),
                      subtitle: context.nouveauText(
                        '筛选 · 探索提示',
                        'Filters & cues',
                      ),
                      color: widget.secondary,
                      hex: _formatHex(widget.secondary),
                      selected: _activeSlot == NouveauTokenSlot.secondary,
                      onTap: () => _selectSlot(NouveauTokenSlot.secondary),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // 3. Quick mineral/botanical swatches
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final swatch in widget.swatches)
                    _SwatchDot(
                      color: swatch,
                      selected: swatch.toARGB32() == _activeColor.toARGB32(),
                      onTap: () => _updateActiveColor(swatch),
                    ),
                ],
              ),
              const SizedBox(height: 16),

              // 4. Perceptual OKLCH sliders for fine tuning
              _OklchSliderRow(
                label: context.nouveauText('色相', 'Hue'),
                valueLabel: '${activeOklch.h.round()}°',
                value: activeOklch.h.clamp(0.0, 360.0),
                min: 0,
                max: 360,
                gradient: LinearGradient(
                  colors: [
                    for (var deg = 0; deg <= 360; deg += 45)
                      NouveauOklch(
                        activeOklch.l.clamp(0.50, 0.68),
                        activeOklch.c.clamp(0.11, 0.16),
                        deg.toDouble(),
                      ).toColor(),
                  ],
                ),
                onChanged: (h) => _updateActiveColor(
                  activeOklch
                      .copyWith(
                        h: h,
                        c: activeOklch.c < 0.02 ? 0.10 : activeOklch.c,
                      )
                      .toColor(),
                ),
              ),
              const SizedBox(height: 8),
              _OklchSliderRow(
                label: context.nouveauText('彩度', 'Chroma'),
                valueLabel: '${(activeOklch.c * 100).round()}%',
                value: activeOklch.c.clamp(0.0, 0.22),
                min: 0.0,
                max: 0.22,
                gradient: LinearGradient(
                  colors: [
                    activeOklch.copyWith(c: 0.0).toColor(),
                    activeOklch.copyWith(c: 0.11).toColor(),
                    activeOklch.copyWith(c: 0.22).toColor(),
                  ],
                ),
                onChanged: (c) =>
                    _updateActiveColor(activeOklch.copyWith(c: c).toColor()),
              ),
              const SizedBox(height: 8),
              _OklchSliderRow(
                label: context.nouveauText('明度', 'Lightness'),
                valueLabel: '${(activeOklch.l * 100).round()}%',
                value: activeOklch.l.clamp(0.28, 0.84),
                min: 0.28,
                max: 0.84,
                gradient: LinearGradient(
                  colors: [
                    activeOklch.copyWith(l: 0.28).toColor(),
                    activeOklch.copyWith(l: 0.56).toColor(),
                    activeOklch.copyWith(l: 0.84).toColor(),
                  ],
                ),
                onChanged: (l) =>
                    _updateActiveColor(activeOklch.copyWith(l: l).toColor()),
              ),
              const SizedBox(height: 14),

              // 5. Hex input + optional reset to preset
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _hexController,
                      maxLength: 7,
                      style: text.labelLarge?.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                      decoration: InputDecoration(
                        counterText: '',
                        isDense: true,
                        labelText: context.nouveauText('色值 HEX', 'Hex code'),
                        errorText: _hexError
                            ? context.nouveauText('请输入 6 位色值', 'Use #RRGGBB')
                            : null,
                        prefixIcon: Padding(
                          padding: const EdgeInsets.all(11),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: _activeColor,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: scheme.outlineVariant,
                                width: 1,
                              ),
                            ),
                          ),
                        ),
                      ),
                      onSubmitted: (raw) {
                        final parsed = _parseHex(raw);
                        if (parsed == null) {
                          setState(() => _hexError = true);
                        } else {
                          _updateActiveColor(parsed);
                        }
                      },
                    ),
                  ),
                  if (widget.onReset != null && widget.isCustom) ...[
                    const SizedBox(width: 10),
                    NouveauButton(
                      variant: NouveauButtonVariant.outlined,
                      size: NouveauControlSize.compact,
                      secondary: true,
                      onPressed: widget.onReset,
                      icon: const Icon(Icons.restart_alt_rounded, size: 16),
                      label: Text(context.nouveauText('恢复预设', 'Reset')),
                    ),
                  ],
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _FunctionalPreviewCard extends StatelessWidget {
  const _FunctionalPreviewCard({required this.palette, required this.dark});

  final NouveauPalette palette;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final scheme = palette.scheme;
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: dark ? const Color(0xFF131317) : scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: dark ? Colors.white.withValues(alpha: 0.11) : palette.hairline,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                context.nouveauText('功能语义实时预览', 'Live semantic preview'),
                style: text.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const Spacer(),
              NouveauFactPill(
                label: context.nouveauText('在看', 'Watching'),
                tone: NouveauFactTone.primary,
              ),
              const SizedBox(width: 6),
              NouveauFactPill(
                label: context.nouveauText('近期新起', 'Trending'),
                tone: NouveauFactTone.secondary,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: NouveauButton(
                  size: NouveauControlSize.compact,
                  onPressed: () {},
                  icon: const Icon(Icons.play_arrow_rounded, size: 16),
                  label: Text(context.nouveauText('主操作 · 播放', 'Primary CTA')),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: NouveauButton(
                  variant: NouveauButtonVariant.tonal,
                  size: NouveauControlSize.compact,
                  secondary: true,
                  onPressed: () {},
                  icon: const Icon(Icons.auto_awesome_outlined, size: 15),
                  label: Text(context.nouveauText('辅助 · 探索', 'Secondary')),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              NouveauSelectablePill(
                label: context.nouveauText('已选筛选', 'Active filter'),
                selected: true,
                onTap: () {},
              ),
              const SizedBox(width: 8),
              NouveauSectionLinkPill(
                label: context.nouveauText('全部 →', 'All →'),
                onTap: () {},
              ),
              const Spacer(),
              // Compact 5-bar primary-peak vs secondary-companion chart preview
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final (h, isPeak) in const [
                    (12.0, false),
                    (22.0, true),
                    (16.0, false),
                    (9.0, false),
                    (6.0, false),
                  ])
                    Container(
                      width: 6,
                      height: h,
                      margin: const EdgeInsets.only(left: 3),
                      decoration: BoxDecoration(
                        color: isPeak
                            ? palette.compositionAnchor
                            : palette.compositionMomentum.withValues(
                                alpha: dark ? 0.78 : 0.72,
                              ),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TokenSlotChip extends StatelessWidget {
  const _TokenSlotChip({
    required this.title,
    required this.subtitle,
    required this.color,
    required this.hex,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final Color color;
  final String hex;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final scheme = palette.scheme;
    final dark = palette.brightness == Brightness.dark;
    final text = Theme.of(context).textTheme;
    return PrismPress(
      onTap: onTap,
      selected: selected,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : NouveauMotion.quick,
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
        decoration: BoxDecoration(
          color: selected
              ? (dark
                    ? Colors.white.withValues(alpha: 0.07)
                    : scheme.surfaceContainer)
              : (dark
                    ? Colors.white.withValues(alpha: 0.03)
                    : scheme.surfaceContainerLow),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected
                ? color.withValues(alpha: dark ? 0.85 : 0.72)
                : palette.hairline,
            width: selected ? 1.5 : 1.0,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: dark ? 0.24 : 0.65),
                  width: 1.5,
                ),
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    '$hex · $subtitle',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.labelSmall?.copyWith(
                      fontSize: 10,
                      color: scheme.onSurfaceVariant,
                      fontFeatures: const [FontFeature.tabularFigures()],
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

class _SwatchDot extends StatelessWidget {
  const _SwatchDot({
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return PrismPress(
      onTap: onTap,
      selected: selected,
      scaleDown: 0.9,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        width: 32,
        height: 32,
        padding: const EdgeInsets.all(2.5),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: selected
                ? (dark ? Colors.white : Colors.black87)
                : Colors.transparent,
            width: 1.8,
          ),
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.white.withValues(alpha: dark ? 0.18 : 0.45),
              width: 0.8,
            ),
          ),
          child: selected
              ? Icon(
                  Icons.check_rounded,
                  size: 14,
                  color: NouveauPalette.contrastingInk(color),
                )
              : null,
        ),
      ),
    );
  }
}

class _OklchSliderRow extends StatelessWidget {
  const _OklchSliderRow({
    required this.label,
    required this.valueLabel,
    required this.value,
    required this.min,
    required this.max,
    required this.gradient,
    required this.onChanged,
  });

  final String label;
  final String valueLabel;
  final double value;
  final double min;
  final double max;
  final Gradient gradient;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(
              label,
              style: text.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const Spacer(),
            Text(
              valueLabel,
              style: text.labelSmall?.copyWith(
                color: scheme.onSurface,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Stack(
          alignment: Alignment.center,
          children: [
            Container(
              height: 8,
              margin: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                gradient: gradient,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 8,
                activeTrackColor: Colors.transparent,
                inactiveTrackColor: Colors.transparent,
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
                thumbShape: const RoundSliderThumbShape(
                  enabledThumbRadius: 8.5,
                  elevation: 2.5,
                ),
                thumbColor: Colors.white,
              ),
              child: Slider(
                value: value.clamp(min, max),
                min: min,
                max: max,
                onChanged: onChanged,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
