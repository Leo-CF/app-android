import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:uuid/uuid.dart';
import '../models/run.dart';
import '../services/achievement_service.dart';
import '../services/location_service.dart';
import '../services/storage_service.dart';

export '../services/achievement_service.dart' show AchievementType;

enum RunState { idle, running, paused }

class StopRunResult {
  final Run run;
  final List<AchievementType> newRecords;
  StopRunResult(this.run, this.newRecords);
}

class RunProvider extends ChangeNotifier {
  RunState _state = RunState.idle;
  List<Run> _runs = [];
  Map<String, List<AchievementType>> _recordHolders = {};

  // dados da corrida ativa
  DateTime? _startTime;
  final List<LatLng> _routePoints = [];
  double _distanceMeters = 0;
  int _elapsedSeconds = 0;
  Position? _lastPosition;
  StreamSubscription<Position>? _positionSub;
  Timer? _timer;

  RunState get state => _state;
  List<Run> get runs => _runs;
  Map<String, List<AchievementType>> get recordHolders => _recordHolders;
  List<LatLng> get routePoints => List.unmodifiable(_routePoints);
  double get distanceMeters => _distanceMeters;
  double get distanceKm => _distanceMeters / 1000;
  int get elapsedSeconds => _elapsedSeconds;

  String get formattedDuration {
    final h = _elapsedSeconds ~/ 3600;
    final m = (_elapsedSeconds % 3600) ~/ 60;
    final s = _elapsedSeconds % 60;
    final mm = m.toString().padLeft(2, '0');
    final ss = s.toString().padLeft(2, '0');
    return h > 0 ? '$h:$mm:$ss' : '$mm:$ss';
  }

  String get formattedPace {
    if (distanceKm == 0 || _elapsedSeconds == 0) return '--:--';
    final paceSeconds = (_elapsedSeconds / distanceKm).round();
    final m = paceSeconds ~/ 60;
    final s = paceSeconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  void loadRuns() {
    _runs = StorageService.getAllRuns();
    _recordHolders = AchievementService.computeRecordHolders(_runs);
    notifyListeners();
  }

  Future<bool> startRun() async {
    final hasPermission = await LocationService.requestPermission();
    if (!hasPermission) return false;

    _routePoints.clear();
    _distanceMeters = 0;
    _elapsedSeconds = 0;
    _lastPosition = null;
    _startTime = DateTime.now();
    _state = RunState.running;

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      _elapsedSeconds++;
      notifyListeners();
    });

    _positionSub = LocationService.positionStream().listen((position) {
      if (_lastPosition != null) {
        final d = LocationService.distanceBetween(
          _lastPosition!.latitude,
          _lastPosition!.longitude,
          position.latitude,
          position.longitude,
        );
        _distanceMeters += d;
      }
      _lastPosition = position;
      _routePoints.add(LatLng(position.latitude, position.longitude));
      notifyListeners();
    });

    notifyListeners();
    return true;
  }

  Future<StopRunResult?> stopRun() async {
    if (_startTime == null) return null;

    _timer?.cancel();
    await _positionSub?.cancel();
    _state = RunState.idle;

    if (_routePoints.isEmpty) {
      notifyListeners();
      return null;
    }

    final previousRuns = List<Run>.from(_runs);

    final run = Run(
      id: const Uuid().v4(),
      startTime: _startTime!,
      endTime: DateTime.now(),
      distanceMeters: _distanceMeters,
      latitudes: _routePoints.map((p) => p.latitude).toList(),
      longitudes: _routePoints.map((p) => p.longitude).toList(),
    );

    final newRecords = AchievementService.detectNewRecords(run, previousRuns);

    await StorageService.saveRun(run);
    loadRuns();
    notifyListeners();
    return StopRunResult(run, newRecords);
  }

  Future<void> deleteRun(String id) async {
    await StorageService.deleteRun(id);
    loadRuns();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _positionSub?.cancel();
    super.dispose();
  }
}
