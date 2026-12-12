class ConceptPerformance {
  final String conceptId;
  final int correct;
  final int total;

  const ConceptPerformance({
    required this.conceptId,
    required this.correct,
    required this.total,
  });

  double get accuracy => total == 0 ? 0 : correct / total;

  int get percentage => (accuracy * 100).round();

  bool get needsReview => total > 0 && accuracy < 0.75;
}

class DiagnosticResult {
  final DateTime completedAt;
  final int correctAnswers;
  final int totalQuestions;
  final List<ConceptPerformance> conceptPerformance;
  final List<String> recommendedConceptIds;

  const DiagnosticResult({
    required this.completedAt,
    required this.correctAnswers,
    required this.totalQuestions,
    required this.conceptPerformance,
    required this.recommendedConceptIds,
  });

  int get overallAccuracy {
    if (totalQuestions == 0) return 0;
    return (correctAnswers / totalQuestions * 100).round();
  }

  List<String> get weakConceptIds {
    return conceptPerformance
        .where((performance) => performance.needsReview)
        .map((performance) => performance.conceptId)
        .toList();
  }
}
