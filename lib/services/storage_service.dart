import 'package:hive_flutter/hive_flutter.dart';
import '../models/run.dart';

class StorageService {
  static const _boxName = 'runs';

  static Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(RunAdapter());
    await Hive.openBox<Run>(_boxName);
  }

  static Box<Run> get _box => Hive.box<Run>(_boxName);

  static Future<void> saveRun(Run run) async {
    await _box.put(run.id, run);
  }

  static List<Run> getAllRuns() {
    final runs = _box.values.toList();
    runs.sort((a, b) => b.startTime.compareTo(a.startTime));
    return runs;
  }

  static Future<void> deleteRun(String id) async {
    await _box.delete(id);
  }
}
