import '../models/models.dart';

class TxtPreviewParser {
  static List<ParsedTxtCard> parse(String content, {String defaultCategory = 'Ogólne'}) {
    final normalized = content.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
    final lines = normalized.split('\n');
    var currentCategory = defaultCategory.trim().isEmpty ? 'Ogólne' : defaultCategory.trim();
    final results = <ParsedTxtCard>[];

    final headerRegex = RegExp(
      r'^(?:temat|kategoria|category|topic)\s*:\s*(.+)$',
      caseSensitive: false,
    );

    for (final rawLine in lines) {
      final line = rawLine.trim();
      if (line.isEmpty) {
        continue;
      }

      if (line.startsWith('#')) {
        var header = line.replaceFirst(RegExp(r'^#+'), '').trim();
        final match = headerRegex.firstMatch(header);
        if (match != null) {
          header = match.group(1)!.trim();
        }
        if (header.isNotEmpty) {
          currentCategory = header;
        }
        continue;
      }

      final pair = _splitLine(line);
      if (pair == null) {
        continue;
      }

      final question = pair.$1.trim();
      final answer = pair.$2.trim();
      if (question.isEmpty || answer.isEmpty) {
        continue;
      }

      results.add(
        ParsedTxtCard(
          categoryName: currentCategory,
          question: question,
          answer: answer,
        ),
      );
    }

    return results;
  }

  static (String, String)? _splitLine(String line) {
    if (line.contains(';')) {
      final idx = line.indexOf(';');
      return (line.substring(0, idx), line.substring(idx + 1));
    }
    if (line.contains('\t')) {
      final idx = line.indexOf('\t');
      return (line.substring(0, idx), line.substring(idx + 1));
    }
    for (final sep in [' - ', ' – ', ' — ']) {
      if (line.contains(sep)) {
        final idx = line.indexOf(sep);
        return (line.substring(0, idx), line.substring(idx + sep.length));
      }
    }
    if (line.contains('-')) {
      final idx = line.indexOf('-');
      return (line.substring(0, idx), line.substring(idx + 1));
    }
    return null;
  }
}
