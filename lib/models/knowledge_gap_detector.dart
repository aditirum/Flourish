import 'diagnostic_question_bank.dart';
import 'diagnostic_result.dart';
import 'knowledge_graph.dart';

class KnowledgeGapDetector {
  static DiagnosticResult analyzeAnswers(Map<String, int> studentAnswers) {
    final correctByConcept = <String, int>{};
    final totalByConcept = <String, int>{};

    int totalCorrect = 0;
    int totalAnswered = 0;

    for (final question in DiagnosticQuestionBank.questions) {
      final selectedIndex = studentAnswers[question.id];

      // Only score questions the student answered.
      if (selectedIndex == null) continue;

      if (selectedIndex < 0 || selectedIndex >= question.options.length) {
        continue;
      }

      totalAnswered++;

      totalByConcept[question.conceptId] =
          (totalByConcept[question.conceptId] ?? 0) + 1;

      if (question.isCorrect(selectedIndex)) {
        totalCorrect++;

        correctByConcept[question.conceptId] =
            (correctByConcept[question.conceptId] ?? 0) + 1;
      }
    }

    // Calculate performance for each assessed concept.
    final performances = <ConceptPerformance>[];

    for (final conceptId in totalByConcept.keys) {
      performances.add(
        ConceptPerformance(
          conceptId: conceptId,
          correct: correctByConcept[conceptId] ?? 0,
          total: totalByConcept[conceptId]!,
        ),
      );
    }

    final weakConceptIds = performances
        .where((performance) => performance.needsReview)
        .map((performance) => performance.conceptId)
        .toSet();

    // Add prerequisites to the learning path.
    final recommended = <String>[];
    final visited = <String>{};

    void addWithPrerequisites(String conceptId) {
      if (!visited.add(conceptId)) return;

      final concept = KnowledgeGraph.getConcept(conceptId);
      if (concept == null) return;

      for (final prerequisite in concept.prerequisites) {
        addWithPrerequisites(prerequisite);
      }

      recommended.add(conceptId);
    }

    // Prioritize concepts in graph order.
    for (final concept in KnowledgeGraph.concepts) {
      if (weakConceptIds.contains(concept.id)) {
        addWithPrerequisites(concept.id);
      }
    }

    return DiagnosticResult(
      completedAt: DateTime.now(),
      correctAnswers: totalCorrect,
      totalQuestions: totalAnswered,
      conceptPerformance: performances,
      recommendedConceptIds: recommended,
    );
  }
}
