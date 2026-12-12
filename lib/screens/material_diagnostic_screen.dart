import 'dart:io';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import '../models/flourish_store.dart';
import '../services/ai_diagnostic_service.dart';

const materialSubjects = <String>['Physics','Mathematics','Computer Science','Chemistry','Biology','English','History','Languages','Other'];

class _Question {
  final String concept, prompt, source, explanation;
  final List<String> options;
  final int correct;
  const _Question(this.concept, this.prompt, this.source, this.options, this.correct, [this.explanation = '']);
}

class _Fact {
  final String term, definition, source;
  const _Fact(this.term, this.definition, this.source);
}

class MaterialDiagnosticScreen extends StatefulWidget {
  const MaterialDiagnosticScreen({super.key});
  @override
  State<MaterialDiagnosticScreen> createState() => _MaterialDiagnosticScreenState();
}

class _MaterialDiagnosticScreenState extends State<MaterialDiagnosticScreen> {
  String subject = 'Biology';
  String? filename;
  String sourceText = '';
  String? error;
  List<_Question> questions = [];
  final Map<int,int> answers = {};
  bool finished = false;
  bool busy = false;
  bool useAI = true;
  String? aiNotice;

  Future<void> createDiagnostic() async {
    if (sourceText.isEmpty || busy) return;
    setState(() {busy=true; error=null; aiNotice=null;});
    try {
      List<_Question> built;
      if (useAI) {
        final result = await AiDiagnosticService.generate(subject: subject, text: sourceText);
        built = result.map((q) => _Question(q.concept,q.prompt,q.source,q.options,q.correct,q.explanation)).toList();
        aiNotice = 'AI-generated questions may contain mistakes. Verify them against your notes.';
      } else {
        built = makeQuestions(sourceText);
        aiNotice = 'Offline questions are extracted from definitions in your notes.';
      }
      if (!mounted) return;
      setState(() {questions=built; answers.clear(); finished=false; error=built.isEmpty?'Not enough supported concepts were found in these notes.':null;});
    } catch (e) {
      if (!mounted) return;
      setState(() => error = 'AI diagnostic unavailable: $e. You can switch to Offline mode below.');
    } finally {if (mounted) setState(() => busy=false);}
  }


  Future<void> selectDocument() async {
    setState(() {busy=true; error=null;});
    try {
      final selected = await FilePicker.pickFiles(type: FileType.custom, allowedExtensions: ['pdf','txt','md']);
      if (selected.isEmpty) return;
      final picked = selected.first;
      final path = picked.path;
      if (path == null) throw const FormatException('The selected file could not be accessed.');
      final file = File(path);
      if (await file.length() > 8 * 1024 * 1024) throw const FormatException('Please choose a file under 8 MB.');
      final ext = (picked.extension ?? '').toLowerCase();
      String text;
      if (ext == 'pdf') {
        final doc = PdfDocument(inputBytes: await file.readAsBytes());
        try { text = PdfTextExtractor(doc).extractText(); } finally { doc.dispose(); }
      } else {
        text = await file.readAsString();
      }
      text = text.replaceAll(RegExp(r'\s+'), ' ').trim();
      if (text.length < 100) throw const FormatException('Not enough readable text. Scanned/image-only PDFs are not supported. Try a text-based PDF or TXT notes.');
      if (text.length > 80000) text = text.substring(0,80000);
      setState(() { filename=picked.name; sourceText=text; questions=[]; answers.clear(); finished=false; });
    } catch(e) {
      setState(() => error=e.toString().replaceFirst('FormatException: ',''));
    } finally { if(mounted) setState(() => busy=false); }
  }

  // Deliberately source-grounded and offline. Extracts explicit "term: definition"
  // or "term is definition" statements. Does NOT pretend to be generative AI.
  List<_Question> makeQuestions(String text) {
    final facts = <_Fact>[];
    final chunks = text.split(RegExp(r'(?<=[.!?])\s+|\s*[;\n]\s*'));
    final seen = <String>{};
    for(final chunk in chunks) {
      final sentence = chunk.trim();
      if(sentence.length < 18 || sentence.length > 300) continue;
      final match = RegExp(r'^([A-Za-z][A-Za-z0-9 ,()\-/]{2,48}?)\s+(?:is|are|means|refers to|describes)\s+(.{12,230})$', caseSensitive:false).firstMatch(sentence)
        ?? RegExp(r'^([A-Za-z][A-Za-z0-9 ,()\-/]{2,48}?)\s*:\s*(.{12,230})$').firstMatch(sentence);
      if(match==null) continue;
      final term = match.group(1)!.trim();
      final definition = match.group(2)!.trim().replaceAll(RegExp(r'[.!?]+$'), '');
      if(term.split(' ').length > 6 || term.length < 3 || definition.length < 12 || !seen.add(term.toLowerCase())) continue;
      facts.add(_Fact(term, definition, sentence));
    }
    if(facts.length < 4) return [];
    final result = <_Question>[];
    for(var i=0; i<facts.length && result.length<10; i++) {
      final fact=facts[i];
      final others = facts.where((f)=>f.term!=fact.term).map((f)=>f.definition).toList();
      if(others.length<3) break;
      final choices = <String>[fact.definition, ...others.take(3)];
      final correctIndex = (i*3+1)%4;
      final correct = choices.removeAt(0);
      choices.insert(correctIndex, correct);
      result.add(_Question(fact.term, 'Which description best matches "${fact.term}"?', fact.source, choices, correctIndex));
    }
    return result;
  }

  Future<void> finishQuiz() async {
    if(answers.length!=questions.length) return;
    final correct = [for(var i=0;i<questions.length;i++) if(answers[i]==questions[i].correct) i].length;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('material_diagnostic_last_subject', subject);
    await prefs.setInt('material_diagnostic_last_correct', correct);
    await prefs.setInt('material_diagnostic_last_total', questions.length);
    final missed = [for(var i=0;i<questions.length;i++) if(answers[i]!=questions[i].correct) questions[i].concept];
    await prefs.setStringList('material_diagnostic_review', missed);
    final history = prefs.getStringList('flourish_material_history_v1') ?? [];
    history.add(jsonEncode({
      'subject': subject, 'date': DateTime.now().toIso8601String(),
      'correct': correct, 'total': questions.length,
      'missed': missed, 'mode': useAI ? 'AI' : 'Offline',
    }));
    await prefs.setStringList('flourish_material_history_v1', history.length > 100 ? history.sublist(history.length - 100) : history);
    if(mounted) setState(()=>finished=true);
  }

  @override
  Widget build(BuildContext context) {
    final green=const Color(0xFF456A53);
    return Scaffold(
      backgroundColor: const Color(0xFFFFF9F0),
      appBar: AppBar(title: const Text('My Materials · Diagnostic'), backgroundColor: const Color(0xFFFFF9F0)),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        ClipRRect(borderRadius: BorderRadius.circular(22), child: Image.asset('assets/images/storybook/blossom_tree.jpg',height:145,width:double.infinity,fit:BoxFit.cover)),
        const SizedBox(height:16),
        const Text('Materials diagnostic',style:TextStyle(fontFamily:'Georgia',fontSize:26,fontWeight:FontWeight.bold,color:Color(0xFF355440))),
        const SizedBox(height:7),
        const Text('PDF, TXT, or Markdown.'),
        const SizedBox(height:18),
        DropdownButtonFormField<String>(initialValue:subject,decoration:const InputDecoration(labelText:'Subject',border:OutlineInputBorder()),items:[for(final s in materialSubjects) DropdownMenuItem(value:s,child:Text(s))],onChanged:(v){if(v!=null)setState(()=>subject=v);}),
        const SizedBox(height:14),
        FilledButton.icon(onPressed:busy?null:selectDocument,icon:const Icon(Icons.upload_file_outlined),label:Text(busy?'Reading document...':'Choose PDF, TXT or Markdown'),style:FilledButton.styleFrom(backgroundColor:green,padding:const EdgeInsets.all(16))),
        if(filename!=null) Padding(padding:const EdgeInsets.only(top:10),child:Text('Selected: $filename',style:const TextStyle(fontWeight:FontWeight.w600))),
        if(error!=null) Padding(padding:const EdgeInsets.only(top:12),child:Text(error!,style:const TextStyle(color:Colors.red))),
        if (sourceText.isNotEmpty && questions.isEmpty) ...[
          const SizedBox(height:12),
          SwitchListTile.adaptive(
            title: const Text('AI-powered diagnostic'),
            subtitle: const Text('Use a secure hosted AI service, or turn off for offline questions.'),
            value: useAI,
            onChanged: busy ? null : (v) => setState(() => useAI=v),
          ),
          FilledButton.icon(
            onPressed: busy ? null : createDiagnostic,
            icon: const Icon(Icons.auto_awesome),
            label: Text(busy ? 'Preparing your diagnostic...' : 'Create my diagnostic'),
          ),
          if (useAI) const Padding(
            padding: EdgeInsets.only(top:8),
            child: Text('AI mode sends extracted document text to your configured backend and AI provider. Do not upload private or sensitive information.',style:TextStyle(fontSize:12)),
          ),
        ],
        if (aiNotice != null) Padding(padding:const EdgeInsets.only(top:10),child:Text(aiNotice!,style:const TextStyle(fontSize:12))),
        if(questions.isNotEmpty && !finished) ...[
          const SizedBox(height:20),
          Text('${questions.length} questions · $subject',style:const TextStyle(fontSize:20,fontWeight:FontWeight.bold)),
          const Text('Review generated questions critically. Source excerpts are provided to help you verify answers.'),
          for(var i=0;i<questions.length;i++) Card(margin:const EdgeInsets.only(top:14),color:Colors.white,child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('${i+1}. ${questions[i].prompt}',style:const TextStyle(fontWeight:FontWeight.bold)),for(var j=0;j<4;j++) RadioListTile<int>(dense:true,contentPadding:EdgeInsets.zero,title:Text(questions[i].options[j],style:const TextStyle(fontSize:13)),value:j,groupValue:answers[i],onChanged:(v)=>setState(()=>answers[i]=v!))]))),
          const SizedBox(height:18),
          FilledButton(onPressed:answers.length==questions.length?finishQuiz:null,child:const Text('See my learning gaps')),
        ],
        if(finished) ...[
          const SizedBox(height:22),
          Text('Your Pathwise review plan',style:TextStyle(fontFamily:'Georgia',fontSize:25,color:green,fontWeight:FontWeight.bold)),
          const SizedBox(height:8),
          Text('Correct: ${[for(var i=0;i<questions.length;i++) if(answers[i]==questions[i].correct) i].length} / ${questions.length}'),
          const SizedBox(height:12),
          for(var i=0;i<questions.length;i++) if(answers[i]!=questions[i].correct) Card(color:const Color(0xFFF5EBE0),child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('Review: ${questions[i].concept}',style:const TextStyle(fontWeight:FontWeight.bold)),const SizedBox(height:6),Text('Correct answer: ${questions[i].options[questions[i].correct]}'),const SizedBox(height:6),Text('From your notes: ${questions[i].source}',style:const TextStyle(fontSize:12)),if(questions[i].explanation.isNotEmpty) Padding(padding:const EdgeInsets.only(top:6),child:Text('Explanation: ${questions[i].explanation}',style:const TextStyle(fontSize:12)))]))),
          if(answers.entries.every((e)=>e.value==questions[e.key].correct)) const Text('Great work! All answers correct. Try a new topic or harder materials.'),
          const SizedBox(height:10),
          const Text('Results saved on this device.'),
          const SizedBox(height:12),
          OutlinedButton(onPressed:()=>setState((){questions=[];answers.clear();finished=false;}),child:const Text('Try another diagnostic')),
        ],
      ]),
    );
  }
}
