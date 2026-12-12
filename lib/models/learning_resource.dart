
enum ResourceType {
  guide,
  video,
  practice,
}

class LearningResource {
  final String id;
  final String conceptId;
  final String title;
  final String description;
  final String url;
  final ResourceType type;

  const LearningResource({
    required this.id,
    required this.conceptId,
    required this.title,
    required this.description,
    required this.url,
    required this.type,
  });
}
