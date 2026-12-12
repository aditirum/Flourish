
class LearningStep {
  final String conceptId;
  final String title;
  final String description;
  final bool isPrerequisite;
  final int estimatedMinutes;

  const LearningStep({
    required this.conceptId,
    required this.title,
    required this.description,
    required this.isPrerequisite,
    required this.estimatedMinutes,
  });
}

class LearningPath {
  final DateTime createdAt;
  final String subject;
  final List<LearningStep> steps;

  const LearningPath({
    required this.createdAt,
    required this.subject,
    required this.steps,
  });

  int get totalEstimatedMinutes {
    return steps.fold(
      0,
      (sum, step) => sum + step.estimatedMinutes,
    );
  }

  bool get isEmpty => steps.isEmpty;
}
