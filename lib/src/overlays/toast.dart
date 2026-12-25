import 'dart:async';

import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';

import '../art/icons.dart';
import '../surfaces/glass.dart';
import '../theme/motion.dart';
import '../theme/shapes.dart';
import '../theme/theme.dart';

/// Semantic tone for floating [ShioriToast] notifications.
enum ShioriToastTone {
  success,
  info,
  warning,
  error,
  neutral,
}

class _ToastRequest {
  const _ToastRequest({
    required this.id,
    required this.message,
    required this.tone,
    required this.duration,
    this.icon,
  });

  final int id;
  final String message;
  final ShioriIcons? icon;
  final ShioriToastTone tone;
  final Duration duration;
}

class _ShioriToastHostScope extends InheritedWidget {
  const _ShioriToastHostScope({
    required this.state,
    required super.child,
  });

  final ShioriToastHostState state;

  static ShioriToastHostState? maybeOf(BuildContext context) => context
      .getInheritedWidgetOfExactType<_ShioriToastHostScope>()
      ?.state;

  @override
  bool updateShouldNotify(_ShioriToastHostScope oldWidget) =>
      state != oldWidget.state;
}

/// Hosts floating bottom-center frosted pill toasts above application content.
///
/// Typically installed once inside [ShioriApp]. Calling [ShioriToast.show]
/// outside a [ShioriToastHost] gracefully falls back to the nearest [Overlay].
class ShioriToastHost extends StatefulWidget {
  const ShioriToastHost({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  State<ShioriToastHost> createState() => ShioriToastHostState();
}

class ShioriToastHostState extends State<ShioriToastHost> {
  final ValueNotifier<_ToastRequest?> _current =
      ValueNotifier<_ToastRequest?>(null);
  int _nextId = 0;

  void show({
    required String message,
    ShioriIcons? icon,
    ShioriToastTone tone = ShioriToastTone.success,
    Duration duration = const Duration(milliseconds: 2400),
  }) {
    _nextId += 1;
    _current.value = _ToastRequest(
      id: _nextId,
      message: message,
      icon: icon,
      tone: tone,
      duration: duration,
    );
  }

  void dismiss() {
    _current.value = null;
  }

  @override
  void dispose() {
    _current.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _ShioriToastHostScope(
      state: this,
      child: Stack(
        fit: StackFit.passthrough,
        children: <Widget>[
          widget.child,
          _HostedToastSlot(
            requestListenable: _current,
            onDismiss: dismiss,
          ),
        ],
      ),
    );
  }
}

/// Imperative API for displaying transient editorial pill notifications.
abstract final class ShioriToast {
  static final Expando<_OverlayToastController> _fallbackControllers =
      Expando<_OverlayToastController>('ShioriToastFallback');

  /// Displays a floating bottom-center frosted pill toast.
  static void show(
    BuildContext context, {
    required String message,
    ShioriIcons? icon,
    ShioriToastTone tone = ShioriToastTone.success,
    Duration duration = const Duration(milliseconds: 2400),
  }) {
    final host = _ShioriToastHostScope.maybeOf(context);
    if (host != null) {
      host.show(
        message: message,
        icon: icon,
        tone: tone,
        duration: duration,
      );
      return;
    }

    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;

    var controller = _fallbackControllers[overlay];
    if (controller == null) {
      controller = _OverlayToastController(overlay);
      _fallbackControllers[overlay] = controller;
    }
    controller.show(
      _ToastRequest(
        id: controller.nextId(),
        message: message,
        icon: icon,
        tone: tone,
        duration: duration,
      ),
    );
  }

  /// Dismisses any currently visible toast in the nearest host or overlay.
  static void dismiss(BuildContext context) {
    final host = _ShioriToastHostScope.maybeOf(context);
    if (host != null) {
      host.dismiss();
      return;
    }
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;
    _fallbackControllers[overlay]?.dismiss();
  }
}

class _OverlayToastController {
  _OverlayToastController(this._overlay);

  final OverlayState _overlay;
  OverlayEntry? _entry;
  final ValueNotifier<_ToastRequest?> _request =
      ValueNotifier<_ToastRequest?>(null);
  int _counter = 0;

  int nextId() => ++_counter;

  void show(_ToastRequest request) {
    _request.value = request;
    if (_entry == null || !_entry!.mounted) {
      late final OverlayEntry entry;
      entry = OverlayEntry(
        builder: (BuildContext context) => _HostedToastSlot(
          requestListenable: _request,
          onDismiss: dismiss,
          onExitComplete: () {
            if (_request.value == null && identical(_entry, entry)) {
              if (entry.mounted) {
                entry.remove();
              }
              _entry = null;
            }
          },
        ),
      );
      _entry = entry;
      _overlay.insert(entry);
    }
  }

  void dismiss() {
    _request.value = null;
  }
}

class _HostedToastSlot extends StatefulWidget {
  const _HostedToastSlot({
    required this.requestListenable,
    required this.onDismiss,
    this.onExitComplete,
  });

  final ValueNotifier<_ToastRequest?> requestListenable;
  final VoidCallback onDismiss;
  final VoidCallback? onExitComplete;

  @override
  State<_HostedToastSlot> createState() => _HostedToastSlotState();
}

class _HostedToastSlotState extends State<_HostedToastSlot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Timer? _autoDismissTimer;
  _ToastRequest? _rendered;
  bool _isExiting = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController.unbounded(vsync: this, value: 0.0);
    widget.requestListenable.addListener(_onRequestChanged);
    final initial = widget.requestListenable.value;
    if (initial != null) {
      _present(initial);
    }
  }

  @override
  void didUpdateWidget(covariant _HostedToastSlot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.requestListenable != widget.requestListenable) {
      oldWidget.requestListenable.removeListener(_onRequestChanged);
      widget.requestListenable.addListener(_onRequestChanged);
    }
  }

  @override
  void dispose() {
    _autoDismissTimer?.cancel();
    widget.requestListenable.removeListener(_onRequestChanged);
    _controller.dispose();
    super.dispose();
  }

  void _onRequestChanged() {
    final next = widget.requestListenable.value;
    if (next == null) {
      _hide();
    } else {
      _present(next);
    }
  }

  void _present(_ToastRequest request) {
    _autoDismissTimer?.cancel();
    setState(() {
      _rendered = request;
      _isExiting = false;
    });

    final reducedMotion = mounted && context.animationsDisabled;
    if (reducedMotion) {
      _controller.value = 1.0;
    } else {
      final start = _controller.value.clamp(0.0, 1.0);
      final sim = SpringSimulation(ShioriSprings.snappy, start, 1.0, 0.0);
      _controller.animateWith(sim);
    }

    _autoDismissTimer = Timer(request.duration, () {
      if (!mounted) return;
      if (widget.requestListenable.value?.id == request.id) {
        widget.onDismiss();
      }
    });
  }

  Future<void> _hide() async {
    _autoDismissTimer?.cancel();
    if (_rendered == null || _isExiting) return;
    _isExiting = true;

    final exitDuration = mounted
        ? context.motionDuration(const Duration(milliseconds: 180))
        : Duration.zero;
    if (exitDuration == Duration.zero) {
      _controller.value = 0.0;
    } else {
      await _controller.animateTo(
        0.0,
        duration: exitDuration,
        curve: ShioriEasing.standardAccelerate,
      );
    }

    if (!mounted) return;
    if (widget.requestListenable.value == null) {
      setState(() {
        _rendered = null;
        _isExiting = false;
      });
      widget.onExitComplete?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final request = _rendered;
    if (request == null) {
      return const SizedBox.shrink();
    }

    final mediaQuery = MediaQuery.maybeOf(context);
    final bottomInset =
        (mediaQuery?.padding.bottom ?? 0) +
        (mediaQuery?.viewInsets.bottom ?? 0) +
        24;

    return Positioned(
      left: 20,
      right: 20,
      bottom: bottomInset,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (BuildContext context, Widget? child) {
            final t = _controller.value;
            final opacity = t.clamp(0.0, 1.0);
            final scale = 0.95 + 0.05 * t;
            final slideY = (1.0 - t) * 18.0;
            return IgnorePointer(
              ignoring: _isExiting || opacity < 0.1,
              child: Opacity(
                opacity: opacity,
                child: Transform.translate(
                  offset: Offset(0, slideY),
                  child: Transform.scale(
                    scale: scale,
                    child: child,
                  ),
                ),
              ),
            );
          },
          child: _ShioriToastPill(
            request: request,
            onDismiss: widget.onDismiss,
          ),
        ),
      ),
    );
  }
}

class _ShioriToastPill extends StatelessWidget {
  const _ShioriToastPill({
    required this.request,
    required this.onDismiss,
  });

  final _ToastRequest request;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final theme = context.shiori;
    final colors = theme.colorScheme;
    final text = theme.typography;

    final (Color accent, Color softBg, ShioriIcons defaultIcon) =
        switch (request.tone) {
      ShioriToastTone.success => (
        colors.success,
        colors.successSoft,
        ShioriIcons.check,
      ),
      ShioriToastTone.info => (
        colors.info,
        colors.infoSoft,
        ShioriIcons.info,
      ),
      ShioriToastTone.warning => (
        colors.warning,
        colors.warningSoft,
        ShioriIcons.warning,
      ),
      ShioriToastTone.error => (
        colors.destructive,
        colors.destructiveSoft,
        ShioriIcons.shieldAlert,
      ),
      ShioriToastTone.neutral => (
        colors.foreground,
        colors.muted,
        ShioriIcons.sparkle,
      ),
    };

    return Semantics(
      liveRegion: true,
      button: true,
      label: request.message,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: onDismiss,
            child: ShioriGlassSurface(
              borderRadius: ShioriRadius.full,
              blur: 16,
              opacity: colors.isDark ? 0.88 : 0.94,
              tintColor: colors.card,
              showRim: true,
              showShadow: true,
              padding: const EdgeInsets.fromLTRB(10, 8, 16, 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  DecoratedBox(
                    decoration: ShapeDecoration(
                      color: softBg,
                      shape: ShioriShape.pill(
                        side: BorderSide(
                          color: accent.withValues(
                            alpha: colors.isDark ? 0.34 : 0.22,
                          ),
                          width: 0.75,
                        ),
                      ),
                    ),
                    child: SizedBox(
                      width: 22,
                      height: 22,
                      child: Center(
                        child: ShioriIcon(
                          request.icon ?? defaultIcon,
                          size: 13,
                          color: accent,
                          strokeWidth: 2.0,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      request.message,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.labelLarge.copyWith(
                        color: colors.foreground,
                        fontWeight: FontWeight.w500,
                        height: 1.35,
                      ),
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
