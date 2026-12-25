/// A question that has not been saved yet.
class Draft {
  final String prompt;
  final List<String> options;
  final int answer;
  final String why;
  final String subject;
  const Draft({required this.prompt, required this.options, required this.answer, this.why = '', this.subject = ''});
}
