import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:intl/intl.dart';
import '../models/run.dart';

class RunDetailScreen extends StatelessWidget {
  final Run run;

  const RunDetailScreen({super.key, required this.run});

  @override
  Widget build(BuildContext context) {
    final route = run.route;
    final center = route.isNotEmpty
        ? route[route.length ~/ 2]
        : null;

    return Scaffold(
      appBar: AppBar(
        title: Text(DateFormat('dd/MM/yyyy').format(run.startTime)),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Column(
        children: [
          if (route.length >= 2)
            SizedBox(
              height: 280,
              child: FlutterMap(
                options: MapOptions(
                  initialCenter: center!,
                  initialZoom: 15,
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.example.run_tracker',
                  ),
                  PolylineLayer(
                    polylines: [
                      Polyline(
                        points: route,
                        color: Colors.blue,
                        strokeWidth: 4,
                      ),
                    ],
                  ),
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: route.first,
                        width: 20,
                        height: 20,
                        child: Container(
                          decoration: const BoxDecoration(
                            color: Colors.green,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                      Marker(
                        point: route.last,
                        width: 20,
                        height: 20,
                        child: Container(
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            )
          else
            const SizedBox(
              height: 100,
              child: Center(child: Text('Rota não disponível')),
            ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                _StatRow(
                  icon: Icons.straighten,
                  label: 'Distância',
                  value: '${run.distanceKm.toStringAsFixed(2)} km',
                ),
                _StatRow(
                  icon: Icons.timer,
                  label: 'Tempo',
                  value: run.formattedDuration,
                ),
                _StatRow(
                  icon: Icons.speed,
                  label: 'Pace médio',
                  value: '${run.formattedPace} /km',
                ),
                _StatRow(
                  icon: Icons.schedule,
                  label: 'Início',
                  value: DateFormat('HH:mm').format(run.startTime),
                ),
                _StatRow(
                  icon: Icons.flag,
                  label: 'Fim',
                  value: DateFormat('HH:mm').format(run.endTime),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _StatRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 12),
          Text(label, style: const TextStyle(fontSize: 16)),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
