import '../models/run.dart';

enum AchievementType { bestPace, longestDistance, longestDuration }

extension AchievementTypeExtension on AchievementType {
  String get label {
    switch (this) {
      case AchievementType.bestPace:
        return 'Melhor Pace';
      case AchievementType.longestDistance:
        return 'Maior Distância';
      case AchievementType.longestDuration:
        return 'Maior Tempo';
    }
  }

  String get icon {
    switch (this) {
      case AchievementType.bestPace:
        return '⚡';
      case AchievementType.longestDistance:
        return '📏';
      case AchievementType.longestDuration:
        return '⏱️';
    }
  }
}

class AchievementService {
  // Retorna quais tipos de recorde a corrida recém-completada quebrou
  // comparando com o histórico anterior (sem ela)
  static List<AchievementType> detectNewRecords(
    Run newRun,
    List<Run> previousRuns,
  ) {
    final newRecords = <AchievementType>[];
    final eligible = previousRuns.where((r) => r.id != newRun.id).toList();

    // Melhor pace: só conta corridas >= 1km
    if (newRun.distanceKm >= 1.0) {
      final prevBestPace = eligible
          .where((r) => r.distanceKm >= 1.0)
          .fold<double>(double.infinity, (best, r) => r.paceMinPerKm < best ? r.paceMinPerKm : best);
      if (newRun.paceMinPerKm < prevBestPace) {
        newRecords.add(AchievementType.bestPace);
      }
    }

    // Maior distância
    final prevBestDist = eligible.fold<double>(
      0,
      (best, r) => r.distanceMeters > best ? r.distanceMeters : best,
    );
    if (newRun.distanceMeters > prevBestDist) {
      newRecords.add(AchievementType.longestDistance);
    }

    // Maior tempo
    final prevBestDuration = eligible.fold<int>(
      0,
      (best, r) => r.duration.inSeconds > best ? r.duration.inSeconds : best,
    );
    if (newRun.duration.inSeconds > prevBestDuration) {
      newRecords.add(AchievementType.longestDuration);
    }

    return newRecords;
  }

  // Retorna quais recordes cada corrida detém no histórico completo
  static Map<String, List<AchievementType>> computeRecordHolders(
    List<Run> runs,
  ) {
    final result = <String, List<AchievementType>>{};
    if (runs.isEmpty) return result;

    final eligible = runs.where((r) => r.distanceKm >= 1.0).toList();

    // Melhor pace
    if (eligible.isNotEmpty) {
      final best = eligible.reduce(
        (a, b) => a.paceMinPerKm < b.paceMinPerKm ? a : b,
      );
      result.putIfAbsent(best.id, () => []).add(AchievementType.bestPace);
    }

    // Maior distância
    final bestDist = runs.reduce(
      (a, b) => a.distanceMeters > b.distanceMeters ? a : b,
    );
    result.putIfAbsent(bestDist.id, () => []).add(AchievementType.longestDistance);

    // Maior tempo
    final bestDur = runs.reduce(
      (a, b) => a.duration > b.duration ? a : b,
    );
    result.putIfAbsent(bestDur.id, () => []).add(AchievementType.longestDuration);

    return result;
  }
}
