import 'package:flutter/material.dart';

/// A preview dialog with a dismiss command and a single export action.
///
/// Pass a scalable widget such as a NouveauShareCard as [child]. Its image
/// capture boundary stays separate from the buttons. The host owns dismissal,
/// encoding, saving or sending, and sets [busy] while the action is in flight.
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
  });

  final Widget child;
  final String dismissLabel;
  final VoidCallback onDismiss;
  final String actionLabel;
  final IconData actionIcon;

  /// Null disables the action even while idle.
  final VoidCallback? onAction;

  /// Replaces the icon with a progress indicator and disables [onAction].
  final bool busy;

  @override
  Widget build(BuildContext context) {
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
              Flexible(child: child),
              // Keep both actions reachable even when the window is shorter
              // than two rows of scaled labels.
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: bounds.maxHeight * .75),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                  child: OverflowBar(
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
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
