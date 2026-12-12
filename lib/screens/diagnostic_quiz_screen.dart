
import 'package:flutter/material.dart';

import '../models/assessment_history.dart';
import '../models/diagnostic_question.dart';
import '../models/diagnostic_question_bank.dart';
import '../models/diagnostic_result.dart';
import '../models/knowledge_gap_detector.dart';
import '../models/knowledge_graph.dart';
import '../models/learning_path_generator.dart';

import 'learning_path_screen.dart';
import 'mastery_report_screen.dart';
import 'knowledge_map_screen.dart';

// =====================================================
// FLOURISH: PATHWISE
// Diagnostic Quiz + Personalized Results
// =====================================================

class DiagnosticQuizScreen extends StatefulWidget {
  const DiagnosticQuizScreen({super.key});

  @override
  State<DiagnosticQuizScreen> createState() =>
      _DiagnosticQuizScreenState();
}

class _DiagnosticQuizScreenState
    extends State<DiagnosticQuizScreen> {
  static const Color ivory = Color(0xFFFFFBF5);
  static const Color sage = Color(0xFF9DBCA5);
  static const Color dark = Color(0xFF51465F);
  static const Color lavender = Color(0xFFEAE1F4);
  static const Color selectedLavender = Color(0xFFF0EAF8);
  static const Color lavenderBorder = Color(0xFFB7A0D5);
  static const Color mutedText = Color(0xFF827889);

  final List<DiagnosticQuestion> questions =
      DiagnosticQuestionBank.questions;

  final Map<String, int> answers = {};

  int currentIndex = 0;
  int? selectedAnswer;
  bool isSubmitting = false;

  Future<void> nextQuestion() async {
    if (selectedAnswer == null || isSubmitting) return;

    answers[questions[currentIndex].id] = selectedAnswer!;

    if (currentIndex < questions.length - 1) {
      setState(() {
        currentIndex++;
        selectedAnswer = answers[questions[currentIndex].id];
      });
      return;
    }

    setState(() {
      isSubmitting = true;
    });

    final result = KnowledgeGapDetector.analyzeAnswers(
      answers,
    );

    try {
      await AssessmentHistory.instance.addResult(result);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Your results could not be saved. '
              'You can still view them.',
            ),
          ),
        );
      }
    }

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => DiagnosticResultsScreen(
          result: result,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (questions.isEmpty) {
      return Scaffold(
        backgroundColor: ivory,
        appBar: AppBar(
          title: const Text('Pathwise'),
          backgroundColor: ivory,
          foregroundColor: dark,
        ),
        body: const Center(
          child: Text(
            'No diagnostic questions are available yet.',
          ),
        ),
      );
    }

    final question = questions[currentIndex];
    final progress = (currentIndex + 1) / questions.length;

    return Scaffold(
      backgroundColor: ivory,
      appBar: AppBar(
        backgroundColor: ivory,
        elevation: 0,
        foregroundColor: dark,
        centerTitle: true,
        title: const Text(
          'Pathwise',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: dark,
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Your learning journey',
                style: TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.w600,
                  color: dark,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Every answer helps us understand '
                'your learning needs.',
                style: TextStyle(
                  fontSize: 14,
                  color: mutedText,
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 28),

              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 9,
                  backgroundColor: lavender,
                  valueColor:
                      const AlwaysStoppedAnimation<Color>(
                    sage,
                  ),
                ),
              ),

              const SizedBox(height: 12),

              Text(
                'Question ${currentIndex + 1} '
                'of ${questions.length}',
                style: const TextStyle(
                  fontSize: 13,
                  color: mutedText,
                  fontWeight: FontWeight.w500,
                ),
              ),

              const SizedBox(height: 30),

              Text(
                question.question,
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w600,
                  color: dark,
                  height: 1.4,
                ),
              ),

              const SizedBox(height: 25),

              // Answer choices
              Expanded(
                child: ListView.separated(
                  itemCount: question.options.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final isSelected =
                        selectedAnswer == index;

                    return InkWell(
                      onTap: isSubmitting
                          ? null
                          : () {
                              setState(() {
                                selectedAnswer = index;
                              });
                            },
                      borderRadius:
                          BorderRadius.circular(18),
                      child: AnimatedContainer(
                        duration: const Duration(
                          milliseconds: 180,
                        ),
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? selectedLavender
                              : Colors.white,
                          borderRadius:
                              BorderRadius.circular(18),
                          border: Border.all(
                            color: isSelected
                                ? lavenderBorder
                                : const Color(0xFFECE6E7),
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              isSelected
                                  ? Icons.radio_button_checked
                                  : Icons.radio_button_unchecked,
                              color: isSelected
                                  ? const Color(0xFF9678B8)
                                  : const Color(0xFFB7AEBB),
                            ),

                            const SizedBox(width: 14),

                            Expanded(
                              child: Text(
                                question.options[index],
                                style: const TextStyle(
                                  fontSize: 15,
                                  color: dark,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: selectedAnswer == null ||
                          isSubmitting
                      ? null
                      : nextQuestion,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: sage,
                    foregroundColor: dark,
                    disabledBackgroundColor:
                        const Color(0xFFE8E4E8),
                    disabledForegroundColor: mutedText,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(18),
                    ),
                  ),
                  child: isSubmitting
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: dark,
                          ),
                        )
                      : Text(
                          currentIndex ==
                                  questions.length - 1
                              ? 'See my results'
                              : 'Continue',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =====================================================
// DIAGNOSTIC RESULTS SCREEN
// =====================================================

class DiagnosticResultsScreen extends StatelessWidget {
  final DiagnosticResult result;

  const DiagnosticResultsScreen({
    super.key,
    required this.result,
  });

  static const Color ivory = Color(0xFFFFFBF5);
  static const Color dark = Color(0xFF51465F);
  static const Color sage = Color(0xFF9DBCA5);
  static const Color mutedText = Color(0xFF827889);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ivory,
      appBar: AppBar(
        title: const Text('Your results'),
        backgroundColor: ivory,
        foregroundColor: dark,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text(
            'A little clarity goes a long way',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w600,
              color: dark,
            ),
          ),

          const SizedBox(height: 12),

          const Text(
            'Here is what your answers suggest. '
            'These are starting points, not final judgments.',
            style: TextStyle(
              fontSize: 15,
              color: mutedText,
              height: 1.5,
            ),
          ),

          const SizedBox(height: 24),

          // Overall accuracy card
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFFE6F0E8),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                const Text(
                  'Diagnostic accuracy',
                  style: TextStyle(color: dark),
                ),

                const SizedBox(height: 8),

                Text(
                  '${result.overallAccuracy}%',
                  style: const TextStyle(
                    fontSize: 44,
                    fontWeight: FontWeight.bold,
                    color: dark,
                  ),
                ),

                Text(
                  '${result.correctAnswers} of '
                  '${result.totalQuestions} correct',
                  style: const TextStyle(color: dark),
                ),
              ],
            ),
          ),

          const SizedBox(height: 30),

          const Text(
            'Your concept breakdown',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: dark,
            ),
          ),

          const SizedBox(height: 14),

          // Concept performance cards
          ...result.conceptPerformance.map((performance) {
            final concept = KnowledgeGraph.getConcept(
              performance.conceptId,
            );

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: const Color(0xFFF0EBEE),
                ),
              ),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Text(
                    concept?.name ??
                        performance.conceptId,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                      color: dark,
                    ),
                  ),

                  const SizedBox(height: 10),

                  LinearProgressIndicator(
                    value: performance.accuracy,
                    minHeight: 8,
                    borderRadius:
                        BorderRadius.circular(8),
                    backgroundColor:
                        const Color(0xFFECE6F0),
                    color: performance.needsReview
                        ? const Color(0xFFE0B5A8)
                        : sage,
                  ),

                  const SizedBox(height: 8),

                  Text(
                    '${performance.percentage}% correct',
                    style: const TextStyle(
                      fontSize: 12,
                      color: mutedText,
                    ),
                  ),
                ],
              ),
            );
          }),

          const SizedBox(height: 24),

          const Text(
            'Suggested learning order',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: dark,
            ),
          ),

          const SizedBox(height: 12),

          if (result.recommendedConceptIds.isEmpty)
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFFE6F0E8),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Text(
                'No specific review areas were flagged '
                'by this short diagnostic.',
                style: TextStyle(
                  color: dark,
                  height: 1.5,
                ),
              ),
            )
          else
            ...result.recommendedConceptIds
                .asMap()
                .entries
                .map((entry) {
              final concept = KnowledgeGraph.getConcept(
                entry.value,
              );

              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius:
                      BorderRadius.circular(18),
                ),
                child: ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 5,
                  ),
                  leading: CircleAvatar(
                    backgroundColor:
                        const Color(0xFFEAE1F4),
                    child: Text(
                      '${entry.key + 1}',
                      style: const TextStyle(
                        color: dark,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  title: Text(
                    concept?.name ?? entry.value,
                    style: const TextStyle(
                      color: dark,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    concept?.description ?? '',
                    style: const TextStyle(
                      fontSize: 12,
                      color: mutedText,
                    ),
                  ),
                ),
              );
            }),

          const SizedBox(height: 28),

          // Adaptive learning path button
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton.icon(
              onPressed: () {
                final path =
                    LearningPathGenerator.generate(result);

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => LearningPathScreen(
                      learningPath: path,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.route_rounded),
              label: const Text(
                'Explore my learning path',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    const Color(0xFFEAE1F4),
                foregroundColor: dark,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(18),
                ),
              ),
            ),
          ),
          
const SizedBox(height: 14),

SizedBox(
  width: double.infinity,
  height: 54,
  child: OutlinedButton.icon(
    onPressed: () {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => KnowledgeMapScreen(
            diagnosticResult: result,
          ),
        ),
      );
    },
    icon: const Icon(Icons.account_tree_outlined),
    label: const Text('Explore my knowledge map'),
    style: OutlinedButton.styleFrom(
      foregroundColor: dark,
      side: const BorderSide(
        color: Color(0xFFB7A0D5),
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
    ),
  ),
),


          const SizedBox(height: 14),

          // Mastery report button
          SizedBox(
            width: double.infinity,
            height: 54,
            child: OutlinedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        const MasteryReportScreen(),
                  ),
                );
              },
              icon: const Icon(
                Icons.insights_rounded,
              ),
              label: const Text(
                'View my mastery report',
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: dark,
                side: const BorderSide(
                  color: Color(0xFFB7A0D5),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(18),
                ),
              ),
            ),
          ),

          const SizedBox(height: 14),

          // Back to Flourish button
          SizedBox(
            width: double.infinity,
            height: 54,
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
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
