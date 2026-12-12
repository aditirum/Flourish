
import 'diagnostic_result.dart';
import 'knowledge_graph.dart';
import 'learning_path.dart';

class LearningPathGenerator {
  static LearningPath generate(DiagnosticResult result) {
    final weakConceptIds = result.weakConceptIds.toSet();
    final steps = <LearningStep>[];

    for (final conceptId in result.recommendedConceptIds) {
      final concept = KnowledgeGraph.getConcept(conceptId);

      if (concept == null) continue;

      steps.add(
        LearningStep(
          conceptId: concept.id,
          title: concept.name,
          description: concept.description,
          isPrerequisite: !weakConceptIds.contains(concept.id),
          estimatedMinutes: weakConceptIds.contains(concept.id)
              ? 20
              : 10,
        ),
      );
    }

    return LearningPath(
      createdAt: DateTime.now(),
      subject: 'Physics',
      steps: steps,
    );
  }
}
