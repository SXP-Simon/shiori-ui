import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/nouveau_theme.dart';

/// A single press target for touch, mouse, keyboard and assistive technology.
class PrismPress extends StatefulWidget {
  const PrismPress({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.scaleDown = 0.975,
    this.borderRadius,
    this.selected,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double scaleDown;
  final BorderRadius? borderRadius;
  final bool? selected;

  @override
  State<PrismPress> createState() => _PrismPressState();
}

class _PrismPressState extends State<PrismPress> {
  bool _pressed = false;
  bool _focused = false;
  bool _hovered = false;

  @override
  void didUpdateWidget(PrismPress oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Removing the last gesture handler can synchronously cancel a pending
    // tap while GestureDetector rebuilds. Reset it before onTapCancel runs.
    if (widget.onTap == null && widget.onLongPress == null) _pressed = false;
  }

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final disableMotion = MediaQuery.disableAnimationsOf(context);
    final enabled = widget.onTap != null || widget.onLongPress != null;
    final selectable = widget.selected != null;
    final radius = widget.borderRadius;
    final canHover = enabled && widget.selected == false;
    final hoverTint = canHover && _hovered ? context.nouveau.accentFill : null;

    return Semantics(
      // Keep selection, availability and activation in one accessible node.
      // Disabled choices have no gesture recognizer to separate siblings.
      container: selectable && !enabled,
      button: enabled || selectable,
      enabled: selectable ? enabled : null,
      selected: widget.selected,
      child: FocusableActionDetector(
        enabled: enabled,
        mouseCursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
        onShowFocusHighlight: (show) => setState(() => _focused = show),
        onShowHoverHighlight: widget.selected == null
            ? null
            : (show) => setState(() => _hovered = show),
        shortcuts: const {
          SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
          SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
        },
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              (widget.onTap ?? widget.onLongPress)?.call();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          onLongPress: widget.onLongPress,
          onTapDown: enabled ? (_) => _setPressed(true) : null,
          onTapUp: enabled ? (_) => _setPressed(false) : null,
          onTapCancel: enabled ? () => _setPressed(false) : null,
          child: AnimatedScale(
            scale: enabled && !disableMotion && _pressed ? widget.scaleDown : 1,
            duration: disableMotion
                ? Duration.zero
                : const Duration(milliseconds: 140),
            curve: NouveauMotion.curve,
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                color: hoverTint?.withValues(alpha: hoverTint.a * 0.45),
                borderRadius: radius ?? BorderRadius.circular(14),
                border: _focused && enabled
                    ? Border.all(color: context.nouveau.accentInk, width: 2)
                    : null,
              ),
              child: radius == null
                  ? widget.child
                  : ClipRRect(borderRadius: radius, child: widget.child),
            ),
          ),
        ),
      ),
    );
  }
}
