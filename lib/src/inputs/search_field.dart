import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../glyphs/glyphs_barrel.dart';
import '../theme/theme_barrel.dart';
import 'text_field.dart';

/// A botanical search capsule built atop [ShioriTextField].
///
/// Features a leading [ShioriGlyphs.monocleSearch] glyph that gilds on focus,
/// an animated blooming clear button ([ShioriGlyphs.crossedStemsClose]) that
/// appears while text is non-empty, and an optional trailing filter trigger
/// ([ShioriGlyphs.filterFunnel]).
class ShioriSearchField extends StatefulWidget {
  const ShioriSearchField({
    super.key,
    this.controller,
    this.focusNode,
    this.placeholder,
    this.onChanged,
    this.onSubmitted,
    this.onClear,
    this.onFilterTap,
    this.enabled = true,
    this.autofocus = false,
  });

  /// Controls the search query text. Created and disposed internally when null.
  final TextEditingController? controller;

  /// Controls keyboard focus. Created and disposed internally when null.
  final FocusNode? focusNode;

  /// Hint copy shown when empty. Defaults to localized `Search`.
  final String? placeholder;

  /// Called whenever the query text changes.
  final ValueChanged<String>? onChanged;

  /// Called when the user submits the search query.
  final ValueChanged<String>? onSubmitted;

  /// Called after the clear button empties the controller.
  final VoidCallback? onClear;

  /// When provided, displays a trailing filter button using
  /// [ShioriGlyphs.filterFunnel].
  final VoidCallback? onFilterTap;

  /// Whether the search field and trailing actions accept interaction.
  final bool enabled;

  /// Whether the field requests focus immediately when first built.
  final bool autofocus;

  @override
  State<ShioriSearchField> createState() => _ShioriSearchFieldState();
}

class _ShioriSearchFieldState extends State<ShioriSearchField> {
  TextEditingController? _internalController;
  FocusNode? _internalFocusNode;
  bool _hasText = false;
  bool _isFieldFocused = false;

  TextEditingController get _effectiveController =>
      widget.controller ?? _internalController!;

  FocusNode get _effectiveFocusNode => widget.focusNode ?? _internalFocusNode!;

  @override
  void initState() {
    super.initState();
    if (widget.controller == null) {
      _internalController = TextEditingController();
    }
    if (widget.focusNode == null) {
      _internalFocusNode = FocusNode(canRequestFocus: widget.enabled);
    }
    _hasText = _effectiveController.text.isNotEmpty;
    _isFieldFocused = _effectiveFocusNode.hasFocus;
    _effectiveController.addListener(_handleTextChanged);
    _effectiveFocusNode.addListener(_handleFocusChanged);
  }

  @override
  void didUpdateWidget(ShioriSearchField oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.controller != oldWidget.controller) {
      final TextEditingController oldController =
          oldWidget.controller ?? _internalController!;
      oldController.removeListener(_handleTextChanged);

      if (oldWidget.controller == null && widget.controller != null) {
        _internalController?.dispose();
        _internalController = null;
      } else if (oldWidget.controller != null && widget.controller == null) {
        _internalController = TextEditingController();
      }

      _effectiveController.addListener(_handleTextChanged);
      _hasText = _effectiveController.text.isNotEmpty;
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
      _isFieldFocused = _effectiveFocusNode.hasFocus;
    }

    if (widget.enabled != oldWidget.enabled && _internalFocusNode != null) {
      _internalFocusNode!.canRequestFocus = widget.enabled;
    }
  }

  @override
  void dispose() {
    _effectiveController.removeListener(_handleTextChanged);
    _effectiveFocusNode.removeListener(_handleFocusChanged);
    _internalController?.dispose();
    _internalFocusNode?.dispose();
    super.dispose();
  }

  void _handleTextChanged() {
    final bool hasText = _effectiveController.text.isNotEmpty;
    if (hasText != _hasText) {
      setState(() {
        _hasText = hasText;
      });
    }
  }

  void _handleFocusChanged() {
    final bool hasFocus = _effectiveFocusNode.hasFocus;
    if (hasFocus != _isFieldFocused) {
      setState(() {
        _isFieldFocused = hasFocus;
      });
    }
  }

  void _handleClear() {
    if (!widget.enabled) {
      return;
    }
    _effectiveController.clear();
    widget.onChanged?.call('');
    widget.onClear?.call();
    if (!_effectiveFocusNode.hasFocus) {
      _effectiveFocusNode.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final ShioriColorScheme colors = context.shioriColors;
    final ShioriLocalizations l10n = context.shioriL10n;
    final Duration motionDuration = ShioriMotion.resolveDuration(
      context,
      ShioriMotion.gentleDuration,
    );

    final Widget clearButton = ExcludeSemantics(
      excluding: !_hasText,
      child: ExcludeFocus(
        excluding: !_hasText || !widget.enabled,
        child: IgnorePointer(
          ignoring: !_hasText || !widget.enabled,
          child: AnimatedSize(
            duration: motionDuration,
            curve: ShioriMotion.unfurlCurve,
            alignment: AlignmentDirectional.centerEnd,
            child: SizedBox(
              width: _hasText ? 28.0 : 0.0,
              height: 28.0,
              child: OverflowBox(
                maxWidth: 28.0,
                maxHeight: 28.0,
                child: AnimatedOpacity(
                  opacity: _hasText ? 1.0 : 0.0,
                  duration: motionDuration,
                  curve: ShioriMotion.unfurlCurve,
                  child: AnimatedScale(
                    scale: _hasText ? 1.0 : 0.55,
                    duration: motionDuration,
                    curve: ShioriMotion.petalSpringCurve,
                    child: _SearchTrailingButton(
                      glyph: ShioriGlyphs.crossedStemsClose,
                      semanticLabel: l10n.clear,
                      enabled: widget.enabled && _hasText,
                      fieldFocused: _isFieldFocused && widget.enabled,
                      onTap: _handleClear,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    final bool hasFilter = widget.onFilterTap != null;
    final Widget suffix = Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        clearButton,
        if (hasFilter) ...<Widget>[
          AnimatedContainer(
            duration: motionDuration,
            curve: ShioriMotion.unfurlCurve,
            width: _hasText ? 1.0 : 0.0,
            height: 16.0,
            margin: EdgeInsets.symmetric(horizontal: _hasText ? 4.0 : 0.0),
            color: colors.borderGold.withValues(alpha: _hasText ? 1.0 : 0.0),
          ),
          _SearchTrailingButton(
            glyph: ShioriGlyphs.filterFunnel,
            semanticLabel: 'Filter',
            enabled: widget.enabled,
            fieldFocused: _isFieldFocused && widget.enabled,
            onTap: widget.onFilterTap!,
          ),
        ],
      ],
    );

    return ShioriTextField(
      controller: _effectiveController,
      focusNode: _effectiveFocusNode,
      placeholder: widget.placeholder ?? l10n.search,
      prefixGlyph: ShioriGlyphs.monocleSearch,
      suffix: suffix,
      keyboardType: TextInputType.text,
      textInputAction: TextInputAction.search,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      enabled: widget.enabled,
      autofocus: widget.autofocus,
    );
  }
}

class _SearchTrailingButton extends StatefulWidget {
  const _SearchTrailingButton({
    required this.glyph,
    required this.semanticLabel,
    required this.enabled,
    required this.fieldFocused,
    required this.onTap,
  });

  final ShioriGlyph glyph;
  final String semanticLabel;
  final bool enabled;
  final bool fieldFocused;
  final VoidCallback onTap;

  @override
  State<_SearchTrailingButton> createState() => _SearchTrailingButtonState();
}

class _SearchTrailingButtonState extends State<_SearchTrailingButton> {
  bool _isHovered = false;
  bool _isFocused = false;

  @override
  Widget build(BuildContext context) {
    final ShioriColorScheme colors = context.shioriColors;
    final bool active = widget.enabled && (_isHovered || _isFocused);
    final bool tinted = active || (widget.enabled && widget.fieldFocused);
    final Duration duration = ShioriMotion.resolveDuration(
      context,
      const Duration(milliseconds: 220),
    );

    return Semantics(
      button: true,
      enabled: widget.enabled,
      label: widget.semanticLabel,
      onTap: widget.enabled ? widget.onTap : null,
      excludeSemantics: true,
      child: FocusableActionDetector(
        enabled: widget.enabled,
        mouseCursor: widget.enabled
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        shortcuts: const <ShortcutActivator, Intent>{
          SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
          SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
        },
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              if (widget.enabled) {
                widget.onTap();
              }
              return null;
            },
          ),
        },
        onShowHoverHighlight: (bool hovered) {
          if (_isHovered != hovered) {
            setState(() {
              _isHovered = hovered;
            });
          }
        },
        onShowFocusHighlight: (bool focused) {
          if (_isFocused != focused) {
            setState(() {
              _isFocused = focused;
            });
          }
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.enabled ? widget.onTap : null,
          child: AnimatedContainer(
            duration: duration,
            curve: ShioriMotion.gentleCurve,
            width: 28.0,
            height: 28.0,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: active
                  ? colors.primary.withValues(alpha: 0.12)
                  : colors.primary.withValues(alpha: 0.0),
              border: _isFocused
                  ? Border.all(color: colors.primary.withValues(alpha: 0.65))
                  : null,
            ),
            child: Center(
              child: ShioriGlyphIcon(
                widget.glyph,
                size: 16.0,
                color: tinted ? colors.primary : colors.inkMuted,
                stamenColor: tinted ? colors.primary : colors.inkSubtle,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
