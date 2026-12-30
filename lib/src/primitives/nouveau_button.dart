import 'package:flutter/material.dart';

import '../theme/nouveau_labels.dart';
import '../theme/nouveau_metrics.dart';
import '../theme/nouveau_theme.dart';
import 'nouveau_progress.dart';

/// The emphasis of an action. Use [text] for secondary actions, [outlined] or
/// [tonal] for alternatives and [filled] for the primary action.
enum NouveauButtonVariant { text, outlined, tonal, filled }

/// A controlled button with an optional leading/trailing icon. [loading]
/// preserves the label's layout and accessibility name, prevents a second
/// activation and announces progress without changing the surrounding row.
class NouveauButton extends StatelessWidget {
  const NouveauButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.iconAlignment = IconAlignment.start,
    this.variant = NouveauButtonVariant.filled,
    this.size,
    this.loading = false,
    this.loadingLabel,
    this.destructive = false,
    this.secondary = false,
    this.color,
    this.alignment,
    this.focusNode,
    this.autofocus = false,
  });

  final Widget label;
  final VoidCallback? onPressed;
  final Widget? icon;
  final IconAlignment iconAlignment;
  final NouveauButtonVariant variant;
  final NouveauControlSize? size;
  final bool loading;
  final String? loadingLabel;
  final bool destructive;

  /// Uses the fused secondary companion token for auxiliary/exploratory actions
  /// (such as sharing, filtering, or secondary shortcuts). Ignored when
  /// [destructive] is true.
  final bool secondary;

  /// Optional semantic foreground color. Disabled and destructive states
  /// always use the theme, including destructive foreground contrast.
  final Color? color;
  final AlignmentGeometry? alignment;
  final FocusNode? focusNode;
  final bool autofocus;

  ButtonStyle _styles(BuildContext context) {
    final metrics = context.nouveauMetrics;
    final density = size ?? metrics.controlSize;
    final muted = variant == NouveauButtonVariant.text;
    final palette = context.nouveau;
    final scheme = palette.scheme;
    // Material shares one theme between FilledButton and FilledButton.tonal.
    // Keep the tonal wash for alternatives and a solid fill for primary actions.
    final solid = variant == NouveauButtonVariant.filled;
    final (ink, fill, borderColor) = switch (variant) {
      NouveauButtonVariant.filled when destructive => (
        scheme.onError,
        scheme.error,
        null,
      ),
      NouveauButtonVariant.tonal when destructive => (
        scheme.onErrorContainer,
        scheme.errorContainer,
        null,
      ),
      _ when destructive => (scheme.error, null, null),
      NouveauButtonVariant.filled when secondary => (
        color ?? palette.onCompanionAccent,
        palette.companionAccent,
        null,
      ),
      NouveauButtonVariant.tonal when secondary => (
        color ?? palette.companionInk,
        palette.companionFill,
        palette.companionStroke,
      ),
      NouveauButtonVariant.outlined when secondary => (
        color ?? palette.companionInk,
        null,
        palette.companionStroke,
      ),
      NouveauButtonVariant.text when secondary => (
        color ?? palette.companionInk,
        null,
        null,
      ),
      NouveauButtonVariant.filled => (
        color ?? scheme.onPrimary,
        scheme.primary,
        null,
      ),
      _ => (color, null, null),
    };
    WidgetStateProperty<Color?>? enabledColor(Color? value) => value == null
        ? null
        : WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.disabled) ? null : value,
          );
    return ButtonStyle(
      alignment: alignment,
      foregroundColor: enabledColor(ink),
      backgroundColor: enabledColor(fill),
      side: solid
          ? WidgetStateProperty<BorderSide?>.fromMap({
              WidgetState.disabled: null,
              WidgetState.focused: BorderSide(color: ink!, width: 2),
              WidgetState.any: BorderSide.none,
            })
          : borderColor != null
          ? WidgetStateProperty<BorderSide?>.fromMap({
              WidgetState.disabled: null,
              WidgetState.focused: BorderSide(color: ink!, width: 1.5),
              WidgetState.any: BorderSide(color: borderColor),
            })
          : null,
      visualDensity: density == NouveauControlSize.regular
          ? null
          : VisualDensity.compact,
      padding: switch (density) {
        NouveauControlSize.regular => null,
        NouveauControlSize.compact => WidgetStatePropertyAll(
          EdgeInsets.symmetric(
            horizontal: muted ? 8 : 14,
            vertical: muted ? 4 : 8,
          ),
        ),
        NouveauControlSize.inline => const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        ),
      },
      minimumSize: density == NouveauControlSize.inline
          ? const WidgetStatePropertyAll(Size(24, 28))
          : null,
      tapTargetSize: density == NouveauControlSize.inline
          ? MaterialTapTargetSize.shrinkWrap
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final callback = loading ? null : onPressed;
    final style = _styles(context);
    final busy = loading
        ? loadingLabel ?? context.nouveauText('加载中', 'Loading')
        : null;
    final content = icon == null ? _activity(label, busy) : label;
    final mark = icon == null ? null : _activity(icon!, busy);
    // Flutter's icon constructors retain the default padding and label
    // subtree of a plain button when the icon is null.
    final buildButton = switch (variant) {
      NouveauButtonVariant.text => TextButton.icon,
      NouveauButtonVariant.outlined => OutlinedButton.icon,
      NouveauButtonVariant.tonal => FilledButton.tonalIcon,
      NouveauButtonVariant.filled => FilledButton.icon,
    };
    return buildButton(
      onPressed: callback,
      focusNode: focusNode,
      autofocus: autofocus,
      style: style,
      icon: mark,
      label: content,
      iconAlignment: iconAlignment,
    );
  }
}

/// Shared layout and labels for standalone icon actions. [tooltip] is
/// mandatory and should describe the action rather than the glyph.
///
/// Keep [selected] null for a momentary action. Set it for a toggle so the
/// underlying platform button exposes its on/off state to assistive technology.
class NouveauIconButton extends StatelessWidget {
  const NouveauIconButton({
    super.key,
    required this.tooltip,
    required this.icon,
    required this.onPressed,
    this.size,
    this.tonal = false,
    this.selected,
    this.selectedIcon,
    this.loading = false,
    this.loadingLabel,
    this.color,
    this.iconSize,
    this.focusNode,
    this.autofocus = false,
  }) : assert(iconSize == null || iconSize > 0);

  final String tooltip;
  final Widget icon;
  final VoidCallback? onPressed;
  final NouveauControlSize? size;
  final bool tonal;
  final bool? selected;
  final Widget? selectedIcon;
  final bool loading;
  final String? loadingLabel;
  final Color? color;
  final double? iconSize;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final density = size ?? context.nouveauMetrics.controlSize;
    final compact = density != NouveauControlSize.regular;
    final inline = density == NouveauControlSize.inline;
    final style = ButtonStyle(
      iconSize: iconSize == null ? null : WidgetStatePropertyAll(iconSize),
      visualDensity: compact ? VisualDensity.compact : null,
      padding: inline ? const WidgetStatePropertyAll(EdgeInsets.zero) : null,
      minimumSize: WidgetStatePropertyAll(
        Size.square(switch (density) {
          NouveauControlSize.regular => kMinInteractiveDimension,
          NouveauControlSize.compact => 40,
          NouveauControlSize.inline => 36,
        }),
      ),
      tapTargetSize: inline ? MaterialTapTargetSize.shrinkWrap : null,
    );
    final busy = loading
        ? loadingLabel ?? context.nouveauText('加载中', 'Loading')
        : null;
    final mark = _activity(
      selected == true ? selectedIcon ?? icon : icon,
      busy,
    );
    final buildIcon = tonal ? IconButton.filledTonal : IconButton.new;
    return buildIcon(
      tooltip: tooltip,
      icon: mark,
      style: style,
      isSelected: selected,
      color: color,
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed: loading ? null : onPressed,
    );
  }
}

Widget _activity(Widget child, String? loading) {
  if (loading == null) return child;
  return Semantics(
    value: loading,
    liveRegion: true,
    child: Stack(
      alignment: Alignment.center,
      children: [
        Opacity(opacity: 0, alwaysIncludeSemantics: true, child: child),
        const Positioned.fill(
          child: ExcludeSemantics(
            child: Center(child: NouveauSpinner(size: 16)),
          ),
        ),
      ],
    ),
  );
}
