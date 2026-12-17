import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

abstract final class CodeSyntax {
  static const Map<String, Set<String>> _keywords = {
    'dart': {
      'abstract',
      'as',
      'assert',
      'async',
      'await',
      'break',
      'case',
      'catch',
      'class',
      'const',
      'continue',
      'default',
      'do',
      'else',
      'enum',
      'export',
      'extends',
      'extension',
      'external',
      'factory',
      'false',
      'final',
      'finally',
      'for',
      'get',
      'if',
      'implements',
      'import',
      'in',
      'is',
      'late',
      'library',
      'mixin',
      'new',
      'null',
      'on',
      'operator',
      'part',
      'required',
      'rethrow',
      'return',
      'sealed',
      'set',
      'show',
      'static',
      'super',
      'switch',
      'sync',
      'this',
      'throw',
      'true',
      'try',
      'typedef',
      'var',
      'when',
      'while',
      'with',
      'yield',
    },
    'typescript': {
      'abstract',
      'as',
      'async',
      'await',
      'break',
      'case',
      'catch',
      'class',
      'const',
      'continue',
      'debugger',
      'declare',
      'default',
      'delete',
      'do',
      'else',
      'enum',
      'export',
      'extends',
      'false',
      'finally',
      'for',
      'from',
      'function',
      'get',
      'if',
      'implements',
      'import',
      'in',
      'instanceof',
      'interface',
      'is',
      'keyof',
      'let',
      'namespace',
      'new',
      'null',
      'of',
      'private',
      'protected',
      'public',
      'readonly',
      'return',
      'satisfies',
      'set',
      'static',
      'super',
      'switch',
      'this',
      'throw',
      'true',
      'try',
      'type',
      'typeof',
      'undefined',
      'var',
      'while',
      'yield',
    },
    'javascript': {
      'async',
      'await',
      'break',
      'case',
      'catch',
      'class',
      'const',
      'continue',
      'debugger',
      'default',
      'delete',
      'do',
      'else',
      'export',
      'extends',
      'false',
      'finally',
      'for',
      'from',
      'function',
      'get',
      'if',
      'import',
      'in',
      'instanceof',
      'let',
      'new',
      'null',
      'of',
      'return',
      'set',
      'static',
      'super',
      'switch',
      'this',
      'throw',
      'true',
      'try',
      'typeof',
      'undefined',
      'var',
      'while',
      'yield',
    },
    'python': {
      'and',
      'as',
      'assert',
      'async',
      'await',
      'break',
      'class',
      'continue',
      'def',
      'del',
      'elif',
      'else',
      'except',
      'false',
      'finally',
      'for',
      'from',
      'global',
      'if',
      'import',
      'in',
      'is',
      'lambda',
      'none',
      'nonlocal',
      'not',
      'or',
      'pass',
      'raise',
      'return',
      'true',
      'try',
      'while',
      'with',
      'yield',
    },
    'sql': {
      'all',
      'alter',
      'and',
      'as',
      'asc',
      'avg',
      'between',
      'by',
      'case',
      'count',
      'create',
      'delete',
      'desc',
      'distinct',
      'drop',
      'else',
      'end',
      'from',
      'group',
      'having',
      'in',
      'index',
      'inner',
      'insert',
      'into',
      'is',
      'join',
      'left',
      'like',
      'limit',
      'not',
      'null',
      'on',
      'or',
      'order',
      'outer',
      'right',
      'select',
      'set',
      'sum',
      'table',
      'then',
      'union',
      'update',
      'values',
      'when',
      'where',
      'with',
    },
    'shell': {
      'alias',
      'case',
      'cd',
      'do',
      'done',
      'echo',
      'elif',
      'else',
      'esac',
      'export',
      'fi',
      'for',
      'function',
      'if',
      'in',
      'local',
      'return',
      'source',
      'sudo',
      'then',
      'unset',
      'until',
      'while',
    },
    'css': <String>{},
  };

  static const Map<String, Set<String>> _types = {
    'dart': {
      'bool',
      'double',
      'dynamic',
      'future',
      'int',
      'list',
      'map',
      'num',
      'object',
      'regexp',
      'set',
      'stream',
      'string',
      'void',
    },
    'typescript': {
      'any',
      'array',
      'boolean',
      'never',
      'number',
      'object',
      'promise',
      'record',
      'string',
      'symbol',
      'unknown',
      'void',
    },
    'javascript': {
      'boolean',
      'number',
      'object',
      'promise',
      'string',
      'symbol'
    },
    'python': {
      'bool',
      'bytes',
      'dict',
      'float',
      'int',
      'len',
      'list',
      'open',
      'print',
      'range',
      'self',
      'set',
      'str',
      'tuple',
    },
    'sql': {
      'int',
      'integer',
      'text',
      'varchar',
      'timestamp',
      'boolean',
      'date'
    },
    'shell': <String>{},
    'css': <String>{},
  };

  static const _tokenPattern =
      r'''('(?:\\.|[^'\\])*'|"(?:\\.|[^"\\])*"|`(?:\\.|[^`\\])*`)|(\b\d+(?:\.\d+)?\b)|([A-Za-z_$][A-Za-z0-9_$]*)|([{}()\[\].,;:+\-*/=<>!&|?]+)''';

  static List<InlineSpan> lineSpans({
    required String line,
    required String language,
    required TextStyle style,
    required AppPalette palette,
  }) {
    final lang = language.toLowerCase();
    final comment = switch (lang) {
      'python' || 'shell' => r'#[^\n]*',
      'sql' => r'--[^\n]*',
      'css' => r'/\*.*?\*/',
      _ => r'//[^\n]*',
    };
    final pattern = RegExp('($comment)|$_tokenPattern', multiLine: true);
    final spans = <InlineSpan>[];
    var index = 0;

    for (final match in pattern.allMatches(line)) {
      if (match.start > index) {
        spans.add(TextSpan(text: line.substring(index, match.start)));
      }
      final token = match.group(0)!;
      TextStyle? tokenStyle;
      if (match.group(1) != null) {
        tokenStyle = style.copyWith(
          color: palette.codeComment,
          fontStyle: FontStyle.italic,
        );
      } else if (match.group(2) != null) {
        tokenStyle = style.copyWith(color: palette.codeString);
      } else if (match.group(3) != null) {
        tokenStyle = style.copyWith(color: palette.codeNumber);
      } else if (match.group(4) != null) {
        final lower = token.toLowerCase();
        final keywords = _keywords[lang] ?? _keywords['dart']!;
        final types = _types[lang] ?? const <String>{};
        if (keywords.contains(lower)) {
          tokenStyle = style.copyWith(
            color: palette.codeKeyword,
            fontWeight: FontWeight.w600,
          );
        } else if (types.contains(lower)) {
          tokenStyle = style.copyWith(color: palette.codeType);
        } else if (lang == 'css' &&
            RegExp(r'^\s*:').hasMatch(line.substring(match.end))) {
          tokenStyle = style.copyWith(color: palette.codeType);
        }
      } else {
        tokenStyle = style.copyWith(color: palette.codeMuted);
      }
      spans.add(TextSpan(text: token, style: tokenStyle));
      index = match.end;
    }

    if (index < line.length) {
      spans.add(TextSpan(text: line.substring(index)));
    }
    return spans;
  }
}

class CodeLines extends StatelessWidget {
  const CodeLines({
    super.key,
    required this.code,
    required this.language,
    this.fontSize = 12.5,
    this.lineHeight = 1.58,
    this.maxLines,
    this.lineNumbers = true,
    this.selectable = false,
  });

  final String code;
  final String language;
  final double fontSize;
  final double lineHeight;
  final int? maxLines;
  final bool lineNumbers;
  final bool selectable;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final normalized = code.trim();
    final allLines = normalized.isEmpty ? const [''] : normalized.split('\n');
    final truncated = maxLines != null && allLines.length > maxLines!;
    final visible = truncated ? allLines.take(maxLines!).toList() : allLines;
    final digitWidth = allLines.length > 99 ? 34.0 : 26.0;
    final baseStyle = TextStyle(
      fontFamily: 'monospace',
      fontFamilyFallback: const ['Courier New', 'Courier'],
      fontSize: fontSize,
      height: lineHeight,
      fontWeight: FontWeight.w500,
      color: p.codeInk,
      letterSpacing: 0,
    );

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < visible.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 1),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (lineNumbers)
                  SizedBox(
                    width: digitWidth,
                    child: Text(
                      '${i + 1}',
                      textDirection: TextDirection.ltr,
                      textAlign: TextAlign.right,
                      style: baseStyle.copyWith(
                        color: p.codeMuted.withValues(alpha: 0.55),
                        fontSize: fontSize - 1.5,
                      ),
                    ),
                  ),
                if (lineNumbers) const SizedBox(width: 12),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      style: baseStyle,
                      children: [
                        ...CodeSyntax.lineSpans(
                          line: visible[i].isEmpty ? ' ' : visible[i],
                          language: language,
                          style: baseStyle,
                          palette: p,
                        ),
                        if (truncated && i == visible.length - 1)
                          TextSpan(
                            text: ' …',
                            style: baseStyle.copyWith(color: p.codeMuted),
                          ),
                      ],
                    ),
                    textDirection: TextDirection.ltr,
                    textAlign: TextAlign.left,
                  ),
                ),
              ],
            ),
          ),
      ],
    );

    final ltr = Directionality(
      textDirection: TextDirection.ltr,
      child: content,
    );

    return selectable ? SelectionArea(child: ltr) : ltr;
  }
}
