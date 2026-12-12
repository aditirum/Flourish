
import 'package:flutter/material.dart';

import '../models/assessment_history.dart';
import '../models/knowledge_graph.dart';

class MasteryReportScreen extends StatefulWidget {
  const MasteryReportScreen({super.key});

  @override
  State<MasteryReportScreen> createState() =>
      _MasteryReportScreenState();
}

class _MasteryReportScreenState extends State<MasteryReportScreen> {
  static const Color ivory = Color(0xFFFFFBF5);
  static const Color dark = Color(0xFF51465F);
  static const Color sage = Color(0xFF9DBCA5);
  static const Color muted = Color(0xFF827889);

  final history = AssessmentHistory.instance;

  @override
  void initState() {
    super.initState();
    history.load();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: history,
      builder: (context, child) {
        final records = history.records;

        return Scaffold(
          backgroundColor: ivory,
          appBar: AppBar(
            title: const Text('My Mastery Report'),
            backgroundColor: ivory,
            foregroundColor: dark,
          ),
          body: !history.isLoaded
              ? const Center(
                  child: CircularProgressIndicator(color: sage),
                )
              : records.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                          'Complete your first diagnostic '
                          'to begin tracking your progress.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: muted),
                        ),
                      ),
                    )
                  : _buildReport(records),
        );
      },
    );
  }

  Widget _buildReport(List<AssessmentRecord> records) {
    final first = records.first;
    final latest = records.last;
    final difference = latest.accuracy - first.accuracy;

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Text(
          'Mastery history',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w600,
            color: dark,
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'Compare your first diagnostic with '
          'your most recent assessment.',
          style: TextStyle(
            fontSize: 14,
            color: muted,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 24),

        Row(
          children: [
            Expanded(
              child: _scoreCard(
                'First diagnostic',
                first.accuracy,
                const Color(0xFFEAE1F4),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _scoreCard(
                'Most recent',
                latest.accuracy,
                const Color(0xFFE6F0E8),
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: [
              Text(
                difference > 0
                    ? '+$difference percentage points'
                    : '$difference percentage points',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: dark,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Change since your first diagnostic',
                style: TextStyle(color: muted),
              ),
            ],
          ),
        ),

        const SizedBox(height: 28),

        const Text(
          'Concept improvement',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: dark,
          ),
        ),
        const SizedBox(height: 12),

        ...latest.totalByConcept.keys.map((conceptId) {
          final concept = KnowledgeGraph.getConcept(conceptId);

          final beforeCorrect =
              first.correctByConcept[conceptId] ?? 0;
          final beforeTotal =
              first.totalByConcept[conceptId] ?? 0;
          final afterCorrect =
              latest.correctByConcept[conceptId] ?? 0;
          final afterTotal =
              latest.totalByConcept[conceptId] ?? 0;

          final before = beforeTotal == 0
              ? 0
              : (beforeCorrect / beforeTotal * 100).round();

          final after = afterTotal == 0
              ? 0
              : (afterCorrect / afterTotal * 100).round();

          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  concept?.name ?? conceptId,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: dark,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Before: $before%    After: $after%',
                  style: const TextStyle(
                    fontSize: 13,
                    color: muted,
                  ),
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: after / 100,
                  minHeight: 9,
                  borderRadius: BorderRadius.circular(10),
                  backgroundColor: const Color(0xFFEAE1F4),
                  color: sage,
                ),
              ],
            ),
          );
        }),

        const SizedBox(height: 16),

        const Text(
          'These results show performance on short '
          'diagnostic quizzes. Higher scores can suggest '
          'improvement, but do not guarantee mastery.',
          style: TextStyle(
            fontSize: 12,
            color: muted,
            height: 1.5,
          ),
        ),

        const SizedBox(height: 24),

        Text(
          '${records.length} assessment(s) completed',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 13,
            color: muted,
          ),
        ),
      ],
    );
  }

  Widget _scoreCard(
    String label,
    int score,
    Color background,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              color: muted,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '$score%',
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: dark,
            ),
          ),
        ],
      ),
    );
  }
}
