import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StudyPlannerScreen extends StatefulWidget {
  const StudyPlannerScreen({super.key});
  @override
  State<StudyPlannerScreen> createState() => _StudyPlannerScreenState();
}

class _StudyPlannerScreenState extends State<StudyPlannerScreen> {
  static const _key = 'flourish_study_plan_v1';
  final List<Map<String, dynamic>> tasks = [];
  final title = TextEditingController();
  String subject = 'Physics';
  DateTime due = DateTime.now().add(const Duration(days: 3));
  static const subjects = ['Physics','Mathematics','Computer Science','Chemistry','Biology','English','History','Languages','Other'];

  @override
  void initState() { super.initState(); _load(); }
  @override
  void dispose() { title.dispose(); super.dispose(); }
  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    final saved = p.getStringList(_key) ?? [];
    if (!mounted) return;
    setState(() { for (final item in saved) { try { tasks.add(Map<String,dynamic>.from(jsonDecode(item) as Map)); } catch (_) {} } });
  }
  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setStringList(_key, tasks.map(jsonEncode).toList());
  }
  Future<void> _add() async {
    title.clear(); subject = 'Physics'; due = DateTime.now().add(const Duration(days: 3));
    await showDialog<void>(context: context, builder: (dialogContext) => StatefulBuilder(builder: (context, refresh) => AlertDialog(
      title: const Text('Add study task'),
      content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: title, autofocus: true, maxLength: 70, decoration: const InputDecoration(labelText: 'Task / test', hintText: 'Unit 3 test')),
        DropdownButtonFormField<String>(initialValue: subject, decoration: const InputDecoration(labelText: 'Subject'),
          items: [for (final s in subjects) DropdownMenuItem(value: s, child: Text(s))], onChanged: (v) { if (v != null) refresh(() => subject = v); }),
        const SizedBox(height: 12),
        OutlinedButton.icon(icon: const Icon(Icons.calendar_month), label: Text('${due.month}/${due.day}/${due.year}'),
          onPressed: () async { final date = await showDatePicker(context: context, initialDate: due, firstDate: DateTime.now().subtract(const Duration(days: 1)), lastDate: DateTime.now().add(const Duration(days: 730))); if (date != null) refresh(() => due = date); }),
      ])),
      actions: [TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
        FilledButton(onPressed: () { if (title.text.trim().isEmpty) return; setState(() => tasks.add({'title': title.text.trim(), 'subject': subject, 'due': due.toIso8601String(), 'done': false})); _save(); Navigator.pop(dialogContext); }, child: const Text('Add'))],
    )));
  }
  @override
  Widget build(BuildContext context) {
    final ordered = tasks.toList()..sort((a,b) => (a['due'] as String).compareTo(b['due'] as String));
    return Scaffold(backgroundColor: const Color(0xFFFFFAF1), appBar: AppBar(title: const Text('Study plan')),
      floatingActionButton: FloatingActionButton.extended(onPressed: _add, icon: const Icon(Icons.add), label: const Text('Add task')),
      body: ListView(padding: const EdgeInsets.all(18), children: [
        ClipRRect(borderRadius: BorderRadius.circular(22), child: Image.asset('assets/images/storybook/learn_art.jpg', height: 135, fit: BoxFit.cover)),
        const SizedBox(height: 14),
        if (tasks.isEmpty) const Padding(padding: EdgeInsets.all(22), child: Text('No tasks yet.')),
        for (final task in ordered) Card(color: Colors.white, child: CheckboxListTile(
          value: task['done'] == true,
          title: Text(task['title'] as String, style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Text('${task['subject']} · ${_date(task['due'] as String)}'),
          secondary: IconButton(icon: const Icon(Icons.delete_outline), tooltip: 'Delete', onPressed: () { setState(() => tasks.remove(task)); _save(); }),
          onChanged: (v) { setState(() => task['done'] = v ?? false); _save(); },
        )),
        const SizedBox(height: 80),
      ]),
    );
  }
  String _date(String raw) { final d = DateTime.parse(raw); return '${d.month}/${d.day}/${d.year}'; }
}
