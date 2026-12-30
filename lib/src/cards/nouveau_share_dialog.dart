import 'package:flutter/material.dart';

import '../primitives/prism_segmented_pill.dart';
import '../theme/nouveau_labels.dart';
import '../theme/nouveau_palette.dart';
import '../theme/nouveau_theme.dart';

/// A preview dialog with a dismiss command, optional light/dark export preview
/// switch, and a single export action.
///
/// Pass a scalable widget such as a NouveauShareCard as [child]. Its image
/// capture boundary stays separate from the controls. When [brightness] is
/// supplied, [child] renders inside the matching `NouveauPalette` theme for
/// that appearance so both preview and exported image match. The host owns
/// dismissal, encoding, saving or sending, and sets [busy] while the action
/// is in flight.
class NouveauShareDialog extends StatelessWidget {
  const NouveauShareDialog({
    super.key,
    required this.child,
    required this.dismissLabel,
    required this.onDismiss,
    required this.actionLabel,
    required this.onAction,
    this.actionIcon = Icons.ios_share_rounded,
    this.busy = false,
    this.brightness,
    this.onBrightnessChanged,
    this.lightLabel,
    this.darkLabel,
    this.previewControls,
  });

  final Widget child;
  final String dismissLabel;
  final VoidCallback onDismiss;
  final String actionLabel;
  final IconData actionIcon;

  /// Null disables the action even while idle.
  final VoidCallback? onAction;

  /// Replaces the icon with a progress indicator and disables [onAction] and
  /// [onBrightnessChanged].
  final bool busy;

  /// Optional appearance override for previewing and exporting [child].
  final Brightness? brightness;

  /// Called when the user switches between light and dark preview modes.
  /// Supplying a non-null callback displays a compact toggle above the actions.
  final ValueChanged<Brightness>? onBrightnessChanged;

  /// Custom label for the light option; defaults to a localized label.
  final String? lightLabel;

  /// Custom label for the dark option; defaults to a localized label.
  final String? darkLabel;

  /// Optional extra controls shown between the artwork preview and the
  /// appearance switch.
  final Widget? previewControls;

  @override
  Widget build(BuildContext context) {
    final currentBrightness = brightness;
    final palette = context.nouveau;
    final preset = NouveauPalette.of(context.nouveauKind, palette.brightness);
    final isCustomSeeds =
        palette.tokens.primarySeed != preset.tokens.primarySeed ||
        palette.tokens.secondarySeed != preset.tokens.secondarySeed;
    final preview = currentBrightness == null
        ? child
        : Theme(
            data: isCustomSeeds
                ? buildNouveauThemeFromSeeds(
                    primary: palette.tokens.primarySeed,
                    secondary: palette.tokens.secondarySeed,
                    brightness: currentBrightness,
                    kind: context.nouveauKind,
                  )
                : buildNouveauTheme(context.nouveauKind, currentBrightness),
            child: child,
          );
    final showToggle = currentBrightness != null && onBrightnessChanged != null;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      clipBehavior: Clip.antiAlias,
      backgroundColor: Theme.of(context).colorScheme.surface,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 412),
        child: LayoutBuilder(
          builder: (context, bounds) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(child: preview),
              // Keep controls reachable even when the window is shorter
              // than two rows of scaled labels.
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: bounds.maxHeight * .75),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (previewControls != null) ...[
                        Center(child: previewControls!),
                        const SizedBox(height: 10),
                      ],
                      if (showToggle) ...[
                        Center(
                          child: PrismSegmentedPill<Brightness>(
                            compact: true,
                            enabled: !busy,
                            selected: currentBrightness,
                            onChanged: onBrightnessChanged!,
                            options: [
                              PillOption(
                                value: Brightness.light,
                                icon: Icons.light_mode_rounded,
                                label:
                                    lightLabel ??
                                    context.nouveauText('浅色', 'Light'),
                              ),
                              PillOption(
                                value: Brightness.dark,
                                icon: Icons.dark_mode_rounded,
                                label:
                                    darkLabel ??
                                    context.nouveauText('深色', 'Dark'),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                      OverflowBar(
                        alignment: MainAxisAlignment.spaceBetween,
                        overflowAlignment: OverflowBarAlignment.end,
                        children: [
                          TextButton(
                            onPressed: onDismiss,
                            child: Text(dismissLabel),
                          ),
                          FilledButton.icon(
                            onPressed: busy ? null : onAction,
                            icon: busy
                                ? const SizedBox.square(
                                    dimension: 17,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Icon(actionIcon, size: 18),
                            label: Text(actionLabel),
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
      ),
    );
  }
}
