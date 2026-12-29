import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/nouveau_metrics.dart';
import '../theme/nouveau_theme.dart';

/// Embedded fields use an enclosing editor or pill surface. The enclosing
/// surface owns padding, fill and outline even while the field is disabled.
enum NouveauFieldStyle { standard, embedded, editor }

/// A Shiori text input. The native [TextField] retains editing, keyboard,
/// autofill and selection behavior. [controller] and [focusNode] remain
/// owned by the caller. For an expanding editor supply a bounded parent and
/// set [maxLines] and [minLines] to null.
class NouveauTextField extends StatelessWidget {
  const NouveauTextField({
    super.key,
    this.fieldKey,
    this.controller,
    this.focusNode,
    this.label,
    this.hint,
    this.error,
    this.prefixIcon,
    this.suffixIcon,
    this.variant = NouveauFieldStyle.standard,
    this.size,
    this.style,
    this.monospace = false,
    this.hintStyle,
    this.hintMaxLines,
    this.floatLabel = false,
    this.showCounter = true,
    this.keyboardType,
    this.textInputAction,
    this.textAlign = TextAlign.start,
    this.textAlignVertical,
    this.enabled,
    this.readOnly = false,
    this.autofocus = false,
    this.autocorrect = true,
    this.enableSuggestions = true,
    this.enableIMEPersonalizedLearning = true,
    this.sensitive = false,
    this.obscureText = false,
    this.autofillHints = const [],
    this.maxLength,
    this.minLines,
    this.maxLines = 1,
    this.expands = false,
    this.inputFormatters,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.onEditingComplete,
  }) : assert(!expands || (minLines == null && maxLines == null)),
       assert(!obscureText || maxLines == 1);

  /// Optional key for the inner platform editing control.
  final Key? fieldKey;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? label, hint, error;
  final Widget? prefixIcon, suffixIcon;
  final NouveauFieldStyle variant;
  final NouveauControlSize? size;
  final TextStyle? style, hintStyle;

  /// Use a code face for snippets, keys and structured input. The bundled
  /// CJK font stays available for mixed-language content.
  final bool monospace;
  final int? hintMaxLines;
  final bool floatLabel, showCounter;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextAlign textAlign;
  final TextAlignVertical? textAlignVertical;
  final bool? enabled;
  final bool readOnly, autofocus, autocorrect, enableSuggestions;
  final bool enableIMEPersonalizedLearning, obscureText, expands;

  /// Use for sensitive, pasteable text such as an access token. Defaults to
  /// false. This does not mask the value. Set [obscureText] for masking.
  ///
  /// Overrides [autocorrect], [autofillHints] and
  /// [enableIMEPersonalizedLearning] to disable correction, autofill and
  /// personalized learning. These are requests to the platform keyboard.
  /// Suggestions are disabled except for visible input on native Android,
  /// where Flutter otherwise requests a password keyboard that may block
  /// paste. Use [TextInputType.text] for an ordinary, single-line keyboard.
  ///
  /// Use distinct keys for ordinary and sensitive editors in the same form
  /// slot. Flutter can otherwise reuse an active keyboard connection with
  /// the previous editor's input settings.
  final bool sensitive;
  final Iterable<String>? autofillHints;
  final int? maxLength, minLines, maxLines;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged, onSubmitted;
  final VoidCallback? onTap, onEditingComplete;

  @override
  Widget build(BuildContext context) {
    final embedded = variant == NouveauFieldStyle.embedded;
    final editor = variant == NouveauFieldStyle.editor;
    final suggestions = sensitive
        ? !obscureText &&
              !kIsWeb &&
              defaultTargetPlatform == TargetPlatform.android
        : enableSuggestions;
    final density = size ?? context.nouveauMetrics.controlSize;
    final compact = density != NouveauControlSize.regular;
    final border = embedded ? InputBorder.none : null;
    final padding = switch (variant) {
      NouveauFieldStyle.embedded =>
        density == NouveauControlSize.compact
            ? const EdgeInsets.symmetric(vertical: 8)
            : EdgeInsets.zero,
      NouveauFieldStyle.editor => const EdgeInsets.all(12),
      NouveauFieldStyle.standard =>
        compact
            ? const EdgeInsets.symmetric(horizontal: 10, vertical: 8)
            : null,
    };
    return TextField(
      key: fieldKey,
      controller: controller,
      focusNode: focusNode,
      enabled: enabled,
      readOnly: readOnly,
      autofocus: autofocus,
      autocorrect: !sensitive && autocorrect,
      enableSuggestions: suggestions,
      enableIMEPersonalizedLearning:
          !sensitive && enableIMEPersonalizedLearning,
      obscureText: obscureText,
      autofillHints: sensitive ? null : autofillHints,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      style: monospace
          ? (style ?? Theme.of(context).textTheme.bodySmall)?.copyWith(
              fontFamily: 'monospace',
              fontFamilyFallback: kNouveauCjkFallback,
              height: 1.38,
            )
          : style,
      textAlign: textAlign,
      textAlignVertical: textAlignVertical,
      maxLength: maxLength,
      minLines: minLines,
      maxLines: maxLines,
      expands: expands,
      inputFormatters: inputFormatters,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      onEditingComplete: onEditingComplete,
      onTap: onTap,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        hintStyle: hintStyle,
        hintMaxLines: hintMaxLines,
        errorText: error,
        prefixIcon: prefixIcon,
        suffixIcon: suffixIcon,
        counterText: showCounter ? null : '',
        floatingLabelBehavior: floatLabel ? FloatingLabelBehavior.always : null,
        isDense: embedded || compact,
        alignLabelWithHint: editor,
        contentPadding: padding,
        filled: embedded ? false : null,
        border: border,
        enabledBorder: border,
        focusedBorder: border,
        disabledBorder: border,
        errorBorder: border,
        focusedErrorBorder: border,
        prefixIconConstraints: compact
            ? const BoxConstraints(minHeight: 36, minWidth: 36)
            : null,
        suffixIconConstraints: compact
            ? const BoxConstraints(minHeight: 36)
            : null,
      ),
    );
  }
}

/// A controlled single-value menu. Missing selections and empty option sets
/// render as a hint instead of silently choosing the first entry. Long labels
/// stay within the field and may wrap in the menu.
class NouveauDropdown<T extends Object> extends StatelessWidget {
  const NouveauDropdown({
    super.key,
    required this.selected,
    required this.options,
    required this.onSelect,
    this.label,
    this.hint,
    this.error,
    this.size,
    this.embedded = false,
    this.menuMaxHeight = 340,
  }) : assert(menuMaxHeight > 0);

  final T? selected;
  final Map<T, String> options;
  final ValueChanged<T>? onSelect;
  final String? label, hint, error;
  final NouveauControlSize? size;
  final bool embedded;
  final double menuMaxHeight;

  @override
  Widget build(BuildContext context) {
    final metrics = context.nouveauMetrics;
    final compact = (size ?? metrics.controlSize) != NouveauControlSize.regular;
    final valid = options.containsKey(selected);
    final enabled = onSelect != null && options.isNotEmpty;
    final menu = DropdownButtonHideUnderline(
      child: DropdownButton<T>(
        value: valid ? selected : null,
        isExpanded: true,
        isDense: !embedded,
        itemHeight: null,
        menuMaxHeight: menuMaxHeight,
        borderRadius: BorderRadius.circular(metrics.fieldRadius),
        style: Theme.of(context).textTheme.bodyLarge,
        hint: hint == null
            ? null
            : Text(hint!, maxLines: 1, overflow: TextOverflow.ellipsis),
        items: [
          for (final option in options.entries)
            DropdownMenuItem<T>(value: option.key, child: Text(option.value)),
        ],
        selectedItemBuilder: (_) => [
          for (final text in options.values)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
        ],
        onChanged: enabled
            ? (value) {
                if (value != null &&
                    value != selected &&
                    options.containsKey(value)) {
                  onSelect?.call(value);
                }
              }
            : null,
      ),
    );
    if (embedded) return menu;
    return InputDecorator(
      isEmpty: !valid && hint == null,
      decoration: InputDecoration(
        enabled: enabled,
        labelText: label,
        errorText: error,
        isDense: compact,
        contentPadding: compact
            ? const EdgeInsets.symmetric(horizontal: 12, vertical: 10)
            : null,
      ),
      child: menu,
    );
  }
}
