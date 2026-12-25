import 'dart:ui' show ImageFilter;

import 'package:flutter/widgets.dart';

import '../glyphs/glyphs_barrel.dart';
import '../theme/theme_barrel.dart';

/// Semantic botanical tone for [ShioriToast] and [ShioriBanner].
enum ShioriFeedbackVariant {
  /// Calm wisteria informational note.
  info,

  /// Verdant sage botanical confirmation.
  success,

  /// Warm amber sap caution notice.
  warning,

  /// Berry rose alert or error notice.
  error,

  /// Celebratory antique-gold illuminated highlight.
  gilded,
}

@immutable
class _FeedbackStyle {
  const _FeedbackStyle({
    required this.accent,
    required this.wash,
    required this.border,
    required this.glyph,
  });

  final Color accent;
  final Color wash;
  final Color border;
  final ShioriGlyph glyph;

  static _FeedbackStyle resolve(
    ShioriColorScheme colors,
    ShioriFeedbackVariant variant,
  ) {
    return switch (variant) {
      ShioriFeedbackVariant.info => _FeedbackStyle(
        accent: colors.wisteria,
        wash: colors.wisteriaContainer,
        border: colors.wisteria.withValues(alpha: colors.isDark ? 0.36 : 0.28),
        glyph: ShioriGlyphs.infoMedallion,
      ),
      ShioriFeedbackVariant.success => _FeedbackStyle(
        accent: colors.success,
        wash: colors.leafContainer,
        border: colors.success.withValues(alpha: colors.isDark ? 0.36 : 0.28),
        glyph: ShioriGlyphs.sproutCheck,
      ),
      ShioriFeedbackVariant.warning => _FeedbackStyle(
        accent: colors.warning,
        wash: colors.goldContainer,
        border: colors.warning.withValues(alpha: colors.isDark ? 0.38 : 0.30),
        glyph: ShioriGlyphs.warningThorn,
      ),
      ShioriFeedbackVariant.error => _FeedbackStyle(
        accent: colors.error,
        wash: colors.errorContainer,
        border: colors.error.withValues(alpha: colors.isDark ? 0.40 : 0.30),
        glyph: ShioriGlyphs.warningThorn,
      ),
      ShioriFeedbackVariant.gilded => _FeedbackStyle(
        accent: colors.primary,
        wash: colors.primaryContainer,
        border: colors.primary.withValues(alpha: colors.isDark ? 0.40 : 0.32),
        glyph: ShioriGlyphs.sparkleDew,
      ),
    };
  }
}

/// Optional scope configuring alignment and edge padding for [ShioriToast].
class ShioriToastScope extends InheritedWidget {
  /// Creates a toast placement scope for descendant calls to [ShioriToast.show].
  const ShioriToastScope({
    super.key,
    this.alignment = Alignment.bottomCenter,
    this.padding = const EdgeInsets.fromLTRB(20.0, 20.0, 20.0, 28.0),
    this.maxWidth = 440.0,
    required super.child,
  });

  /// Screen anchor alignment for floating ribbon toasts.
  final AlignmentGeometry alignment;

  /// Outer safe margin separating toasts from viewport edges.
  final EdgeInsetsGeometry padding;

  /// Maximum logical width of each ribbon toast.
  final double maxWidth;

  /// Reads the enclosing [ShioriToastScope], if present.
  static ShioriToastScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<ShioriToastScope>();
  }

  @override
  bool updateShouldNotify(ShioriToastScope oldWidget) {
    return oldWidget.alignment != alignment ||
        oldWidget.padding != padding ||
        oldWidget.maxWidth != maxWidth;
  }
}

class _ToastItemRecord {
  _ToastItemRecord({
    required this.id,
    required this.theme,
    required this.l10n,
    required this.title,
    required this.message,
    required this.variant,
    required this.duration,
    required this.glyph,
    required this.maxWidth,
    required this.onTap,
  });

  final Object id;
  final ShioriThemeData theme;
  final ShioriLocalizations l10n;
  final String title;
  final String? message;
  final ShioriFeedbackVariant variant;
  final Duration duration;
  final ShioriGlyph? glyph;
  final double maxWidth;
  final VoidCallback? onTap;
  VoidCallback? dismiss;
}

class _ToastOverlayHost {
  _ToastOverlayHost(this.overlay);

  final OverlayState overlay;
  final ValueNotifier<List<_ToastItemRecord>> items =
      ValueNotifier<List<_ToastItemRecord>>(const <_ToastItemRecord>[]);
  OverlayEntry? _entry;
  AlignmentGeometry _alignment = Alignment.bottomCenter;
  EdgeInsetsGeometry _padding = const EdgeInsets.fromLTRB(
    20.0,
    20.0,
    20.0,
    28.0,
  );

  void show({
    required _ToastItemRecord record,
    required AlignmentGeometry alignment,
    required EdgeInsetsGeometry padding,
  }) {
    _alignment = alignment;
    _padding = padding;

    final List<_ToastItemRecord> current = List<_ToastItemRecord>.of(
      items.value,
    );
    while (current.length >= 3) {
      final _ToastItemRecord oldest = current.removeAt(0);
      oldest.dismiss?.call();
    }
    current.add(record);
    items.value = current;

    if (_entry == null || !_entry!.mounted) {
      _entry = OverlayEntry(
        builder: (BuildContext overlayContext) {
          return ValueListenableBuilder<List<_ToastItemRecord>>(
            valueListenable: items,
            builder: (BuildContext context, List<_ToastItemRecord> list, _) {
              if (list.isEmpty) {
                return const SizedBox.shrink();
              }
              final bool alignTop =
                  _alignment
                      .resolve(
                        Directionality.maybeOf(context) ?? TextDirection.ltr,
                      )
                      .y <
                  0.0;
              final List<_ToastItemRecord> ordered = alignTop
                  ? list.reversed.toList()
                  : list;

              return SafeArea(
                child: Padding(
                  padding: _padding,
                  child: Align(
                    alignment: _alignment,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: <Widget>[
                        for (int i = 0; i < ordered.length; i++) ...<Widget>[
                          if (i > 0) const SizedBox(height: 10.0),
                          ShioriTheme(
                            key: ValueKey<Object>(ordered[i].id),
                            data: ordered[i].theme,
                            child: ShioriLocalizationsScope(
                              localizations: ordered[i].l10n,
                              child: _ShioriToastCard(
                                title: ordered[i].title,
                                message: ordered[i].message,
                                variant: ordered[i].variant,
                                duration: ordered[i].duration,
                                glyph: ordered[i].glyph,
                                maxWidth: ordered[i].maxWidth,
                                onTap: ordered[i].onTap,
                                onRegisterDismiss: (VoidCallback fn) {
                                  ordered[i].dismiss = fn;
                                },
                                onDismissed: () => remove(ordered[i]),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      );
      overlay.insert(_entry!);
    } else {
      _entry!.markNeedsBuild();
    }
  }

  void remove(_ToastItemRecord record) {
    final List<_ToastItemRecord> current = List<_ToastItemRecord>.of(
      items.value,
    );
    if (!current.remove(record)) {
      return;
    }
    items.value = current;
    if (current.isEmpty && _entry != null) {
      final OverlayEntry entry = _entry!;
      _entry = null;
      if (entry.mounted) {
        entry.remove();
      }
    }
  }
}

/// Floating Art Nouveau ribbon toast overlay API.
///
/// Uses `Overlay.maybeOf(context, rootOverlay: true)` directly, optionally
/// respecting an enclosing [ShioriToastScope] for custom alignment and width.
abstract final class ShioriToast {
  static final Expando<_ToastOverlayHost> _hosts = Expando<_ToastOverlayHost>(
    'shiori_toast_hosts',
  );

  static _ToastOverlayHost _hostFor(OverlayState overlay) {
    return _hosts[overlay] ??= _ToastOverlayHost(overlay);
  }

  /// Displays a floating parchment ribbon toast with a blossom seal and an
  /// animated shrinking golden vine progress filament along its bottom edge.
  static void show(
    BuildContext context, {
    required String title,
    String? message,
    ShioriFeedbackVariant variant = ShioriFeedbackVariant.info,
    Duration duration = const Duration(seconds: 4),
    ShioriGlyph? glyph,
    VoidCallback? onTap,
  }) {
    final OverlayState? overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) {
      return;
    }

    final ShioriThemeData theme = ShioriTheme.of(context);
    final ShioriLocalizations l10n = ShioriLocalizations.of(context);
    final ShioriToastScope? scope = ShioriToastScope.maybeOf(context);
    final AlignmentGeometry alignment =
        scope?.alignment ?? Alignment.bottomCenter;
    final EdgeInsetsGeometry padding =
        scope?.padding ?? const EdgeInsets.fromLTRB(20.0, 20.0, 20.0, 28.0);
    final double maxWidth = scope?.maxWidth ?? 440.0;

    final _ToastItemRecord record = _ToastItemRecord(
      id: Object(),
      theme: theme,
      l10n: l10n,
      title: title,
      message: message,
      variant: variant,
      duration: duration,
      glyph: glyph,
      maxWidth: maxWidth,
      onTap: onTap,
    );
    _hostFor(
      overlay,
    ).show(record: record, alignment: alignment, padding: padding);
  }
}

class _ShioriToastCard extends StatefulWidget {
  const _ShioriToastCard({
    required this.title,
    required this.message,
    required this.variant,
    required this.duration,
    required this.glyph,
    required this.maxWidth,
    required this.onTap,
    required this.onRegisterDismiss,
    required this.onDismissed,
  });

  final String title;
  final String? message;
  final ShioriFeedbackVariant variant;
  final Duration duration;
  final ShioriGlyph? glyph;
  final double maxWidth;
  final VoidCallback? onTap;
  final ValueChanged<VoidCallback> onRegisterDismiss;
  final VoidCallback onDismissed;

  @override
  State<_ShioriToastCard> createState() => _ShioriToastCardState();
}

class _ShioriToastCardState extends State<_ShioriToastCard>
    with TickerProviderStateMixin {
  late final AnimationController _entranceController;
  late final AnimationController _progressController;
  bool _hasStarted = false;
  bool _isDismissing = false;
  bool _hovered = false;

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 340),
      reverseDuration: const Duration(milliseconds: 220),
    );
    _progressController = AnimationController(
      vsync: this,
      duration: widget.duration > Duration.zero
          ? widget.duration
          : const Duration(seconds: 4),
    )..addStatusListener(_handleProgressStatus);
    widget.onRegisterDismiss(_dismiss);
  }

  void _handleProgressStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && !_isDismissing) {
      _dismiss();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_hasStarted) {
      return;
    }
    _hasStarted = true;
    final bool reduceMotion =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduceMotion) {
      _entranceController.value = 1.0;
    } else {
      _entranceController.forward(from: 0.0);
    }
    if (widget.duration > Duration.zero && !reduceMotion) {
      _progressController.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _progressController.removeStatusListener(_handleProgressStatus);
    _progressController.dispose();
    _entranceController.dispose();
    super.dispose();
  }

  void _dismiss() {
    if (_isDismissing) {
      return;
    }
    _isDismissing = true;
    _progressController.stop();

    if (!mounted) {
      widget.onDismissed();
      return;
    }
    final bool reduceMotion =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduceMotion) {
      widget.onDismissed();
      return;
    }
    _entranceController.reverse().whenComplete(() {
      widget.onDismissed();
    });
  }

  void _handleHoverChanged(bool hovered) {
    if (_hovered == hovered || _isDismissing) {
      return;
    }
    _hovered = hovered;
    if (widget.duration <= Duration.zero) {
      return;
    }
    final bool reduceMotion =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduceMotion) {
      return;
    }
    if (hovered) {
      _progressController.stop();
    } else {
      _progressController.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    final ShioriThemeData theme = ShioriTheme.of(context);
    final ShioriColorScheme colors = theme.colorScheme;
    final ShioriTypography typography = theme.typography;
    final ShioriLocalizations l10n = ShioriLocalizations.of(context);
    final _FeedbackStyle style = _FeedbackStyle.resolve(colors, widget.variant);
    const BorderRadius radius = BorderRadius.all(Radius.circular(16.0));

    final Widget leadingIndicator = widget.glyph != null
        ? ShioriGlyphIcon(
            widget.glyph!,
            size: 18.0,
            color: style.accent,
            accentColor: style.accent.withValues(alpha: 0.72),
            stamenColor: style.accent,
          )
        : Container(
            width: 8.0,
            height: 8.0,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: style.accent,
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: style.accent.withValues(
                    alpha: colors.isDark ? 0.42 : 0.28,
                  ),
                  blurRadius: 6.0,
                ),
              ],
            ),
          );

    final Widget card = Semantics(
      liveRegion: true,
      container: true,
      child: MouseRegion(
        onEnter: (_) => _handleHoverChanged(true),
        onExit: (_) => _handleHoverChanged(false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap == null
              ? null
              : () {
                  widget.onTap?.call();
                  _dismiss();
                },
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: widget.maxWidth),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: radius,
                boxShadow: ShioriShadows.floatingConservatory(colors),
              ),
              child: ClipRRect(
                borderRadius: radius,
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 16.0, sigmaY: 16.0),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.surfaceElevated.withValues(
                        alpha: colors.isDark ? 0.88 : 0.92,
                      ),
                      borderRadius: radius,
                      border: Border.all(color: colors.borderGold, width: 1.0),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            16.0,
                            13.0,
                            12.0,
                            13.0,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: <Widget>[
                              leadingIndicator,
                              const SizedBox(width: 12.0),
                              Expanded(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      widget.title,
                                      style: typography.title.copyWith(
                                        fontSize: 15.0,
                                        height: 1.28,
                                        color: colors.ink,
                                      ),
                                    ),
                                    if (widget.message != null) ...<Widget>[
                                      const SizedBox(height: 2.0),
                                      Text(
                                        widget.message!,
                                        style: typography.bodySm.copyWith(
                                          fontFamily: shioriEditorialFontFamily,
                                          fontFamilyFallback:
                                              shioriEditorialFallback,
                                          fontSize: 13.5,
                                          height: 1.42,
                                          color: colors.inkMuted,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8.0),
                              _OverlayDismissButton(
                                label: l10n.close,
                                colors: colors,
                                size: 28.0,
                                onPressed: _dismiss,
                              ),
                            ],
                          ),
                        ),
                        // Razor-thin 2px straight countdown bar along the bottom.
                        SizedBox(
                          height: 2.0,
                          child: ColoredBox(
                            color: style.accent.withValues(alpha: 0.12),
                            child: AnimatedBuilder(
                              animation: _progressController,
                              builder: (BuildContext context, _) {
                                final double remaining =
                                    widget.duration > Duration.zero
                                    ? (1.0 - _progressController.value).clamp(
                                        0.0,
                                        1.0,
                                      )
                                    : 1.0;
                                return Align(
                                  alignment: AlignmentDirectional.centerStart,
                                  child: FractionallySizedBox(
                                    widthFactor: remaining,
                                    heightFactor: 1.0,
                                    child: ColoredBox(color: style.accent),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    return AnimatedBuilder(
      animation: _entranceController,
      builder: (BuildContext context, Widget? child) {
        final double t = ShioriMotion.unfurlCurve.transform(
          _entranceController.value.clamp(0.0, 1.0),
        );
        return Opacity(
          opacity: t.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0.0, 14.0 * (1.0 - t)),
            child: Transform.scale(scale: 0.96 + 0.04 * t, child: child),
          ),
        );
      },
      child: card,
    );
  }
}

/// Calm inline tonal callout banner with an `18px` radius, single `1px` subtle
/// accent border, and a clean leading [ShioriGlyphIcon].
class ShioriBanner extends StatelessWidget {
  /// Creates an inline callout banner.
  const ShioriBanner({
    super.key,
    required this.title,
    this.message,
    this.variant = ShioriFeedbackVariant.info,
    this.glyph,
    this.action,
    this.onDismiss,
    this.showCornerVines = false,
    this.padding = const EdgeInsets.symmetric(horizontal: 18.0, vertical: 15.0),
  });

  /// Primary heading displayed in serif typography.
  final String title;

  /// Optional supporting body line in Fangsong/editorial serif.
  final String? message;

  /// Semantic palette variant.
  final ShioriFeedbackVariant variant;

  /// Optional icon override rendered at the leading edge.
  final ShioriGlyph? glyph;

  /// Optional trailing inline action widget.
  final Widget? action;

  /// Optional dismiss callback revealing a subtle close button.
  final VoidCallback? onDismiss;

  /// Retained for API compatibility; restrained banners omit corner vines.
  final bool showCornerVines;

  /// Internal banner padding.
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final ShioriThemeData theme = ShioriTheme.of(context);
    final ShioriColorScheme colors = theme.colorScheme;
    final ShioriTypography typography = theme.typography;
    final ShioriLocalizations l10n = ShioriLocalizations.of(context);
    final _FeedbackStyle style = _FeedbackStyle.resolve(colors, variant);
    final ShioriGlyph emblem = glyph ?? style.glyph;
    const BorderRadius radius = BorderRadius.all(Radius.circular(18.0));

    final Color bgTint = Color.lerp(
      colors.surface,
      style.wash,
      colors.isDark ? 0.36 : 0.48,
    )!.withValues(alpha: colors.isDark ? 0.88 : 0.92);
    final Color titleColor = shioriEnsureContrast(
      colors.ink,
      bgTint,
      minContrast: 4.5,
      preferLighter: colors.isDark,
    );
    final Color bodyColor = shioriEnsureContrast(
      colors.inkMuted,
      bgTint,
      minContrast: 4.0,
      preferLighter: colors.isDark,
    );

    final bool urgent =
        variant == ShioriFeedbackVariant.error ||
        variant == ShioriFeedbackVariant.warning;

    return Semantics(
      container: true,
      liveRegion: urgent,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: bgTint,
          borderRadius: radius,
          border: Border.all(color: style.border, width: 1.0),
        ),
        child: Padding(
          padding: padding,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.only(top: 1.5),
                child: ShioriGlyphIcon(
                  emblem,
                  size: 19.0,
                  color: style.accent,
                  accentColor: style.accent.withValues(alpha: 0.72),
                  stamenColor: style.accent,
                ),
              ),
              const SizedBox(width: 12.0),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      style: typography.title.copyWith(
                        fontSize: 16.0,
                        height: 1.3,
                        color: titleColor,
                      ),
                    ),
                    if (message != null) ...<Widget>[
                      const SizedBox(height: 3.0),
                      Text(
                        message!,
                        style: typography.bodySm.copyWith(
                          fontFamily: shioriEditorialFontFamily,
                          fontFamilyFallback: shioriEditorialFallback,
                          fontSize: 14.0,
                          height: 1.5,
                          color: bodyColor,
                        ),
                      ),
                    ],
                    if (action != null) ...<Widget>[
                      const SizedBox(height: 10.0),
                      action!,
                    ],
                  ],
                ),
              ),
              if (onDismiss != null) ...<Widget>[
                const SizedBox(width: 10.0),
                _OverlayDismissButton(
                  label: l10n.close,
                  colors: colors,
                  size: 30.0,
                  onPressed: onDismiss!,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _OverlayDismissButton extends StatefulWidget {
  const _OverlayDismissButton({
    required this.label,
    required this.colors,
    required this.size,
    required this.onPressed,
  });

  final String label;
  final ShioriColorScheme colors;
  final double size;
  final VoidCallback onPressed;

  @override
  State<_OverlayDismissButton> createState() => _OverlayDismissButtonState();
}

class _OverlayDismissButtonState extends State<_OverlayDismissButton> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final bool active = _hovered || _focused;
    final ShioriColorScheme colors = widget.colors;
    return Semantics(
      button: true,
      label: widget.label,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowHoverHighlight: (bool v) => setState(() => _hovered = v),
        onShowFocusHighlight: (bool v) => setState(() => _focused = v),
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (ActivateIntent intent) {
              widget.onPressed();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onPressed,
          child: Container(
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: active
                  ? colors.primaryContainer.withValues(
                      alpha: colors.isDark ? 0.55 : 0.75,
                    )
                  : const Color(0x00000000),
              border: Border.all(
                color: active
                    ? colors.primary.withValues(alpha: 0.40)
                    : colors.borderGold,
                width: _focused ? 1.3 : 1.0,
              ),
            ),
            child: Center(
              child: ShioriGlyphIcon(
                ShioriGlyphs.crossedStemsClose,
                size: widget.size * 0.48,
                color: active ? colors.primary : colors.inkMuted,
                stamenColor: active ? colors.primary : colors.inkMuted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
