import 'dart:convert';
import 'dart:io';

class AiQuestion {
  final String concept, prompt, source, explanation;
  final List<String> options;
  final int correct;
  const AiQuestion({required this.concept,required this.prompt,required this.source,required this.explanation,required this.options,required this.correct});
}

class AiDiagnosticService {
  // Android emulator: http://10.0.2.2:8000
  // Physical phone: use an HTTPS deployment URL, not localhost.
  static const String backendUrl = String.fromEnvironment(
    'FLOURISH_AI_URL', defaultValue: 'http://10.0.2.2:8000');

  static Future<List<AiQuestion>> generate({required String subject,required String text}) async {
    if (text.trim().length < 100) throw const FormatException('Upload a longer study guide.');
    final client=HttpClient()..connectionTimeout=const Duration(seconds:15);
    try {
      final req=await client.postUrl(Uri.parse('$backendUrl/api/diagnostic'));
      req.headers.contentType=ContentType.json;
      req.add(utf8.encode(jsonEncode({'subject':subject,'text':text.substring(0,text.length>24000?24000:text.length)})));
      final response=await req.close().timeout(const Duration(seconds:65));
      final body=await utf8.decoder.bind(response).join();
      final parsed=jsonDecode(body);
      if(response.statusCode!=200) throw FormatException(parsed is Map ? (parsed['detail']?.toString()??'Server error') : 'Server error');
      if(parsed is! Map || parsed['questions'] is! List) throw const FormatException('Invalid server response');
      final output=<AiQuestion>[];
      for(final raw in parsed['questions'] as List) {
        if(raw is! Map) continue;
        final opts=(raw['options'] as List?)?.map((x)=>x.toString()).toList()??[];
        final correct=raw['correct_index'];
        if(opts.length!=4 || correct is! int || correct<0 || correct>3) continue;
        output.add(AiQuestion(concept:raw['concept']?.toString()??'Concept',prompt:raw['question']?.toString()??'',source:raw['source_quote']?.toString()??'',explanation:raw['explanation']?.toString()??'',options:opts,correct:correct));
      }
      if(output.length<3) throw const FormatException('The AI could not create enough reliable questions from this material.');
      return output;
    } finally {client.close(force:true);}
  }
}
