
import 'package:flutter/material.dart';
import '../models/app_data.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF4F7D55);
    const dark = Color(0xFF253128);

    // Placeholder data. We will connect real results later.
    final weeklyMinutes = [20, 35, 15, 40, 30, 45, 25];
    final days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

   return AnimatedBuilder(
  animation: AppData.instance,
  builder: (context, _) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8F3),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F8F3),
        title: const Text(
          'Your Progress',
          style: TextStyle(
            color: dark,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Every step helps you grow 🌱',
                style: TextStyle(
                  fontSize: 16,
                  color: Color(0xFF68736B),
                ),
              ),
              const SizedBox(height: 24),

              // Progress statistics
               Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      value: '${AppData.instance.totalStudyMinutes}',
                      label: 'Study Minutes',
                      icon: Icons.timer_outlined,
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      value: '${AppData.instance.quizAccuracy}%',
                      label: 'Quiz Accuracy',
                      icon: Icons.quiz_outlined,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
               Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      value:'${AppData.instance.completedSessions}',
                      label: 'Study Sessions',
                      icon: Icons.menu_book_outlined,
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      value:'${AppData.instance.plantXP}',
                      label: 'Plant XP',
                      icon: Icons.spa_outlined,
                    ),
                  ),
                ],
              ),

  
const SizedBox(height: 12),

// Adaptive Practice Accuracy
Row(
  children: [
    Expanded(
      child: _StatCard(
        value: '${AppData.instance.practiceAccuracy}%',
        label: 'Practice Accuracy',
        icon: Icons.psychology_outlined,
      ),
    ),
    const SizedBox(width: 12),
    const Expanded(
      child: SizedBox(),
    ),
  ],
),

const SizedBox(height: 30),
const Text(
  'Weekly Study Activity',

                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                  color: dark,
                ),
              ),
              const SizedBox(height: 16),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: SizedBox(
                  height: 200,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: List.generate(7, (index) {
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Text(
                                '${weeklyMinutes[index]}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFF68736B),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                height: weeklyMinutes[index] * 2.5,
                                decoration: BoxDecoration(
                                  color: green,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                days[index],
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: dark,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ),

              const SizedBox(height: 30),
              const Text(
                'Learning Insights',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                  color: dark,
                ),
              ),
              const SizedBox(height: 14),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFFDCEBD8),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Your Next Step',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: dark,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      AppData.instance.missedTopics.isEmpty
                          ? 'Complete a quiz to discover which topics you should review next.'
                          : 'Topics to review: ${AppData.instance.missedTopics.toSet().join(', ')}',
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.5,
                        color: dark,
                      ),
                    ),
                  ],
                ),
              ),

            ],
          ),
        ),
      ),
    );
  },
);
  }
}




class _StatCard extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;

  const _StatCard({
    required this.value,
    required this.label,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFE3E7E1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFF4F7D55)),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontSize: 27,
              fontWeight: FontWeight.bold,
              color: Color(0xFF253128),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF68736B),
            ),
          ),
        ],
      ),
    );
  }
}
