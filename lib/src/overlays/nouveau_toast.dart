import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../navigation/nouveau_adaptive_shell.dart';

/// The default icon and accent of a [NouveauToast].
enum NouveauToastTone { info, success, warning, error }

/// Where [showNouveauToast] places the message inside the safe area.
enum NouveauToastPosition {
  /// Use the bottom on pages and the top over popups or a short keyboard gap.
  auto,
  top,
  bottom,
}

/// A localized button label and the operation to perform once tapped.
typedef NouveauToastAction = ({String label, VoidCallback onTap});

/// Shows one message above the root navigator of this window.
/// Set [useRootOverlay] to false to keep it in a nested navigator or an
/// independently themed overlay. Each overlay has its own active toast.
///
/// New messages replace the current one. Repeating the same message without an
/// action restarts its timeout without repeating the entrance or announcement.
/// An action removes its toast before calling `onTap`, so it can show a result.
///
/// The default [duration] is two seconds, four for long messages, warnings and
/// errors, or five for an action. Accessible navigation allows at least nine
/// seconds. Keyboard focus on an action pauses expiration.
///
/// Calls with a blank message, an unmounted context or no overlay are ignored.
/// Use [dismissNouveauToast] for early removal and [NouveauToast] for inline use.
///
/// ```dart
/// showNouveauToast(
///   context,
///   'Removed',
///   tone: NouveauToastTone.success,
///   action: (label: 'Undo', onTap: restore),
/// );
/// ```
void showNouveauToast(
  BuildContext context,
  String message, {
  NouveauToastTone tone = NouveauToastTone.info,
  IconData? icon,
  Color? accentColor,
  NouveauToastAction? action,
  Duration? duration,
  NouveauToastPosition position = NouveauToastPosition.auto,
  bool useRootOverlay = true,
}) {
  assert(duration == null || duration > Duration.zero);
  if (!context.mounted || message.trim().isEmpty) return;
  _outsideBuild(() {
    final overlay = _findOverlay(context, useRootOverlay);
    if (overlay == null) return;
    final route = ModalRoute.of(context);
    // A sheet may call back into the page behind it.
    final overPopup = route is PopupRoute || route?.isCurrent == false;
    final spec = (
      message: message,
      tone: tone,
      icon: icon,
      accentColor: accentColor,
      action: action,
      duration: duration,
      position: position == NouveauToastPosition.auto && overPopup
          ? NouveauToastPosition.top
          : position,
    );
    final active = _active[overlay];
    if (active != null && action == null && active.spec == spec) {
      active.restart?.call();
      return;
    }
    active?.remove();
    final next = _Notice(
      overlay,
      spec,
      action == null ? null : FocusScope.of(context, createDependency: false),
    );
    _active[overlay] = next;
    overlay.insert(next.entry);
  });
}

/// Immediately removes the active toast on the chosen overlay, if any.
void dismissNouveauToast(BuildContext context, {bool useRootOverlay = true}) {
  _outsideBuild(() {
    final overlay = _findOverlay(context, useRootOverlay);
    if (overlay != null) _active[overlay]?.remove();
  });
}

OverlayState? _findOverlay(BuildContext context, bool useRootOverlay) {
  if (!context.mounted) return null;
  return Overlay.maybeOf(context, rootOverlay: useRootOverlay) ??
      Navigator.maybeOf(context, rootNavigator: useRootOverlay)?.overlay;
}

// Defer both operations together to preserve show/dismiss order during build.
void _outsideBuild(VoidCallback callback) {
  if (SchedulerBinding.instance.schedulerPhase ==
      SchedulerPhase.persistentCallbacks) {
    WidgetsBinding.instance.addPostFrameCallback((_) => callback());
  } else {
    callback();
  }
}

typedef _ToastSpec = ({
  String message,
  NouveauToastTone tone,
  IconData? icon,
  Color? accentColor,
  NouveauToastAction? action,
  Duration? duration,
  NouveauToastPosition position,
});

final _active = Expando<_Notice>('Nouveau toast');

class _Notice {
  _Notice(this.overlay, this.spec, this.focusScope);

  final OverlayState overlay;
  final _ToastSpec spec;
  final FocusScopeNode? focusScope;
  late final entry = OverlayEntry(builder: (_) => _ToastOverlay(this));
  VoidCallback? restart;

  void performAction() {
    if (!overlay.mounted || _active[overlay] != this) return;
    remove();
    spec.action!.onTap();
  }

  void remove() {
    if (_active[overlay] != this) return;
    _active[overlay] = null;
    entry.remove();
    entry.dispose();
  }
}

class _ToastOverlay extends StatefulWidget {
  const _ToastOverlay(this.notice);
  final _Notice notice;

  @override
  State<_ToastOverlay> createState() => _ToastOverlayState();
}

class _ToastOverlayState extends State<_ToastOverlay>
    with SingleTickerProviderStateMixin {
  late final _fade = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 175),
    reverseDuration: const Duration(milliseconds: 130),
  );
  Timer? _timer;
  bool? _accessible;
  bool _reduced = false;
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    // Overlay rebuilds (including navigation) must not extend the timeout.
    widget.notice.restart = _show;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final accessible = MediaQuery.accessibleNavigationOf(context);
    final reduced = accessible || MediaQuery.disableAnimationsOf(context);
    if (_accessible != accessible || _reduced != reduced) {
      _accessible = accessible;
      _reduced = reduced;
      _show();
    }
  }

  void _show() {
    _timer?.cancel();
    if (_reduced) {
      _fade.value = 1;
    } else {
      _fade.forward();
    }
    if (_focused) return;
    final spec = widget.notice.spec;
    final seconds = switch (spec.tone) {
      _ when spec.action != null => 5,
      NouveauToastTone.error || NouveauToastTone.warning => 4,
      _ => spec.message.length > 36 ? 4 : 2,
    };
    final duration = spec.duration ?? Duration(seconds: seconds);
    const readingTime = Duration(seconds: 9);
    _timer = Timer(
      _accessible! && duration < readingTime ? readingTime : duration,
      _hide,
    );
  }

  Future<void> _hide() async {
    if (!_reduced && TickerMode.of(context)) {
      try {
        await _fade.reverse().orCancel;
      } on TickerCanceled {
        return;
      }
    }
    if (mounted) widget.notice.remove();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _fade.dispose();
    widget.notice.restart = null;
    // An opaque overlay can unmount us without an explicit dismissal. Do not
    // resurrect an expired action when the covering entry is removed.
    widget.notice.remove();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final notice = widget.notice;
    final spec = notice.spec;
    final action = spec.action;
    final media = MediaQuery.of(context);
    final safe = media.viewPadding;
    final insets = media.viewInsets;
    final motion = _fade.drive(CurveTween(curve: Curves.easeOutCubic));
    Widget content = NouveauToast(
      message: spec.message,
      tone: spec.tone,
      icon: spec.icon,
      accentColor: spec.accentColor,
      action: action == null
          ? null
          : (label: action.label, onTap: notice.performAction),
    );
    if (action != null) {
      content = Focus(
        // The root overlay is outside the route's Tab traversal loop.
        parentNode: notice.focusScope,
        canRequestFocus: false,
        onFocusChange: (focused) {
          _focused = focused;
          _show();
        },
        child: content,
      );
    }
    return Positioned.fill(
      child: IgnorePointer(
        ignoring: action == null,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            math.max(safe.left, insets.left),
            math.max(safe.top, insets.top),
            math.max(safe.right, insets.right),
            math.max(safe.bottom, insets.bottom),
          ),
          child: LayoutBuilder(
            builder: (context, bounds) {
              final tight = bounds.maxHeight < 135;
              final top =
                  spec.position == NouveauToastPosition.top ||
                  (tight && spec.position == NouveauToastPosition.auto);
              final compact =
                  bounds.maxWidth < NouveauAdaptiveShell.railBreakpoint &&
                  bounds.maxHeight > 420;
              final bottom = tight
                  ? 4.0
                  : insets.bottom > 0
                  ? 12.0
                  : compact
                  ? 92.0
                  : 30.0;
              final horizontal = bounds.maxWidth < 240 ? 8.0 : 16.0;
              return Padding(
                padding: EdgeInsets.fromLTRB(
                  horizontal,
                  tight ? 5 : 18,
                  horizontal,
                  top ? 4 : bottom,
                ),
                child: Align(
                  alignment: top ? Alignment.topCenter : Alignment.bottomCenter,
                  child: FadeTransition(
                    opacity: motion,
                    child: SlideTransition(
                      position: Tween(
                        begin: Offset(0, top ? -.18 : .18),
                        end: Offset.zero,
                      ).animate(motion),
                      child: content,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// A compact live-region message with an optional action.
///
/// Place it directly in a layout for persistent feedback. The host controls
/// removal in this form. [showNouveauToast] handles positioning and expiration
/// when an overlay is preferred. The surface and text use [SnackBarThemeData].
class NouveauToast extends StatelessWidget {
  const NouveauToast({
    super.key,
    required this.message,
    this.tone = NouveauToastTone.info,
    this.icon,
    this.accentColor,
    this.action,
  });

  /// Text to announce, even when the available space requires truncation.
  final String message;

  /// Selects the default badge and border.
  final NouveauToastTone tone;

  /// Overrides the default icon for [tone].
  final IconData? icon;

  /// Overrides the badge and border color without changing the text.
  final Color? accentColor;

  /// Optional trailing button. Use a short, localized label.
  final NouveauToastAction? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final snack = theme.snackBarTheme;
    final accent =
        accentColor ??
        switch (tone) {
          NouveauToastTone.error => scheme.error,
          NouveauToastTone.warning => scheme.tertiary,
          _ => scheme.onPrimaryContainer,
        };
    final glyph =
        icon ??
        switch (tone) {
          NouveauToastTone.info => Icons.info_outline_rounded,
          NouveauToastTone.success => Icons.check_rounded,
          NouveauToastTone.warning => Icons.error_outline_rounded,
          NouveauToastTone.error => Icons.report_gmailerrorred_rounded,
        };
    final button = action;
    final vertical = button == null ? 9.0 : 3.0;
    final style = theme.textTheme.bodyMedium
        ?.copyWith(fontWeight: FontWeight.w600, color: scheme.onSurface)
        .merge(snack.contentTextStyle)
        .copyWith(height: 1.38);

    return Semantics(
      liveRegion: true,
      container: true,
      child: Material(
        type: MaterialType.transparency,
        child: Container(
          key: const ValueKey('shiori-toast-surface'),
          constraints: const BoxConstraints(minHeight: 48, maxWidth: 416),
          decoration: BoxDecoration(
            color: snack.backgroundColor ?? scheme.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: accent.withValues(alpha: dark ? .32 : .22),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: dark ? .33 : .14),
                blurRadius: 22,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          padding: EdgeInsetsDirectional.fromSTEB(
            10,
            vertical,
            button == null ? 16 : 5,
            vertical,
          ),
          child: LayoutBuilder(
            builder: (context, bounds) {
              final large =
                  MediaQuery.textScalerOf(
                    context,
                  ).scale(style?.fontSize ?? 15) >=
                  24;
              final stack =
                  button != null &&
                  bounds.maxHeight >= 130 &&
                  (large || bounds.maxWidth < 220);
              final showIcon =
                  bounds.maxWidth >= (button == null || stack ? 90 : 170) &&
                  bounds.maxHeight >= 28;
              final actionButton = button == null
                  ? null
                  : ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: stack
                            ? bounds.maxWidth
                            : math.min(114, bounds.maxWidth * .48),
                      ),
                      child: TextButton(
                        onPressed: button.onTap,
                        style: TextButton.styleFrom(
                          foregroundColor: snack.actionTextColor,
                          minimumSize: const Size(48, 48),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(button.label, maxLines: 1),
                        ),
                      ),
                    );
              final row = Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (showIcon) ...[
                    CircleAvatar(
                      backgroundColor: accent.withValues(
                        alpha: dark ? .15 : .10,
                      ),
                      radius: 14,
                      child: Icon(glyph, color: accent, size: 18),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Flexible(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        vertical: button == null ? 0 : 6,
                      ),
                      child: Text(
                        message,
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                        style: style,
                      ),
                    ),
                  ),
                  if (!stack && actionButton != null) actionButton,
                ],
              );
              if (!stack) return row;
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Flexible(child: row),
                  actionButton!,
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
