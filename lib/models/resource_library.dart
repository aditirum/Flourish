
import 'learning_resource.dart';

class ResourceLibrary {
  static const Map<String, String> _topics = {
    'vectors': 'vectors physics',
    'free_body_diagrams': 'free body diagrams physics',
    'newtons_second_law': 'newtons second law',
    'friction': 'friction forces physics',
    'circular_motion': 'uniform circular motion',
    'gravitation': 'newton law universal gravitation',
  };

  static List<LearningResource> getResourcesForConcept(
    String conceptId,
  ) {
    final topic = _topics[conceptId];

    if (topic == null) return [];

    final encodedTopic = Uri.encodeComponent(topic);

    return [
      LearningResource(
        id: '${conceptId}_guide',
        conceptId: conceptId,
        title: 'Explore concept guides',
        description:
            'Find explanations and worked examples '
            'for this topic.',
        url:
            'https://www.khanacademy.org/search?page_search_query=$encodedTopic',
        type: ResourceType.guide,
      ),
      LearningResource(
        id: '${conceptId}_video',
        conceptId: conceptId,
        title: 'Watch video lessons',
        description:
            'Explore visual explanations and '
            'step-by-step demonstrations.',
        url:
            'https://www.youtube.com/results?search_query=${Uri.encodeComponent('Khan Academy $topic')}',
        type: ResourceType.video,
      ),
      LearningResource(
        id: '${conceptId}_practice',
        conceptId: conceptId,
        title: 'Find practice exercises',
        description:
            'Search for practice activities '
            'and strengthen your understanding.',
        url:
            'https://www.khanacademy.org/search?page_search_query=${Uri.encodeComponent('$topic practice')}',
        type: ResourceType.practice,
      ),
    ];
  }
}
