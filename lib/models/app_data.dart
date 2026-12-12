

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'study_session.dart';


class AppData extends ChangeNotifier {
  // Singleton instance
  AppData._();

  static final AppData instance = AppData._();
  
bool _isLoading = false;

@override
void notifyListeners() {
  super.notifyListeners();

  if (!_isLoading) {
    saveData().catchError((Object error) {
      debugPrint('Unable to save Flourish data: $error');
    });
  }
}


  // ==========================================
  // STUDY DATA
  // ==========================================

  int totalStudyMinutes = 0;
  int completedSessions = 0;

  final List<StudySession> studySessions = [];

  // ==========================================
  // PLANT XP AND FLOWER COINS
  // ==========================================

  int plantXP = 0;
  int flowerCoins = 0;

  int get plantLevel => (plantXP ~/ 100) + 1;

  // ==========================================
  // SUBJECTS AND SUBJECT XP
  // ==========================================

  final Map<String, int> subjectXP = {
    'Mathematics': 0,
    'Science': 0,
    'English': 0,
    'History': 0,
    'Computer Science': 0,
    'Physics': 0,
    'Chemistry': 0,
    'Biology': 0,
    'Foreign Languages': 0,
  };

  List<String> get subjects => subjectXP.keys.toList();

  void addSubject(String name) {
    final subject = name.trim();

    if (subject.isEmpty) return;

    final alreadyExists = subjectXP.keys.any(
      (existing) =>
          existing.toLowerCase() == subject.toLowerCase(),
    );

    if (alreadyExists) return;

    subjectXP[subject] = 0;
    notifyListeners();
  }

  int getSubjectXP(String subject) {
    return subjectXP[subject] ?? 0;
  }

  double getSubjectGrowth(String subject) {
    return (getSubjectXP(subject) / 100).clamp(0.0, 1.0);
  }

  void addSubjectXP(String subject, int xp) {
    if (!subjectXP.containsKey(subject) || xp <= 0) {
      return;
    }

    subjectXP[subject] = subjectXP[subject]! + xp;

    notifyListeners();
  }

  // ==========================================
  // STUDY SESSION TRACKING
  // ==========================================

  void saveStudySession(
    int durationSeconds, {
    String subject = 'General',
    int? focusRating,
  }) {
    if (durationSeconds <= 0) return;

    if (focusRating != null &&
        (focusRating < 1 || focusRating > 5)) {
      return;
    }

    final session = StudySession(
      subject: subject,
      durationSeconds: durationSeconds,
      completedAt: DateTime.now(),
      focusRating: focusRating,
    );

    studySessions.add(session);

    totalStudyMinutes += (durationSeconds / 60).ceil();
    completedSessions++;

    final earnedXP = durationSeconds ~/ 60;

    plantXP += earnedXP;
    flowerCoins += earnedXP;

    notifyListeners();
  }

  // ==========================================
  // QUIZ TRACKING
  // ==========================================

  int totalCorrectAnswers = 0;
  int totalQuizQuestions = 0;

  final List<String> missedTopics = [];

  int get quizAccuracy {
    if (totalQuizQuestions == 0) return 0;

    return (totalCorrectAnswers /
            totalQuizQuestions *
            100)
        .round();
  }

  void saveQuizResult({
    required int correctAnswers,
    required int totalQuestions,
    required List<String> topicsMissed,
  }) {
    if (totalQuestions <= 0 ||
        correctAnswers < 0 ||
        correctAnswers > totalQuestions) {
      return;
    }

    totalCorrectAnswers += correctAnswers;
    totalQuizQuestions += totalQuestions;

    missedTopics.addAll(topicsMissed);

    plantXP += correctAnswers * 10;

    notifyListeners();
  }

  // ==========================================
  // ADAPTIVE PRACTICE TRACKING
  // ==========================================

  int totalPracticeQuestions = 0;
  int totalPracticeCorrect = 0;

  int get practiceAccuracy {
    if (totalPracticeQuestions == 0) return 0;

    return (totalPracticeCorrect /
            totalPracticeQuestions *
            100)
        .round();
  }

  void savePracticeResult({
    required int correctAnswers,
    required int totalQuestions,
  }) {
    if (totalQuestions <= 0 ||
        correctAnswers < 0 ||
        correctAnswers > totalQuestions) {
      return;
    }

    totalPracticeCorrect += correctAnswers;
    totalPracticeQuestions += totalQuestions;

    plantXP += correctAnswers * 5;

    notifyListeners();
  }

  // ==========================================
  // FLOWER SHOP AND INVENTORY
  // ==========================================

  final Map<String, int> inventory = {};

  final Map<String, int> placedDecorations = {};

  int ownedQuantity(String itemName) {
    return inventory[itemName] ?? 0;
  }

  int placedQuantity(String itemName) {
    return placedDecorations[itemName] ?? 0;
  }

  bool purchaseItem(String itemName, int price) {
    if (price < 0 || flowerCoins < price) {
      return false;
    }

    flowerCoins -= price;

    inventory[itemName] = ownedQuantity(itemName) + 1;

    notifyListeners();

    return true;
  }

  // ==========================================
  // PLACE GARDEN DECORATIONS
  // ==========================================

  bool placeDecoration(String itemName) {
    final owned = ownedQuantity(itemName);
    final placed = placedQuantity(itemName);

    if (placed >= owned) {
      return false;
    }

    placedDecorations[itemName] = placed + 1;

    notifyListeners();

    return true;
  }

  // ==========================================
  // REMOVE GARDEN DECORATIONS
  // ==========================================

  bool removeDecoration(String itemName) {
    final placed = placedQuantity(itemName);

    if (placed <= 0) {
      return false;
    }

    if (placed == 1) {
      placedDecorations.remove(itemName);
    } else {
      placedDecorations[itemName] = placed - 1;
    }

    notifyListeners();

    return true;
  }
  
Future<void> saveData() async {
  final prefs = await SharedPreferences.getInstance();

  final data = {
    'totalStudyMinutes': totalStudyMinutes,
    'completedSessions': completedSessions,
    'totalCorrectAnswers': totalCorrectAnswers,
    'totalQuizQuestions': totalQuizQuestions,
    'plantXP': plantXP,
    'flowerCoins': flowerCoins,
    'subjectXP': subjectXP,
    'inventory': inventory,
    'placedDecorations': placedDecorations,
    'missedTopics': missedTopics,
    'totalPracticeQuestions': totalPracticeQuestions,
    'totalPracticeCorrect': totalPracticeCorrect,
    'studySessions':
        studySessions.map((session) => session.toJson()).toList(),
  };

  await prefs.setString('flourish_data', jsonEncode(data));
}

Future<void> loadData() async {
  final prefs = await SharedPreferences.getInstance();
  final saved = prefs.getString('flourish_data');

  if (saved == null) return;
  _isLoading = true;

  try {
    final data = jsonDecode(saved) as Map<String, dynamic>;

    totalStudyMinutes = data['totalStudyMinutes'] ?? 0;
    completedSessions = data['completedSessions'] ?? 0;
    totalCorrectAnswers = data['totalCorrectAnswers'] ?? 0;
    totalQuizQuestions = data['totalQuizQuestions'] ?? 0;
    plantXP = data['plantXP'] ?? 0;
    flowerCoins = data['flowerCoins'] ?? 0;

    if (data['subjectXP'] is Map) {
      subjectXP.addAll(
        Map<String, int>.from(data['subjectXP']),
      );
    }

    inventory
      ..clear()
      ..addAll(
        Map<String, int>.from(data['inventory'] ?? {}),
      );

    placedDecorations
      ..clear()
      ..addAll(
        Map<String, int>.from(
          data['placedDecorations'] ?? {},
        ),
      );

    missedTopics
      ..clear()
      ..addAll(
        List<String>.from(data['missedTopics'] ?? []),
      );

    totalPracticeQuestions =
        data['totalPracticeQuestions'] ?? 0;
    totalPracticeCorrect =
        data['totalPracticeCorrect'] ?? 0;

    studySessions
      ..clear()
      ..addAll(
        (data['studySessions'] as List<dynamic>? ?? [])
            .map(
              (item) => StudySession.fromJson(
                Map<String, dynamic>.from(item as Map),
              ),
            ),
      );


  } catch (error) {
    debugPrint('Unable to load Flourish data: $error');
  } finally {
    _isLoading = false;
    notifyListeners();
  }

}

}
