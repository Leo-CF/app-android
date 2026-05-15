import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/run.dart';
import '../services/achievement_service.dart';

class RunCard extends StatelessWidget {
  final Run run;
  final List<AchievementType> achievements;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const RunCard({
    super.key,
    required this.run,
    required this.achievements,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          child: Icon(
            Icons.directions_run,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                DateFormat('dd/MM/yyyy HH:mm').format(run.startTime),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            if (achievements.isNotEmpty)
              Row(
                children: achievements
                    .map((a) => Text(a.icon, style: const TextStyle(fontSize: 16)))
                    .toList(),
              ),
          ],
        ),
        subtitle: Text(
          '${run.distanceKm.toStringAsFixed(2)} km  •  ${run.formattedDuration}  •  ${run.formattedPace} /km',
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline),
          onPressed: onDelete,
        ),
      ),
    );
  }
}
