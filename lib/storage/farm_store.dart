import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/farm_models.dart';

class FarmStore {
  static const _flocksKey='sokokuku.flocks.v1', _eggsKey='sokokuku.eggs.v1', _vaccinesKey='sokokuku.vaccines.v1';
  late SharedPreferences _prefs;
  List<FlockBatch> flocks=[]; List<EggLog> eggs=[]; List<VaccineTask> vaccines=[];
  Future<void> load() async {
    _prefs=await SharedPreferences.getInstance();
    flocks=(_decode(_prefs.getString(_flocksKey)) as List).map((e)=>FlockBatch.fromJson(Map<String,dynamic>.from(e))).toList();
    eggs=(_decode(_prefs.getString(_eggsKey)) as List).map((e)=>EggLog.fromJson(Map<String,dynamic>.from(e))).toList();
    vaccines=(_decode(_prefs.getString(_vaccinesKey)) as List).map((e)=>VaccineTask.fromJson(Map<String,dynamic>.from(e))).toList();
    if(flocks.isEmpty) _seed();
  }
  dynamic _decode(String? s)=>s==null?[]:jsonDecode(s);
  void _seed(){
    final b=FlockBatch(id:'demo-01',name:'Kienyeji Starter',house:'House A',type:BirdType.kienyeji,arrival:DateTime.now().subtract(const Duration(days:28)),initialBirds:250,mortality:4,sampleWeightKg:.62);
    flocks=[b];
    vaccines=[for(final v in [( 'Newcastle',7),('Gumboro',14),('Newcastle booster',21),('Fowl Pox',42),('Fowl Typhoid',56)]) VaccineTask(name:v.$1,day:v.$2,batchId:b.id)];
    persist();
  }
  Future<void> persist() async {
    await _prefs.setString(_flocksKey,jsonEncode(flocks.map((e)=>e.toJson()).toList()));
    await _prefs.setString(_eggsKey,jsonEncode(eggs.map((e)=>e.toJson()).toList()));
    await _prefs.setString(_vaccinesKey,jsonEncode(vaccines.map((e)=>e.toJson()).toList()));
  }
  int get totalBirds=>flocks.where((e)=>!e.closed).fold(0,(s,e)=>s+e.liveBirds);
  int get totalEggs=>eggs.fold(0,(s,e)=>s+e.intact*30+e.cracked+e.rejected);
}
