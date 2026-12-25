import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../art/icons.dart';
import '../theme/motion.dart';
import '../theme/shapes.dart';
import '../theme/theme.dart';
import 'chip.dart';

/// Pure `EditableText`-based input field (zero Material dependency) with
/// animated focus ring, continuous squircle surface, hover border shift,
/// prefix/suffix slots, and optional clear button.
class ShioriTextField extends StatefulWidget {
  const ShioriTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.label,
    this.hintText,
    this.helperText,
    this.errorText,
    this.prefix,
    this.suffix,
    this.obscureText = false,
    this.enabled = true,
    this.readOnly = false,
    this.maxLines = 1,
    this.minLines,
    this.keyboardType,
    this.textInputAction,
    this.onChanged,
    this.onSubmitted,
    this.onClear,
    this.showClearButton = false,
    this.autofocus = false,
    this.style,
    this.borderRadius,
    this.contentPadding,
    this.semanticLabel,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? label;
  final String? hintText;
  final String? helperText;
  final String? errorText;
  final Widget? prefix;
  final Widget? suffix;
  final bool obscureText;
  final bool enabled;
  final bool readOnly;
  final int? maxLines;
  final int? minLines;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onClear;
  final bool showClearButton;
  final bool autofocus;
  final TextStyle? style;
  final BorderRadius? borderRadius;
  final EdgeInsets? contentPadding;
  final String? semanticLabel;

  @override
  State<ShioriTextField> createState() => _ShioriTextFieldState();
}

class _ShioriTextFieldState extends State<ShioriTextField> {
  TextEditingController? _internalController;
  FocusNode? _internalFocusNode;
  bool _focused = false;
  bool _hovered = false;
  bool _hasText = false;

  TextEditingController get _controller =>
      widget.controller ?? _internalController!;
  FocusNode get _focusNode => widget.focusNode ?? _internalFocusNode!;

  @override
  void initState() {
    super.initState();
    if (widget.controller == null) {
      _internalController = TextEditingController();
    }
    if (widget.focusNode == null) {
      _internalFocusNode = FocusNode();
    }
    _hasText = _controller.text.isNotEmpty;
    _focused = _focusNode.hasFocus;
    _controller.addListener(_handleTextChange);
    _focusNode.addListener(_handleFocusChange);
  }

  @override
  void didUpdateWidget(ShioriTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      (oldWidget.controller ?? _internalController)?.removeListener(
        _handleTextChange,
      );
      if (widget.controller != null) {
        _internalController?.dispose();
        _internalController = null;
      } else {
        _internalController ??= TextEditingController(
          text: oldWidget.controller?.text ?? '',
        );
      }
      _controller.addListener(_handleTextChange);
      _hasText = _controller.text.isNotEmpty;
    }

    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _internalFocusNode)?.removeListener(
        _handleFocusChange,
      );
      if (widget.focusNode != null) {
        _internalFocusNode?.dispose();
        _internalFocusNode = null;
      } else {
        _internalFocusNode ??= FocusNode();
      }
      _focusNode.addListener(_handleFocusChange);
      _focused = _focusNode.hasFocus;
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_handleTextChange);
    _focusNode.removeListener(_handleFocusChange);
    _internalController?.dispose();
    _internalFocusNode?.dispose();
    super.dispose();
  }

  void _handleTextChange() {
    final nextHasText = _controller.text.isNotEmpty;
    if (nextHasText != _hasText) {
      setState(() => _hasText = nextHasText);
    }
  }

  void _handleFocusChange() {
    final nextFocused = _focusNode.hasFocus;
    if (nextFocused != _focused) {
      setState(() => _focused = nextFocused);
    }
  }

  void _handleClear() {
    _controller.clear();
    widget.onChanged?.call('');
    widget.onClear?.call();
    if (!_focusNode.hasFocus && widget.enabled) {
      _focusNode.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final typography = context.shioriText;
    final hasError = widget.errorText != null && widget.errorText!.isNotEmpty;
    final isSingleLine = (widget.obscureText ? 1 : widget.maxLines) == 1;
    final radius = widget.borderRadius ?? ShioriRadius.md;
    final padding =
        widget.contentPadding ??
        EdgeInsets.symmetric(
          horizontal: 13,
          vertical: isSingleLine ? 10.5 : 11,
        );

    final bgColor = widget.enabled
        ? (colors.isDark ? colors.inset : colors.card)
        : colors.muted.withValues(alpha: 0.65);

    final ringColor = hasError ? colors.destructive : colors.ring;
    final borderColor = hasError
        ? colors.destructive
        : _focused && widget.enabled
        ? colors.ring
        : _hovered && widget.enabled
        ? colors.input
        : colors.border;

    final textStyle = (widget.style ?? typography.bodyMedium).copyWith(
      color: widget.enabled ? colors.foreground : colors.mutedForeground,
      height: isSingleLine ? 1.35 : 1.55,
    );
    final hintStyle = textStyle.copyWith(color: colors.faintForeground);
    final showClear =
        widget.showClearButton && _hasText && widget.enabled && !widget.readOnly;

    final editable = EditableText(
      controller: _controller,
      focusNode: _focusNode,
      style: textStyle,
      cursorColor: hasError ? colors.destructive : colors.primary,
      backgroundCursorColor: colors.mutedForeground,
      selectionColor: colors.primary.withValues(
        alpha: colors.isDark ? 0.34 : 0.20,
      ),
      cursorWidth: 1.8,
      cursorRadius: const Radius.circular(1.5),
      obscureText: widget.obscureText,
      readOnly: widget.readOnly || !widget.enabled,
      autofocus: widget.autofocus,
      maxLines: widget.obscureText ? 1 : widget.maxLines,
      minLines: widget.obscureText ? 1 : widget.minLines,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      onChanged: widget.enabled ? widget.onChanged : null,
      onSubmitted: widget.enabled ? widget.onSubmitted : null,
      scrollPadding: const EdgeInsets.all(20),
      rendererIgnoresPointer: !widget.enabled,
      enableInteractiveSelection: widget.enabled,
    );

    final inputStack = Stack(
      alignment: isSingleLine ? Alignment.centerLeft : Alignment.topLeft,
      children: <Widget>[
        if (widget.hintText != null)
          IgnorePointer(
            child: AnimatedOpacity(
              opacity: _hasText ? 0.0 : 1.0,
              duration: context.motionDuration(
                const Duration(milliseconds: 120),
              ),
              child: Text(
                widget.hintText!,
                maxLines: isSingleLine ? 1 : widget.maxLines,
                overflow: TextOverflow.ellipsis,
                style: hintStyle,
              ),
            ),
          ),
        editable,
      ],
    );

    final fieldBox = MouseRegion(
      cursor: widget.enabled
          ? SystemMouseCursors.text
          : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: widget.enabled
            ? () {
                if (!_focusNode.hasFocus) _focusNode.requestFocus();
              }
            : null,
        child: AnimatedContainer(
          duration: context.motionDuration(const Duration(milliseconds: 170)),
          curve: ShioriEasing.standard,
          padding: padding,
          decoration: ShapeDecoration(
            color: bgColor,
            shape: ShioriShape.fromRadius(
              radius,
              side: BorderSide(
                color: borderColor,
                width: _focused && widget.enabled ? 1.25 : 1.0,
              ),
            ),
            shadows: _focused && widget.enabled
                ? <BoxShadow>[
                    BoxShadow(
                      color: ringColor.withValues(
                        alpha: colors.isDark ? 0.25 : 0.14,
                      ),
                      blurRadius: 0,
                      spreadRadius: 3,
                    ),
                  ]
                : null,
          ),
          child: Row(
            crossAxisAlignment: isSingleLine
                ? CrossAxisAlignment.center
                : CrossAxisAlignment.start,
            children: <Widget>[
              if (widget.prefix != null) ...<Widget>[
                widget.prefix!,
                const SizedBox(width: 9),
              ],
              Expanded(child: inputStack),
              if (widget.showClearButton)
                AnimatedSize(
                  duration: context.motionDuration(
                    const Duration(milliseconds: 140),
                  ),
                  curve: ShioriEasing.standard,
                  child: showClear
                      ? Padding(
                          padding: const EdgeInsets.only(left: 6),
                          child: _ClearIconButton(onPressed: _handleClear),
                        )
                      : const SizedBox.shrink(),
                ),
              if (widget.suffix != null) ...<Widget>[
                const SizedBox(width: 8),
                widget.suffix!,
              ],
            ],
          ),
        ),
      ),
    );

    final Widget wrappedField = Semantics(
      textField: true,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      label: widget.semanticLabel ?? widget.label ?? widget.hintText,
      child: widget.enabled
          ? fieldBox
          : Opacity(opacity: 0.58, child: fieldBox),
    );

    final helper = hasError ? widget.errorText : widget.helperText;
    if (widget.label == null && (helper == null || helper.isEmpty)) {
      return wrappedField;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (widget.label != null) ...<Widget>[
          Text(
            widget.label!,
            style: typography.labelMedium.copyWith(
              color: hasError ? colors.destructive : colors.foreground,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
        ],
        wrappedField,
        if (helper != null && helper.isNotEmpty) ...<Widget>[
          const SizedBox(height: 5),
          Text(
            helper,
            style: typography.bodySmall.copyWith(
              fontSize: 12,
              color: hasError ? colors.destructive : colors.mutedForeground,
              height: 1.35,
            ),
          ),
        ],
      ],
    );
  }
}

class _ClearIconButton extends StatefulWidget {
  const _ClearIconButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  State<_ClearIconButton> createState() => _ClearIconButtonState();
}

class _ClearIconButtonState extends State<_ClearIconButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onPressed,
        child: Semantics(
          button: true,
          label: 'Clear',
          child: AnimatedContainer(
            duration: context.motionDuration(const Duration(milliseconds: 120)),
            width: 20,
            height: 20,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _hovered
                  ? colors.foreground.withValues(alpha: 0.12)
                  : colors.muted,
            ),
            child: ShioriIcon(
              ShioriIcons.close,
              size: 12,
              color: _hovered ? colors.foreground : colors.mutedForeground,
              strokeWidth: 2.0,
            ),
          ),
        ),
      ),
    );
  }
}

/// Editorial search bar combining a `ShioriIcons.search` prefix, animated
/// clear affordance, and optional trailing [ShioriKbd] shortcut hint.
class ShioriSearchField extends StatelessWidget {
  const ShioriSearchField({
    super.key,
    this.controller,
    this.focusNode,
    this.hintText = '搜索...',
    this.onChanged,
    this.onSubmitted,
    this.shortcutHint,
    this.onClear,
    this.autofocus = false,
    this.compact = false,
    this.enabled = true,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String hintText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final List<String>? shortcutHint;
  final VoidCallback? onClear;
  final bool autofocus;
  final bool compact;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final hasHint = shortcutHint != null && shortcutHint!.isNotEmpty;

    return ShioriTextField(
      controller: controller,
      focusNode: focusNode,
      hintText: hintText,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      onClear: onClear,
      autofocus: autofocus,
      enabled: enabled,
      showClearButton: true,
      textInputAction: TextInputAction.search,
      borderRadius: compact ? ShioriRadius.sm : ShioriRadius.full,
      contentPadding: EdgeInsets.symmetric(
        horizontal: compact ? 11 : 14,
        vertical: compact ? 7.5 : 10,
      ),
      prefix: ShioriIcon(
        ShioriIcons.search,
        size: compact ? 15 : 16.5,
        color: colors.mutedForeground,
      ),
      suffix: hasHint
          ? _ShortcutHintBadge(
              keys: shortcutHint!,
              controller: controller,
              compact: compact,
            )
          : null,
      semanticLabel: hintText,
    );
  }
}

class _ShortcutHintBadge extends StatelessWidget {
  const _ShortcutHintBadge({
    required this.keys,
    required this.controller,
    required this.compact,
  });

  final List<String> keys;
  final TextEditingController? controller;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    if (controller == null) {
      return ShioriKbd(keys: keys, compact: true);
    }
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller!,
      builder: (context, value, child) => AnimatedSwitcher(
        duration: context.motionDuration(const Duration(milliseconds: 140)),
        child: value.text.isEmpty ? child! : const SizedBox.shrink(),
      ),
      child: ShioriKbd(keys: keys, compact: compact),
    );
  }
}
