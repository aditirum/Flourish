
import 'package:flutter/material.dart';
import '../models/app_data.dart';
import 'adaptive_practice_screen.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int currentQuestion = 0;
  int score = 0;
  bool resultsSaved = false;
  int? selectedAnswer;
  bool answered = false;
  final List<String> missedTopics = [];

  final List<Map<String, dynamic>> questions = [
    {
      'question': "What is Newton's Second Law?",
      'answers': [
        'F = mv',
        'F = ma',
        'F = mg',
        'F = m/a',
      ],
      'correct': 1,
      'topic': 'Newton\'s Laws',
    },
    {
      'question': 'A 5 kg object accelerates at 3 m/s². What is the net force?',
      'answers': [
        '8 N',
        '15 N',
        '1.67 N',
        '30 N',
      ],
      'correct': 1,
      'topic': 'Net Force',
    },
    {
      'question': 'If the net force on an object is zero, what happens?',
      'answers': [
        'It must stop moving',
        'It accelerates',
        'Its velocity remains constant',
        'Its mass becomes zero',
      ],
      'correct': 2,
      'topic': 'Equilibrium',
    },
  ];


void selectAnswer(int index) {
  if (answered) return;

  setState(() {
    selectedAnswer = index;
    answered = true;

    if (index == questions[currentQuestion]['correct']) {
      score++;
    } else {
      missedTopics.add(
        questions[currentQuestion]['topic'] as String,
      );
    }
  });
}

  void nextQuestion() {
    if (currentQuestion < questions.length - 1) {
      setState(() {
        currentQuestion++;
        selectedAnswer = null;
        answered = false;
      });
    } else {
      showResults();
    }
  }



void showResults() {
  final percentage = (score / questions.length * 100).round();
if (!resultsSaved) {
  resultsSaved = true;

  AppData.instance.saveQuizResult(
    correctAnswers: score,
    totalQuestions: questions.length,
    topicsMissed: missedTopics,
  );
}

  String recommendation;

  if (missedTopics.isEmpty) {
    recommendation =
        'Excellent work! You demonstrated a strong understanding '
        'of these concepts. Try more challenging questions next.';
  } else {
    final topics = missedTopics.toSet().join(', ');

    recommendation =
        'You may benefit from reviewing: $topics.\n\n'
        'Spend 10 minutes reviewing these concepts, '
        'then take another short quiz to check your understanding.';
  }

  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) {
      return AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        title: const Text('Your Learning Insights 🌱'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Quiz Score: $score/${questions.length} ($percentage%)',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Your Personalized Recommendation',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF4F7D55),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                recommendation,
                style: const TextStyle(
                  fontSize: 15,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),

actions: [
  if (missedTopics.isNotEmpty)
    TextButton(
      onPressed: () {
        Navigator.pop(dialogContext);

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => AdaptivePracticeScreen(
              weakTopics: List<String>.from(missedTopics),
            ),
          ),
        );
      },
      child: const Text('PRACTICE WEAK TOPICS'),
    ),
  TextButton(
    onPressed: () {
      Navigator.pop(dialogContext);
      Navigator.pop(context);
    },
    child: const Text('DONE'),
  ),
],

      );
    },
  );
}

  @override
  Widget build(BuildContext context) {
    final question = questions[currentQuestion];
    final answers = question['answers'] as List<String>;
    final correctIndex = question['correct'] as int;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8F3),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F8F3),
        title: const Text('Quick Quiz'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Question ${currentQuestion + 1} of ${questions.length}',
                style: const TextStyle(color: Color(0xFF68736B)),
              ),
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: (currentQuestion + 1) / questions.length,
                color: const Color(0xFF4F7D55),
                backgroundColor: const Color(0xFFDCEBD8),
                minHeight: 8,
              ),
              const SizedBox(height: 30),
              const Text(
                'Physics • Forces',
                style: TextStyle(
                  color: Color(0xFF4F7D55),
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                question['question'] as String,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF253128),
                ),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: ListView.builder(
                  itemCount: answers.length,
                  itemBuilder: (context, index) {
                    final isCorrect = index == correctIndex;
                    final isSelected = selectedAnswer == index;

                    Color background = Colors.white;
                    Color border = const Color(0xFFE3E7E1);

                    if (answered && isCorrect) {
                      background = const Color(0xFFDCEBD8);
                      border = const Color(0xFF4F7D55);
                    } else if (answered && isSelected) {
                      background = const Color(0xFFFFE4E1);
                      border = Colors.redAccent;
                    }

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: InkWell(
                        onTap: () => selectAnswer(index),
                        borderRadius: BorderRadius.circular(18),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: background,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: border, width: 1.5),
                          ),
                          child: Text(
                            '${String.fromCharCode(65 + index)}. ${answers[index]}',
                            style: const TextStyle(
                              fontSize: 16,
                              color: Color(0xFF253128),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              if (answered)
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: nextQuestion,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4F7D55),
                      foregroundColor: Colors.white,
                    ),
                    child: Text(
                      currentQuestion == questions.length - 1
                          ? 'SEE RESULTS'
                          : 'NEXT QUESTION',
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
