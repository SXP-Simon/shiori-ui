import 'package:flutter/material.dart';

import '../theme/nouveau_metrics.dart';
import '../theme/nouveau_theme.dart';
import 'nouveau_progress.dart';

/// A themed, clipped surface. Use [PrismGroupedCard] for multiple settings
/// with shared dividers. An optional [onTap] makes the entire card actionable.
class NouveauCard extends StatelessWidget {
  const NouveauCard({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.onTap,
    this.onLongPress,
    this.semanticLabel,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final content = padding == EdgeInsets.zero
        ? child
        : Padding(padding: padding, child: child);
    final interactive = onTap != null || onLongPress != null;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: interactive
          ? Semantics(
              label: semanticLabel,
              button: true,
              child: InkWell(
                onTap: onTap,
                onLongPress: onLongPress,
                child: content,
              ),
            )
          : semanticLabel == null
          ? content
          : Semantics(label: semanticLabel, child: content),
    );
  }
}

/// A neutral or subtle hairline. [height] is the total vertical space, not
/// the thickness of the line. Set [indent] to align with a list's text column.
class NouveauDivider extends StatelessWidget {
  const NouveauDivider({
    super.key,
    this.height = 1,
    this.subtle = false,
    this.indent = 0,
    this.endIndent = 0,
  }) : assert(height >= 1);

  final double height, indent, endIndent;
  final bool subtle;

  @override
  Widget build(BuildContext context) => Divider(
    height: height,
    indent: indent,
    endIndent: endIndent,
    color: subtle
        ? context.nouveau.hairline.withValues(alpha: .24)
        : context.nouveau.hairline,
    thickness: subtle ? .7 : 1,
  );
}

/// An interactive list row with rich text slots and an optional pending state.
/// Use [PrismListRow] for simple string labels with line limits. Each row owns
/// a transparent ink surface, including inside a frosted sheet.
class NouveauListTile extends StatelessWidget {
  const NouveauListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.onLongPress,
    this.enabled = true,
    this.selected = false,
    this.busy = false,
    this.showChevron = false,
    this.contentPadding,
    this.size,
  }) : assert(!showChevron || trailing == null);

  final Widget title;
  final Widget? subtitle, leading, trailing;
  final VoidCallback? onTap, onLongPress;
  final bool enabled, selected, busy, showChevron;
  final EdgeInsetsGeometry? contentPadding;
  final NouveauControlSize? size;

  @override
  Widget build(BuildContext context) {
    final active = enabled && !busy;
    final compact =
        (size ?? context.nouveauMetrics.controlSize) !=
        NouveauControlSize.regular;
    return Material(
      type: MaterialType.transparency,
      child: ListTile(
        enabled: active,
        selected: selected,
        dense: compact,
        contentPadding: contentPadding,
        title: title,
        subtitle: subtitle,
        leading: leading,
        trailing: busy
            ? const NouveauSpinner(size: 18)
            : showChevron
            ? const Icon(Icons.chevron_right_rounded, size: 18)
            : trailing,
        onTap: active ? onTap : null,
        onLongPress: active ? onLongPress : null,
      ),
    );
  }
}

/// Expandable row for details, statistics and long lists. Expansion follows
/// the system motion preference. A stable page-storage key preserves open rows.
class NouveauExpansionTile extends StatelessWidget {
  const NouveauExpansionTile({
    super.key,
    required this.title,
    required this.children,
    this.subtitle,
    this.leading,
    this.tilePadding,
    this.childrenPadding,
    this.initiallyExpanded = false,
    this.maintainState = false,
    this.onExpansionChanged,
  });

  final Widget title;
  final Widget? subtitle, leading;
  final EdgeInsetsGeometry? tilePadding, childrenPadding;
  final bool initiallyExpanded, maintainState;
  final List<Widget> children;
  final ValueChanged<bool>? onExpansionChanged;

  @override
  Widget build(BuildContext context) => ExpansionTile(
    shape: const Border(),
    collapsedShape: const Border(),
    leading: leading,
    title: title,
    subtitle: subtitle,
    tilePadding: tilePadding,
    childrenPadding: childrenPadding,
    initiallyExpanded: initiallyExpanded,
    maintainState: maintainState,
    onExpansionChanged: onExpansionChanged,
    expansionAnimationStyle: MediaQuery.disableAnimationsOf(context)
        ? AnimationStyle.noAnimation
        : null,
    children: children,
  );
}

/// Standalone on/off control. Supply [semanticLabel] when the control has no
/// enclosing label. Prefer [NouveauSwitchTile] for a single tappable row.
class NouveauSwitch extends StatelessWidget {
  const NouveauSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
    this.adaptive = true,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? semanticLabel;
  final bool adaptive;

  @override
  Widget build(BuildContext context) {
    final toggle = adaptive
        ? Switch.adaptive(
            value: value,
            onChanged: onChanged,
            applyCupertinoTheme: true,
          )
        : Switch(value: value, onChanged: onChanged);
    return semanticLabel == null
        ? toggle
        : Semantics(label: semanticLabel, child: toggle);
  }
}

/// Adaptive full-row toggle. The title and optional description share a
/// single switch action, avoiding nested button and toggle announcements.
class NouveauSwitchTile extends StatelessWidget {
  const NouveauSwitchTile({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.leading,
    this.contentPadding,
    this.size,
  });

  final Widget title;
  final Widget? subtitle, leading;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final EdgeInsetsGeometry? contentPadding;
  final NouveauControlSize? size;

  @override
  Widget build(BuildContext context) => Material(
    type: MaterialType.transparency,
    child: SwitchListTile.adaptive(
      title: title,
      subtitle: subtitle,
      secondary: leading,
      contentPadding: contentPadding,
      dense:
          (size ?? context.nouveauMetrics.controlSize) !=
          NouveauControlSize.regular,
      value: value,
      onChanged: onChanged,
      applyCupertinoTheme: true,
    ),
  );
}

/// One item in a multi-selection group. A null callback disables the row,
/// including taps on the text or the checkmark. Use [tristate] for mixed sets.
class NouveauCheckboxTile extends StatelessWidget {
  const NouveauCheckboxTile({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.leading = false,
    this.tristate = false,
    this.contentPadding,
    this.size,
  }) : assert(tristate || value != null);

  final Widget title;
  final Widget? subtitle;
  final bool? value;
  final ValueChanged<bool?>? onChanged;
  final bool leading, tristate;
  final EdgeInsetsGeometry? contentPadding;
  final NouveauControlSize? size;

  @override
  Widget build(BuildContext context) => Material(
    type: MaterialType.transparency,
    child: CheckboxListTile(
      title: title,
      subtitle: subtitle,
      contentPadding: contentPadding,
      value: value,
      onChanged: onChanged,
      tristate: tristate,
      controlAffinity: leading
          ? ListTileControlAffinity.leading
          : ListTileControlAffinity.platform,
      dense:
          (size ?? context.nouveauMetrics.controlSize) !=
          NouveauControlSize.regular,
    ),
  );
}

/// A bounded, optionally stepped value selector with a spoken unit formatter.
/// The visual value is clamped so an older stored rating can be shown safely
/// after a scale change, without writing the clamped value to the host.
class NouveauSlider extends StatelessWidget {
  const NouveauSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.label,
    this.semanticFormatterCallback,
  }) : assert(max > min),
       assert(divisions == null || divisions > 0);

  final double value, min, max;
  final int? divisions;
  final String? label;
  final ValueChanged<double>? onChanged;
  final SemanticFormatterCallback? semanticFormatterCallback;

  @override
  Widget build(BuildContext context) => Slider(
    value: value.isFinite ? value.clamp(min, max) : min,
    min: min,
    max: max,
    divisions: divisions,
    activeColor: context.nouveau.scheme.primary,
    inactiveColor: context.nouveau.accentFill,
    label: label,
    onChanged: onChanged,
    semanticFormatterCallback: semanticFormatterCallback,
  );
}
