import 'dart:math';

import 'draft.dart';

/// QuickRevise: turns notes into multiple-choice questions, on the phone and
/// without the internet. It reads three things:
///  - "Q: ... / A: ..." pairs,
///  - definitions ("Term: meaning", "Term - meaning", "Term is ..."),
///  - other sentences, by blanking out a key term.
/// The wrong options always come from the same notes, so they are believable.
List<Draft> questionsFromNotes(String notes, {int limit = 30, Random? random}) {
  random ??= Random();
  final lines = notes
      .replaceAll('\r', '\n')
      .split('\n')
      .map((l) => l.trim().replaceFirst(RegExp(r'^([•●▪◦*>#\-–—]+|\(?\d{1,2}[.)]|\(?[a-z][.)])\s+'), '').replaceAll('**', '').trim())
      .toList();

  final pairs = <(String, String)>[]; // question, answer
  final defs = <(String, String)>[]; // term, meaning
  final sentences = <String>[];

  String? openQuestion;
  for (final line in lines) {
    if (line.isEmpty) continue;
    final q = RegExp(r'^(?:q|question)\s*\d*\s*[:.)]\s*(.+)$', caseSensitive: false).firstMatch(line);
    final a = RegExp(r'^(?:a|ans|answer)\s*\d*\s*[:.)]\s*(.+)$', caseSensitive: false).firstMatch(line);
    if (q != null) {
      openQuestion = q[1]!.trim();
      continue;
    }
    if (a != null && openQuestion != null) {
      pairs.add((openQuestion, _tidy(a[1]!)));
      openQuestion = null;
      continue;
    }
    final d = RegExp(r'^([^:=.?!]{2,60}?)\s*(?::|=|\s[-–—])\s+(.+)$').firstMatch(line);
    if (d != null && _words(d[1]!).length <= 6 && _words(d[2]!).length >= 3) {
      defs.add((d[1]!.trim(), _tidy(d[2]!)));
      continue;
    }
    for (final s in line.split(RegExp(r'(?<=[.!?])\s+(?=[\p{L}\d"(])', unicode: true))) {
      final n = _words(s).length;
      if (n < 5 || n > 45 || s.endsWith('?')) continue;
      final m = RegExp(r'^((?:(?:the|a|an)\s+)?[\p{L}\p{M}\d+/#\-() ]{2,50}?)\s+(is|are|means|refers to|is called|is defined as)\s+(.+)$', caseSensitive: false, unicode: true).firstMatch(s);
      if (m != null && _words(m[1]!).length <= 5 && _words(m[3]!).length >= 4 && !_vague.contains(_stem(_words(m[1]!).first))) {
        final term = m[1]!.replaceFirst(RegExp(r'^(the|a|an)\s+', caseSensitive: false), '').trim();
        // "There is", "It is" and the like define nothing.
        if (!_vague.contains(term.toLowerCase())) {
          defs.add((term, _tidy(m[3]!)));
          continue;
        }
      }
      sentences.add(s.trim());
    }
  }

  final terms = _keyTerms(sentences, defs);
  final out = <Draft>[];
  final used = <String>{};
  void add(String prompt, String answer, List<String> wrong, String why) {
    if (wrong.length < 2 || !used.add(prompt.toLowerCase())) return;
    final options = [answer, ...wrong.take(3)]..shuffle(random);
    out.add(Draft(prompt: prompt, options: options, answer: options.indexOf(answer), why: why));
  }

  for (final (q, a) in pairs) {
    final others = _different(a, pairs.map((p) => p.$2).where((o) => o != a), '', random);
    add(q, a, others.length >= 2 ? others : _different(a, [...others, ...terms], q, random), '');
  }
  for (final (term, meaning) in defs) {
    // The meaning must not give the term away.
    final hidden = meaning.replaceAll(RegExp('(?<![\\p{L}\\d])${RegExp.escape(term)}(?![\\p{L}\\d])', caseSensitive: false, unicode: true), '____');
    final others = _different(term, [...defs.map((d) => d.$1), ...terms], meaning, random);
    add('Which term fits this description?\n\n${_capital(hidden)}', _capital(term), others.map(_capital).toList(), '${_capital(term)}: $meaning');
  }
  for (final s in sentences) {
    final found = terms.where((t) => _contains(s, t)).toList();
    if (found.isEmpty) continue;
    final term = found.first; // terms are sorted, most useful first
    final wrong = RegExp(r'^\d').hasMatch(term) ? _nearNumbers(term, random) : _different(term, terms, s, random);
    final blank = s.replaceAll(_wordPattern(term), '____');
    add('Fill in the blank.\n\n$blank', term, wrong, s);
  }

  // A mix from across the notes, not just the beginning.
  out.shuffle(random);
  return out.take(limit).toList();
}

final _word = RegExp(r"[\p{L}\p{M}\d][\p{L}\p{M}\d'’+#/\-]*", unicode: true);
List<String> _words(String s) => _word.allMatches(s).map((m) => m[0]!).toList();
String _tidy(String s) => s.trim().replaceFirst(RegExp(r'[.;,]+$'), '');
String _capital(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
String _stem(String s) => s.toLowerCase().replaceFirst(RegExp(r'(es|s)$'), '');
RegExp _wordPattern(String t) => RegExp('(?<![\\p{L}\\p{M}\\d])${RegExp.escape(t)}(?![\\p{L}\\p{M}\\d])', caseSensitive: false, unicode: true);
bool _contains(String s, String t) => _wordPattern(t).hasMatch(s);

/// Up to three wrong options: not the answer, not a variant of it, and not
/// something already visible in the question.
List<String> _different(String answer, Iterable<String> pool, String shown, Random random) {
  final seen = {_stem(answer)};
  final result = <String>[];
  final sorted = pool.toList()..shuffle(random);
  // Prefer options of a similar length, so the answer does not stand out.
  sorted.sort((a, b) => (_words(a).length - _words(answer).length).abs().compareTo((_words(b).length - _words(answer).length).abs()));
  for (final p in sorted) {
    if (RegExp(r'^\d').hasMatch(p) != RegExp(r'^\d').hasMatch(answer)) continue;
    if (shown.isNotEmpty && _contains(shown, p)) continue;
    if (_contains(p, answer) || _contains(answer, p)) continue;
    if (!seen.add(_stem(p))) continue;
    result.add(p);
    if (result.length == 3) break;
  }
  return result;
}

List<String> _nearNumbers(String n, Random random) {
  final m = RegExp(r'^(\d+)(\D.*)?$').firstMatch(n);
  final v = m == null ? null : int.tryParse(m[1]!);
  if (v == null) return const [];
  final year = v >= 1500 && v <= 2100 && m![2] == null;
  final steps = year ? [-12, -7, -3, 4, 9, 15] : [if (v > 1) -1, 1, 2, if (v >= 10) -(v ~/ 5), if (v >= 10) v ~/ 4, v];
  final options = steps.map((s) => v + s).where((x) => x >= 0 && x != v).toSet().toList()..shuffle(random);
  return options.take(3).map((x) => '$x${m![2] ?? ''}').toList();
}

/// Words worth asking about, best first: defined terms, short forms such as
/// CPU, names, then words the notes keep coming back to, then numbers.
List<String> _keyTerms(List<String> sentences, List<(String, String)> defs) {
  final score = <String, double>{};
  final shape = <String, String>{};
  void bump(String t, double by) {
    final k = t.toLowerCase();
    score[k] = (score[k] ?? 0) + by;
    shape.putIfAbsent(k, () => t);
  }

  for (final (term, _) in defs) {
    bump(term, 6);
  }
  for (final s in [...sentences, ...defs.map((d) => d.$2)]) {
    final words = _words(s);
    for (var i = 0; i < words.length; i++) {
      final w = words[i];
      final low = w.toLowerCase();
      if (_common.contains(low)) continue;
      if (RegExp(r'^[A-Z][A-Z0-9]+$').hasMatch(w)) {
        bump(w, 3);
      } else if (RegExp(r'^\d+%?$').hasMatch(w)) {
        bump(w, 0.4);
      } else if (i > 0 && RegExp(r'^\p{Lu}\p{Ll}+', unicode: true).hasMatch(w)) {
        // Keep names together: "Tim Berners-Lee", "Red Sea".
        final start = i;
        while (i + 1 < words.length && RegExp(r'^\p{Lu}', unicode: true).hasMatch(words[i + 1]) && s.contains('${words[i]} ${words[i + 1]}')) {
          i++;
        }
        bump(words.sublist(start, i + 1).join(' '), 2.5);
      } else if (w.length >= 5 && !RegExp(r'(ly|ed|ing)$').hasMatch(low)) {
        bump(low, 1);
      }
    }
  }
  final keep = score.keys.where((k) => score[k]! >= 0.4).toList()
    ..sort((a, b) {
      final d = (score[b]! + b.length * 0.05).compareTo(score[a]! + a.length * 0.05);
      return d != 0 ? d : a.compareTo(b);
    });
  return [for (final k in keep) shape[k]!];
}

const _vague = {'it', 'thi', 'this', 'that', 'there', 'these', 'those', 'they', 'he', 'she', 'we', 'you', 'i', 'which', 'what', 'here', 'one', 'some', 'if', 'when', 'and', 'but', 'so', 'all', 'most', 'many', 'each', 'both', 'example'};

const _common = {
  'about', 'above', 'build', 'builds', 'built', 'equal', 'place', 'release', 'releases', 'inside', 'outside', 'every', 'after', 'again', 'against', 'almost', 'along', 'already', 'also', 'although', 'always', 'among',
  'another', 'around', 'because', 'become', 'becomes', 'before', 'being', 'below', 'between', 'called', 'cannot',
  'could', 'different', 'doing', 'during', 'either', 'enough', 'example', 'first', 'following', 'given',
  'gives', 'having', 'however', 'important', 'instead', 'known', 'large', 'later', 'least', 'little', 'makes',
  'making', 'might', 'mostly', 'never', 'often', 'other', 'others', 'quite', 'rather', 'really', 'right', 'second',
  'several', 'should', 'since', 'small', 'something', 'sometimes', 'still', 'takes', 'their', 'there', 'therefore',
  'these', 'thing', 'things', 'third', 'those', 'three', 'through', 'together', 'under', 'until', 'using', 'usually',
  'very', 'where', 'whether', 'which', 'while', 'whose', 'within', 'without', 'would', 'the', 'a', 'an', 'this',
  'that', 'it', 'in', 'on', 'at', 'by', 'for', 'and', 'but', 'or', 'if', 'when', 'as', 'to', 'of', 'is', 'are', 'was',
  'were', 'he', 'she', 'they', 'we', 'you', 'its', 'his', 'her', 'uses', 'used', 'based', 'allows', 'needs', 'means',
  'needed', 'works', 'found', 'helps', 'keeps', 'faster', 'slower', 'better', 'i', 'not', 'no', 'all', 'some', 'many',
  'most', 'each', 'both', 'more', 'than', 'then', 'into', 'from', 'with',
};
