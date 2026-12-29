import 'package:flutter/material.dart';

import '../primitives/nouveau_button.dart';
import '../theme/nouveau_labels.dart';

/// Opens a custom dialog on the selected navigator. Keeps native barrier,
/// focus traversal and restoration labels while honoring reduced motion.
Future<T?> showNouveauDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  String? barrierLabel,
  bool useRootNavigator = true,
  bool useSafeArea = true,
  bool? requestFocus,
  RouteSettings? routeSettings,
}) => showDialog<T>(
  context: context,
  builder: builder,
  barrierDismissible: barrierDismissible,
  barrierLabel: barrierLabel,
  useRootNavigator: useRootNavigator,
  useSafeArea: useSafeArea,
  requestFocus: requestFocus,
  routeSettings: routeSettings,
  animationStyle: MediaQuery.disableAnimationsOf(context)
      ? AnimationStyle.noAnimation
      : null,
);

/// A themed dialog with scrollable content, bounded desktop width and actions
/// that wrap when the system text size increases. [content] should have an
/// intrinsic width, as for [AlertDialog]. Give lazy views explicit bounds.
class NouveauDialog extends StatelessWidget {
  const NouveauDialog({
    super.key,
    required this.title,
    required this.content,
    this.actions = const [],
    this.icon,
    this.semanticLabel,
    this.maxWidth = 480,
  }) : assert(maxWidth > 0);

  final Widget title;
  final Widget content;
  final List<Widget> actions;
  final Widget? icon;
  final String? semanticLabel;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      semanticLabel: semanticLabel,
      scrollable: true,
      constraints: BoxConstraints(
        minWidth: maxWidth.clamp(0, 280),
        maxWidth: maxWidth,
      ),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      titlePadding: EdgeInsets.fromLTRB(20, icon == null ? 20 : 8, 16, 8),
      contentPadding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      actionsPadding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
      actionsOverflowButtonSpacing: 6,
      icon: icon,
      title: title,
      content: content,
      actions: actions,
    );
  }
}

/// Ask before a change. Barrier taps, Escape and the back gesture return false.
/// Pass either [message] for ordinary copy or [content] for a custom comparison.
Future<bool> showNouveauConfirmation({
  required BuildContext context,
  required String title,
  required String confirmLabel,
  String? message,
  Widget? content,
  String? cancelLabel,
  IconData? icon,
  bool destructive = false,
  bool useRootNavigator = true,
  RouteSettings? routeSettings,
}) async {
  assert(
    (message != null) != (content != null),
    'Provide exactly one of message and content.',
  );
  final result = await showNouveauDialog<bool>(
    context: context,
    useRootNavigator: useRootNavigator,
    routeSettings: routeSettings,
    builder: (dialog) {
      final scheme = Theme.of(dialog).colorScheme;
      return NouveauDialog(
        title: Text(title),
        icon: icon == null
            ? null
            : Icon(icon, color: destructive ? scheme.error : scheme.primary),
        content: content ?? Text(message!),
        actions: [
          NouveauButton(
            variant: NouveauButtonVariant.text,
            onPressed: () => Navigator.pop(dialog, false),
            label: Text(cancelLabel ?? dialog.nouveauText('取消', 'Cancel')),
          ),
          NouveauButton(
            destructive: destructive,
            onPressed: () => Navigator.pop(dialog, true),
            label: Text(confirmLabel),
          ),
        ],
      );
    },
  );
  return result == true;
}

/// Present a longer explanation with one acknowledgement action.
Future<void> showNouveauMessage({
  required BuildContext context,
  required String title,
  required String message,
  String? actionLabel,
  IconData? icon,
}) => showNouveauDialog<void>(
  context: context,
  builder: (dialog) => NouveauDialog(
    title: Text(title),
    content: Text(message),
    icon: icon == null ? null : Icon(icon),
    actions: [
      NouveauButton(
        variant: NouveauButtonVariant.text,
        onPressed: () => Navigator.pop(dialog),
        label: Text(actionLabel ?? dialog.nouveauText('知道了', 'Got it')),
      ),
    ],
  ),
);
