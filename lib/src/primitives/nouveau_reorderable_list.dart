import 'package:flutter/material.dart';

import '../navigation/nouveau_actions.dart';
import '../theme/nouveau_labels.dart';
import '../theme/nouveau_metrics.dart';
import '../theme/nouveau_theme.dart';
import 'nouveau_button.dart';
import 'nouveau_feedback_controls.dart';

/// A vertical, controlled list with drag handles, keyboard buttons and
/// Flutter's localized screen reader actions for reordering.
///
/// Each [itemBuilder] result needs a stable key based on the item's identity,
/// never its current position. Use [NouveauReorderableRow] for the built-in
/// controls. A custom row can provide its own [ReorderableDragStartListener].
/// Disable custom handles when [onMove] is null or there are fewer than two
/// items, just as the built-in row does.
///
/// Both indices delivered to [onMove] are zero based. The destination is
/// already adjusted for removal, including moves to the end of the list.
///
/// ```dart
/// NouveauReorderableList(
///   itemCount: tracks.length,
///   onMove: (from, to) => setState(() {
///     tracks.insert(to, tracks.removeAt(from));
///   }),
///   itemBuilder: (context, index) => NouveauReorderableRow(
///     key: ValueKey(tracks[index].id),
///     title: tracks[index].title,
///   ),
/// )
/// ```
class NouveauReorderableList extends StatefulWidget {
  const NouveauReorderableList({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    required this.onMove,
    this.title,
    this.description,
    this.errorText,
    this.header,
    this.controller,
    this.physics,
    this.padding = const EdgeInsets.fromLTRB(16, 8, 16, 32),
    this.shrinkWrap = false,
  }) : assert(itemCount >= 0);

  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;

  /// Update the order synchronously. A second input in the same frame is
  /// ignored to avoid applying stale indices. Passing null disables dragging,
  /// arrows and reorder semantics while leaving the contents scrollable.
  final ReorderCallback? onMove;

  /// Optional introductory text, outside the sortable items.
  final String? title;
  final String? description;

  /// A localized message announced when the host reports a failure.
  final String? errorText;

  /// Optional custom content before the text and the list.
  final Widget? header;

  /// Optional caller-owned scroll controller, retained while moves are disabled.
  final ScrollController? controller;
  final ScrollPhysics? physics;
  final EdgeInsetsGeometry padding;
  final bool shrinkWrap;

  @override
  State<NouveauReorderableList> createState() => _NouveauReorderableListState();
}

class _NouveauReorderableListState extends State<NouveauReorderableList> {
  final _scrollKey = PageStorageKey(Object());
  bool _awaitingFrame = false;
  ({Key key, int to, bool up})? _restoreFocus;

  bool get _enabled => widget.onMove != null && widget.itemCount > 1;

  void _move(int from, int to, {Key? focusedItem}) {
    if (!mounted ||
        !_enabled ||
        _awaitingFrame ||
        from == to ||
        from < 0 ||
        to < 0 ||
        from >= widget.itemCount ||
        to >= widget.itemCount) {
      return;
    }
    _awaitingFrame = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _awaitingFrame = false;
      _restoreFocus = null;
    });
    // Also release the guard if the host rejects the request without rebuilding.
    WidgetsBinding.instance.ensureVisualUpdate();
    // Flutter recreates moved rows, including their focus nodes. Restore the
    // same action on the same item only if the host accepts this move.
    if (focusedItem != null) {
      _restoreFocus = (key: focusedItem, to: to, up: to < from);
    }
    widget.onMove!(from, to);
  }

  Widget _item(BuildContext context, int index) {
    final child = widget.itemBuilder(context, index);
    final key = child.key;
    if (key == null) {
      throw FlutterError(
        'NouveauReorderableList requires a stable key on each item. '
        'Use a ValueKey based on the item ID, including at index $index.',
      );
    }
    final request = _restoreFocus;
    // Keep this scope inside each item so it travels with the drag overlay.
    return _ReorderSlot(
      key: _SlotKey(key),
      index: index,
      count: widget.itemCount,
      focusUp: request != null && request.key == key && request.to == index
          ? index > 0 && (request.up || index == widget.itemCount - 1)
          : null,
      onMove: !_enabled
          ? null
          : (to, focused) {
              if (context.mounted) {
                _move(index, to, focusedItem: focused ? key : null);
              }
            },
      child: child,
    );
  }

  Widget? _header(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = context.nouveau.scheme;
    final title = widget.title;
    final description = widget.description;
    final error = widget.errorText;
    if (title == null && description == null && error == null) {
      return widget.header;
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.header != null) widget.header!,
          if (title != null)
            Semantics(
              header: true,
              child: Text(title, style: text.titleMedium),
            ),
          if (description != null) ...[
            if (title != null) const SizedBox(height: 4),
            Text(
              description,
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
          if (error != null) ...[
            const SizedBox(height: 10),
            Semantics(
              liveRegion: true,
              child: Text(
                error,
                style: text.bodySmall?.copyWith(color: scheme.error),
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final header = _header(context);
    if (!_enabled) {
      // A no-op onReorder would still advertise native custom actions.
      final offset = header == null ? 0 : 1;
      return ListView.builder(
        key: _scrollKey,
        controller: widget.controller,
        physics: widget.physics,
        shrinkWrap: widget.shrinkWrap,
        padding: widget.padding,
        itemCount: widget.itemCount + offset,
        itemBuilder: (context, index) =>
            index < offset ? header! : _item(context, index - offset),
      );
    }
    return ReorderableListView.builder(
      key: _scrollKey,
      scrollController: widget.controller,
      physics: widget.physics,
      shrinkWrap: widget.shrinkWrap,
      padding: widget.padding.resolve(Directionality.of(context)),
      header: header,
      itemCount: widget.itemCount,
      itemBuilder: _item,
      buildDefaultDragHandles: false,
      proxyDecorator: MediaQuery.disableAnimationsOf(context)
          ? (child, index, animation) =>
                Material(type: MaterialType.transparency, child: child)
          : null,
      // Flutter 3.40 lacks onReorderItem. The old callback supplies an
      // insertion gap before the source has been removed.
      // ignore: deprecated_member_use
      onReorder: (from, gap) => _move(from, gap > from ? gap - 1 : gap),
    );
  }
}

class _SlotKey extends ValueKey<Key> {
  const _SlotKey(super.value);
}

class _ReorderSlot extends InheritedWidget {
  const _ReorderSlot({
    required super.key,
    required this.index,
    required this.count,
    required this.focusUp,
    required this.onMove,
    required super.child,
  });

  final int index;
  final int count;
  final bool? focusUp;
  final void Function(int to, bool focused)? onMove;

  @override
  bool updateShouldNotify(_ReorderSlot oldWidget) =>
      index != oldWidget.index ||
      count != oldWidget.count ||
      focusUp != oldWidget.focusUp ||
      onMove != oldWidget.onMove;
}

/// A numbered, optionally highlighted entry in [NouveauReorderableList].
///
/// The enclosing list provides the current index and move permissions. The
/// drag handle stays separate from the arrows for touch and mouse input.
/// Tab to an arrow and press Enter or Space to move the item by one position.
class NouveauReorderableRow extends StatefulWidget {
  const NouveauReorderableRow({
    required super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.highlighted = false,
    this.moveUpLabel,
    this.moveDownLabel,
    this.dragLabel,
  });

  final String title;
  final String? subtitle;

  /// An optional portrait, icon or preview, constrained to 56 logical pixels
  /// in width. Large images should provide their own display height.
  final Widget? leading;
  final bool highlighted;

  /// Localized tooltips. Arrow defaults include the item's title.
  final String? moveUpLabel;
  final String? moveDownLabel;
  final String? dragLabel;

  @override
  State<NouveauReorderableRow> createState() => _NouveauReorderableRowState();
}

class _NouveauReorderableRowState extends State<NouveauReorderableRow> {
  final _arrowsKey = GlobalKey();
  final _up = FocusNode();
  final _down = FocusNode();

  @override
  void dispose() {
    _up.dispose();
    _down.dispose();
    super.dispose();
  }

  Widget _arrow(_ReorderSlot slot, {required bool up}) {
    final target = slot.index + (up ? -1 : 1);
    final focused = up ? _up : _down;
    final title = widget.title;
    final move = slot.onMove;
    return NouveauIconButton(
      size: NouveauControlSize.regular,
      tooltip: up
          ? widget.moveUpLabel ??
                context.nouveauText('上移 $title', 'Move $title up')
          : widget.moveDownLabel ??
                context.nouveauText('下移 $title', 'Move $title down'),
      focusNode: focused,
      autofocus: slot.focusUp == up,
      icon: Icon(
        up
            ? Icons.keyboard_arrow_up_rounded
            : Icons.keyboard_arrow_down_rounded,
      ),
      onPressed: move != null && target >= 0 && target < slot.count
          ? () {
              if (mounted) move(target, focused.hasFocus);
            }
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final slot = context.dependOnInheritedWidgetOfExactType<_ReorderSlot>();
    if (slot == null) {
      throw FlutterError(
        'Place NouveauReorderableRow inside a NouveauReorderableList.',
      );
    }
    final text = Theme.of(context).textTheme;
    final scheme = context.nouveau.scheme;
    final enabled = slot.onMove != null;
    final subtitle = widget.subtitle;
    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '#${slot.index + 1}${subtitle == null || subtitle.isEmpty ? '' : ' · $subtitle'}',
          style: text.labelSmall?.copyWith(color: scheme.primary),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        Text(
          widget.title,
          style: text.titleSmall,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
    final arrows = Wrap(
      key: _arrowsKey,
      children: [_arrow(slot, up: true), _arrow(slot, up: false)],
    );
    final handle = ReorderableDragStartListener(
      index: slot.index,
      enabled: enabled,
      child: MouseRegion(
        cursor: enabled ? SystemMouseCursors.grab : SystemMouseCursors.basic,
        child: NouveauTooltip(
          message: enabled
              ? widget.dragLabel ??
                    context.nouveauText('拖动排序', 'Drag to reorder')
              : '',
          child: SizedBox(
            width: kMinInteractiveDimension,
            height: 56,
            child: Icon(
              Icons.drag_indicator_rounded,
              color: enabled
                  ? scheme.onSurfaceVariant
                  : Theme.of(context).disabledColor,
            ),
          ),
        ),
      ),
    );
    final leading = widget.leading;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: NouveauContentPanel(
        padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 6, 10),
        highlighted: widget.highlighted,
        child: LayoutBuilder(
          builder: (context, box) {
            final narrow = box.maxWidth < 220;
            final compact =
                box.maxWidth < 305 ||
                MediaQuery.textScalerOf(context).scale(14) > 20;
            final portrait = leading == null
                ? null
                : ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 56),
                    child: leading,
                  );
            final stackPortrait = portrait != null && box.maxWidth < 140;
            final content = Row(
              children: [
                if (portrait != null && !stackPortrait) ...[
                  portrait,
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [info, if (compact && !narrow) arrows],
                  ),
                ),
                if (!compact) arrows,
                if (!narrow) handle,
              ],
            );
            if (!narrow) return content;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (stackPortrait) portrait,
                content,
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [arrows, handle],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
