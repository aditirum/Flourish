
import 'package:flutter/material.dart';

import '../models/learning_path.dart';
import '../models/mastery_tracker.dart';
import 'resource_library_screen.dart';

class LearningPathScreen extends StatefulWidget {
  final LearningPath learningPath;

  const LearningPathScreen({
    super.key,
    required this.learningPath,
  });

  @override
  State<LearningPathScreen> createState() =>
      _LearningPathScreenState();
}

class _LearningPathScreenState extends State<LearningPathScreen> {
  static const Color ivory = Color(0xFFFFFBF5);
  static const Color dark = Color(0xFF51465F);
  static const Color sage = Color(0xFF9DBCA5);
  static const Color lavender = Color(0xFFEAE1F4);
  static const Color muted = Color(0xFF827889);

  final MasteryTracker tracker = MasteryTracker.instance;

  @override
  void initState() {
    super.initState();
    tracker.load();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: tracker,
      builder: (context, child) {
        final steps = widget.learningPath.steps;

        final completed = tracker.completedCount(
          steps.map((step) => step.conceptId),
        );

        final progress =
            steps.isEmpty ? 0.0 : completed / steps.length;

        return Scaffold(
          backgroundColor: ivory,
          appBar: AppBar(
            title: const Text('My Learning Path'),
            backgroundColor: ivory,
            foregroundColor: dark,
            elevation: 0,
          ),
          body: !tracker.isLoaded
              ? const Center(
                  child: CircularProgressIndicator(
                    color: sage,
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(24),
                  children: [
                    const Text(
                      'Your path to understanding',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w600,
                        color: dark,
                      ),
                    ),

                    const SizedBox(height: 10),

                    const Text(
                      'Small steps build strong foundations. '
                      'Every concept you review brings '
                      'you closer to your goal.',
                      style: TextStyle(
                        fontSize: 15,
                        color: muted,
                        height: 1.5,
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Progress summary
                    Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE6F0E8),
                        borderRadius:
                            BorderRadius.circular(22),
                      ),
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.learningPath.subject,
                            style: const TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w600,
                              color: dark,
                            ),
                          ),

                          const SizedBox(height: 8),

                          Text(
                            '$completed of ${steps.length} '
                            'steps completed',
                            style: const TextStyle(
                              fontSize: 14,
                              color: muted,
                            ),
                          ),

                          const SizedBox(height: 15),

                          ClipRRect(
                            borderRadius:
                                BorderRadius.circular(12),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 12,
                              backgroundColor:
                                  Colors.white,
                              valueColor:
                                  const AlwaysStoppedAnimation<
                                      Color>(sage),
                            ),
                          ),

                          const SizedBox(height: 10),

                          Text(
                            '${(progress * 100).round()}% complete',
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: dark,
                            ),
                          ),

                          const SizedBox(height: 6),

                          Text(
                            '${widget.learningPath.totalEstimatedMinutes} '
                            'estimated minutes of learning',
                            style: const TextStyle(
                              fontSize: 12,
                              color: muted,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 26),

                    if (steps.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius:
                              BorderRadius.circular(18),
                        ),
                        child: const Text(
                          'No review topics were flagged '
                          'by this diagnostic.',
                          style: TextStyle(color: dark),
                        ),
                      )
                    else
                      ...steps.asMap().entries.map((entry) {
                        final index = entry.key;
                        final step = entry.value;

                        final isCompleted =
                            tracker.isCompleted(
                          step.conceptId,
                        );

                        return Container(
                          margin:
                              const EdgeInsets.only(bottom: 14),
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius:
                                BorderRadius.circular(20),
                            border: Border.all(
                              color: isCompleted
                                  ? sage
                                  : const Color(0xFFF0EBEE),
                              width: isCompleted ? 2 : 1,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  CircleAvatar(
                                    radius: 21,
                                    backgroundColor:
                                        isCompleted
                                            ? const Color(
                                                0xFFE6F0E8)
                                            : lavender,
                                    child: isCompleted
                                        ? const Icon(
                                            Icons.check,
                                            color: Color(
                                                0xFF70977B),
                                          )
                                        : Text(
                                            '${index + 1}',
                                            style:
                                                const TextStyle(
                                              color: dark,
                                              fontWeight:
                                                  FontWeight.w600,
                                            ),
                                          ),
                                  ),

                                  const SizedBox(width: 14),

                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          step.title,
                                          style:
                                              const TextStyle(
                                            fontSize: 17,
                                            fontWeight:
                                                FontWeight.w600,
                                            color: dark,
                                          ),
                                        ),

                                        const SizedBox(height: 6),

                                        Text(
                                          step.description,
                                          style:
                                              const TextStyle(
                                            fontSize: 13,
                                            color: muted,
                                            height: 1.4,
                                          ),
                                        ),

                                        const SizedBox(height: 9),

                                        Text(
                                          step.isPrerequisite
                                              ? 'Foundation review'
                                              : 'Focus area',
                                          style:
                                              const TextStyle(
                                            fontSize: 12,
                                            color: Color(
                                                0xFF9678B8),
                                            fontWeight:
                                                FontWeight.w500,
                                          ),
                                        ),

                                        const SizedBox(height: 5),

                                        Text(
                                          '${step.estimatedMinutes} '
                                          'min suggested',
                                          style:
                                              const TextStyle(
                                            fontSize: 12,
                                            color: muted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 16),

                              // Completion checkbox
                              CheckboxListTile(
                                contentPadding: EdgeInsets.zero,
                                controlAffinity:
                                    ListTileControlAffinity.leading,
                                activeColor: sage,
                                title: Text(
                                  isCompleted
                                      ? 'Reviewed'
                                      : 'Mark as reviewed',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: dark,
                                  ),
                                ),
                                subtitle: const Text(
                                  'You can change this anytime.',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: muted,
                                  ),
                                ),
                                value: isCompleted,
                                onChanged: (value) {
                                  tracker.setCompleted(
                                    step.conceptId,
                                    value ?? false,
                                  );
                                },
                              ),

                              // Resource library navigation
                              Align(
                                alignment: Alignment.centerLeft,
                                child: TextButton.icon(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            ResourceLibraryScreen(
                                          conceptId:
                                              step.conceptId,
                                          conceptTitle:
                                              step.title,
                                        ),
                                      ),
                                    );
                                  },
                                  icon: const Icon(
                                    Icons.menu_book_rounded,
                                    size: 19,
                                  ),
                                  label: const Text(
                                    'Explore resources',
                                  ),
                                  style: TextButton.styleFrom(
                                    foregroundColor:
                                        const Color(
                                            0xFF70977B),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),

                    if (steps.isNotEmpty &&
                        completed == steps.length)
                      Container(
                        margin: const EdgeInsets.only(
                          top: 12,
                          bottom: 20,
                        ),
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEAE1F4),
                          borderRadius:
                              BorderRadius.circular(20),
                        ),
                        child: const Column(
                          children: [
                            Icon(
                              Icons.celebration_rounded,
                              color: Color(0xFF9678B8),
                              size: 34,
                            ),
                            SizedBox(height: 10),
                            Text(
                              'You completed your review path!',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight:
                                    FontWeight.w600,
                                color: dark,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Great progress! Try another '
                              'diagnostic to check your '
                              'understanding.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                color: muted,
                              ),
                            ),
                          ],
                        ),
                      ),

                    const SizedBox(height: 20),

                    SizedBox(
                      height: 52,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).popUntil(
                            (route) => route.isFirst,
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: sage,
                          foregroundColor: dark,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(18),
                          ),
                        ),
                        child: const Text(
                          'Back to Flourish',
                        ),
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }
}
