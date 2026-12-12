
import 'package:flutter/material.dart';

import '../models/knowledge_graph.dart';
import '../models/diagnostic_result.dart';
import 'resource_library_screen.dart';

class KnowledgeMapScreen extends StatefulWidget {
  final DiagnosticResult? diagnosticResult;

  const KnowledgeMapScreen({
    super.key,
    this.diagnosticResult,
  });

  @override
  State<KnowledgeMapScreen> createState() =>
      _KnowledgeMapScreenState();
}

class _KnowledgeMapScreenState
    extends State<KnowledgeMapScreen> {
  static const Color ivory = Color(0xFFFFFBF5);
  static const Color dark = Color(0xFF51465F);
  static const Color sage = Color(0xFFE6F0E8);
  static const Color lavender = Color(0xFFEAE1F4);
  static const Color peach = Color(0xFFF9E8DF);
  static const Color muted = Color(0xFF827889);

  String? selectedConceptId;

  @override
  Widget build(BuildContext context) {
    final concepts =
        KnowledgeGraph.getConceptsForSubject('Physics');

    final recommendedIds = widget
            .diagnosticResult?.recommendedConceptIds
            .toSet() ??
        <String>{};

    return Scaffold(
      backgroundColor: ivory,
      appBar: AppBar(
        title: const Text('Knowledge Map'),
        backgroundColor: ivory,
        foregroundColor: dark,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'See how ideas connect',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w600,
              color: dark,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Tap any concept to discover what '
            'comes before it and what you can '
            'learn next.',
            style: TextStyle(
              fontSize: 14,
              color: muted,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 20),

          if (recommendedIds.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(bottom: 18),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: peach,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.lightbulb_outline_rounded,
                    color: dark,
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Highlighted concepts are part '
                      'of your recommended learning path.',
                      style: TextStyle(
                        color: dark,
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // The map is scrollable horizontally.
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: const Color(0xFFF0EBEE),
              ),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: 380,
                height: 660,
                child: Stack(
                  children: [
                    // Connection lines
                    CustomPaint(
                      size: const Size(380, 660),
                      painter: _KnowledgeConnectionPainter(
                        concepts: concepts,
                      ),
                    ),

                    // Concept cards
                    for (int i = 0;
                        i < concepts.length;
                        i++)
                      Positioned(
                        left: _positionFor(i).dx,
                        top: _positionFor(i).dy,
                        child: _conceptNode(
                          concepts[i],
                          recommendedIds.contains(
                            concepts[i].id,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 18),

          if (selectedConceptId != null)
            _buildSelectedConcept(),

          const SizedBox(height: 20),

          const Text(
            'How to read your map',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w600,
              color: dark,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'The connecting lines show prerequisite '
            'relationships. Concepts that come '
            'earlier provide foundations for '
            'more advanced topics.',
            style: TextStyle(
              fontSize: 13,
              color: muted,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  // Positions for the six current Physics concepts.
  Offset _positionFor(int index) {
    const positions = [
      Offset(110, 24),
      Offset(110, 124),
      Offset(110, 224),
      Offset(14, 344),
      Offset(206, 344),
      Offset(206, 484),
    ];

    if (index >= positions.length) {
      return const Offset(110, 560);
    }

    return positions[index];
  }

  Widget _conceptNode(
    LearningConcept concept,
    bool isRecommended,
  ) {
    final isSelected = selectedConceptId == concept.id;

    final Color background = isRecommended
        ? peach
        : isSelected
            ? lavender
            : sage;

    return Material(
      color: background,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: () {
          setState(() {
            selectedConceptId = concept.id;
          });
        },
        borderRadius: BorderRadius.circular(18),
        child: Container(
          width: 160,
          height: 76,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isSelected
                  ? const Color(0xFF9678B8)
                  : isRecommended
                      ? const Color(0xFFD9B1A0)
                      : const Color(0xFFB8CDBB),
              width: isSelected ? 2.5 : 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                concept.name,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: dark,
                ),
              ),
              if (isRecommended)
                const Padding(
                  padding: EdgeInsets.only(top: 4),
                  child: Text(
                    'Recommended',
                    style: TextStyle(
                      fontSize: 10,
                      color: dark,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSelectedConcept() {
    final concept = KnowledgeGraph.getConcept(
      selectedConceptId!,
    );

    if (concept == null) {
      return const SizedBox.shrink();
    }

    final prerequisites =
        KnowledgeGraph.getPrerequisites(concept.id);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: lavender,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            concept.name,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: dark,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            concept.description,
            style: const TextStyle(
              fontSize: 14,
              color: dark,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Prerequisites',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: dark,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            prerequisites.isEmpty
                ? 'This is a foundation concept.'
                : prerequisites
                    .map((item) => item.name)
                    .join(' • '),
            style: const TextStyle(
              fontSize: 13,
              color: muted,
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ResourceLibraryScreen(
                      conceptId: concept.id,
                      conceptTitle: concept.name,
                    ),
                  ),
                );
              },
              icon: const Icon(
                Icons.menu_book_rounded,
              ),
              label: const Text(
                'Explore learning resources',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    const Color(0xFF9DBCA5),
                foregroundColor: dark,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(16),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================
// KNOWLEDGE GRAPH CONNECTIONS
// =====================================================

class _KnowledgeConnectionPainter extends CustomPainter {
  final List<LearningConcept> concepts;

  _KnowledgeConnectionPainter({
    required this.concepts,
  });

  static const List<Offset> positions = [
    Offset(110, 24),
    Offset(110, 124),
    Offset(110, 224),
    Offset(14, 344),
    Offset(206, 344),
    Offset(206, 484),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFB8C8B8)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    for (int i = 0;
        i < concepts.length && i < positions.length;
        i++) {
      final concept = concepts[i];

      for (final prerequisiteId
          in concept.prerequisites) {
        final parentIndex = concepts.indexWhere(
          (item) => item.id == prerequisiteId,
        );

        if (parentIndex < 0 ||
            parentIndex >= positions.length) {
          continue;
        }

        final parent = positions[parentIndex];
        final child = positions[i];

        final start = Offset(
          parent.dx + 80,
          parent.dy + 76,
        );

        final end = Offset(
          child.dx + 80,
          child.dy,
        );

        final path = Path()
          ..moveTo(start.dx, start.dy)
          ..cubicTo(
            start.dx,
            start.dy + 20,
            end.dx,
            end.dy - 20,
            end.dx,
            end.dy,
          );

        canvas.drawPath(path, paint);
      }
    }
  }

  @override
  bool shouldRepaint(
    covariant _KnowledgeConnectionPainter oldDelegate,
  ) {
    return oldDelegate.concepts != concepts;
  }
}
