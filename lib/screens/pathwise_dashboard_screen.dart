
import 'package:flutter/material.dart';
import 'knowledge_map_screen.dart';
import 'diagnostic_quiz_screen.dart';
import 'mastery_report_screen.dart';

class PathwiseDashboardScreen extends StatelessWidget {
  const PathwiseDashboardScreen({super.key});

  static const Color ivory = Color(0xFFFFFBF5);
  static const Color dark = Color(0xFF51465F);
  static const Color sage = Color(0xFF9DBCA5);
  static const Color muted = Color(0xFF827889);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ivory,
      appBar: AppBar(
        title: const Text('Pathwise'),
        backgroundColor: ivory,
        foregroundColor: dark,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text(
            'Grow through understanding',
            style: TextStyle(
              fontSize: 27,
              fontWeight: FontWeight.w600,
              color: dark,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Discover what to review, follow your '
            'learning path, and celebrate your progress.',
            style: TextStyle(
              fontSize: 15,
              color: muted,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 26),

          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: const Color(0xFFE6F0E8),
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.auto_awesome_rounded,
                  color: Color(0xFF70977B),
                  size: 34,
                ),
                SizedBox(height: 12),
                Text(
                  'Your next step starts here',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w600,
                    color: dark,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Take a short Physics diagnostic '
                  'to discover a recommended '
                  'learning path.',
                  style: TextStyle(
                    fontSize: 14,
                    color: muted,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          _PathwiseActionCard(
            title: 'Knowledge Gap Detective',
            description:
                'Take a diagnostic to identify '
                'concepts worth reviewing.',
            icon: Icons.psychology_alt_outlined,
            background: const Color(0xFFEAE1F4),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      const DiagnosticQuizScreen(),
                ),
              );
            },
          ),
          
_PathwiseActionCard(
  title: 'Interactive Knowledge Map',
  description:
      'Explore how Physics concepts connect '
      'and build on one another.',
  icon: Icons.account_tree_outlined,
  background: const Color(0xFFE6F0E8),
  onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const KnowledgeMapScreen(),
      ),
    );
  },
),

const SizedBox(height: 14),


          const SizedBox(height: 14),

          _PathwiseActionCard(
            title: 'My Mastery Report',
            description:
                'Compare your diagnostic results '
                'and see how your scores change.',
            icon: Icons.insights_rounded,
            background: const Color(0xFFF8E8DC),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      const MasteryReportScreen(),
                ),
              );
            },
          ),

          const SizedBox(height: 28),

          const Text(
            'How Pathwise works',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: dark,
            ),
          ),

          const SizedBox(height: 16),

          const _HowItWorksStep(
            number: '01',
            title: 'Discover',
            description:
                'Answer questions to identify '
                'possible knowledge gaps.',
          ),

          const _HowItWorksStep(
            number: '02',
            title: 'Understand',
            description:
                'Review your concept breakdown '
                'and recommended learning order.',
          ),

          const _HowItWorksStep(
            number: '03',
            title: 'Grow',
            description:
                'Explore resources, complete '
                'review steps, and reassess.',
          ),
        ],
      ),
    );
  }
}

class _PathwiseActionCard extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final Color background;
  final VoidCallback onTap;

  const _PathwiseActionCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.background,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: background,
                  borderRadius: BorderRadius.circular(17),
                ),
                child: Icon(
                  icon,
                  color: const Color(0xFF51465F),
                  size: 27,
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF51465F),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      description,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF827889),
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: Color(0xFF9DBCA5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HowItWorksStep extends StatelessWidget {
  final String number;
  final String title;
  final String description;

  const _HowItWorksStep({
    required this.number,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            number,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Color(0xFF9DBCA5),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF51465F),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF827889),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
