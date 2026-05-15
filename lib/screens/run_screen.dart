import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../providers/run_provider.dart';
import '../services/achievement_service.dart';
import 'run_detail_screen.dart';

class RunScreen extends StatefulWidget {
  const RunScreen({super.key});

  @override
  State<RunScreen> createState() => _RunScreenState();
}

class _RunScreenState extends State<RunScreen> {
  final MapController _mapController = MapController();
  bool _started = false;
  bool _loading = false;

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _startRun() async {
    setState(() => _loading = true);
    final ok = await context.read<RunProvider>().startRun();
    setState(() {
      _loading = false;
      _started = ok;
    });
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Permissão de localização negada.')),
      );
    }
  }

  Future<void> _stopRun() async {
    final provider = context.read<RunProvider>();
    final result = await provider.stopRun();
    if (!mounted) return;

    if (result == null) {
      Navigator.pop(context);
      return;
    }

    if (result.newRecords.isNotEmpty) {
      await _showNewRecordsDialog(result.newRecords);
      if (!mounted) return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => RunDetailScreen(run: result.run)),
    );
  }

  Future<void> _showNewRecordsDialog(List<AchievementType> records) {
    return showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('🏆 Novo Recorde!', textAlign: TextAlign.center),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: records
              .map(
                (r) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Text(r.icon, style: const TextStyle(fontSize: 24)),
                      const SizedBox(width: 12),
                      Text(
                        r.label,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              )
              .toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Incrível!'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RunProvider>();
    final points = provider.routePoints;

    if (points.isNotEmpty) {
      _mapController.move(points.last, 16);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Corrida'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Column(
        children: [
          Expanded(
            child: FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: points.isNotEmpty
                    ? points.last
                    : const LatLng(-23.5505, -46.6333),
                initialZoom: 16,
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.run_tracker',
                ),
                if (points.length >= 2)
                  PolylineLayer(
                    polylines: [
                      Polyline(
                        points: points.toList(),
                        color: Colors.blue,
                        strokeWidth: 4,
                      ),
                    ],
                  ),
                if (points.isNotEmpty)
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: points.last,
                        width: 20,
                        height: 20,
                        child: Container(
                          decoration: const BoxDecoration(
                            color: Colors.blue,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(20),
            color: Theme.of(context).colorScheme.surface,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _Stat(
                      label: 'Distância',
                      value: '${provider.distanceKm.toStringAsFixed(2)} km',
                    ),
                    _Stat(label: 'Tempo', value: provider.formattedDuration),
                    _Stat(label: 'Pace', value: '${provider.formattedPace} /km'),
                  ],
                ),
                const SizedBox(height: 20),
                _started
                    ? ElevatedButton.icon(
                        onPressed: _stopRun,
                        icon: const Icon(Icons.stop),
                        label: const Text('Parar Corrida'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(double.infinity, 50),
                        ),
                      )
                    : ElevatedButton.icon(
                        onPressed: _loading ? null : _startRun,
                        icon: _loading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.play_arrow),
                        label: const Text('Iniciar Corrida'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(double.infinity, 50),
                        ),
                      ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;

  const _Stat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(color: Colors.grey)),
      ],
    );
  }
}
