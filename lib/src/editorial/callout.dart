import 'package:flutter/widgets.dart';

import '../art/icons.dart';
import '../surfaces/press_surface.dart';
import '../surfaces/surface.dart';
import '../theme/motion.dart';
import '../theme/palette.dart';
import '../theme/shapes.dart';
import '../theme/theme.dart';

/// Semantic classification for editorial callout blocks, inspired by
/// HelianNuits literary blog admonitions.
enum ShioriCalloutType { note, tip, important, warning, caution }

/// Tinted editorial callout block featuring a crisp 3px left accent bar,
/// semantic icon, uppercase header label, body prose or custom child, and
/// smooth collapse/expand animation when [collapsible] is enabled.
class ShioriCallout extends StatefulWidget {
  const ShioriCallout({
    super.key,
    this.type = ShioriCalloutType.note,
    this.title,
    this.child,
    this.body,
    this.collapsible = false,
    this.initiallyExpanded = true,
    this.icon,
  });

  /// Semantic variant controlling accent hue, tinted paper wash, and default
  /// icon/title.
  final ShioriCalloutType type;

  /// Optional override for the header label.
  final String? title;

  /// Custom body content rendered below the header.
  final Widget? child;

  /// Convenience plain-text body rendered in calm reading typography.
  final String? body;

  /// Enables tapping the header to smoothly expand or collapse the content.
  final bool collapsible;

  /// Initial expansion state when [collapsible] is true.
  final bool initiallyExpanded;

  /// Optional override for the leading semantic icon.
  final ShioriIcons? icon;

  @override
  State<ShioriCallout> createState() => _ShioriCalloutState();
}

class _ShioriCalloutState extends State<ShioriCallout>
    with SingleTickerProviderStateMixin {
  late bool _expanded;
  late final AnimationController _controller;
  late final CurvedAnimation _sizeCurve;
  late final CurvedAnimation _fadeCurve;

  @override
  void initState() {
    super.initState();
    _expanded = !widget.collapsible || widget.initiallyExpanded;
    _controller = AnimationController(
      vsync: this,
      value: _expanded ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 240),
    );
    _sizeCurve = CurvedAnimation(
      parent: _controller,
      curve: ShioriEasing.standard,
      reverseCurve: ShioriEasing.standardAccelerate,
    );
    _fadeCurve = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.15, 1.0, curve: Curves.easeOut),
      reverseCurve: const Interval(0.0, 0.7, curve: Curves.easeIn),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _controller.duration = context.motionDuration(
      const Duration(milliseconds: 240),
    );
  }

  @override
  void didUpdateWidget(ShioriCallout oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.collapsible && !_expanded) {
      _expanded = true;
      _controller.value = 1.0;
    }
  }

  @override
  void dispose() {
    _sizeCurve.dispose();
    _fadeCurve.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _toggle() {
    if (!widget.collapsible) return;
    setState(() {
      _expanded = !_expanded;
    });
    if (context.animationsDisabled) {
      _controller.value = _expanded ? 1.0 : 0.0;
    } else if (_expanded) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.shioriText;
    final style = _resolveStyle(widget.type, colors);
    final label = (widget.title ?? style.defaultTitle).trim();
    final hasBodyText = widget.body != null && widget.body!.isNotEmpty;
    final hasBody = hasBodyText || widget.child != null;
    final chevronDuration = context.motionDuration(
      const Duration(milliseconds: 220),
    );

    final headerContent = Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        ShioriIcon(
          widget.icon ?? style.defaultIcon,
          size: 16,
          color: style.accent,
          strokeWidth: 1.9,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: text.labelSmall.copyWith(
              color: style.accent,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.15,
              height: 1.2,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (widget.collapsible && hasBody) ...<Widget>[
          const SizedBox(width: 8),
          AnimatedRotation(
            turns: _expanded ? 0.5 : 0.0,
            duration: chevronDuration,
            curve: ShioriEasing.standard,
            child: ShioriIcon(
              ShioriIcons.chevronDown,
              size: 16,
              color: style.accent.withValues(alpha: 0.8),
              strokeWidth: 1.8,
            ),
          ),
        ],
      ],
    );

    final header = widget.collapsible && hasBody
        ? ShioriPressSurface(
            onPressed: _toggle,
            look: ShioriPressLook.subtle,
            scaleOnPress: false,
            borderRadius: ShioriRadius.xs,
            padding: const EdgeInsets.fromLTRB(16, 12, 14, 12),
            semanticLabel: label,
            child: headerContent,
          )
        : Padding(
            padding: EdgeInsets.fromLTRB(16, 13, 16, hasBody ? 6 : 13),
            child: headerContent,
          );

    final bodyContent = hasBody
        ? Padding(
            padding: EdgeInsets.fromLTRB(
              16,
              widget.collapsible ? 2 : 0,
              16,
              14,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (hasBodyText)
                  Text(
                    widget.body!,
                    style: text.bodyMedium.copyWith(
                      color: colors.foreground.withValues(alpha: 0.9),
                      height: 1.62,
                    ),
                  ),
                if (hasBodyText && widget.child != null)
                  const SizedBox(height: 8),
                if (widget.child != null) widget.child!,
              ],
            ),
          )
        : const SizedBox.shrink();

    return Semantics(
      container: true,
      expanded: widget.collapsible ? _expanded : null,
      child: ShioriSurface(
        borderRadius: ShioriRadius.md,
        color: style.background,
        borderColor: style.accent.withValues(alpha: colors.isDark ? 0.28 : 0.2),
        showTopHighlight: false,
        showBorder: true,
        clip: true,
        child: Stack(
          children: <Widget>[
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              width: 3,
              child: ColoredBox(color: style.accent),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                header,
                if (hasBody)
                  widget.collapsible
                      ? SizeTransition(
                          sizeFactor: _sizeCurve,
                          alignment: AlignmentDirectional.topStart,
                          child: FadeTransition(
                            opacity: _fadeCurve,
                            child: bodyContent,
                          ),
                        )
                      : bodyContent,
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CalloutStyle {
  const _CalloutStyle({
    required this.accent,
    required this.background,
    required this.defaultIcon,
    required this.defaultTitle,
  });

  final Color accent;
  final Color background;
  final ShioriIcons defaultIcon;
  final String defaultTitle;
}

_CalloutStyle _resolveStyle(ShioriCalloutType type, ShioriColorScheme colors) {
  switch (type) {
    case ShioriCalloutType.note:
      return _CalloutStyle(
        accent: colors.info,
        background: colors.infoSoft,
        defaultIcon: ShioriIcons.info,
        defaultTitle: 'NOTE',
      );
    case ShioriCalloutType.tip:
      return _CalloutStyle(
        accent: colors.success,
        background: colors.successSoft,
        defaultIcon: ShioriIcons.bulb,
        defaultTitle: 'TIP',
      );
    case ShioriCalloutType.important:
      final accent = colors.isDark
          ? const Color(0xFFC4B0F7)
          : const Color(0xFF6B4BA8);
      final background =
          Color.lerp(colors.card, accent, colors.isDark ? 0.14 : 0.08) ??
          colors.secondarySoft;
      return _CalloutStyle(
        accent: accent,
        background: background,
        defaultIcon: ShioriIcons.sparkle,
        defaultTitle: 'IMPORTANT',
      );
    case ShioriCalloutType.warning:
      return _CalloutStyle(
        accent: colors.warning,
        background: colors.warningSoft,
        defaultIcon: ShioriIcons.warning,
        defaultTitle: 'WARNING',
      );
    case ShioriCalloutType.caution:
      return _CalloutStyle(
        accent: colors.destructive,
        background: colors.destructiveSoft,
        defaultIcon: ShioriIcons.shieldAlert,
        defaultTitle: 'CAUTION',
      );
  }
}
