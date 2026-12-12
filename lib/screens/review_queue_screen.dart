import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ReviewQueueScreen extends StatefulWidget {
  const ReviewQueueScreen({super.key});
  @override
  State<ReviewQueueScreen> createState() => _ReviewQueueScreenState();
}

class _ReviewQueueScreenState extends State<ReviewQueueScreen> {
  List<Map<String,dynamic>> history = [];
  List<String> review = [];
  String subject = '';
  @override
  void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    final records = <Map<String,dynamic>>[];
    for (final raw in p.getStringList('flourish_material_history_v1') ?? []) {
      try { records.add(Map<String,dynamic>.from(jsonDecode(raw) as Map)); } catch (_) {}
    }
    if (!mounted) return;
    setState(() {
      history = records.reversed.toList();
      review = p.getStringList('material_diagnostic_review') ?? [];
      subject = p.getString('material_diagnostic_last_subject') ?? '';
    });
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFFFFAF1),
    appBar: AppBar(title: const Text('Review queue')),
    body: ListView(padding: const EdgeInsets.all(18), children: [
      ClipRRect(borderRadius: BorderRadius.circular(22), child: Image.asset('assets/images/storybook/blossom_tree.jpg', height: 130, fit: BoxFit.cover)),
      const SizedBox(height: 20),
      Text('Latest gaps${subject.isEmpty ? '' : ' · $subject'}', style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 10),
      if (review.isEmpty) const Card(child: Padding(padding: EdgeInsets.all(16), child: Text('No missed concepts recorded.'))),
      for (final concept in review.toSet()) Card(color: Colors.white, child: ListTile(leading: const Icon(Icons.bookmark_outline), title: Text(concept), subtitle: const Text('Review notes, then retake a diagnostic.'))),
      const SizedBox(height: 22),
      Text('Diagnostic history', style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 8),
      if (history.isEmpty) const Text('Complete a materials diagnostic to track results.'),
      for (final entry in history) Card(color: Colors.white, child: ListTile(
        title: Text('${entry['subject'] ?? 'Subject'} · ${entry['correct'] ?? 0}/${entry['total'] ?? 0}'),
        subtitle: Text('${entry['mode'] ?? 'Diagnostic'} · ${_date(entry['date']?.toString() ?? '')}'),
        trailing: const Icon(Icons.check_circle_outline),
      )),
    ]),
  );
  String _date(String raw) { final d = DateTime.tryParse(raw); return d == null ? '' : '${d.month}/${d.day}/${d.year}'; }
}
