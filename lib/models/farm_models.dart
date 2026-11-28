import 'dart:convert';

enum BirdType { broiler, layer, kienyeji }
enum FeedType { starter, grower, finisher, layersMash }

class FeedEntry {
  const FeedEntry({required this.date, required this.type, required this.bags, required this.kgPerBag});
  final DateTime date; final FeedType type; final double bags; final double kgPerBag;
  double get kilograms => bags * kgPerBag;
  Map<String, dynamic> toJson() => {'date': date.toIso8601String(), 'type': type.name, 'bags': bags, 'kgPerBag': kgPerBag};
  factory FeedEntry.fromJson(Map<String, dynamic> j) => FeedEntry(date: DateTime.parse(j['date']), type: FeedType.values.byName(j['type']), bags: (j['bags'] as num).toDouble(), kgPerBag: (j['kgPerBag'] as num).toDouble());
}

class FlockBatch {
  FlockBatch({required this.id, required this.name, required this.house, required this.type, required this.arrival, required this.initialBirds, this.mortality = 0, this.feed = const [], this.sampleWeightKg = 0, this.closed = false});
  final String id, name, house; final BirdType type; final DateTime arrival; final int initialBirds;
  int mortality; List<FeedEntry> feed; double sampleWeightKg; bool closed;
  int get liveBirds => (initialBirds - mortality).clamp(0, initialBirds).toInt();
  int get ageDays => DateTime.now().difference(arrival).inDays;
  double get feedKg => feed.fold(0, (s, e) => s + e.kilograms);
  double get biomassKg => liveBirds * sampleWeightKg;
  double get fcr => biomassKg <= 0 ? 0 : feedKg / biomassKg;
  Map<String, dynamic> toJson() => {'id':id,'name':name,'house':house,'type':type.name,'arrival':arrival.toIso8601String(),'initialBirds':initialBirds,'mortality':mortality,'feed':feed.map((e)=>e.toJson()).toList(),'sampleWeightKg':sampleWeightKg,'closed':closed};
  factory FlockBatch.fromJson(Map<String,dynamic> j) => FlockBatch(id:j['id'],name:j['name'],house:j['house'],type:BirdType.values.byName(j['type']),arrival:DateTime.parse(j['arrival']),initialBirds:j['initialBirds'],mortality:j['mortality'] ?? 0,feed:(j['feed'] as List? ?? []).map((e)=>FeedEntry.fromJson(Map<String,dynamic>.from(e))).toList(),sampleWeightKg:(j['sampleWeightKg'] as num? ?? 0).toDouble(),closed:j['closed'] ?? false);
}

class EggLog {
  const EggLog({required this.date, required this.intact, required this.cracked, required this.rejected});
  final DateTime date; final int intact, cracked, rejected;
  int get trays => intact + cracked + rejected;
  Map<String,dynamic> toJson()=>{'date':date.toIso8601String(),'intact':intact,'cracked':cracked,'rejected':rejected};
  factory EggLog.fromJson(Map<String,dynamic> j)=>EggLog(date:DateTime.parse(j['date']),intact:j['intact'],cracked:j['cracked'],rejected:j['rejected']);
}

class VaccineTask {
  const VaccineTask({required this.name,required this.day,required this.batchId, this.completedAt});
  final String name,batchId; final int day; final DateTime? completedAt;
  Map<String,dynamic> toJson()=>{'name':name,'day':day,'batchId':batchId,'completedAt':completedAt?.toIso8601String()};
  factory VaccineTask.fromJson(Map<String,dynamic> j)=>VaccineTask(name:j['name'],day:j['day'],batchId:j['batchId'],completedAt:j['completedAt']==null?null:DateTime.parse(j['completedAt']));
}
