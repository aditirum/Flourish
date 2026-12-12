
import 'package:flutter/material.dart';
import '../models/app_data.dart';

class AdaptivePracticeScreen extends StatefulWidget {
  final List<String> weakTopics;

  const AdaptivePracticeScreen({
    super.key,
    required this.weakTopics,
  });

  @override
  State<AdaptivePracticeScreen> createState() =>
      _AdaptivePracticeScreenState();
}

class _AdaptivePracticeScreenState extends State<AdaptivePracticeScreen> {
  int currentQuestion = 0;
  int? selectedAnswer;
  int practiceScore = 0;

  final Map<String, Map<String, dynamic>> practiceBank = {
    "Newton's Laws": {
      'question':
          'A 4 kg object experiences a net force of 20 N. '
          'What is its acceleration?',
      'answers': ['4 m/s²', '5 m/s²', '16 m/s²', '80 m/s²'],
      'correct': 1,
    },
    'Net Force': {
      'question':
          'Two horizontal forces of 12 N right and 5 N left '
          'act on an object. What is the net force?',
      'answers': ['17 N right', '7 N right', '7 N left', '60 N'],
      'correct': 1,
    },
    'Equilibrium': {
      'question':
          'An object moves at a constant velocity. '
          'What is the net force acting on it?',
      'answers': ['Zero', 'Equal to its mass', 'Increasing', 'Negative'],
      'correct': 0,
    },
  };

  @override
  Widget build(BuildContext context) {
    final topics = widget.weakTopics
        .where((topic) => practiceBank.containsKey(topic))
        .toSet()
        .toList();

    if (topics.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Adaptive Practice')),
        body: const Center(child: Text('No practice questions available.')),
      );
    }

    final topic = topics[currentQuestion];
    final question = practiceBank[topic]!;
    final answers = question['answers'] as List<String>;
    final correctIndex = question['correct'] as int;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8F3),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F8F3),
        title: const Text('Adaptive Practice'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Practice ${currentQuestion + 1} of ${topics.length}',
                style: const TextStyle(color: Color(0xFF68736B)),
              ),
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: (currentQuestion + 1) / topics.length,
                color: const Color(0xFF4F7D55),
              ),
              const SizedBox(height: 28),
              Text(
                'Reviewing: $topic',
                style: const TextStyle(
                  color: Color(0xFF4F7D55),
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                question['question'] as String,
                style: const TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: ListView.builder(
                  itemCount: answers.length,
                  itemBuilder: (context, index) {
                    final answered = selectedAnswer != null;
                    final isCorrect = index == correctIndex;
                    final isSelected = index == selectedAnswer;

                    Color color = Colors.white;

                    if (answered && isCorrect) {
                      color = const Color(0xFFDCEBD8);
                    } else if (answered && isSelected) {
                      color = const Color(0xFFFFE4E1);
                    }

                    return Card(
                      color: color,
                      child: ListTile(
                        title: Text(answers[index]),
onTap: answered
    ? null
    : () {
        setState(() {
          selectedAnswer = index;

          if (index == correctIndex) {
            practiceScore++;
          }
        });
      },
                      ),
                    );
                  },
                ),
              ),
 
              if (selectedAnswer != null)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      if (currentQuestion < topics.length - 1) {
                        setState(() {
                          currentQuestion++;
                          selectedAnswer = null;
                        });
} else {
  AppData.instance.savePracticeResult(
    correctAnswers: practiceScore,
    totalQuestions: topics.length,
  );

  showDialog(
                          context: context,
                          barrierDismissible: false,
                          builder: (dialogContext) {
                            final percentage =
                                (practiceScore / topics.length * 100).round();

                            return AlertDialog(
                              title: const Text('Practice Complete! 🌱'),
                              content: Text(
                                'You answered $practiceScore out of '
                                '${topics.length} practice questions correctly.\n\n'
                                'Practice Accuracy: $percentage%\n\n'
                                'Keep reviewing your weak topics to strengthen '
                                'your understanding!',
                              ),
                              actions: [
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
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4F7D55),
                      foregroundColor: Colors.white,
                    ),
                    child: Text(
                      currentQuestion == topics.length - 1
                          ? 'FINISH PRACTICE'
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
