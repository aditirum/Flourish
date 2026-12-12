class LearningConcept {
  final String id;
  final String name;
  final String subject;
  final String description;
  final List<String> prerequisites;

  const LearningConcept({
    required this.id,
    required this.name,
    required this.subject,
    required this.description,
    this.prerequisites = const [],
  });
}

class KnowledgeGraph {
  static const List<LearningConcept> concepts = [
    LearningConcept(
      id: 'vectors',
      name: 'Vector Components',
      subject: 'Physics',
      description: 'Resolve vectors into horizontal and vertical components.',
    ),
    LearningConcept(
      id: 'free_body_diagrams',
      name: 'Free-Body Diagrams',
      subject: 'Physics',
      description: 'Identify the forces acting on an object.',
      prerequisites: ['vectors'],
    ),
    LearningConcept(
      id: 'newtons_second_law',
      name: "Newton's Second Law",
      subject: 'Physics',
      description: 'Apply net force, mass, and acceleration.',
      prerequisites: ['free_body_diagrams'],
    ),
    LearningConcept(
      id: 'friction',
      name: 'Friction',
      subject: 'Physics',
      description: 'Analyze static and kinetic friction.',
      prerequisites: ['free_body_diagrams', 'newtons_second_law'],
    ),
    LearningConcept(
      id: 'circular_motion',
      name: 'Circular Motion',
      subject: 'Physics',
      description: 'Apply radial acceleration and net force.',
      prerequisites: ['vectors', 'newtons_second_law'],
    ),
    LearningConcept(
      id: 'gravitation',
      name: 'Gravitation',
      subject: 'Physics',
      description: 'Analyze gravitational forces and circular orbits.',
      prerequisites: ['newtons_second_law', 'circular_motion'],
    ),
  ];

  static LearningConcept? getConcept(String id) {
    for (final concept in concepts) {
      if (concept.id == id) return concept;
    }
    return null;
  }

  static List<LearningConcept> getPrerequisites(String conceptId) {
    final concept = getConcept(conceptId);
    if (concept == null) return [];

    return concept.prerequisites
        .map(getConcept)
        .whereType<LearningConcept>()
        .toList();
  }

  static List<LearningConcept> getConceptsForSubject(String subject) {
    return concepts
        .where(
          (concept) => concept.subject.toLowerCase() == subject.toLowerCase(),
        )
        .toList();
  }

  static List<LearningConcept> getAllPrerequisites(String conceptId) {
    final result = <LearningConcept>[];
    final visited = <String>{};

    void visit(String id) {
      final concept = getConcept(id);
      if (concept == null) return;

      for (final prerequisiteId in concept.prerequisites) {
        if (visited.add(prerequisiteId)) {
          visit(prerequisiteId);

          final prerequisite = getConcept(prerequisiteId);
          if (prerequisite != null) result.add(prerequisite);
        }
      }
    }

    visit(conceptId);
    return result;
  }
}
