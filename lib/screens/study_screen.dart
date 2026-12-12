import 'dart:async';

import 'package:flutter/material.dart';

import 'quiz_screen.dart';
import '../models/app_data.dart';

class StudyScreen extends StatefulWidget {
  const StudyScreen({super.key});

  @override
  State<StudyScreen> createState() => _StudyScreenState();
}

class _StudyScreenState extends State<StudyScreen> {

String selectedSubject = 'Science';

List<String> get subjects => AppData.instance.subjects;
  Timer? _timer;

  int _seconds = 0;
  bool _isStudying = false;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

Future<void> _chooseSubject() async {
  final controller = TextEditingController();

  await showDialog<void>(
    context: context,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (context, _) {
          return AlertDialog(
            title: const Text('Choose your subject 🌸'),
            content: SizedBox(
              width: double.maxFinite,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
RadioGroup<String>(
  groupValue: selectedSubject,
  onChanged: (value) {
    if (value == null) return;

    setState(() {
      selectedSubject = value;
    });

    Navigator.pop(dialogContext);
  },
  child: Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      ...subjects.map(
        (subject) => RadioListTile<String>(
          title: Text(subject),
          value: subject,
        ),
      ),
    ],
  ),
),

                    const Divider(),
                    TextField(
                      controller: controller,
                      decoration: const InputDecoration(
                        labelText: 'Add custom subject',
                        hintText: 'e.g. AP Calculus BC',
                      ),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () {
                        final name = controller.text.trim();

                        if (name.isEmpty) return;

                        final existing = subjects.where(
                          (s) => s.toLowerCase() == name.toLowerCase(),
                        );

                        setState(() {
                          if (existing.isEmpty) {
                    AppData.instance.addSubject(name);
                            selectedSubject = name;
                          } else {
                            selectedSubject = existing.first;
                          }
                        });

                        Navigator.pop(dialogContext);
                      },
                      child: const Text('ADD SUBJECT'),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    },
  );

  controller.dispose();
}

  void _startTimer() {
    if (_isStudying) return;

    setState(() {
      _isStudying = true;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;

      setState(() {
        _seconds++;
      });
    });
  }

  void _pauseTimer() {
    _timer?.cancel();

    setState(() {
      _isStudying = false;
    });
  }

  void _finishSession() {
    _timer?.cancel();

    if (_seconds == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Start studying before finishing a session.'),
        ),
      );
      return;
    }


AppData.instance.saveStudySession(
  _seconds,
  subject: selectedSubject,
);

    final earnedXP = _seconds ~/ 60;

AppData.instance.addSubjectXP(
  selectedSubject,
  earnedXP,
);

    final minutes = (_seconds / 60).ceil();

    setState(() {
      _seconds = 0;
      _isStudying = false;
    });

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Session Complete! 🌱'),
          content: Text(
            'You completed a $minutes-minute study session. '
            'Your progress has been saved!',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('DONE'),
            ),
          ],
        );
      },
    );
  }

  void _showFocusCheckIn() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'How focused are you?',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF253128),
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'This helps Flourish personalize your study session.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, color: Color(0xFF68736B)),
              ),

              const SizedBox(height: 24),

              _FocusOption(
                emoji: '😣',
                text: 'Very distracted',
                onTap: () => Navigator.pop(context),
              ),

              _FocusOption(
                emoji: '😐',
                text: 'Somewhat distracted',
                onTap: () => Navigator.pop(context),
              ),

              _FocusOption(
                emoji: '🙂',
                text: 'Pretty focused',
                onTap: () => Navigator.pop(context),
              ),

              _FocusOption(
                emoji: '🔥',
                text: 'Extremely focused',
                onTap: () => Navigator.pop(context),
              ),

              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }

  String _formatTime() {
    final minutes = _seconds ~/ 60;
    final seconds = _seconds % 60;

    return '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8F3),

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF253128)),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text(
          'Study Session',
          style: TextStyle(
            color: Color(0xFF253128),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
          child: Column(
            children: [
              // Subject card
             
GestureDetector(
onTap: _seconds > 0 ? null : _chooseSubject,
  child: Container(
    width: double.infinity,
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(
      color: const Color(0xFFDCD0F3),
      borderRadius: BorderRadius.circular(26),
    ),
    child: Column(
      children: [
        const Text(
          '🌸',
          style: TextStyle(fontSize: 48),
        ),
        const SizedBox(height: 8),
        Text(
          selectedSubject,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Color(0xFF51465F),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          _isStudying
              ? 'Your subject is locked during this session'
              : 'Tap to change or add a subject',
          style: const TextStyle(
            fontSize: 14,
            color: Color(0xFF51465F),
          ),
        ),
      ],
    ),
  ),
),


              const Spacer(),

              // Timer
              const Text(
                'Study time',
                style: TextStyle(fontSize: 16, color: Color(0xFF68736B)),
              ),

              const SizedBox(height: 8),

              Text(
                _formatTime(),
                style: const TextStyle(
                  fontSize: 64,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF253128),
                ),
              ),

              const SizedBox(height: 8),

              Text(
                _isStudying ? 'Stay focused 🌱' : 'Ready when you are',
                style: const TextStyle(fontSize: 16, color: Color(0xFF68736B)),
              ),

              const Spacer(),

              // Start/Pause button
              SizedBox(
                width: double.infinity,
                height: 58,
                child: ElevatedButton(
                  onPressed: _isStudying ? _pauseTimer : _startTimer,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4F7D55),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: Text(
                    _isStudying ? 'PAUSE SESSION' : 'START SESSION',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              SizedBox(
                width: double.infinity,
                height: 56,
                child: OutlinedButton(
                  onPressed: _finishSession,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF4F7D55),
                    side: const BorderSide(color: Color(0xFF4F7D55)),
                  ),
                  child: const Text('FINISH SESSION'),
                ),
              ),

              const SizedBox(height: 12),

              // Focus check-in
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton(
                  onPressed: _showFocusCheckIn,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF4F7D55),
                    side: const BorderSide(color: Color(0xFF4F7D55)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: const Text(
                    'CHECK IN ON MY FOCUS',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const QuizScreen(),
                      ),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF4F7D55),
                    side: const BorderSide(color: Color(0xFF4F7D55)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: const Text(
                    'TAKE QUICK QUIZ',
                    style: TextStyle(fontWeight: FontWeight.bold),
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

class _FocusOption extends StatelessWidget {
  final String emoji;
  final String text;
  final VoidCallback onTap;

  const _FocusOption({
    required this.emoji,
    required this.text,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: OutlinedButton(
          onPressed: onTap,
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFF253128),
            side: const BorderSide(color: Color(0xFFE3E7E1)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: Row(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 22)),

              const SizedBox(width: 14),

              Text(
                text,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
