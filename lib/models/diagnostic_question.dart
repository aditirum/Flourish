class DiagnosticQuestion {
  final String id;
  final String conceptId;
  final String question;
  final List<String> options;
  final int correctAnswerIndex;
  final String explanation;

  const DiagnosticQuestion({
    required this.id,
    required this.conceptId,
    required this.question,
    required this.options,
    required this.correctAnswerIndex,
    required this.explanation,
  });

  bool isCorrect(int selectedIndex) {
    return selectedIndex == correctAnswerIndex;
  }
}
