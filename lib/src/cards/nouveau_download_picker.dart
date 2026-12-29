import 'package:flutter/material.dart';

import '../primitives/nouveau_progress.dart';
import '../primitives/prism_press.dart';
import '../theme/nouveau_theme.dart';

/// A status line for an episode or group of downloads. Keep listeners on this
/// widget so rapid progress updates don't rebuild a poster or unrelated rows.
///
/// Set [indeterminate] when the total is unknown. Omitting [progress] otherwise
/// hides the track, e.g. for completed and failed downloads.
class NouveauDownloadStatus extends StatelessWidget {
  const NouveauDownloadStatus({
    super.key,
    required this.label,
    this.progress,
    this.indeterminate = false,
    this.failed = false,
    this.details = const [],
  });

  final String label;
  final double? progress;
  final bool indeterminate;
  final bool failed;
  final List<String> details;

  @override
  Widget build(BuildContext context) {
    final scheme = context.nouveau.scheme;
    final style = Theme.of(context).textTheme.bodySmall?.copyWith(
      color: failed ? scheme.error : scheme.onSurfaceVariant,
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: style),
        if (details.isNotEmpty)
          Wrap(
            spacing: 10,
            children: [for (final item in details) Text(item, style: style)],
          ),
        if (indeterminate || progress != null) ...[
          const SizedBox(height: 6),
          NouveauProgressBar(value: indeterminate ? null : progress, height: 4),
        ],
      ],
    );
  }
}

/// A focused task in a download picker. [status] can update independently.
/// A [notice] replaces all actions, e.g. while an episode is being played.
class NouveauDownloadPanel extends StatelessWidget {
  const NouveauDownloadPanel({
    super.key,
    required this.title,
    required this.icon,
    required this.status,
    this.failed = false,
    this.actions = const [],
    this.notice,
  });

  final String title;
  final IconData icon;
  final Widget status;
  final bool failed;
  final List<Widget> actions;
  final String? notice;

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final scheme = palette.scheme;
    final type = Theme.of(context).textTheme;
    final accent = failed ? scheme.error : palette.accentInk;
    return Container(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: palette.accentStroke),
      ),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: accent),
              const SizedBox(width: 8),
              Expanded(child: Text(title, style: type.titleSmall)),
            ],
          ),
          const SizedBox(height: 6),
          status,
          if (notice != null || actions.isNotEmpty) ...[
            const SizedBox(height: 8),
            if (notice case final message?)
              Text(message, style: type.labelMedium?.copyWith(color: accent))
            else
              Wrap(spacing: 8, runSpacing: 8, children: actions),
          ],
        ],
      ),
    );
  }
}

/// A numbered download choice with optional task icon and progress.
///
/// [available] describes the track, while a null [onTap] only suspends input.
/// Supply [semanticsLabel] with both the number and the localized task state.
class NouveauDownloadTile extends StatelessWidget {
  const NouveauDownloadTile({
    super.key,
    this.pressKey,
    required this.label,
    required this.semanticsLabel,
    required this.onTap,
    this.selected = false,
    this.available = true,
    this.current = false,
    this.highlighted = false,
    this.taskIcon,
    this.failed = false,
    this.progress,
  });

  /// Key of the underlying [PrismPress], useful for scroll targeting.
  final Key? pressKey;
  final String label;
  final String semanticsLabel;
  final VoidCallback? onTap;
  final bool selected;
  final bool available;
  final bool current;
  final bool highlighted;
  final IconData? taskIcon;
  final bool failed;
  final double? progress;

  /// Size a picker grid to the current system text size.
  static SliverGridDelegateWithMaxCrossAxisExtent gridDelegate(
    BuildContext context,
  ) {
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    return SliverGridDelegateWithMaxCrossAxisExtent(
      maxCrossAxisExtent: 99 * scale.clamp(1.0, 2.0),
      mainAxisExtent: (34 + 16 * scale).clamp(
        kMinInteractiveDimension,
        double.infinity,
      ),
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.nouveau;
    final scheme = palette.scheme;
    final ink = selected
        ? scheme.onPrimary
        : failed
        ? scheme.error
        : taskIcon != null || current
        ? palette.accentInk
        : available
        ? scheme.onSurface
        : scheme.onSurfaceVariant;
    final background = selected
        ? scheme.primary
        : taskIcon != null
        ? palette.accentFill
        : scheme.surfaceContainerLow;
    final border = selected
        ? scheme.primary
        : highlighted || current
        ? palette.accentStroke
        : palette.hairline;
    final icon = selected
        ? Icons.check_rounded
        : taskIcon ??
              (!available
                  ? Icons.remove_rounded
                  : failed
                  ? Icons.error_outline_rounded
                  : current
                  ? Icons.play_arrow_rounded
                  : null);
    const radius = BorderRadius.all(Radius.circular(14));
    final enabled = available && onTap != null;
    return MergeSemantics(
      child: PrismPress(
        key: pressKey,
        selected: selected,
        borderRadius: radius,
        onTap: enabled ? onTap : null,
        child: Semantics(
          label: semanticsLabel,
          enabled: enabled,
          button: true,
          excludeSemantics: true,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: kMinInteractiveDimension,
              minWidth: kMinInteractiveDimension,
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: background,
                borderRadius: radius,
                border: Border.all(color: border),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: progress == null ? 6 : 11,
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (icon != null) ...[
                            Icon(icon, size: 15, color: ink),
                            const SizedBox(width: 4),
                          ],
                          Text(
                            label,
                            style: Theme.of(context).textTheme.labelLarge
                                ?.copyWith(
                                  color: ink,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (progress != null)
                    Positioned(
                      left: 12,
                      right: 12,
                      bottom: 6,
                      child: NouveauProgressBar(
                        value: progress,
                        height: 3,
                        color: selected ? scheme.onPrimary : null,
                        backgroundColor: selected
                            ? scheme.onPrimary.withValues(alpha: .24)
                            : null,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
