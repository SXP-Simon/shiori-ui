import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../glyphs/glyphs_barrel.dart';
import '../shapes/shapes_barrel.dart';
import '../theme/theme_barrel.dart';

/// An Art Nouveau botanical text input built purely on Flutter's [EditableText]
/// and [TextSelectionGestureDetectorBuilder].
///
/// Renders as a recessed `999px` capsule for single-line input (`maxLines == 1`)
/// and a `28px` organic alcove for multiline input (`maxLines != 1`). On focus,
/// the frame blooms over `550ms` into a gilded border with a soft golden aura
/// and delicate sprouting leaf buds at the top-left and bottom-right curves.
class ShioriTextField extends StatefulWidget {
  const ShioriTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.label,
    this.placeholder,
    this.helperText,
    this.errorText,
    this.prefix,
    this.suffix,
    this.prefixGlyph,
    this.suffixGlyph,
    this.obscureText = false,
    this.readOnly = false,
    this.enabled = true,
    this.maxLines = 1,
    this.minLines,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.onChanged,
    this.onSubmitted,
    this.onEditingComplete,
    this.autofocus = false,
    this.textStyle,
    this.contentPadding,
  }) : assert(maxLines == null || maxLines > 0),
       assert(minLines == null || minLines > 0),
       assert(
         maxLines == null || minLines == null || maxLines >= minLines,
         'maxLines must be greater than or equal to minLines.',
       ),
       assert(
         !obscureText || maxLines == 1,
         'Obscured text fields cannot be multiline.',
       );

  /// Controls the text being edited. When omitted, an internal controller is
  /// created and disposed automatically.
  final TextEditingController? controller;

  /// Manages keyboard focus. When omitted, an internal focus node is created
  /// and disposed automatically.
  final FocusNode? focusNode;

  /// Tracked small-caps serif label displayed above the field with flanking
  /// gold dots.
  final String? label;

  /// Italic editorial hint shown when the field is empty.
  final String? placeholder;

  /// Quiet explanatory text displayed below the field when [errorText] is null.
  final String? helperText;

  /// Validation error message. Switches the border to berry-rose and displays
  /// [ShioriGlyphs.warningThorn].
  final String? errorText;

  /// Optional custom leading widget placed inside the input capsule/alcove.
  final Widget? prefix;

  /// Optional custom trailing widget placed inside the input capsule/alcove.
  final Widget? suffix;

  /// Optional leading botanical glyph tinted dynamically with focus/error state.
  final ShioriGlyph? prefixGlyph;

  /// Optional trailing botanical glyph tinted dynamically with focus/error state.
  final ShioriGlyph? suffixGlyph;

  /// Whether entered characters are masked with `•`.
  final bool obscureText;

  /// Whether the text can be selected and copied but not edited.
  final bool readOnly;

  /// Whether the field accepts user interaction and focus.
  final bool enabled;

  /// Maximum visible lines. `1` produces a capsule; any other value produces
  /// a multiline organic alcove.
  final int? maxLines;

  /// Minimum visible lines for multiline fields.
  final int? minLines;

  /// Keyboard layout hint for soft keyboards.
  final TextInputType? keyboardType;

  /// Action button hint for soft keyboards.
  final TextInputAction? textInputAction;

  /// Formatters applied to user edits.
  final List<TextInputFormatter>? inputFormatters;

  /// Called whenever the user modifies the text.
  final ValueChanged<String>? onChanged;

  /// Called when the user submits the field via the keyboard action.
  final ValueChanged<String>? onSubmitted;

  /// Called when editing is completed (e.g. pressing done/enter).
  final VoidCallback? onEditingComplete;

  /// Whether this field requests focus immediately when first built.
  final bool autofocus;

  /// Optional style override for the entered text.
  final TextStyle? textStyle;

  /// Optional inner padding override around the editable content.
  final EdgeInsetsGeometry? contentPadding;

  @override
  State<ShioriTextField> createState() => _ShioriTextFieldState();
}

class _ShioriTextFieldState extends State<ShioriTextField>
    with TickerProviderStateMixin
    implements TextSelectionGestureDetectorBuilderDelegate {
  final GlobalKey<EditableTextState> _editableTextKey =
      GlobalKey<EditableTextState>();

  TextEditingController? _internalController;
  FocusNode? _internalFocusNode;
  late final TextSelectionGestureDetectorBuilder _selectionGestureDetectorBuilder;

  late final AnimationController _focusController;
  late final AnimationController _hoverController;
  late final CurvedAnimation _focusAnimation;
  late final CurvedAnimation _hoverAnimation;

  bool _isFocused = false;
  bool _isHovered = false;
  bool _isEmpty = true;

  TextEditingController get _effectiveController =>
      widget.controller ?? _internalController!;

  FocusNode get _effectiveFocusNode => widget.focusNode ?? _internalFocusNode!;

  bool get _hasError => widget.errorText != null && widget.errorText!.isNotEmpty;

  bool get _isSingleLine => widget.maxLines == 1;

  @override
  GlobalKey<EditableTextState> get editableTextKey => _editableTextKey;

  @override
  bool get forcePressEnabled => false;

  @override
  bool get selectionEnabled => true;

  @override
  void initState() {
    super.initState();
    _selectionGestureDetectorBuilder = _ShioriTextSelectionGestureDetectorBuilder(
      state: this,
    );

    if (widget.controller == null) {
      _internalController = TextEditingController();
    }
    if (widget.focusNode == null) {
      _internalFocusNode = FocusNode(canRequestFocus: widget.enabled);
    }

    _focusController = AnimationController(
      vsync: this,
      duration: ShioriMotion.unfurlDuration,
    );
    _focusAnimation = CurvedAnimation(
      parent: _focusController,
      curve: ShioriMotion.unfurlCurve,
    );

    _hoverController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
    _hoverAnimation = CurvedAnimation(
      parent: _hoverController,
      curve: ShioriMotion.gentleCurve,
    );

    _isEmpty = _effectiveController.text.isEmpty;
    _isFocused = _effectiveFocusNode.hasFocus;
    if (_isFocused && widget.enabled) {
      _focusController.value = 1.0;
    }

    _effectiveController.addListener(_handleControllerChanged);
    _effectiveFocusNode.addListener(_handleFocusChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final Duration focusDuration =
        ShioriMotion.resolveDuration(context, ShioriMotion.unfurlDuration);
    final Duration hoverDuration = ShioriMotion.resolveDuration(
      context,
      const Duration(milliseconds: 280),
    );
    _focusController.duration = focusDuration;
    _hoverController.duration = hoverDuration;

    if (focusDuration == Duration.zero) {
      _focusController.value = (_isFocused && widget.enabled) ? 1.0 : 0.0;
    }
    if (hoverDuration == Duration.zero) {
      _hoverController.value = (_isHovered && widget.enabled) ? 1.0 : 0.0;
    }
  }

  @override
  void didUpdateWidget(ShioriTextField oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.controller != oldWidget.controller) {
      final TextEditingController oldController =
          oldWidget.controller ?? _internalController!;
      oldController.removeListener(_handleControllerChanged);

      if (oldWidget.controller == null && widget.controller != null) {
        _internalController?.dispose();
        _internalController = null;
      } else if (oldWidget.controller != null && widget.controller == null) {
        _internalController = TextEditingController();
      }

      _effectiveController.addListener(_handleControllerChanged);
      _isEmpty = _effectiveController.text.isEmpty;
    }

    if (widget.focusNode != oldWidget.focusNode) {
      final FocusNode oldNode = oldWidget.focusNode ?? _internalFocusNode!;
      oldNode.removeListener(_handleFocusChanged);

      if (oldWidget.focusNode == null && widget.focusNode != null) {
        _internalFocusNode?.dispose();
        _internalFocusNode = null;
      } else if (oldWidget.focusNode != null && widget.focusNode == null) {
        _internalFocusNode = FocusNode(canRequestFocus: widget.enabled);
      }

      _effectiveFocusNode.addListener(_handleFocusChanged);
      _isFocused = _effectiveFocusNode.hasFocus;
      _animateFocus();
    }

    if (widget.enabled != oldWidget.enabled) {
      if (_internalFocusNode != null) {
        _internalFocusNode!.canRequestFocus = widget.enabled;
      }
      if (!widget.enabled) {
        _isHovered = false;
        if (_internalFocusNode != null && _internalFocusNode!.hasFocus) {
          _internalFocusNode!.unfocus();
        }
        _hoverController.reverse();
      }
      _animateFocus();
    }
  }

  @override
  void dispose() {
    _effectiveController.removeListener(_handleControllerChanged);
    _effectiveFocusNode.removeListener(_handleFocusChanged);
    _internalController?.dispose();
    _internalFocusNode?.dispose();
    _focusAnimation.dispose();
    _hoverAnimation.dispose();
    _focusController.dispose();
    _hoverController.dispose();
    super.dispose();
  }

  void _handleControllerChanged() {
    final bool empty = _effectiveController.text.isEmpty;
    if (empty != _isEmpty) {
      setState(() {
        _isEmpty = empty;
      });
    }
  }

  void _handleFocusChanged() {
    final bool hasFocus = _effectiveFocusNode.hasFocus;
    if (hasFocus != _isFocused) {
      setState(() {
        _isFocused = hasFocus;
      });
      _animateFocus();
    }
  }

  void _animateFocus() {
    final bool target = _isFocused && widget.enabled;
    final Duration duration =
        ShioriMotion.resolveDuration(context, ShioriMotion.unfurlDuration);
    if (duration == Duration.zero) {
      _focusController.value = target ? 1.0 : 0.0;
    } else if (target) {
      _focusController.forward();
    } else {
      _focusController.reverse();
    }
  }

  void _handleHoverChanged(bool hovered) {
    if (!widget.enabled) {
      return;
    }
    if (_isHovered != hovered) {
      setState(() {
        _isHovered = hovered;
      });
      final Duration duration = ShioriMotion.resolveDuration(
        context,
        const Duration(milliseconds: 280),
      );
      if (duration == Duration.zero) {
        _hoverController.value = hovered ? 1.0 : 0.0;
      } else if (hovered) {
        _hoverController.forward();
      } else {
        _hoverController.reverse();
      }
    }
  }

  EdgeInsetsGeometry _resolvePadding() {
    if (widget.contentPadding != null) {
      return widget.contentPadding!;
    }
    final bool hasLeading = widget.prefix != null || widget.prefixGlyph != null;
    final bool hasTrailing =
        widget.suffix != null || widget.suffixGlyph != null;
    if (_isSingleLine) {
      return EdgeInsetsDirectional.only(
        start: hasLeading ? 14.0 : 20.0,
        end: hasTrailing ? 12.0 : 20.0,
        top: 12.0,
        bottom: 12.0,
      );
    }
    return EdgeInsetsDirectional.only(
      start: hasLeading ? 16.0 : 20.0,
      end: hasTrailing ? 16.0 : 20.0,
      top: 16.0,
      bottom: 16.0,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ShioriThemeData theme = ShioriTheme.of(context);
    final ShioriColorScheme colors = theme.colorScheme;
    final ShioriTypography text = theme.typography;
    final bool isDark = colors.brightness == Brightness.dark;
    final bool hasError = _hasError;
    final double cornerRadius =
        _isSingleLine ? ShioriRadius.pill : ShioriRadius.alcove;
    final BorderRadius borderRadius =
        BorderRadius.all(Radius.circular(cornerRadius));

    final TextStyle effectiveTextStyle = (widget.textStyle ??
            text.body.copyWith(height: _isSingleLine ? 1.35 : 1.55))
        .copyWith(
      color: widget.enabled
          ? (widget.textStyle?.color ?? colors.ink)
          : colors.inkSubtle,
    );

    final TextStyle placeholderStyle = effectiveTextStyle.copyWith(
      color: colors.inkSubtle,
      fontStyle: FontStyle.italic,
      fontWeight: FontWeight.w400,
    );

    final EdgeInsetsGeometry resolvedPadding = _resolvePadding();

    final Widget editable = Stack(
      alignment: _isSingleLine
          ? AlignmentDirectional.centerStart
          : AlignmentDirectional.topStart,
      children: <Widget>[
        if (widget.placeholder != null && _isEmpty)
          IgnorePointer(
            child: Padding(
              padding: const EdgeInsets.only(top: 1.0),
              child: Text(
                widget.placeholder!,
                style: placeholderStyle,
                maxLines: _isSingleLine ? 1 : widget.maxLines,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        EditableText(
          key: _editableTextKey,
          controller: _effectiveController,
          focusNode: _effectiveFocusNode,
          readOnly: widget.readOnly || !widget.enabled,
          obscureText: widget.obscureText,
          obscuringCharacter: '•',
          autocorrect: !widget.obscureText,
          enableSuggestions: !widget.obscureText,
          autofocus: widget.autofocus && widget.enabled,
          style: effectiveTextStyle,
          cursorColor: hasError ? colors.error : colors.primary,
          backgroundCursorColor: colors.inkSubtle,
          selectionColor: (hasError ? colors.error : colors.primary)
              .withValues(alpha: isDark ? 0.30 : 0.20),
          cursorWidth: 1.8,
          cursorRadius: const Radius.circular(2.0),
          maxLines: widget.maxLines,
          minLines: widget.minLines,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          inputFormatters: widget.inputFormatters,
          onChanged: widget.onChanged,
          onSubmitted: widget.onSubmitted,
          onEditingComplete: widget.onEditingComplete,
          rendererIgnoresPointer: true,
        ),
      ],
    );

    final Widget fieldShell = AnimatedBuilder(
      animation: Listenable.merge(<Listenable>[
        _focusAnimation,
        _hoverAnimation,
      ]),
      builder: (BuildContext context, Widget? child) {
        final double focusT = _focusAnimation.value.clamp(0.0, 1.0);
        final double hoverT = _hoverAnimation.value.clamp(0.0, 1.0);

        final Color idleFill = colors.surfaceAlcove;
        final Color activeFill = Color.lerp(
          idleFill,
          isDark ? colors.surface : colors.surfaceElevated,
          isDark ? 0.42 : 0.72,
        )!;
        final Color fillColor = Color.lerp(
          Color.lerp(idleFill, activeFill, hoverT * 0.35)!,
          activeFill,
          focusT,
        )!;

        final Color idleBorder = hasError
            ? colors.error.withValues(alpha: 0.72)
            : Color.lerp(
                colors.borderGold,
                colors.primary.withValues(alpha: 0.35),
                hoverT,
              )!;
        final Color focusedBorder = hasError ? colors.error : colors.primary;
        final Color borderColor =
            Color.lerp(idleBorder, focusedBorder, focusT)!;

        final double borderWidth = lerpDouble(
          hasError ? 1.2 : lerpDouble(1.0, 1.15, hoverT)!,
          1.6,
          focusT,
        )!;

        final Color auraBase = hasError ? colors.error : colors.primary;
        final List<BoxShadow>? shadows = focusT > 0.001
            ? <BoxShadow>[
                BoxShadow(
                  color: auraBase.withValues(
                    alpha: (hasError ? (isDark ? 0.24 : 0.18) : 0.16) * focusT,
                  ),
                  blurRadius: 18.0 * focusT,
                  spreadRadius: 0.5 * focusT,
                ),
                BoxShadow(
                  color: auraBase.withValues(
                    alpha: (hasError ? 0.12 : 0.08) * focusT,
                  ),
                  blurRadius: 6.0 * focusT,
                ),
              ]
            : (hoverT > 0.001 && widget.enabled
                ? <BoxShadow>[
                    BoxShadow(
                      color: auraBase.withValues(
                        alpha: (hasError ? 0.10 : 0.08) * hoverT,
                      ),
                      blurRadius: 10.0 * hoverT,
                    ),
                  ]
                : null);

        final Color glyphColor = Color.lerp(
          hasError
              ? colors.error
              : Color.lerp(colors.inkMuted, colors.primary, hoverT * 0.45)!,
          hasError ? colors.error : colors.primary,
          focusT,
        )!;

        final Widget innerRow = Padding(
          padding: resolvedPadding,
          child: Row(
            crossAxisAlignment: _isSingleLine
                ? CrossAxisAlignment.center
                : CrossAxisAlignment.start,
            children: <Widget>[
              if (widget.prefixGlyph != null) ...<Widget>[
                Padding(
                  padding: EdgeInsets.only(top: _isSingleLine ? 0.0 : 2.0),
                  child: ShioriGlyphIcon(
                    widget.prefixGlyph!,
                    size: 18.0,
                    color: glyphColor,
                    stamenColor: hasError
                        ? colors.error
                        : Color.lerp(colors.inkSubtle, colors.gold, focusT)!,
                  ),
                ),
                const SizedBox(width: ShioriSpacing.sm + 2.0),
              ],
              if (widget.prefix != null) ...<Widget>[
                widget.prefix!,
                const SizedBox(width: ShioriSpacing.sm),
              ],
              Expanded(child: child!),
              if (widget.suffix != null) ...<Widget>[
                const SizedBox(width: ShioriSpacing.sm),
                widget.suffix!,
              ],
              if (widget.suffixGlyph != null) ...<Widget>[
                const SizedBox(width: ShioriSpacing.sm),
                Padding(
                  padding: EdgeInsets.only(top: _isSingleLine ? 0.0 : 2.0),
                  child: ShioriGlyphIcon(
                    widget.suffixGlyph!,
                    size: 18.0,
                    color: glyphColor,
                    stamenColor: hasError
                        ? colors.error
                        : Color.lerp(colors.inkSubtle, colors.gold, focusT)!,
                  ),
                ),
              ],
            ],
          ),
        );

        return DecoratedBox(
          decoration: BoxDecoration(
            color: fillColor,
            borderRadius: borderRadius,
            boxShadow: shadows,
          ),
          child: CustomPaint(
            foregroundPainter: _ShioriFieldFramePainter(
              cornerRadius: cornerRadius,
              borderColor: borderColor,
              borderWidth: borderWidth,
              focusProgress: focusT,
              sproutColor: hasError ? colors.error : colors.primary,
              goldColor: hasError ? colors.error : colors.primary,
              isDark: isDark,
              textDirection:
                  Directionality.maybeOf(context) ?? TextDirection.ltr,
            ),
            child: _selectionGestureDetectorBuilder.buildGestureDetector(
              behavior: HitTestBehavior.translucent,
              child: innerRow,
            ),
          ),
        );
      },
      child: editable,
    );

    final Widget interactiveField = ExcludeFocus(
      excluding: !widget.enabled,
      child: IgnorePointer(
        ignoring: !widget.enabled,
        child: MouseRegion(
          cursor: widget.enabled
              ? SystemMouseCursors.text
              : SystemMouseCursors.basic,
          onEnter: (_) => _handleHoverChanged(true),
          onExit: (_) => _handleHoverChanged(false),
          child: AnimatedOpacity(
            opacity: widget.enabled ? 1.0 : 0.56,
            duration: ShioriMotion.resolveDuration(
              context,
              const Duration(milliseconds: 220),
            ),
            child: fieldShell,
          ),
        ),
      ),
    );

    final Widget column = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (widget.label != null && widget.label!.isNotEmpty) ...<Widget>[
          _ShioriFieldLabel(
            label: widget.label!,
            focusAnimation: _focusAnimation,
            hasError: hasError,
            enabled: widget.enabled,
          ),
          const SizedBox(height: ShioriSpacing.sm),
        ],
        interactiveField,
        _ShioriFieldMessage(
          helperText: widget.helperText,
          errorText: widget.errorText,
        ),
      ],
    );

    return Semantics(
      label: widget.label,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      textField: true,
      child: column,
    );
  }
}

class _ShioriTextSelectionGestureDetectorBuilder
    extends TextSelectionGestureDetectorBuilder {
  _ShioriTextSelectionGestureDetectorBuilder({
    required _ShioriTextFieldState state,
  }) : _state = state,
       super(delegate: state);

  final _ShioriTextFieldState _state;

  @override
  bool get onUserTapAlwaysCalled => false;

  @override
  void onUserTap() {
    if (_state.widget.enabled && !_state.widget.readOnly) {
      _state._effectiveFocusNode.requestFocus();
    }
  }
}

class _ShioriFieldLabel extends StatelessWidget {
  const _ShioriFieldLabel({
    required this.label,
    required this.focusAnimation,
    required this.hasError,
    required this.enabled,
  });

  final String label;
  final Animation<double> focusAnimation;
  final bool hasError;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final ShioriThemeData theme = ShioriTheme.of(context);
    final ShioriColorScheme colors = theme.colorScheme;
    final ShioriTypography text = theme.typography;

    return AnimatedBuilder(
      animation: focusAnimation,
      builder: (BuildContext context, Widget? _) {
        final double t = focusAnimation.value.clamp(0.0, 1.0);
        final Color labelColor = !enabled
            ? colors.inkSubtle
            : Color.lerp(
                hasError ? colors.error : colors.inkMuted,
                hasError
                    ? colors.error
                    : shioriEnsureContrast(
                        colors.primary,
                        colors.background,
                        minContrast: 4.5,
                      ),
                t,
              )!;
        final Color dotColor = !enabled
            ? colors.borderGold
            : Color.lerp(
                hasError ? colors.error : colors.primary.withValues(alpha: 0.55),
                hasError ? colors.error : colors.primary,
                t,
              )!;
        final double dotSize = lerpDouble(3.5, 4.2, t)!;

        return Align(
          alignment: AlignmentDirectional.centerStart,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10.0),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  width: dotSize,
                  height: dotSize,
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: ShioriSpacing.sm - 1.0),
                Flexible(
                  child: Text(
                    label.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.rubric.copyWith(
                      color: labelColor,
                      letterSpacing: 1.9,
                    ),
                  ),
                ),
                const SizedBox(width: ShioriSpacing.sm - 1.0),
                Container(
                  width: dotSize,
                  height: dotSize,
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ShioriFieldMessage extends StatelessWidget {
  const _ShioriFieldMessage({
    required this.helperText,
    required this.errorText,
  });

  final String? helperText;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final ShioriThemeData theme = ShioriTheme.of(context);
    final ShioriColorScheme colors = theme.colorScheme;
    final ShioriTypography text = theme.typography;

    final bool hasError = errorText != null && errorText!.isNotEmpty;
    final bool hasHelper = helperText != null && helperText!.isNotEmpty;
    final Duration duration = ShioriMotion.resolveDuration(
      context,
      const Duration(milliseconds: 280),
    );

    final Widget content;
    if (hasError) {
      content = Padding(
        key: ValueKey<String>('error:$errorText'),
        padding: const EdgeInsets.only(top: 7.0, left: 12.0, right: 12.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.only(top: 2.0),
              child: ShioriGlyphIcon(
                ShioriGlyphs.warningThorn,
                size: 15.0,
                color: colors.error,
                stamenColor: colors.gold,
              ),
            ),
            const SizedBox(width: 6.0),
            Expanded(
              child: Text(
                errorText!,
                style: text.bodySm.copyWith(
                  color: colors.error,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      );
    } else if (hasHelper) {
      content = Padding(
        key: ValueKey<String>('helper:$helperText'),
        padding: const EdgeInsets.only(top: 6.0, left: 12.0, right: 12.0),
        child: Text(
          helperText!,
          style: text.captionItalic.copyWith(
            color: colors.inkSubtle,
            height: 1.4,
          ),
        ),
      );
    } else {
      content = const SizedBox.shrink(key: ValueKey<String>('empty'));
    }

    return AnimatedSize(
      duration: duration,
      curve: ShioriMotion.unfurlCurve,
      alignment: Alignment.topCenter,
      child: AnimatedSwitcher(
        duration: duration,
        switchInCurve: ShioriMotion.unfurlCurve,
        switchOutCurve: ShioriMotion.gentleCurve,
        child: content,
      ),
    );
  }
}

/// Paints the organic rim border, faint inner bevel highlight, and focus-driven
/// sprouting botanical leaf buds on the top-left and bottom-right outer curves.
class _ShioriFieldFramePainter extends CustomPainter {
  const _ShioriFieldFramePainter({
    required this.cornerRadius,
    required this.borderColor,
    required this.borderWidth,
    required this.focusProgress,
    required this.sproutColor,
    required this.goldColor,
    required this.isDark,
    required this.textDirection,
  });

  final double cornerRadius;
  final Color borderColor;
  final double borderWidth;
  final double focusProgress;
  final Color sproutColor;
  final Color goldColor;
  final bool isDark;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) {
      return;
    }

    final double maxR = math.min(size.width, size.height) * 0.5;
    final double r = math.min(cornerRadius, maxR);
    final Rect outerRect = Offset.zero & size;
    final RRect frameRRect = RRect.fromRectAndRadius(
      outerRect.deflate(borderWidth * 0.5),
      Radius.circular(math.max(0.0, r - borderWidth * 0.5)),
    );

    // Subtle inner vellum recess sheen along the lower curve.
    final RRect innerRRect = RRect.fromRectAndRadius(
      outerRect.deflate(borderWidth + 1.0),
      Radius.circular(math.max(0.0, r - borderWidth - 1.0)),
    );
    final Paint innerSheenPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.75
      ..color = goldColor.withValues(
        alpha: (isDark ? 0.08 : 0.10) * focusProgress,
      );
    canvas.drawRRect(innerRRect, innerSheenPaint);

    // Primary organic border stroke.
    final Paint borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = borderWidth
      ..color = borderColor;
    canvas.drawRRect(frameRRect, borderPaint);

    if (focusProgress <= 0.01) {
      return;
    }

    // Sprouting leaf buds hugging the top-left and bottom-right outer curves.
    final double diag = r * (1.0 - math.sqrt1_2);
    final bool mirror = textDirection == TextDirection.rtl;

    final Offset topAnchor = mirror
        ? Offset(size.width - diag, diag)
        : Offset(diag, diag);
    final Offset bottomAnchor = mirror
        ? Offset(diag, size.height - diag)
        : Offset(size.width - diag, size.height - diag);

    _paintCornerSprout(
      canvas: canvas,
      anchor: topAnchor,
      angle: mirror ? -math.pi * 0.25 : -math.pi * 0.75,
      progress: focusProgress,
      flipBlade: mirror,
    );
    _paintCornerSprout(
      canvas: canvas,
      anchor: bottomAnchor,
      angle: mirror ? math.pi * 0.75 : math.pi * 0.25,
      progress: focusProgress,
      flipBlade: !mirror,
    );
  }

  void _paintCornerSprout({
    required Canvas canvas,
    required Offset anchor,
    required double angle,
    required double progress,
    required bool flipBlade,
  }) {
    final double ease = ShioriMotion.unfurlCurve.transform(
      progress.clamp(0.0, 1.0),
    );
    final double stemLen = 9.0 * ease;
    final double sideLen = 6.2 * ease;

    canvas.save();
    canvas.translate(anchor.dx, anchor.dy);
    canvas.rotate(angle);

    // Primary arching leaf emerging outward from the gilded rim.
    final Offset leafBase = Offset(-1.0, flipBlade ? -0.6 : 0.6);
    final Offset leafTip = Offset(
      stemLen,
      (flipBlade ? -1.0 : 1.0) * (3.8 * ease),
    );
    final Path primaryLeaf = buildNouveauLeafPath(
      base: leafBase,
      tip: leafTip,
      widthFactor: 0.56,
      curveOffset: flipBlade ? -0.18 : 0.18,
    );

    // Secondary tucked bud curling along the opposite tangent.
    final Offset budTip = Offset(
      sideLen * 0.85,
      (flipBlade ? 1.0 : -1.0) * (sideLen * 0.8),
    );
    final Path secondaryBud = buildNouveauLeafPath(
      base: Offset.zero,
      tip: budTip,
      widthFactor: 0.62,
      curveOffset: flipBlade ? 0.14 : -0.14,
    );

    final Paint leafFill = Paint()
      ..style = PaintingStyle.fill
      ..color = sproutColor.withValues(alpha: (isDark ? 0.86 : 0.78) * ease);
    final Paint leafStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.85
      ..strokeJoin = StrokeJoin.round
      ..color = goldColor.withValues(alpha: 0.92 * ease);

    canvas.drawPath(secondaryBud, leafFill);
    canvas.drawPath(secondaryBud, leafStroke);
    canvas.drawPath(primaryLeaf, leafFill);
    canvas.drawPath(primaryLeaf, leafStroke);

    // Tiny gilded dewdrop node anchored where the twin shoots part.
    final Paint dewPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = goldColor.withValues(alpha: ease);
    canvas.drawCircle(Offset(0.8 * ease, 0.0), 1.65 * ease, dewPaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(_ShioriFieldFramePainter oldDelegate) {
    return oldDelegate.cornerRadius != cornerRadius ||
        oldDelegate.borderColor != borderColor ||
        oldDelegate.borderWidth != borderWidth ||
        oldDelegate.focusProgress != focusProgress ||
        oldDelegate.sproutColor != sproutColor ||
        oldDelegate.goldColor != goldColor ||
        oldDelegate.isDark != isDark ||
        oldDelegate.textDirection != textDirection;
  }
}
