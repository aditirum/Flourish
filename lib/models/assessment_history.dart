
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'diagnostic_result.dart';

class AssessmentRecord {
  final DateTime completedAt;
  final int correctAnswers;
  final int totalQuestions;
  final Map<String, int> correctByConcept;
  final Map<String, int> totalByConcept;

  const AssessmentRecord({
    required this.completedAt,
    required this.correctAnswers,
    required this.totalQuestions,
    required this.correctByConcept,
    required this.totalByConcept,
  });

  int get accuracy => totalQuestions == 0
      ? 0
      : (correctAnswers / totalQuestions * 100).round();

  factory AssessmentRecord.fromResult(DiagnosticResult result) {
    return AssessmentRecord(
      completedAt: result.completedAt,
      correctAnswers: result.correctAnswers,
      totalQuestions: result.totalQuestions,
      correctByConcept: {
        for (final item in result.conceptPerformance)
          item.conceptId: item.correct,
      },
      totalByConcept: {
        for (final item in result.conceptPerformance)
          item.conceptId: item.total,
      },
    );
  }

  Map<String, dynamic> toJson() => {
        'completedAt': completedAt.toIso8601String(),
        'correctAnswers': correctAnswers,
        'totalQuestions': totalQuestions,
        'correctByConcept': correctByConcept,
        'totalByConcept': totalByConcept,
      };

  factory AssessmentRecord.fromJson(Map<String, dynamic> json) {
    Map<String, int> readCounts(dynamic raw) {
      if (raw is! Map) return {};
      return raw.map(
        (key, value) => MapEntry(
          key.toString(),
          (value as num).toInt(),
        ),
      );
    }

    return AssessmentRecord(
      completedAt: DateTime.parse(json['completedAt'] as String),
      correctAnswers: (json['correctAnswers'] as num).toInt(),
      totalQuestions: (json['totalQuestions'] as num).toInt(),
      correctByConcept: readCounts(json['correctByConcept']),
      totalByConcept: readCounts(json['totalByConcept']),
    );
  }
}

class AssessmentHistory extends ChangeNotifier {
  AssessmentHistory._();

  static final AssessmentHistory instance = AssessmentHistory._();

  static const String _key = 'pathwise_assessments_v1';

  final List<AssessmentRecord> _records = [];
  bool _loaded = false;

  List<AssessmentRecord> get records =>
      List.unmodifiable(_records);

  bool get isLoaded => _loaded;

  Future<void> load() async {
    if (_loaded) return;

    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList(_key) ?? [];

    _records.clear();

    for (final item in saved) {
      try {
        final decoded = jsonDecode(item) as Map<String, dynamic>;
        _records.add(AssessmentRecord.fromJson(decoded));
      } catch (_) {
        // Skip invalid saved entries without crashing the app.
      }
    }

    _loaded = true;
    notifyListeners();
  }

  Future<void> addResult(DiagnosticResult result) async {
    await load();

    _records.add(AssessmentRecord.fromResult(result));
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _key,
      _records.map((record) => jsonEncode(record.toJson())).toList(),
    );
  }
}
