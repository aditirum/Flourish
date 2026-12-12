
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MasteryTracker extends ChangeNotifier {
  MasteryTracker._();

  static final MasteryTracker instance = MasteryTracker._();

  static const String _storageKey =
      'pathwise_completed_concepts_v1';

  final Set<String> _completedConceptIds = {};

  bool _loaded = false;

  bool get isLoaded => _loaded;

  bool isCompleted(String conceptId) {
    return _completedConceptIds.contains(conceptId);
  }

  int completedCount(Iterable<String> conceptIds) {
    return conceptIds
        .where((id) => _completedConceptIds.contains(id))
        .length;
  }

  Future<void> load() async {
    if (_loaded) return;

    final prefs = await SharedPreferences.getInstance();

    _completedConceptIds
      ..clear()
      ..addAll(
        prefs.getStringList(_storageKey) ?? <String>[],
      );

    _loaded = true;
    notifyListeners();
  }

  Future<void> setCompleted(
    String conceptId,
    bool completed,
  ) async {
    if (!_loaded) {
      await load();
    }

    if (completed) {
      _completedConceptIds.add(conceptId);
    } else {
      _completedConceptIds.remove(conceptId);
    }

    notifyListeners();

    final prefs = await SharedPreferences.getInstance();

    await prefs.setStringList(
      _storageKey,
      _completedConceptIds.toList(),
    );
  }
}
