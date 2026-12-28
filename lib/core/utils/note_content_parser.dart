import 'dart:convert';

import 'package:flutter_quill/flutter_quill.dart';

abstract final class NoteContentParser {
  static String toPlainText(String rawContent) {
    final trimmed = rawContent.trim();
    if (trimmed.isEmpty) return '';

    if (trimmed.startsWith('[')) {
      try {
        final decoded = jsonDecode(trimmed);
        if (decoded is List) {
          final doc = Document.fromJson(decoded);
          return doc.toPlainText().trim();
        }
      } catch (_) {
        // Fallback to raw content if JSON is malformed.
      }
    }
    return trimmed;
  }

  static Document toQuillDocument(String rawContent) {
    final trimmed = rawContent.trim();
    if (trimmed.isEmpty) {
      return Document();
    }
    if (trimmed.startsWith('[')) {
      try {
        final decoded = jsonDecode(trimmed);
        if (decoded is List && decoded.isNotEmpty) {
          return Document.fromJson(decoded);
        }
      } catch (_) {
        // Fall through to plain text document creation.
      }
    }
    return Document()..insert(0, trimmed);
  }

  static String plainTextToDeltaJson(String text) {
    final normalized = text.trimRight();
    final doc = Document();
    if (normalized.isNotEmpty) {
      doc.insert(0, normalized);
    }
    return jsonEncode(doc.toDelta().toJson());
  }

  /// Converts Markdown text (headings, lists, blockquotes, bold, italic, code)
  /// into valid Quill Delta JSON so AI-generated notes render richly in the editor.
  static String markdownToDeltaJson(String markdown) {
    final trimmed = markdown.trim();
    if (trimmed.isEmpty) {
      return plainTextToDeltaJson('');
    }

    final ops = <Map<String, dynamic>>[];
    final lines = trimmed.replaceAll('\r\n', '\n').split('\n');
    var inCodeBlock = false;

    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];
      final trimmedLine = line.trim();

      if (trimmedLine.startsWith('```')) {
        inCodeBlock = !inCodeBlock;
        continue;
      }

      if (inCodeBlock) {
        if (line.isNotEmpty) {
          ops.add({'insert': line});
        }
        ops.add({
          'insert': '\n',
          'attributes': {'code-block': true},
        });
        continue;
      }

      if (RegExp(r'^(-{3,}|\*{3,}|_{3,})$').hasMatch(trimmedLine)) {
        continue;
      }

      String content = line;
      Map<String, dynamic>? blockAttrs;

      final headingMatch = RegExp(r'^(#{1,6})\s+(.+)$').firstMatch(trimmedLine);
      final checkMatch = RegExp(r'^[-*+]\s+\[([ xX])\]\s+(.+)$').firstMatch(trimmedLine);
      final bulletMatch = RegExp(r'^[-*+]\s+(.+)$').firstMatch(trimmedLine);
      final orderedMatch = RegExp(r'^\d+\.\s+(.+)$').firstMatch(trimmedLine);
      final quoteMatch = RegExp(r'^>\s*(.+)$').firstMatch(trimmedLine);

      if (headingMatch != null) {
        final level = headingMatch.group(1)!.length.clamp(1, 3);
        content = headingMatch.group(2)!.trim();
        blockAttrs = {'header': level};
      } else if (checkMatch != null) {
        final checked = checkMatch.group(1)!.toLowerCase() == 'x';
        content = checkMatch.group(2)!.trim();
        blockAttrs = {'list': checked ? 'checked' : 'unchecked'};
      } else if (bulletMatch != null) {
        content = bulletMatch.group(1)!.trim();
        blockAttrs = {'list': 'bullet'};
      } else if (orderedMatch != null) {
        content = orderedMatch.group(1)!.trim();
        blockAttrs = {'list': 'ordered'};
      } else if (quoteMatch != null) {
        content = quoteMatch.group(1)!.trim();
        blockAttrs = {'blockquote': true};
      } else {
        content = content.trimRight();
      }

      if (content.isNotEmpty) {
        _appendInlineOps(ops, content);
      }

      if (blockAttrs != null) {
        ops.add({'insert': '\n', 'attributes': blockAttrs});
      } else {
        ops.add({'insert': '\n'});
      }
    }

    if (ops.isEmpty) {
      return plainTextToDeltaJson('');
    }

    // Validate through Quill Document to guarantee Delta invariants.
    final doc = Document.fromJson(ops);
    return jsonEncode(doc.toDelta().toJson());
  }

  static final RegExp _inlinePattern = RegExp(
    r'(\*\*[^*]+\*\*|__[^_]+__|~~[^~]+~~|`[^`]+`|\*[^*\n]+\*)',
  );

  static void _appendInlineOps(List<Map<String, dynamic>> ops, String text) {
    var cursor = 0;
    for (final match in _inlinePattern.allMatches(text)) {
      if (match.start > cursor) {
        ops.add({'insert': text.substring(cursor, match.start)});
      }
      final token = match.group(0)!;
      if ((token.startsWith('**') && token.endsWith('**')) ||
          (token.startsWith('__') && token.endsWith('__'))) {
        ops.add({
          'insert': token.substring(2, token.length - 2),
          'attributes': {'bold': true},
        });
      } else if (token.startsWith('~~') && token.endsWith('~~')) {
        ops.add({
          'insert': token.substring(2, token.length - 2),
          'attributes': {'strike': true},
        });
      } else if (token.startsWith('`') && token.endsWith('`')) {
        ops.add({
          'insert': token.substring(1, token.length - 1),
          'attributes': {'code': true},
        });
      } else if (token.startsWith('*') && token.endsWith('*')) {
        ops.add({
          'insert': token.substring(1, token.length - 1),
          'attributes': {'italic': true},
        });
      } else {
        ops.add({'insert': token});
      }
      cursor = match.end;
    }
    if (cursor < text.length) {
      ops.add({'insert': text.substring(cursor)});
    }
  }

  /// Counts words in [rawContent].
  static int wordCount(String rawContent) {
    final plain = toPlainText(rawContent);
    if (plain.isEmpty) return 0;
    return plain.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
  }
}
