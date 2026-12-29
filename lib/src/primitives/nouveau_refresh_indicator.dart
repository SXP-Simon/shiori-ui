import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:flutter/services.dart';

import '../theme/nouveau_theme.dart';
import 'nouveau_progress.dart';

/// Pull-to-refresh for a vertical scrollable. Flutter owns the drag gesture,
/// trigger threshold and scroll physics. Use [AlwaysScrollableScrollPhysics]
/// when short and empty lists should also accept a pull.
///
/// The region and its descendants accept F5 while focused. Screen readers
/// can invoke the same operation as a custom action. There is no global
/// keyboard handler, and focus is never requested on mount.
///
/// ```dart
/// NouveauRefreshIndicator(
///   onRefresh: reload,
///   child: ListView.builder(
///     physics: const AlwaysScrollableScrollPhysics(),
///     itemCount: items.length,
///     itemBuilder: (context, index) => Text(items[index]),
///   ),
/// )
/// ```
class NouveauRefreshIndicator extends StatefulWidget {
  const NouveauRefreshIndicator({
    super.key,
    required this.onRefresh,
    required this.child,
    this.onError,
    this.notificationPredicate = defaultScrollNotificationPredicate,
    this.triggerMode = RefreshIndicatorTriggerMode.onEdge,
    this.displacement = 40,
    this.edgeOffset = 0,
    this.semanticsLabel,
    this.semanticsValue,
    this.shortcut = const SingleActivator(
      LogicalKeyboardKey.f5,
      includeRepeats: false,
    ),
  }) : assert(displacement >= 0),
       assert(edgeOffset >= 0);

  /// Return a future that settles when the operation ends. Set to null to
  /// suspend input without replacing the scrollable or canceling an active job.
  final RefreshCallback? onRefresh;
  final Widget child;

  /// Handles thrown errors and failed futures once, while still mounted.
  /// Defaults to [FlutterError.reportError]. No server message is rendered.
  /// Handle expected failures in the host when more context is needed.
  final FutureOr<void> Function(Object error, StackTrace stack)? onError;

  /// The nearest vertical scrollable by default. For nested lists supply a
  /// predicate that selects exactly the desired viewport.
  final ScrollNotificationPredicate notificationPredicate;
  final RefreshIndicatorTriggerMode triggerMode;
  final double displacement;
  final double edgeOffset;

  /// Accessible action and indicator label. Defaults to the Material locale.
  final String? semanticsLabel;

  /// Optional localized status text announced with the indicator label. The
  /// native drag progress retains its numeric semantics value.
  final String? semanticsValue;

  /// A local shortcut. Pass null to keep keyboard handling entirely in the host.
  final ShortcutActivator? shortcut;

  @override
  NouveauRefreshIndicatorState createState() => NouveauRefreshIndicatorState();
}

/// Use a `GlobalKey<NouveauRefreshIndicatorState>` to refresh from a toolbar.
class NouveauRefreshIndicatorState extends State<NouveauRefreshIndicator> {
  final _indicator = GlobalKey<RefreshIndicatorState>();
  Completer<void>? _running;
  Completer<void>? _showing;
  bool _visible = false;
  late bool _reduced;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced = MediaQuery.disableAnimationsOf(context);
    // Only noSpinner reports a canceled drag. When switching to the native
    // spinner mid-pull, discard that preview but preserve any active request.
    if (!_reduced && _running == null) _visible = false;
  }

  /// Starts the same operation as a pull, or joins the existing request.
  ///
  /// Completes after the callback and any error handler, or when disposed.
  /// A disabled or detached region does nothing. Errors are routed through
  /// [NouveauRefreshIndicator.onError], independent of how the refresh began.
  Future<void> show() {
    final state = _indicator.currentState;
    if (!mounted || widget.onRefresh == null || state == null) {
      return Future<void>.value();
    }
    final active = _showing ?? _running;
    if (active != null) return active.future;

    // Flutter waits for the snap animation before invoking onRefresh. Its
    // future can remain pending if the subtree disappears during that snap.
    final request = _showing = Completer<void>();
    unawaited(
      state.show().then((_) {
        if (identical(_showing, request)) {
          _showing = null;
          request.complete();
        }
      }),
    );
    return request.future;
  }

  Future<void> _start() {
    if (!mounted || widget.onRefresh == null) return Future<void>.value();
    final active = _running;
    if (active != null) return active.future;
    // Install the guard before the host can re-enter from synchronous code.
    final request = _running = Completer<void>();
    _setVisible(true);
    unawaited(_execute(request, widget.onRefresh!, widget.onError));
    return request.future;
  }

  Future<void> _execute(
    Completer<void> request,
    RefreshCallback refresh,
    FutureOr<void> Function(Object, StackTrace)? report,
  ) async {
    try {
      await refresh();
    } catch (error, stack) {
      if (!mounted) return;
      if (report == null) {
        _report(error, stack);
      } else {
        try {
          await report(error, stack);
        } catch (failure, trace) {
          if (mounted) _report(failure, trace);
        }
      }
    } finally {
      if (identical(_running, request)) {
        _running = null;
        _setVisible(false);
        request.complete();
      }
    }
  }

  void _report(Object error, StackTrace stack) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stack,
        library: 'shiori_ui',
        context: ErrorDescription('while refreshing a scrollable'),
      ),
    );
  }

  void _setVisible(bool visible) {
    if (mounted && _visible != visible) setState(() => _visible = visible);
  }

  bool _accept(ScrollNotification event) {
    // Let an already-started drag settle when the parent disables refreshing.
    return mounted &&
        (widget.onRefresh != null || event is ScrollEndNotification) &&
        event.metrics.axis == Axis.vertical &&
        widget.notificationPredicate(event);
  }

  KeyEventResult _handleKey(FocusNode node, KeyEvent event) {
    if (!mounted ||
        widget.onRefresh == null ||
        widget.shortcut?.accepts(event, HardwareKeyboard.instance) != true) {
      return KeyEventResult.ignored;
    }
    unawaited(show());
    return KeyEventResult.handled;
  }

  @override
  void dispose() {
    _running?.complete();
    _running = null;
    _showing?.complete();
    _showing = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final enabled = widget.onRefresh != null;
    final action = widget.semanticsLabel?.trim().isNotEmpty == true
        ? widget.semanticsLabel!
        : MaterialLocalizations.of(context).refreshIndicatorSemanticLabel;
    final label = [
      action,
      if (widget.semanticsValue?.trim().isNotEmpty == true)
        widget.semanticsValue!,
    ].join(', ');
    final indicator = _reduced
        ? RefreshIndicator.noSpinner(
            key: _indicator,
            onRefresh: _start,
            notificationPredicate: _accept,
            triggerMode: widget.triggerMode,
            onStatusChange: (status) {
              _setVisible(
                status == RefreshIndicatorStatus.armed ||
                    status == RefreshIndicatorStatus.snap ||
                    status == RefreshIndicatorStatus.refresh,
              );
            },
            child: widget.child,
          )
        : RefreshIndicator(
            key: _indicator,
            color: colors.primary,
            backgroundColor: colors.surfaceContainerLow,
            onRefresh: _start,
            notificationPredicate: _accept,
            triggerMode: widget.triggerMode,
            displacement: widget.displacement,
            edgeOffset: widget.edgeOffset,
            semanticsLabel: label,
            child: widget.child,
          );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      customSemanticsActions: enabled && !_visible
          ? {CustomSemanticsAction(label: action): () => unawaited(show())}
          : null,
      child: Focus(
        canRequestFocus: enabled && widget.shortcut != null,
        onKeyEvent: _handleKey,
        child: Builder(
          builder: (context) => DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              border: Focus.of(context).hasPrimaryFocus
                  ? Border.all(color: context.nouveau.accentInk, width: 2)
                  : null,
            ),
            child: Stack(
              children: [
                indicator,
                if (_reduced && _visible) _staticIndicator(colors, label),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _staticIndicator(ColorScheme colors, String label) => Positioned(
    left: 0,
    right: 0,
    top: widget.edgeOffset + widget.displacement,
    child: IgnorePointer(
      child: Center(
        child: Semantics(
          liveRegion: true,
          excludeSemantics: true,
          label: label,
          child: Material(
            type: MaterialType.circle,
            color: colors.surfaceContainerLow,
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(9),
              child: NouveauSpinner(size: 22, color: colors.primary),
            ),
          ),
        ),
      ),
    ),
  );
}
