import 'draft.dart';

/// Reads comma, semicolon or tab separated text, including quoted cells that
/// contain separators, line breaks and doubled quotes.
List<List<String>> parseCsv(String text) {
  text = text.replaceFirst('\uFEFF', '').replaceAll('\r\n', '\n').replaceAll('\r', '\n');
  final firstLine = text.split('\n').firstWhere((l) => l.trim().isNotEmpty, orElse: () => '');
  var sep = ',';
  for (final s in ['\t', ';']) {
    if (s.allMatches(firstLine).length > sep.allMatches(firstLine).length) sep = s;
  }
  final rows = <List<String>>[];
  var row = <String>[];
  final cell = StringBuffer();
  var quoted = false;
  void endCell() {
    row.add(cell.toString().trim());
    cell.clear();
  }

  for (var i = 0; i < text.length; i++) {
    final c = text[i];
    if (quoted) {
      if (c != '"') {
        cell.write(c);
      } else if (i + 1 < text.length && text[i + 1] == '"') {
        cell.write('"');
        i++;
      } else {
        quoted = false;
      }
    } else if (c == '"' && cell.toString().trim().isEmpty) {
      cell.clear();
      quoted = true;
    } else if (c == sep) {
      endCell();
    } else if (c == '\n') {
      endCell();
      rows.add(row);
      row = [];
    } else {
      cell.write(c);
    }
  }
  endCell();
  rows.add(row);
  return rows;
}

const csvHeader = ['subject', 'question', 'A', 'B', 'C', 'D', 'answer', 'explanation'];

class ImportResult {
  final List<Draft> drafts;
  final List<String> problems;
  const ImportResult(this.drafts, this.problems);
}

/// Columns: subject, question, A, B, C, D, answer, explanation. C, D and the
/// explanation may be empty. The answer is a letter or the option's own text.
ImportResult questionsFromCsv(String text) {
  final drafts = <Draft>[];
  final problems = <String>[];
  final rows = parseCsv(text);
  for (var i = 0; i < rows.length; i++) {
    final r = rows[i];
    if (r.every((c) => c.isEmpty)) continue;
    if (drafts.isEmpty && r.length > 1 && r[1].toLowerCase() == 'question') continue;
    void bad(String why) => problems.add('Row ${i + 1}: $why');
    if (r.length < 7) {
      bad('needs 7 columns, found ${r.length}');
      continue;
    }
    if (r[1].isEmpty) {
      bad('the question is empty');
      continue;
    }
    final cells = r.sublist(2, 6);
    final options = cells.where((o) => o.isNotEmpty).toList();
    if (options.length < 2) {
      bad('needs at least 2 options');
      continue;
    }
    if (options.map((o) => o.toLowerCase()).toSet().length < options.length) {
      bad('two options are the same');
      continue;
    }
    // The letter A to D names a column. Anything else must be an option's text.
    var answer = -1;
    if (RegExp(r'^[a-dA-D]$').hasMatch(r[6])) answer = options.indexOf(cells['ABCD'.indexOf(r[6].toUpperCase())]);
    if (answer < 0) answer = options.indexWhere((o) => o.toLowerCase() == r[6].toLowerCase());
    if (answer < 0) {
      bad('the answer "${r[6]}" matches no option');
      continue;
    }
    drafts.add(Draft(
      subject: r[0].isEmpty ? 'My questions' : r[0],
      prompt: r[1],
      options: options,
      answer: answer,
      why: r.length > 7 ? r[7] : '',
    ));
  }
  return ImportResult(drafts, problems);
}

String questionsToCsv(Iterable<Draft> drafts) {
  String q(String s) => '"${s.replaceAll('"', '""')}"';
  final lines = [csvHeader.join(',')];
  for (final d in drafts) {
    final cells = [for (var i = 0; i < 4; i++) i < d.options.length ? d.options[i] : ''];
    lines.add([d.subject, d.prompt, ...cells, 'ABCD'[d.answer], d.why].map(q).join(','));
  }
  return '${lines.join('\r\n')}\r\n';
}
