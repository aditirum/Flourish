import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SavedMaterial {
  final String id, title, subject, kind, value;
  const SavedMaterial({required this.id, required this.title, required this.subject, required this.kind, required this.value});
  Map<String, dynamic> toJson() => {'id':id,'title':title,'subject':subject,'kind':kind,'value':value};
  factory SavedMaterial.fromJson(Map<String,dynamic> x) => SavedMaterial(id:x['id'] as String,title:x['title'] as String,subject:x['subject'] as String,kind:x['kind'] as String,value:x['value'] as String);
}

class FlourishStore extends ChangeNotifier {
  FlourishStore._();
  static final FlourishStore instance = FlourishStore._();
  int minutes = 0, sessions = 0, coins = 0;
  final Map<String,int> growth = {'Physics':0,'Mathematics':0,'Computer Science':0};
  final List<SavedMaterial> materials = [];
  final Set<String> decorations = {};
  bool loaded = false;
  Future<void> load() async {
    if (loaded) return;
    final p = await SharedPreferences.getInstance();
    minutes=p.getInt('v2_minutes')??0; sessions=p.getInt('v2_sessions')??0; coins=p.getInt('v2_coins')??0;
    final raw=p.getString('v2_growth');
    if(raw!=null){ final map=jsonDecode(raw) as Map<String,dynamic>; for(final e in map.entries){growth[e.key]=(e.value as num).toInt();}}
    final list=p.getString('v2_materials');
    if(list!=null){for(final e in jsonDecode(list) as List){materials.add(SavedMaterial.fromJson(Map<String,dynamic>.from(e as Map)));}}
    decorations.addAll(p.getStringList('v2_decorations')??[]);
    loaded=true; notifyListeners();
  }
  Future<void> _save() async {
    final p=await SharedPreferences.getInstance();
    await Future.wait([
      p.setInt('v2_minutes',minutes),p.setInt('v2_sessions',sessions),p.setInt('v2_coins',coins),
      p.setString('v2_growth',jsonEncode(growth)),p.setString('v2_materials',jsonEncode(materials.map((e)=>e.toJson()).toList())),
      p.setStringList('v2_decorations',decorations.toList()),
    ]);
    notifyListeners();
  }
  Future<void> finishSession(String subject,int duration) async {
    if(duration<=0)return;
    minutes+=duration; sessions++; coins+=duration;
    growth[subject]=(growth[subject]??0)+duration;
    await _save();
  }
  Future<void> addMaterial(SavedMaterial m) async {materials.add(m);await _save();}
  Future<void> removeMaterial(String id) async {materials.removeWhere((m)=>m.id==id);await _save();}
  Future<bool> buyDecoration(String name,int price) async {
    if(coins<price || decorations.contains(name))return false;
    coins-=price;decorations.add(name);await _save();return true;
  }
}
