import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../theme/nouveau_theme.dart';
import 'nouveau_drag_scroll.dart';
import 'prism_press.dart';

/// Compact factual token pill extracted from HomeScreen rankings & hero slides.
class NouveauTokenPill extends StatelessWidget {
  const NouveauTokenPill({super.key, required this.label, this.leading});

  final String label;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final scheme = palette.scheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: palette.hairline, width: 0.8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leading != null) ...[leading!, const SizedBox(width: 4)],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: scheme.onSurface,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Functional tone for [NouveauFactPill].
enum NouveauFactTone {
  /// Neutral factual metadata (year, studio, episode count).
  neutral,

  /// Primary status cue (currently watching, active rule, airing now).
  primary,

  /// Secondary/auxiliary cue (wishlist, companion tag, recommendation hint).
  secondary,
}

/// Subtle metadata chip extracted from AnimeDetailScreen header.
class NouveauFactPill extends StatelessWidget {
  const NouveauFactPill({
    super.key,
    required this.label,
    this.tone = NouveauFactTone.neutral,
  });

  final String label;
  final NouveauFactTone tone;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final scheme = palette.scheme;
    final (bg, border, ink) = switch (tone) {
      NouveauFactTone.neutral => (
        scheme.surfaceContainer,
        null,
        scheme.onSurfaceVariant,
      ),
      NouveauFactTone.primary => (
        palette.accentFill,
        palette.accentStroke,
        palette.accentInk,
      ),
      NouveauFactTone.secondary => (
        palette.companionFill,
        palette.companionStroke,
        palette.companionInk,
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(9),
        border: border == null ? null : Border.all(color: border, width: 0.8),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: ink,
          fontWeight: tone == NouveauFactTone.neutral
              ? FontWeight.w500
              : FontWeight.w600,
          height: 1.1,
        ),
      ),
    );
  }
}

/// Section header link pill extracted from HomeScreen (e.g. '全部 →').
///
/// Uses the fused secondary token so section navigation links visually read as
/// auxiliary jump cues rather than competing with primary page CTAs.
class NouveauSectionLinkPill extends StatelessWidget {
  const NouveauSectionLinkPill({
    super.key,
    required this.label,
    required this.onTap,
    this.maxLines = 1,
  });

  final String label;
  final VoidCallback onTap;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    return PrismPress(
      onTap: onTap,
      scaleDown: 0.94,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: palette.companionFill,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: palette.companionStroke, width: 0.9),
        ),
        child: Text(
          label,
          maxLines: maxLines,
          overflow: maxLines == null
              ? TextOverflow.clip
              : TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: palette.companionInk,
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

/// Selectable filter/tag capsule pill extracted from DiscoverScreen.
///
/// Selected filter capsules use the secondary companion token by default so
/// active filters remain visually distinct from primary page navigation tabs.
class NouveauSelectablePill extends StatelessWidget {
  const NouveauSelectablePill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.enabled = true,
    this.icon,
    this.selectionWeight,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  /// Disables activation and focus without hiding the selected value.
  final bool enabled;
  final IconData? icon;

  /// Optional continuous selection weight in `[0.0, 1.0]` driven by a linked
  /// swipe pager for real-time fill, border, and ink interpolation.
  final double? selectionWeight;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final scheme = palette.scheme;
    final disableMotion = MediaQuery.disableAnimationsOf(context);
    final weight = (selectionWeight ?? (selected ? 1.0 : 0.0)).clamp(0.0, 1.0);
    final live = selectionWeight != null;

    final disabledColor = enabled ? null : Theme.of(context).disabledColor;
    final bgColor = Color.lerp(
      scheme.surfaceContainer,
      palette.companionFill,
      weight,
    );
    final borderColor = Color.lerp(
      palette.hairline,
      palette.companionStroke,
      weight,
    )!;
    final iconColor =
        disabledColor ??
        Color.lerp(scheme.onSurfaceVariant, palette.companionInk, weight);
    final textColor =
        disabledColor ??
        Color.lerp(scheme.onSurface, palette.companionInk, weight);

    final decoration = BoxDecoration(
      color: bgColor,
      borderRadius: BorderRadius.circular(999),
      border: Border.all(color: borderColor, width: 0.9),
    );
    final child = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 13, color: iconColor),
          const SizedBox(width: 5),
        ],
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: textColor,
              fontSize: 12.5,
              fontWeight: weight > 0.5 ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ],
    );

    return PrismPress(
      onTap: enabled ? onTap : null,
      selected: selected,
      scaleDown: 0.94,
      borderRadius: BorderRadius.circular(999),
      child: live || disableMotion
          ? Container(
              key: ValueKey(palette.brightness),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: decoration,
              child: child,
            )
          : AnimatedContainer(
              key: ValueKey(palette.brightness),
              duration: const Duration(milliseconds: 240),
              curve: NouveauMotion.curve,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: decoration,
              child: child,
            ),
    );
  }
}

/// Data model for a day item inside [NouveauDayPillStrip].
@immutable
class NouveauDayPillItem {
  const NouveauDayPillItem({
    required this.label,
    this.isToday = false,
    this.dateLabel,
    this.semanticLabel,
  });

  final String label;
  final bool isToday;
  final String? dateLabel;
  final String? semanticLabel;
}

/// Horizontal scrolling day selector strip extracted from ScheduleScreen.
///
/// Automatically reveals the active day pill when [selectedIndex] changes.
/// Supply [progress] (e.g. from `NouveauPagerController`) to interpolate day
/// highlights 1:1 with horizontal day swipes.
class NouveauDayPillStrip extends StatefulWidget {
  const NouveauDayPillStrip({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelect,
    this.progress,
    this.height = 42,
    this.padding = const EdgeInsets.symmetric(horizontal: 16),
  });

  final List<NouveauDayPillItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final ValueListenable<double>? progress;
  final double height;
  final EdgeInsetsGeometry padding;

  @override
  State<NouveauDayPillStrip> createState() => _NouveauDayPillStripState();
}

class _NouveauDayPillStripState extends State<NouveauDayPillStrip> {
  final _selectedKey = GlobalKey();
  bool _pendingReveal = false;

  @override
  void initState() {
    super.initState();
    _reveal(false);
  }

  @override
  void didUpdateWidget(covariant NouveauDayPillStrip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedIndex != widget.selectedIndex) {
      _reveal(true);
    } else if (oldWidget.items.length != widget.items.length) {
      _reveal(false);
    }
  }

  void _reveal(bool animate) {
    if (_pendingReveal) return;
    _pendingReveal = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _pendingReveal = false;
      if (!mounted) return;
      final ctx = _selectedKey.currentContext;
      final render = ctx?.findRenderObject();
      final viewport = context.findRenderObject();
      if (ctx == null ||
          render is! RenderBox ||
          !render.attached ||
          viewport is! RenderBox ||
          !viewport.attached) {
        return;
      }
      final left = render.localToGlobal(Offset.zero, ancestor: viewport).dx;
      if (left >= 0 && left + render.size.width <= viewport.size.width) return;
      final position = Scrollable.maybeOf(ctx, axis: Axis.horizontal)?.position;
      if (position == null || !position.hasContentDimensions) return;
      position.ensureVisible(
        render,
        alignment: 0.5,
        duration: animate && !MediaQuery.disableAnimationsOf(ctx)
            ? NouveauMotion.quick
            : Duration.zero,
        curve: NouveauMotion.ease,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) return const SizedBox.shrink();
    final progress = widget.progress;
    if (progress != null) {
      return ValueListenableBuilder<double>(
        valueListenable: progress,
        builder: (context, value, _) => _buildStrip(context, livePage: value),
      );
    }
    return _buildStrip(context);
  }

  Widget _buildStrip(BuildContext context, {double? livePage}) {
    final palette = context.nouveau;
    final scheme = palette.scheme;
    final textTheme = Theme.of(context).textTheme;
    final disableMotion = MediaQuery.disableAnimationsOf(context);
    final items = widget.items;

    final withDates = items.any((item) => item.dateLabel != null);
    final scale = MediaQuery.textScalerOf(context).scale(12) / 12;
    final rowHeight = withDates
        ? widget.height.clamp(64.0, double.infinity)
        : widget.height;

    Widget day(int index) {
      final item = items[index];
      final selected = index == widget.selectedIndex;
      final weight = livePage != null
          ? (1.0 - (index - livePage).abs()).clamp(0.0, 1.0)
          : (selected ? 1.0 : 0.0);
      final ink = item.isToday
          ? palette.accentInk
          : Color.lerp(scheme.onSurfaceVariant, palette.accentInk, weight)!;
      final dateInk = item.isToday
          ? palette.accentInk
          : Color.lerp(scheme.onSurface, palette.accentInk, weight)!;
      final fillColor = Color.lerp(
        scheme.surfaceContainerLow,
        palette.accentFill,
        weight,
      );
      final strokeColor = item.isToday
          ? palette.accentStroke
          : Color.lerp(palette.hairline, palette.accentStroke, weight)!;

      final radius = BorderRadius.circular(withDates ? 15 : 999);
      final label = Text(
        item.label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: textTheme.labelMedium?.copyWith(
          fontSize: withDates ? 12 : 13,
          fontWeight: weight > 0.5 ? FontWeight.w700 : FontWeight.w500,
          color: ink,
        ),
      );
      final decoration = BoxDecoration(
        color: fillColor,
        borderRadius: radius,
        border: Border.all(color: strokeColor),
      );
      final inner = Center(
        child: withDates
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  label,
                  const SizedBox(height: 4),
                  Text(
                    item.dateLabel ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleMedium?.copyWith(
                      fontSize: 19,
                      height: 1.15,
                      color: dateInk,
                    ),
                  ),
                ],
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (item.isToday) ...[
                    DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: ink,
                      ),
                      child: const SizedBox.square(dimension: 5),
                    ),
                    const SizedBox(width: 6),
                  ],
                  label,
                ],
              ),
      );

      return Semantics(
        key: selected ? _selectedKey : null,
        label: item.semanticLabel,
        child: PrismPress(
          selected: selected,
          onTap: () => widget.onSelect(index),
          scaleDown: .94,
          borderRadius: radius,
          child: livePage != null || disableMotion
              ? Container(
                  key: ValueKey(palette.brightness),
                  padding: EdgeInsets.symmetric(horizontal: withDates ? 2 : 15),
                  decoration: decoration,
                  child: inner,
                )
              : AnimatedContainer(
                  key: ValueKey(palette.brightness),
                  duration: NouveauMotion.quick,
                  curve: NouveauMotion.curve,
                  padding: EdgeInsets.symmetric(horizontal: withDates ? 2 : 15),
                  decoration: decoration,
                  child: inner,
                ),
        ),
      );
    }

    return SizedBox(
      height: rowHeight * scale.clamp(1.0, double.infinity),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final available = constraints.maxWidth - widget.padding.horizontal;
          final gap = available < 375 ? 4.0 : 8.0;
          final dayWidth =
              (available - gap * (items.length - 1)) / items.length;
          if (withDates && dayWidth >= 34 * scale) {
            return Padding(
              padding: widget.padding,
              child: Row(
                spacing: gap,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: List.generate(
                  items.length,
                  (i) => Expanded(child: day(i)),
                ),
              ),
            );
          }
          return NouveauDragScroll(
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const ClampingScrollPhysics(),
              padding: widget.padding,
              itemCount: items.length,
              separatorBuilder: (_, _) => SizedBox(width: gap),
              itemBuilder: (context, i) => withDates
                  ? SizedBox(width: 50 * scale, child: day(i))
                  : day(i),
            ),
          );
        },
      ),
    );
  }
}
