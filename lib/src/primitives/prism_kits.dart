import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/nouveau_palette.dart';
import '../theme/nouveau_theme.dart';
import 'nouveau_pills.dart';
import 'prism_press.dart';

/// iOS / prism_ui-inspired tinted squircle icon badge for grouped rows & headers.
class PrismGlyphBadge extends StatelessWidget {
  const PrismGlyphBadge({
    super.key,
    required this.icon,
    this.color,
    this.secondary = false,
    this.size = 32,
    this.iconSize = 17,
  });

  final IconData icon;
  final Color? color;

  /// Uses the fused secondary companion token for auxiliary/exploratory rows.
  final bool secondary;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final dark = palette.brightness == Brightness.dark;
    final tint = color == NouveauColors.gold ? palette.brassInk : color;
    final defaultFill = secondary ? palette.companionFill : palette.accentFill;
    final defaultStroke = secondary
        ? palette.companionStroke
        : palette.accentStroke;
    final defaultInk = secondary ? palette.companionInk : palette.accentInk;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: tint?.withValues(alpha: dark ? 0.13 : 0.08) ?? defaultFill,
        borderRadius: BorderRadius.circular(size * 0.31),
        border: Border.all(
          color: tint?.withValues(alpha: dark ? 0.22 : 0.14) ?? defaultStroke,
          width: 0.9,
        ),
      ),
      child: Center(
        child: Icon(icon, size: iconSize, color: tint ?? defaultInk),
      ),
    );
  }
}

/// Section heading with the action aligned to the far edge. Compact trailing
/// controls stay on the same horizontal baseline as the heading; multi-chip
/// toolbars or ultra-narrow panes wrap onto a second line cleanly.
class PrismSectionHeader extends StatelessWidget {
  const PrismSectionHeader({
    super.key,
    required this.title,
    this.icon,
    this.iconColor,
    this.badge,
    this.trailing,
    this.large = false,
  });

  final String title;
  final IconData? icon;
  final Color? iconColor;
  final String? badge;
  final Widget? trailing;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final scheme = palette.scheme;
    final type = Theme.of(context).textTheme;
    final tint = iconColor == NouveauColors.gold
        ? palette.brassInk
        : iconColor ?? palette.accentInk;

    final badgeChip = (badge?.isNotEmpty ?? false)
        ? DecoratedBox(
            decoration: BoxDecoration(
              color: palette.companionFill,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: palette.companionStroke, width: 0.8),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              child: Text(
                badge!,
                style: type.labelMedium?.copyWith(
                  color: palette.companionInk,
                  fontSize: 12,
                  height: 1.15,
                ),
              ),
            ),
          )
        : null;

    final heading = Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 9,
      runSpacing: 6,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, color: tint, size: large ? 26 : 22),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  style: type.titleMedium?.copyWith(
                    fontSize: large ? 25 : 20,
                    fontWeight: FontWeight.w700,
                    height: 1.25,
                    color: scheme.onSurface,
                  ),
                ),
              ),
            ),
          ],
        ),
        ?badgeChip,
      ],
    );

    if (trailing == null) {
      return SizedBox(width: double.infinity, child: heading);
    }

    return LayoutBuilder(
      builder: (context, bounds) {
        // A Row gives non-flex children unbounded width. Only pin compact
        // actions beside the title. Let Wrap measure toolbars (including
        // segmented controls) against the entire available line first.
        final compactAction =
            trailing is NouveauSectionLinkPill ||
            trailing is IconButton ||
            trailing is Icon ||
            trailing is Switch;
        final keepInline =
            compactAction &&
            bounds.maxWidth >= 220 &&
            MediaQuery.textScalerOf(context).scale(16) <= 26;
        if (keepInline) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(child: heading),
              const SizedBox(width: 8),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: bounds.maxWidth / 2),
                child: trailing,
              ),
            ],
          );
        }
        return SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 10,
            children: [heading, trailing!],
          ),
        );
      },
    );
  }
}

/// Cohesive, atomic Nouveau status/notice banner that keeps its leading icon,
/// wrapping message body, and trailing action anchored on one horizontal axis.
class NouveauNoticeBanner extends StatelessWidget {
  const NouveauNoticeBanner({
    super.key,
    required this.message,
    this.compactMessage,
    this.title,
    this.icon = Icons.info_outline_rounded,
    this.leading,
    this.showLeading = true,
    this.iconColor,
    this.actionLabel,
    this.trailingIcon,
    this.trailing,
    this.actionTooltip,
    this.onTap,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    this.radius = 14,
  });

  final String message;

  /// On narrow layouts, replace the title and message with a short action
  /// and show the trailing icon instead of the action label.
  final String? compactMessage;
  final String? title;
  final IconData icon;
  final Widget? leading;

  /// Omit the illustration and its spacing for a short, text-only notice.
  final bool showLeading;
  final Color? iconColor;
  final String? actionLabel;
  final IconData? trailingIcon;
  final Widget? trailing;
  final String? actionTooltip;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.nouveau;
    final scheme = palette.scheme;
    final tint = iconColor ?? scheme.primary;

    Widget body(bool compact) => !compact && title != null && title!.isNotEmpty
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title!,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurface,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                message,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.38,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          )
        : Text(
            compact ? compactMessage! : message,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.38,
            ),
          );

    Widget? buildTrailing(double maxWidth, bool compact) {
      if (trailing != null) return trailing;
      if (onTap == null) return null;
      final label = actionLabel?.trim();
      if (!compact && label != null && label.isNotEmpty) {
        return ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: math.max(64.0, maxWidth * 0.42),
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: palette.accentFill,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: palette.accentStroke, width: 0.85),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: palette.accentInk,
                  fontWeight: FontWeight.w700,
                  height: 1.15,
                ),
              ),
            ),
          ),
        );
      }
      final glyph = Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: palette.accentFill,
          shape: BoxShape.circle,
          border: Border.all(color: palette.accentStroke, width: 0.8),
        ),
        child: Icon(
          trailingIcon ?? Icons.refresh_rounded,
          size: 16,
          color: palette.accentInk,
        ),
      );
      if (actionTooltip != null && actionTooltip!.isNotEmpty) {
        return Tooltip(message: actionTooltip!, child: glyph);
      }
      return glyph;
    }

    final row = LayoutBuilder(
      builder: (context, bounds) {
        final size = theme.textTheme.bodyMedium?.fontSize ?? 14;
        final compact =
            compactMessage != null &&
            bounds.maxWidth < MediaQuery.textScalerOf(context).scale(size) * 18;
        final action = buildTrailing(bounds.maxWidth, compact);
        return Padding(
          padding: padding,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (showLeading) ...[
                leading ?? Icon(icon, size: 19, color: tint),
                const SizedBox(width: 10),
              ],
              Expanded(child: body(compact)),
              if (action != null) ...[const SizedBox(width: 10), action],
            ],
          ),
        );
      },
    );

    return Material(
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: BorderSide(color: palette.hairline, width: 0.9),
      ),
      clipBehavior: Clip.antiAlias,
      child: onTap != null
          ? Semantics(
              button: true,
              child: InkWell(onTap: onTap, child: row),
            )
          : row,
    );
  }
}

/// prism_ui-inspired grouped inset surface with continuous corners and hairline dividers.
class PrismGroupedCard extends StatelessWidget {
  const PrismGroupedCard({
    super.key,
    required this.children,
    this.header,
    this.radius = 20,
  });

  final List<Widget> children;
  final Widget? header;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final scheme = palette.scheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (header != null) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 0, 6, 10),
            child: header!,
          ),
        ],
        Container(
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: palette.hairline, width: 1),
            boxShadow: [
              BoxShadow(
                color: palette.shadowColor,
                blurRadius: 14,
                spreadRadius: -4,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0)
                  Divider(
                    height: 1,
                    thickness: 0.8,
                    indent: 58,
                    endIndent: 16,
                    color: palette.hairline,
                  ),
                children[i],
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// prism_ui-inspired settings/action row with glyph badge, title, concise subtitle, and trailing widget.
class PrismListRow extends StatelessWidget {
  const PrismListRow({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
    this.keepTrailingInline = false,
    this.titleMaxLines = 1,
    this.subtitleMaxLines = 2,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final bool keepTrailingInline;

  /// Pass null to let the corresponding label wrap in a scrollable menu.
  final int? titleMaxLines, subtitleMaxLines;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final labels = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          maxLines: titleMaxLines,
          overflow: titleMaxLines == null
              ? TextOverflow.clip
              : TextOverflow.ellipsis,
          style: textTheme.bodyLarge?.copyWith(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: scheme.onSurface,
          ),
        ),
        if (subtitle != null && subtitle!.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(
            subtitle!,
            maxLines: subtitleMaxLines,
            overflow: subtitleMaxLines == null
                ? TextOverflow.clip
                : TextOverflow.ellipsis,
            style: textTheme.labelSmall?.copyWith(
              fontSize: 11.5,
              fontWeight: FontWeight.w400,
              letterSpacing: 0,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
    Widget withAction(BuildContext context, BoxConstraints bounds) {
      // A settings pane can be much narrower than the window hosting it.
      // Keep disclosure arrows and switches beside their label on compact phones.
      // Larger text controls still wrap when the label would be squeezed.
      final compactControl =
          ((trailing is Icon || keepTrailingInline) && bounds.maxWidth >= 96) ||
          (trailing is Switch && bounds.maxWidth >= 140);
      if (!compactControl &&
          (bounds.maxWidth < 280 ||
              MediaQuery.textScalerOf(context).scale(15) > 18)) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [labels, const SizedBox(height: 8), trailing!],
        );
      }
      return Row(
        children: [
          Expanded(child: labels),
          const SizedBox(width: 10),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: bounds.maxWidth * 2 / 3),
            child: trailing,
          ),
        ],
      );
    }

    final content = Padding(
      padding: padding,
      child: Row(
        children: [
          if (leading != null) ...[leading!, const SizedBox(width: 12)],
          Expanded(
            child: trailing == null
                ? labels
                : LayoutBuilder(builder: withAction),
          ),
        ],
      ),
    );

    if (onTap == null) return content;
    return PrismPress(onTap: onTap, scaleDown: 0.985, child: content);
  }
}

/// Subtle animated 3-bar golden audio equalizer indicator for the active episode.
class PlayingWaveBars extends StatefulWidget {
  const PlayingWaveBars({
    super.key,
    this.color = NouveauColors.gold,
    this.size = 14,
  });

  final Color color;
  final double size;

  @override
  State<PlayingWaveBars> createState() => _PlayingWaveBarsState();
}

class _PlayingWaveBarsState extends State<PlayingWaveBars>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
      _controller.value = 0.5;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final t = _controller.value * math.pi * 2;
          final h1 = 0.35 + 0.65 * (0.5 + 0.5 * math.sin(t));
          final h2 = 0.35 + 0.65 * (0.5 + 0.5 * math.sin(t + 2.1));
          final h3 = 0.35 + 0.65 * (0.5 + 0.5 * math.sin(t + 4.2));
          final barW = math.max(2.0, widget.size * 0.22);
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _bar(barW, widget.size * h1),
              _bar(barW, widget.size * h2),
              _bar(barW, widget.size * h3),
            ],
          );
        },
      ),
    );
  }

  Widget _bar(double w, double h) => Container(
    width: w,
    height: h,
    decoration: BoxDecoration(
      color: widget.color,
      borderRadius: BorderRadius.circular(999),
    ),
  );
}
