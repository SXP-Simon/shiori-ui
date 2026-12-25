import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../art/icons.dart';
import '../surfaces/glass.dart';
import '../theme/motion.dart';
import '../theme/shapes.dart';
import '../theme/theme.dart';

/// Editorial dialog surface with continuous-curvature squircle framing.
class ShioriDialog extends StatelessWidget {
  const ShioriDialog({
    super.key,
    this.title,
    this.subtitle,
    this.content,
    this.actions = const <Widget>[],
    this.icon,
    this.maxWidth = 440,
    this.padding = const EdgeInsets.all(24),
  });

  final String? title;
  final String? subtitle;
  final Widget? content;
  final List<Widget> actions;
  final ShioriIcons? icon;
  final double maxWidth;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final theme = context.shiori;
    final colors = theme.colorScheme;
    final text = theme.typography;

    return ShioriSurfaceScope(
      level: ShioriSurfaceLevel.card,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: colors.card,
            shape: ShioriShape.xl(
              side: BorderSide(
                color: colors.border.withValues(alpha: colors.isDark ? 0.85 : 0.9),
                width: 0.75,
              ),
            ),
            shadows: ShioriShadows.floating(colors),
          ),
          child: Padding(
            padding: padding,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (icon != null) ...<Widget>[
                  Align(
                    alignment: Alignment.centerLeft,
                    child: DecoratedBox(
                      decoration: ShapeDecoration(
                        color: colors.primarySoft,
                        shape: ShioriShape.md(
                          side: BorderSide(
                            color: colors.primaryLine.withValues(alpha: 0.35),
                            width: 0.75,
                          ),
                        ),
                      ),
                      child: SizedBox(
                        width: 40,
                        height: 40,
                        child: Center(
                          child: ShioriIcon(
                            icon!,
                            size: 20,
                            color: colors.primary,
                            strokeWidth: 1.8,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                if (title != null)
                  Text(
                    title!,
                    style: text.headlineSmall.copyWith(color: colors.foreground),
                  ),
                if (title != null && subtitle != null)
                  const SizedBox(height: 6),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: text.bodySmall.copyWith(
                      color: colors.mutedForeground,
                      height: 1.55,
                    ),
                  ),
                if (content != null) ...<Widget>[
                  if (title != null || subtitle != null)
                    const SizedBox(height: 16),
                  Flexible(
                    child: SingleChildScrollView(
                      child: DefaultTextStyle.merge(
                        style: text.bodyMedium.copyWith(
                          color: colors.foreground,
                        ),
                        child: content!,
                      ),
                    ),
                  ),
                ],
                if (actions.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 22),
                  Wrap(
                    alignment: WrapAlignment.end,
                    spacing: 10,
                    runSpacing: 8,
                    children: actions,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Presents a centered modal dialog with a blurred dim scrim and spring scale
/// entrance animation.
Future<T?> showShioriDialog<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  String barrierLabel = '关闭对话框',
}) {
  final isDark = context.colors.isDark;
  final reducedMotion = context.animationsDisabled;

  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: barrierLabel,
    barrierColor: const Color(0x00000000),
    transitionDuration: reducedMotion
        ? Duration.zero
        : const Duration(milliseconds: 280),
    pageBuilder: (
      BuildContext dialogContext,
      Animation<double> animation,
      Animation<double> secondaryAnimation,
    ) {
      final viewInsets = MediaQuery.maybeViewInsetsOf(dialogContext) ??
          EdgeInsets.zero;
      return SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            20 + viewInsets.bottom,
          ),
          child: Center(
            child: Builder(builder: builder),
          ),
        ),
      );
    },
    transitionBuilder: (
      BuildContext dialogContext,
      Animation<double> animation,
      Animation<double> secondaryAnimation,
      Widget child,
    ) {
      final curvedOpacity = CurvedAnimation(
        parent: animation,
        curve: ShioriEasing.standard,
        reverseCurve: ShioriEasing.standardAccelerate,
      );
      final curvedScale = CurvedAnimation(
        parent: animation,
        curve: ShioriEasing.springOut,
        reverseCurve: ShioriEasing.standardAccelerate,
      );

      return Stack(
        fit: StackFit.expand,
        children: <Widget>[
          _ShioriModalScrim(
            animation: animation,
            maxSigma: 5.0,
            maxAlpha: isDark ? 0.56 : 0.28,
          ),
          FadeTransition(
            opacity: curvedOpacity,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.94, end: 1.0).animate(curvedScale),
              child: child,
            ),
          ),
        ],
      );
    },
  );
}

class _ShioriModalScrim extends StatelessWidget {
  const _ShioriModalScrim({
    required this.animation,
    required this.maxSigma,
    required this.maxAlpha,
  });

  final Animation<double> animation;
  final double maxSigma;
  final double maxAlpha;

  @override
  Widget build(BuildContext context) {
    final glassEnabled = ShioriGlassScope.of(context);
    return Positioned.fill(
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: animation,
          builder: (BuildContext context, Widget? _) {
            final t = ShioriEasing.standard
                .transform(animation.value.clamp(0.0, 1.0))
                .clamp(0.0, 1.0);
            if (t <= 0.005) return const SizedBox.shrink();
            final scrim = ColoredBox(
              color: const Color(0xFF0A0B0E).withValues(alpha: maxAlpha * t),
            );
            if (!glassEnabled) return scrim;
            final sigma = maxSigma * t;
            return BackdropFilter(
              filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
              child: scrim,
            );
          },
        ),
      ),
    );
  }
}

/// Presents a rounded squircle bottom sheet with a grabber pill and
/// drag-down-to-dismiss gesture.
Future<T?> showShioriBottomSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  String? title,
  bool isDismissible = true,
  double? maxHeightFactor = 0.88,
}) {
  final isDark = context.colors.isDark;
  final reducedMotion = context.animationsDisabled;

  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: isDismissible,
    barrierLabel: '关闭底部面板',
    barrierColor: const Color(0x00000000),
    transitionDuration: reducedMotion
        ? Duration.zero
        : const Duration(milliseconds: 300),
    pageBuilder: (
      BuildContext sheetContext,
      Animation<double> animation,
      Animation<double> secondaryAnimation,
    ) {
      return _ShioriBottomSheetFrame(
        title: title,
        isDismissible: isDismissible,
        maxHeightFactor: (maxHeightFactor ?? 0.88).clamp(0.25, 0.98),
        builder: builder,
      );
    },
    transitionBuilder: (
      BuildContext sheetContext,
      Animation<double> animation,
      Animation<double> secondaryAnimation,
      Widget child,
    ) {
      final slide = CurvedAnimation(
        parent: animation,
        curve: ShioriEasing.emphasizedDecelerate,
        reverseCurve: ShioriEasing.standardAccelerate,
      );

      return Stack(
        fit: StackFit.expand,
        children: <Widget>[
          _ShioriModalScrim(
            animation: animation,
            maxSigma: 4.5,
            maxAlpha: isDark ? 0.54 : 0.26,
          ),
          SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 1),
              end: Offset.zero,
            ).animate(slide),
            child: Align(
              alignment: Alignment.bottomCenter,
              child: child,
            ),
          ),
        ],
      );
    },
  );
}

class _ShioriBottomSheetFrame extends StatefulWidget {
  const _ShioriBottomSheetFrame({
    required this.builder,
    required this.isDismissible,
    required this.maxHeightFactor,
    this.title,
  });

  final WidgetBuilder builder;
  final String? title;
  final bool isDismissible;
  final double maxHeightFactor;

  @override
  State<_ShioriBottomSheetFrame> createState() =>
      _ShioriBottomSheetFrameState();
}

class _ShioriBottomSheetFrameState extends State<_ShioriBottomSheetFrame>
    with SingleTickerProviderStateMixin {
  late final AnimationController _dragController;
  double _dragOffset = 0;

  @override
  void initState() {
    super.initState();
    _dragController = AnimationController.unbounded(vsync: this, value: 0.0)
      ..addListener(() {
        setState(() {
          _dragOffset = math.max(0.0, _dragController.value);
        });
      });
  }

  @override
  void dispose() {
    _dragController.dispose();
    super.dispose();
  }

  void _onDragUpdate(DragUpdateDetails details) {
    if (!widget.isDismissible) return;
    _dragController.stop();
    final next = math.max(0.0, _dragOffset + details.delta.dy);
    _dragController.value = next;
  }

  void _onDragEnd(DragEndDetails details) {
    if (!widget.isDismissible) return;
    final velocity = details.primaryVelocity ?? 0;
    if (_dragOffset > 96 || velocity > 650) {
      Navigator.of(context).maybePop();
      return;
    }
    final sim = SpringSimulation(
      ShioriSprings.snappy,
      _dragOffset,
      0.0,
      velocity,
    );
    _dragController.animateWith(sim);
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.shiori;
    final colors = theme.colorScheme;
    final text = theme.typography;
    final mediaQuery = MediaQuery.maybeOf(context);
    final screenHeight = mediaQuery?.size.height ?? 800;
    final bottomInset =
        (mediaQuery?.padding.bottom ?? 0) +
        (mediaQuery?.viewInsets.bottom ?? 0);

    return ShioriSurfaceScope(
      level: ShioriSurfaceLevel.card,
      child: Transform.translate(
        offset: Offset(0, _dragOffset),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 680,
            maxHeight: screenHeight * widget.maxHeightFactor,
          ),
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: colors.card,
              shape: ShioriShape.fromRadius(
                const BorderRadius.vertical(
                  top: Radius.circular(ShioriCorner.xxl),
                ),
                side: BorderSide(
                  color: colors.border.withValues(alpha: colors.isDark ? 0.85 : 0.9),
                  width: 0.75,
                ),
              ),
              shadows: ShioriShadows.floating(colors),
            ),
            child: ClipRSuperellipse(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(ShioriCorner.xxl),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onVerticalDragUpdate: _onDragUpdate,
                    onVerticalDragEnd: _onDragEnd,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        const SizedBox(height: 10),
                        Center(
                          child: Container(
                            width: 38,
                            height: 4,
                            decoration: ShapeDecoration(
                              color: colors.border,
                              shape: ShioriShape.pill(),
                            ),
                          ),
                        ),
                        if (widget.title != null)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(24, 14, 14, 12),
                            child: Row(
                              children: <Widget>[
                                Expanded(
                                  child: Text(
                                    widget.title!,
                                    style: text.headlineSmall.copyWith(
                                      color: colors.foreground,
                                    ),
                                  ),
                                ),
                                if (widget.isDismissible)
                                  _OverlayCloseButton(
                                    onTap: () => Navigator.of(context).maybePop(),
                                  ),
                              ],
                            ),
                          )
                        else
                          const SizedBox(height: 12),
                      ],
                    ),
                  ),
                  if (widget.title != null)
                    Container(
                      height: 0.75,
                      color: colors.border.withValues(alpha: 0.7),
                    ),
                  Flexible(
                    child: Padding(
                      padding: EdgeInsets.only(bottom: bottomInset),
                      child: Builder(builder: widget.builder),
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

/// Presents a right-side editorial drawer inspired by full-report reading views.
Future<T?> showShioriSideSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  String? title,
  String? subtitle,
  double width = 560,
  bool barrierDismissible = true,
}) {
  final isDark = context.colors.isDark;
  final reducedMotion = context.animationsDisabled;

  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: '关闭侧边抽屉',
    barrierColor: const Color(0x00000000),
    transitionDuration: reducedMotion
        ? Duration.zero
        : const Duration(milliseconds: 320),
    pageBuilder: (
      BuildContext sheetContext,
      Animation<double> animation,
      Animation<double> secondaryAnimation,
    ) {
      final theme = sheetContext.shiori;
      final colors = theme.colorScheme;
      final text = theme.typography;
      final mediaQuery = MediaQuery.maybeOf(sheetContext);
      final screenWidth = mediaQuery?.size.width ?? 1024;
      final resolvedWidth = math.min(width, screenWidth * 0.94);

      return ShioriSurfaceScope(
        level: ShioriSurfaceLevel.card,
        child: Align(
          alignment: Alignment.centerRight,
          child: SizedBox(
            width: resolvedWidth,
            height: double.infinity,
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: colors.card,
                shape: ShioriShape.fromRadius(
                  const BorderRadius.horizontal(
                    left: Radius.circular(ShioriCorner.xl),
                  ),
                  side: BorderSide(
                    color: colors.border.withValues(
                      alpha: colors.isDark ? 0.85 : 0.9,
                    ),
                    width: 0.75,
                  ),
                ),
                shadows: ShioriShadows.floating(colors),
              ),
              child: SafeArea(
                left: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 20, 16, 16),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                if (title != null)
                                  Text(
                                    title,
                                    style: text.headlineSmall.copyWith(
                                      color: colors.foreground,
                                    ),
                                  ),
                                if (title != null && subtitle != null)
                                  const SizedBox(height: 4),
                                if (subtitle != null)
                                  Text(
                                    subtitle,
                                    style: text.bodySmall.copyWith(
                                      color: colors.mutedForeground,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          _OverlayCloseButton(
                            onTap: () => Navigator.of(sheetContext).maybePop(),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      height: 0.75,
                      color: colors.border.withValues(alpha: 0.78),
                    ),
                    Expanded(
                      child: Builder(builder: builder),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    },
    transitionBuilder: (
      BuildContext sheetContext,
      Animation<double> animation,
      Animation<double> secondaryAnimation,
      Widget child,
    ) {
      final slide = CurvedAnimation(
        parent: animation,
        curve: ShioriEasing.emphasizedDecelerate,
        reverseCurve: ShioriEasing.standardAccelerate,
      );

      return Stack(
        fit: StackFit.expand,
        children: <Widget>[
          _ShioriModalScrim(
            animation: animation,
            maxSigma: 4.5,
            maxAlpha: isDark ? 0.56 : 0.28,
          ),
          SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(1, 0),
              end: Offset.zero,
            ).animate(slide),
            child: child,
          ),
        ],
      );
    },
  );
}

class _OverlayCloseButton extends StatefulWidget {
  const _OverlayCloseButton({required this.onTap});

  final VoidCallback onTap;

  @override
  State<_OverlayCloseButton> createState() => _OverlayCloseButtonState();
}

class _OverlayCloseButtonState extends State<_OverlayCloseButton> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      button: true,
      label: '关闭',
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowHoverHighlight: (bool value) => setState(() => _hovered = value),
        onShowFocusHighlight: (bool value) => setState(() => _focused = value),
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (ActivateIntent intent) {
              widget.onTap();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: context.motionDuration(const Duration(milliseconds: 150)),
            curve: ShioriEasing.standard,
            width: 34,
            height: 34,
            decoration: ShapeDecoration(
              color: _hovered || _focused
                  ? colors.muted
                  : const Color(0x00000000),
              shape: ShioriShape.sm(
                side: _focused
                    ? BorderSide(color: colors.ring, width: 1.5)
                    : BorderSide.none,
              ),
            ),
            child: Center(
              child: ShioriIcon(
                ShioriIcons.close,
                size: 16,
                color: _hovered ? colors.foreground : colors.mutedForeground,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Action descriptor for [ShioriPopoverButton] menus.
@immutable
class ShioriPopoverItem {
  const ShioriPopoverItem({
    required this.label,
    this.icon,
    this.shortcut,
    this.destructive = false,
    this.enabled = true,
    this.onSelected,
  });

  final String label;
  final ShioriIcons? icon;
  final String? shortcut;
  final bool destructive;
  final bool enabled;
  final VoidCallback? onSelected;
}

/// Anchored popover button rendering a crisp triangular caret pointing directly
/// at the trigger anchor via [OverlayEntry].
class ShioriPopoverButton extends StatefulWidget {
  const ShioriPopoverButton({
    super.key,
    this.child,
    this.anchorBuilder,
    this.items = const <ShioriPopoverItem>[],
    this.menuWidth = 220,
    this.menuBuilder,
    this.alignEnd = false,
  }) : assert(
         child != null || anchorBuilder != null,
         'Either child or anchorBuilder must be provided.',
       );

  final Widget? child;
  final Widget Function(BuildContext context, bool isOpen, VoidCallback toggle)?
  anchorBuilder;
  final List<ShioriPopoverItem> items;
  final double menuWidth;
  final Widget Function(BuildContext context, VoidCallback close)? menuBuilder;
  final bool alignEnd;

  @override
  State<ShioriPopoverButton> createState() => _ShioriPopoverButtonState();
}

class _ShioriPopoverButtonState extends State<ShioriPopoverButton>
    with SingleTickerProviderStateMixin {
  final GlobalKey _anchorKey = GlobalKey();
  late final AnimationController _controller;
  OverlayEntry? _entry;
  bool _isOpen = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 190),
      reverseDuration: const Duration(milliseconds: 130),
    );
  }

  @override
  void dispose() {
    _removeEntry();
    _controller.dispose();
    super.dispose();
  }

  void _toggle() {
    if (_isOpen) {
      _close();
    } else {
      _open();
    }
  }

  void _open() {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    final anchorBox =
        _anchorKey.currentContext?.findRenderObject() as RenderBox?;
    if (overlay == null || anchorBox == null || !anchorBox.hasSize) return;

    final overlayBox = overlay.context.findRenderObject() as RenderBox?;
    if (overlayBox == null || !overlayBox.hasSize) return;

    final topLeft = anchorBox.localToGlobal(Offset.zero, ancestor: overlayBox);
    final anchorRect = topLeft & anchorBox.size;
    final viewportSize = overlayBox.size;

    _removeEntry();
    setState(() => _isOpen = true);

    final theme = context.shiori;
    final reducedMotion = context.animationsDisabled;

    _entry = OverlayEntry(
      builder: (BuildContext overlayContext) {
        return _ShioriCaretPopupOverlay(
          anchorRect: anchorRect,
          viewportSize: viewportSize,
          menuWidth: widget.menuWidth,
          alignEnd: widget.alignEnd,
          animation: _controller,
          theme: theme,
          items: widget.items,
          menuBuilder: widget.menuBuilder,
          onClose: _close,
        );
      },
    );
    overlay.insert(_entry!);

    if (reducedMotion) {
      _controller.value = 1.0;
    } else {
      _controller.forward(from: 0.0);
    }
  }

  Future<void> _close() async {
    if (!_isOpen) return;
    final reducedMotion = mounted && context.animationsDisabled;
    if (reducedMotion) {
      _controller.value = 0.0;
    } else {
      await _controller.reverse();
    }
    _removeEntry();
    if (mounted) {
      setState(() => _isOpen = false);
    }
  }

  void _removeEntry() {
    final entry = _entry;
    _entry = null;
    if (entry != null && entry.mounted) {
      entry.remove();
    }
  }

  @override
  Widget build(BuildContext context) {
    final anchor = widget.anchorBuilder != null
        ? widget.anchorBuilder!(context, _isOpen, _toggle)
        : MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _toggle,
              child: widget.child,
            ),
          );

    return KeyedSubtree(
      key: _anchorKey,
      child: anchor,
    );
  }
}

class _ShioriCaretPopupOverlay extends StatelessWidget {
  const _ShioriCaretPopupOverlay({
    required this.anchorRect,
    required this.viewportSize,
    required this.menuWidth,
    required this.alignEnd,
    required this.animation,
    required this.theme,
    required this.items,
    required this.onClose,
    this.menuBuilder,
  });

  final Rect anchorRect;
  final Size viewportSize;
  final double menuWidth;
  final bool alignEnd;
  final Animation<double> animation;
  final ShioriThemeData theme;
  final List<ShioriPopoverItem> items;
  final Widget Function(BuildContext context, VoidCallback close)? menuBuilder;
  final VoidCallback onClose;

  static const double _caretHeight = 7.0;
  static const double _caretWidth = 14.0;
  static const double _gap = 4.0;
  static const double _screenMargin = 12.0;

  @override
  Widget build(BuildContext context) {
    final colors = theme.colorScheme;
    final effectiveWidth = math.min(
      menuWidth,
      viewportSize.width - _screenMargin * 2,
    );

    final estimatedHeight = menuBuilder != null
        ? 220.0
        : (items.length * 40.0 + 16.0);
    final spaceBelow = viewportSize.height - anchorRect.bottom - _screenMargin;
    final showAbove = spaceBelow < estimatedHeight &&
        anchorRect.top > spaceBelow;

    final preferredLeft = alignEnd
        ? anchorRect.right - effectiveWidth
        : anchorRect.center.dx - effectiveWidth / 2;
    final left = preferredLeft
        .clamp(
          _screenMargin,
          math.max(
            _screenMargin,
            viewportSize.width - effectiveWidth - _screenMargin,
          ),
        )
        .toDouble();
    final caretCenterX = (anchorRect.center.dx - left)
        .clamp(
          20.0,
          math.max(20.0, effectiveWidth - 20.0),
        )
        .toDouble();
    final originAlignmentX = (caretCenterX / effectiveWidth) * 2 - 1;

    final curvedFade = CurvedAnimation(
      parent: animation,
      curve: ShioriEasing.standard,
      reverseCurve: ShioriEasing.standardAccelerate,
    );
    final curvedScale = CurvedAnimation(
      parent: animation,
      curve: ShioriEasing.emphasizedDecelerate,
      reverseCurve: ShioriEasing.standardAccelerate,
    );

    final menuBody = ShioriTheme(
      data: theme,
      child: ShioriSurfaceScope(
        level: ShioriSurfaceLevel.card,
        child: SizedBox(
          width: effectiveWidth,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (!showAbove)
                SizedBox(
                  height: _caretHeight,
                  child: CustomPaint(
                    painter: _CaretPainter(
                      centerX: caretCenterX,
                      width: _caretWidth,
                      height: _caretHeight,
                      fillColor: colors.card,
                      borderColor: colors.border.withValues(
                        alpha: colors.isDark ? 0.85 : 0.9,
                      ),
                      pointsUp: true,
                    ),
                  ),
                ),
              DecoratedBox(
                decoration: ShapeDecoration(
                  color: colors.card,
                  shape: ShioriShape.lg(
                    side: BorderSide(
                      color: colors.border.withValues(
                        alpha: colors.isDark ? 0.85 : 0.9,
                      ),
                      width: 0.75,
                    ),
                  ),
                  shadows: ShioriShadows.floating(colors),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: menuBuilder != null
                      ? menuBuilder!(context, onClose)
                      : Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            for (final item in items)
                              _ShioriPopoverMenuRow(
                                item: item,
                                onActivate: () {
                                  onClose();
                                  item.onSelected?.call();
                                },
                              ),
                          ],
                        ),
                ),
              ),
              if (showAbove)
                SizedBox(
                  height: _caretHeight,
                  child: CustomPaint(
                    painter: _CaretPainter(
                      centerX: caretCenterX,
                      width: _caretWidth,
                      height: _caretHeight,
                      fillColor: colors.card,
                      borderColor: colors.border.withValues(
                        alpha: colors.isDark ? 0.85 : 0.9,
                      ),
                      pointsUp: false,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );

    return Shortcuts(
      shortcuts: const <ShortcutActivator, Intent>{
        SingleActivator(LogicalKeyboardKey.escape): DismissIntent(),
      },
      child: Actions(
        actions: <Type, Action<Intent>>{
          DismissIntent: CallbackAction<DismissIntent>(
            onInvoke: (DismissIntent intent) {
              onClose();
              return null;
            },
          ),
        },
        child: Focus(
          autofocus: true,
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: onClose,
              ),
              Positioned(
                left: left,
                top: showAbove ? null : anchorRect.bottom + _gap,
                bottom: showAbove
                    ? viewportSize.height - anchorRect.top + _gap
                    : null,
                child: FadeTransition(
                  opacity: curvedFade,
                  child: ScaleTransition(
                    alignment: Alignment(
                      originAlignmentX,
                      showAbove ? 1.0 : -1.0,
                    ),
                    scale: Tween<double>(begin: 0.94, end: 1.0)
                        .animate(curvedScale),
                    child: menuBody,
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

class _CaretPainter extends CustomPainter {
  const _CaretPainter({
    required this.centerX,
    required this.width,
    required this.height,
    required this.fillColor,
    required this.borderColor,
    required this.pointsUp,
  });

  final double centerX;
  final double width;
  final double height;
  final Color fillColor;
  final Color borderColor;
  final bool pointsUp;

  @override
  void paint(Canvas canvas, Size size) {
    final half = width / 2;
    final path = Path();
    if (pointsUp) {
      path.moveTo(centerX - half, height + 1.0);
      path.lineTo(centerX, 0.5);
      path.lineTo(centerX + half, height + 1.0);
    } else {
      path.moveTo(centerX - half, -1.0);
      path.lineTo(centerX, height - 0.5);
      path.lineTo(centerX + half, -1.0);
    }

    canvas.drawPath(
      path,
      Paint()
        ..color = fillColor
        ..style = PaintingStyle.fill,
    );

    final edgePath = Path();
    if (pointsUp) {
      edgePath.moveTo(centerX - half, height);
      edgePath.lineTo(centerX, 0.5);
      edgePath.lineTo(centerX + half, height);
    } else {
      edgePath.moveTo(centerX - half, 0.0);
      edgePath.lineTo(centerX, height - 0.5);
      edgePath.lineTo(centerX + half, 0.0);
    }
    canvas.drawPath(
      edgePath,
      Paint()
        ..color = borderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.75
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _CaretPainter oldDelegate) =>
      centerX != oldDelegate.centerX ||
      fillColor != oldDelegate.fillColor ||
      borderColor != oldDelegate.borderColor ||
      pointsUp != oldDelegate.pointsUp;
}

class _ShioriPopoverMenuRow extends StatefulWidget {
  const _ShioriPopoverMenuRow({
    required this.item,
    required this.onActivate,
  });

  final ShioriPopoverItem item;
  final VoidCallback onActivate;

  @override
  State<_ShioriPopoverMenuRow> createState() => _ShioriPopoverMenuRowState();
}

class _ShioriPopoverMenuRowState extends State<_ShioriPopoverMenuRow> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final theme = context.shiori;
    final colors = theme.colorScheme;
    final text = theme.typography;
    final item = widget.item;

    final fgColor = !item.enabled
        ? colors.faintForeground
        : (item.destructive ? colors.destructive : colors.foreground);
    final bgColor = (item.enabled && (_hovered || _focused))
        ? (item.destructive ? colors.destructiveSoft : colors.muted)
        : const Color(0x00000000);

    return Semantics(
      button: true,
      enabled: item.enabled,
      label: item.label,
      child: FocusableActionDetector(
        enabled: item.enabled,
        mouseCursor: item.enabled
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        onShowHoverHighlight: (bool value) => setState(() => _hovered = value),
        onShowFocusHighlight: (bool value) => setState(() => _focused = value),
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (ActivateIntent intent) {
              if (item.enabled) widget.onActivate();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: item.enabled ? widget.onActivate : null,
          child: AnimatedContainer(
            duration: context.motionDuration(const Duration(milliseconds: 120)),
            curve: ShioriEasing.standard,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: ShapeDecoration(
              color: bgColor,
              shape: ShioriShape.sm(),
            ),
            child: Row(
              children: <Widget>[
                if (item.icon != null) ...<Widget>[
                  ShioriIcon(
                    item.icon!,
                    size: 15,
                    color: item.enabled
                        ? (item.destructive
                              ? colors.destructive
                              : colors.mutedForeground)
                        : colors.faintForeground,
                  ),
                  const SizedBox(width: 9),
                ],
                Expanded(
                  child: Text(
                    item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.labelLarge.copyWith(
                      color: fgColor,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                if (item.shortcut != null) ...<Widget>[
                  const SizedBox(width: 10),
                  Text(
                    item.shortcut!,
                    style: text.monoSmall.copyWith(
                      color: colors.faintForeground,
                      fontSize: 11,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Sleek floating editorial tooltip pill triggered on hover or long-press.
class ShioriTooltip extends StatefulWidget {
  const ShioriTooltip({
    super.key,
    required this.message,
    required this.child,
    this.waitDuration = const Duration(milliseconds: 350),
    this.preferBelow = true,
  });

  final String message;
  final Widget child;
  final Duration waitDuration;
  final bool preferBelow;

  @override
  State<ShioriTooltip> createState() => _ShioriTooltipState();
}

class _ShioriTooltipState extends State<ShioriTooltip>
    with SingleTickerProviderStateMixin {
  final GlobalKey _anchorKey = GlobalKey();
  late final AnimationController _controller;
  Timer? _waitTimer;
  Timer? _autoHideTimer;
  OverlayEntry? _entry;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 140),
      reverseDuration: const Duration(milliseconds: 100),
    );
  }

  @override
  void dispose() {
    _waitTimer?.cancel();
    _autoHideTimer?.cancel();
    _removeEntry();
    _controller.dispose();
    super.dispose();
  }

  void _scheduleShow() {
    _waitTimer?.cancel();
    _autoHideTimer?.cancel();
    if (widget.message.isEmpty) return;
    _waitTimer = Timer(widget.waitDuration, _show);
  }

  void _show({bool autoHide = false}) {
    if (!mounted) return;
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    final box = _anchorKey.currentContext?.findRenderObject() as RenderBox?;
    if (overlay == null || box == null || !box.hasSize) return;
    final overlayBox = overlay.context.findRenderObject() as RenderBox?;
    if (overlayBox == null || !overlayBox.hasSize) return;

    final topLeft = box.localToGlobal(Offset.zero, ancestor: overlayBox);
    final anchorRect = topLeft & box.size;
    final viewportSize = overlayBox.size;
    final theme = context.shiori;
    final colors = theme.colorScheme;
    final text = theme.typography;

    final showBelow = widget.preferBelow
        ? (viewportSize.height - anchorRect.bottom > 48)
        : (anchorRect.top <= 48);

    _removeEntry();
    _entry = OverlayEntry(
      builder: (BuildContext context) {
        final top = showBelow ? anchorRect.bottom + 8 : null;
        final bottom = showBelow
            ? null
            : viewportSize.height - anchorRect.top + 8;
        final centeredLeft = (anchorRect.center.dx - 160)
            .clamp(
              10.0,
              math.max(10.0, viewportSize.width - 330),
            )
            .toDouble();

        return Positioned(
          left: centeredLeft,
          top: top,
          bottom: bottom,
          width: math.min(320.0, viewportSize.width - 20),
          child: IgnorePointer(
            child: Align(
              alignment: showBelow
                  ? Alignment.topCenter
                  : Alignment.bottomCenter,
              child: FadeTransition(
                opacity: CurvedAnimation(
                  parent: _controller,
                  curve: ShioriEasing.standard,
                ),
                child: ScaleTransition(
                  scale: Tween<double>(begin: 0.94, end: 1.0).animate(
                    CurvedAnimation(
                      parent: _controller,
                      curve: ShioriEasing.emphasizedDecelerate,
                    ),
                  ),
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      color: colors.isDark ? colors.inset : colors.foreground,
                      shape: ShioriShape.sm(
                        side: BorderSide(
                          color: colors.isDark
                              ? colors.border
                              : const Color(0x00000000),
                          width: 0.75,
                        ),
                      ),
                      shadows: ShioriShadows.panel(colors),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      child: Text(
                        widget.message,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: text.labelMedium.copyWith(
                          color: colors.isDark
                              ? colors.foreground
                              : colors.background,
                          fontSize: 12,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );

    overlay.insert(_entry!);
    if (context.animationsDisabled) {
      _controller.value = 1.0;
    } else {
      _controller.forward(from: 0.0);
    }

    if (autoHide) {
      _autoHideTimer = Timer(const Duration(milliseconds: 1800), _hide);
    }
  }

  Future<void> _hide() async {
    _waitTimer?.cancel();
    _autoHideTimer?.cancel();
    if (_entry == null) return;
    final reducedMotion = mounted && context.animationsDisabled;
    if (reducedMotion) {
      _controller.value = 0.0;
    } else {
      await _controller.reverse();
    }
    _removeEntry();
  }

  void _removeEntry() {
    final entry = _entry;
    _entry = null;
    if (entry != null && entry.mounted) {
      entry.remove();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      tooltip: widget.message,
      child: MouseRegion(
        onEnter: (_) => _scheduleShow(),
        onExit: (_) => _hide(),
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onLongPress: () => _show(autoHide: true),
          child: KeyedSubtree(
            key: _anchorKey,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
