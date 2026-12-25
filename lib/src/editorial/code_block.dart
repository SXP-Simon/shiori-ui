import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../art/icons.dart';
import '../surfaces/press_surface.dart';
import '../surfaces/surface.dart';
import '../theme/motion.dart';
import '../theme/palette.dart';
import '../theme/shapes.dart';
import '../theme/theme.dart';

/// Shiki-inspired editorial code block with muted chrome dots, optional
/// filename and language badge, animated clipboard copy action, line numbers,
/// highlighted rows, regex-based syntax coloring, and optional diff washes.
class ShioriCodeBlock extends StatefulWidget {
  const ShioriCodeBlock({
    super.key,
    required this.code,
    this.language = 'dart',
    this.filename,
    this.showLineNumbers = true,
    this.highlightedLines = const <int>{},
    this.enableDiff = false,
    this.onCopied,
    this.maxHeight,
  });

  /// Source text displayed inside the code block.
  final String code;

  /// Language identifier shown in the chrome header and used for tokenization.
  final String language;

  /// Optional filename or path label rendered beside the muted window dots.
  final String? filename;

  /// Shows 1-indexed tabular line numbers in the leading gutter.
  final bool showLineNumbers;

  /// 1-indexed line numbers tinted with a subtle accent highlight rail.
  final Set<int> highlightedLines;

  /// Tints `+` additions in soft emerald, `-` deletions in soft crimson, and
  /// `@@` hunk headers in soft info blue.
  final bool enableDiff;

  /// Callback fired after the code is copied to the system clipboard.
  final VoidCallback? onCopied;

  /// Optional maximum height for the scrollable code body.
  final double? maxHeight;

  @override
  State<ShioriCodeBlock> createState() => _ShioriCodeBlockState();
}

class _ShioriCodeBlockState extends State<ShioriCodeBlock> {
  bool _copied = false;
  Timer? _resetTimer;

  @override
  void dispose() {
    _resetTimer?.cancel();
    super.dispose();
  }

  Future<void> _copy() async {
    try {
      await Clipboard.setData(ClipboardData(text: widget.code));
    } catch (_) {
      // Clipboard may be unavailable in restricted sandboxes; still notify.
    }
    if (!mounted) return;
    _resetTimer?.cancel();
    setState(() {
      _copied = true;
    });
    widget.onCopied?.call();
    _resetTimer = Timer(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() {
        _copied = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.shioriText;
    final syntax = _SyntaxPalette.fromTheme(colors);
    final lines = _splitLines(widget.code);
    final lineNumberDigits = lines.length.toString().length.clamp(2, 5);
    final gutterWidth = lineNumberDigits * 8.4 + 18.0;
    final copyDuration = context.motionDuration(
      const Duration(milliseconds: 180),
    );
    final dotColor = colors.foreground;

    final header = DecoratedBox(
      decoration: BoxDecoration(
        color: colors.isDark
            ? colors.inset.withValues(alpha: 0.72)
            : colors.muted.withValues(alpha: 0.85),
        border: Border(
          bottom: BorderSide(
            color: colors.border.withValues(alpha: 0.85),
            width: 1,
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        child: Row(
          children: <Widget>[
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                _ChromeDot(color: dotColor.withValues(alpha: 0.16)),
                const SizedBox(width: 6),
                _ChromeDot(color: dotColor.withValues(alpha: 0.24)),
                const SizedBox(width: 6),
                _ChromeDot(color: dotColor.withValues(alpha: 0.32)),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: widget.filename != null &&
                      widget.filename!.trim().isNotEmpty
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        ShioriIcon(
                          ShioriIcons.fileText,
                          size: 13,
                          color: colors.mutedForeground,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            widget.filename!.trim(),
                            style: text.monoSmall.copyWith(
                              color: colors.foreground.withValues(alpha: 0.82),
                              fontSize: 11.5,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    )
                  : const SizedBox.shrink(),
            ),
            const SizedBox(width: 8),
            if (widget.language.trim().isNotEmpty) ...<Widget>[
              DecoratedBox(
                decoration: ShapeDecoration(
                  color: colors.card.withValues(
                    alpha: colors.isDark ? 0.55 : 0.75,
                  ),
                  shape: ShioriShape.pill(
                    side: BorderSide(
                      color: colors.border.withValues(alpha: 0.8),
                      width: 0.7,
                    ),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2.5,
                  ),
                  child: Text(
                    widget.language.trim().toLowerCase(),
                    style: text.monoSmall.copyWith(
                      color: colors.mutedForeground,
                      fontSize: 10.5,
                      height: 1.15,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
            ShioriPressSurface(
              onPressed: _copy,
              look: ShioriPressLook.subtle,
              borderRadius: ShioriRadius.xs,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              semanticLabel: _copied ? '已复制' : '复制代码',
              child: AnimatedSwitcher(
                duration: copyDuration,
                transitionBuilder: (child, animation) =>
                    FadeTransition(opacity: animation, child: child),
                child: _copied
                    ? Row(
                        key: const ValueKey<bool>(true),
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          ShioriIcon(
                            ShioriIcons.check,
                            size: 13.5,
                            color: colors.success,
                            strokeWidth: 2.2,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '已复制',
                            style: text.labelSmall.copyWith(
                              color: colors.success,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      )
                    : Row(
                        key: const ValueKey<bool>(false),
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          ShioriIcon(
                            ShioriIcons.copy,
                            size: 13.5,
                            color: colors.mutedForeground,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '复制',
                            style: text.labelSmall.copyWith(
                              color: colors.mutedForeground,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );

    final codeBaseStyle = text.monoMedium.copyWith(
      fontSize: 12.8,
      height: 1.65,
      color: colors.foreground,
    );

    final codeContent = LayoutBuilder(
      builder: (context, constraints) {
        final minWidth =
            constraints.hasBoundedWidth ? constraints.maxWidth : 0.0;
        final linesColumn = ConstrainedBox(
          constraints: BoxConstraints(minWidth: minWidth),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: IntrinsicWidth(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  for (var i = 0; i < lines.length; i++)
                    _CodeLineRow(
                      lineNumber: i + 1,
                      line: lines[i],
                      language: widget.language,
                      showLineNumbers: widget.showLineNumbers,
                      gutterWidth: gutterWidth,
                      isHighlighted: widget.highlightedLines.contains(i + 1),
                      enableDiff: widget.enableDiff,
                      codeBaseStyle: codeBaseStyle,
                      syntax: syntax,
                      colors: colors,
                    ),
                ],
              ),
            ),
          ),
        );

        final horizontal = SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: linesColumn,
        );

        if (widget.maxHeight != null) {
          return ConstrainedBox(
            constraints: BoxConstraints(maxHeight: widget.maxHeight!),
            child: SingleChildScrollView(child: horizontal),
          );
        }
        return horizontal;
      },
    );

    return ShioriSurface(
      borderRadius: ShioriRadius.md,
      color: colors.card,
      borderColor: colors.border,
      showTopHighlight: true,
      showShadow: true,
      clip: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[header, codeContent],
      ),
    );
  }
}

class _ChromeDot extends StatelessWidget {
  const _ChromeDot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 8.5,
      height: 8.5,
      child: DecoratedBox(
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
    );
  }
}

enum _DiffKind { none, added, removed, hunk }

class _CodeLineRow extends StatelessWidget {
  const _CodeLineRow({
    required this.lineNumber,
    required this.line,
    required this.language,
    required this.showLineNumbers,
    required this.gutterWidth,
    required this.isHighlighted,
    required this.enableDiff,
    required this.codeBaseStyle,
    required this.syntax,
    required this.colors,
  });

  final int lineNumber;
  final String line;
  final String language;
  final bool showLineNumbers;
  final double gutterWidth;
  final bool isHighlighted;
  final bool enableDiff;
  final TextStyle codeBaseStyle;
  final _SyntaxPalette syntax;
  final ShioriColorScheme colors;

  @override
  Widget build(BuildContext context) {
    final diffKind = enableDiff ? _detectDiff(line) : _DiffKind.none;

    Color? background;
    Color? railColor;
    Color lineNumColor = colors.faintForeground;

    switch (diffKind) {
      case _DiffKind.added:
        background = colors.success.withValues(
          alpha: colors.isDark ? 0.14 : 0.10,
        );
        railColor = colors.success;
        lineNumColor = colors.success.withValues(alpha: 0.85);
      case _DiffKind.removed:
        background = colors.destructive.withValues(
          alpha: colors.isDark ? 0.15 : 0.09,
        );
        railColor = colors.destructive;
        lineNumColor = colors.destructive.withValues(alpha: 0.85);
      case _DiffKind.hunk:
        background = colors.info.withValues(
          alpha: colors.isDark ? 0.14 : 0.09,
        );
        railColor = colors.info.withValues(alpha: 0.7);
        lineNumColor = colors.info;
      case _DiffKind.none:
        if (isHighlighted) {
          background = colors.secondary.withValues(
            alpha: colors.isDark ? 0.12 : 0.075,
          );
          railColor = colors.secondary;
          lineNumColor = colors.secondary.withValues(alpha: 0.9);
        }
    }

    final spans = diffKind == _DiffKind.hunk
        ? <InlineSpan>[
            TextSpan(
              text: line,
              style: codeBaseStyle.copyWith(color: colors.info),
            ),
          ]
        : _tokenizeLine(line, language, codeBaseStyle, syntax, diffKind);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        border: Border(
          left: BorderSide(
            color: railColor ?? const Color(0x00000000),
            width: 2.5,
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.only(right: 16),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (showLineNumbers)
              SizedBox(
                width: gutterWidth,
                child: Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Text(
                    '$lineNumber',
                    textAlign: TextAlign.right,
                    style: codeBaseStyle.copyWith(
                      fontSize: 11.5,
                      color: lineNumColor.withValues(
                        alpha: diffKind == _DiffKind.none && !isHighlighted
                            ? 0.65
                            : 0.95,
                      ),
                    ),
                  ),
                ),
              )
            else
              const SizedBox(width: 14),
            Text.rich(
              TextSpan(children: spans.isEmpty ? null : spans, text: spans.isEmpty ? ' ' : null),
              style: codeBaseStyle,
              softWrap: false,
            ),
          ],
        ),
      ),
    );
  }
}

_DiffKind _detectDiff(String line) {
  if (line.startsWith('@@')) return _DiffKind.hunk;
  if (line.startsWith('+') && !line.startsWith('+++')) return _DiffKind.added;
  if (line.startsWith('-') && !line.startsWith('---')) {
    return _DiffKind.removed;
  }
  return _DiffKind.none;
}

class _SyntaxPalette {
  const _SyntaxPalette({
    required this.keyword,
    required this.string,
    required this.comment,
    required this.number,
    required this.type,
    required this.annotation,
    required this.function,
    required this.diffAddPrefix,
    required this.diffRemovePrefix,
  });

  final Color keyword;
  final Color string;
  final Color comment;
  final Color number;
  final Color type;
  final Color annotation;
  final Color function;
  final Color diffAddPrefix;
  final Color diffRemovePrefix;

  factory _SyntaxPalette.fromTheme(ShioriColorScheme colors) {
    if (colors.isDark) {
      return _SyntaxPalette(
        keyword: const Color(0xFFE2A0B9),
        string: const Color(0xFF8ED4B0),
        comment: const Color(0xFF7D8590),
        number: const Color(0xFFE5B582),
        type: const Color(0xFF8ABCE6),
        annotation: const Color(0xFFD6C27D),
        function: const Color(0xFFC5B4EE),
        diffAddPrefix: colors.success,
        diffRemovePrefix: colors.destructive,
      );
    }
    return _SyntaxPalette(
      keyword: const Color(0xFF8C3B5B),
      string: const Color(0xFF2D6A4F),
      comment: const Color(0xFF7C8187),
      number: const Color(0xFFA6521C),
      type: const Color(0xFF2C5E8A),
      annotation: const Color(0xFF9A6324),
      function: const Color(0xFF614796),
      diffAddPrefix: colors.success,
      diffRemovePrefix: colors.destructive,
    );
  }
}

final RegExp _tokenPattern = RegExp(
  r'(?<comment>//[^\n]*|#(?![0-9a-fA-F]{3,8}\b)[^\n]*|/\*[\s\S]*?\*/)'
  r'|(?<string>(?:"""[\s\S]*?"""|'
  "'''[\\s\\S]*?'''"
  r'|"(?:\\.|[^"\\])*"|'
  "'(?:\\\\.|[^'\\\\])*'"
  r'|`(?:\\.|[^`\\])*`))'
  r'|(?<annotation>@[A-Za-z_][A-Za-z0-9_]*)'
  r'|(?<number>\b(?:0x[0-9a-fA-F]+|\d+(?:\.\d+)?)\b)'
  r'|(?<word>\b[A-Za-z_][A-Za-z0-9_]*\b)',
);

const Set<String> _keywords = <String>{
  'abstract',
  'as',
  'assert',
  'async',
  'await',
  'bool',
  'break',
  'case',
  'catch',
  'class',
  'const',
  'continue',
  'def',
  'default',
  'do',
  'dynamic',
  'elif',
  'else',
  'enum',
  'export',
  'extends',
  'extension',
  'factory',
  'false',
  'final',
  'finally',
  'fn',
  'for',
  'from',
  'func',
  'function',
  'get',
  'if',
  'implements',
  'import',
  'in',
  'interface',
  'is',
  'late',
  'let',
  'library',
  'mixin',
  'new',
  'none',
  'None',
  'null',
  'override',
  'package',
  'part',
  'private',
  'pub',
  'public',
  'required',
  'return',
  'sealed',
  'self',
  'set',
  'static',
  'struct',
  'super',
  'switch',
  'this',
  'throw',
  'true',
  'try',
  'type',
  'typedef',
  'var',
  'void',
  'while',
  'with',
  'yield',
};

const Set<String> _hashCommentLanguages = <String>{
  'py',
  'python',
  'sh',
  'bash',
  'zsh',
  'shell',
  'yaml',
  'yml',
  'toml',
  'ruby',
  'rb',
  'perl',
  'r',
  'diff',
};

List<InlineSpan> _tokenizeLine(
  String line,
  String language,
  TextStyle baseStyle,
  _SyntaxPalette syntax,
  _DiffKind diffKind,
) {
  if (line.isEmpty) return const <InlineSpan>[];

  final spans = <InlineSpan>[];
  var source = line;

  if (diffKind == _DiffKind.added || diffKind == _DiffKind.removed) {
    final prefix = line.substring(0, 1);
    source = line.substring(1);
    spans.add(
      TextSpan(
        text: prefix,
        style: baseStyle.copyWith(
          color: diffKind == _DiffKind.added
              ? syntax.diffAddPrefix
              : syntax.diffRemovePrefix,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  final lang = language.trim().toLowerCase();
  final allowHashComment =
      _hashCommentLanguages.contains(lang) || lang.isEmpty;

  var cursor = 0;
  for (final match in _tokenPattern.allMatches(source)) {
    if (match.start > cursor) {
      spans.add(TextSpan(text: source.substring(cursor, match.start)));
    }

    final token = match.group(0)!;
    final comment = match.namedGroup('comment');
    final string = match.namedGroup('string');
    final annotation = match.namedGroup('annotation');
    final number = match.namedGroup('number');
    final word = match.namedGroup('word');

    if (comment != null) {
      if (comment.startsWith('#') && !allowHashComment) {
        spans.add(TextSpan(text: comment));
      } else {
        spans.add(
          TextSpan(
            text: comment,
            style: baseStyle.copyWith(
              color: syntax.comment,
              fontStyle: FontStyle.italic,
            ),
          ),
        );
      }
    } else if (string != null) {
      spans.add(
        TextSpan(
          text: string,
          style: baseStyle.copyWith(color: syntax.string),
        ),
      );
    } else if (annotation != null) {
      spans.add(
        TextSpan(
          text: annotation,
          style: baseStyle.copyWith(color: syntax.annotation),
        ),
      );
    } else if (number != null) {
      spans.add(
        TextSpan(
          text: number,
          style: baseStyle.copyWith(color: syntax.number),
        ),
      );
    } else if (word != null) {
      if (_keywords.contains(word)) {
        spans.add(
          TextSpan(
            text: word,
            style: baseStyle.copyWith(
              color: syntax.keyword,
              fontWeight: FontWeight.w500,
            ),
          ),
        );
      } else if (_isUpperIdentifier(word)) {
        spans.add(
          TextSpan(
            text: word,
            style: baseStyle.copyWith(color: syntax.type),
          ),
        );
      } else if (match.end < source.length && source[match.end] == '(') {
        spans.add(
          TextSpan(
            text: word,
            style: baseStyle.copyWith(color: syntax.function),
          ),
        );
      } else {
        spans.add(TextSpan(text: token));
      }
    } else {
      spans.add(TextSpan(text: token));
    }

    cursor = match.end;
  }

  if (cursor < source.length) {
    spans.add(TextSpan(text: source.substring(cursor)));
  }

  return spans;
}

bool _isUpperIdentifier(String word) {
  if (word.length < 2) return false;
  final first = word.codeUnitAt(0);
  if (first < 65 || first > 90) return false;
  for (var i = 1; i < word.length; i++) {
    final code = word.codeUnitAt(i);
    if (code >= 97 && code <= 122) return true;
  }
  return false;
}

List<String> _splitLines(String code) {
  final normalized = code.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
  final lines = normalized.split('\n');
  if (lines.length > 1 && lines.last.isEmpty) {
    lines.removeLast();
  }
  return lines;
}
