import 'package:flutter_test/flutter_test.dart';
import 'package:soko_kuku/models/farm_models.dart';

void main() {
  test('flock calculations clamp mortality and calculate feed totals', () {
    final flock = FlockBatch(id: '1', name: 'Test', house: 'A', type: BirdType.broiler, arrival: DateTime.now(), initialBirds: 100, mortality: 8, sampleWeightKg: 1.2, feed: [FeedEntry(date: DateTime.now(), type: FeedType.starter, bags: 2, kgPerBag: 50)]);
    expect(flock.liveBirds, 92);
    expect(flock.feedKg, 100);
    expect(flock.biomassKg, closeTo(110.4, 0.001));
  });
}