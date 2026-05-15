import 'package:hive/hive.dart';
import 'package:latlong2/latlong.dart';

part 'run.g.dart';

@HiveType(typeId: 0)
class Run extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final DateTime startTime;

  @HiveField(2)
  final DateTime endTime;

  @HiveField(3)
  final double distanceMeters;

  @HiveField(4)
  final List<double> latitudes;

  @HiveField(5)
  final List<double> longitudes;

  Run({
    required this.id,
    required this.startTime,
    required this.endTime,
    required this.distanceMeters,
    required this.latitudes,
    required this.longitudes,
  });

  Duration get duration => endTime.difference(startTime);

  double get distanceKm => distanceMeters / 1000;

  // minutos por km
  double get paceMinPerKm {
    if (distanceKm == 0) return 0;
    return duration.inSeconds / 60 / distanceKm;
  }

  String get formattedPace {
    if (paceMinPerKm == 0) return '--:--';
    final minutes = paceMinPerKm.floor();
    final seconds = ((paceMinPerKm - minutes) * 60).round();
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  String get formattedDuration {
    final h = duration.inHours;
    final m = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return h > 0 ? '$h:$m:$s' : '$m:$s';
  }

  List<LatLng> get route =>
      List.generate(latitudes.length, (i) => LatLng(latitudes[i], longitudes[i]));
}
