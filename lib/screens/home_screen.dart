import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/run_provider.dart';
import '../services/achievement_service.dart';
import '../widgets/run_card.dart';
import 'run_screen.dart';
import 'run_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RunProvider>().loadRuns();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RunProvider>();
    final runs = provider.runs;
    final recordHolders = provider.recordHolders;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Minhas Corridas'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: runs.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.directions_run, size: 80, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'Nenhuma corrida ainda.\nPressione o botão para começar!',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                _AchievementsBar(runs: runs, recordHolders: recordHolders),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: runs.length,
                    itemBuilder: (context, i) {
                      final run = runs[i];
                      final achievements = recordHolders[run.id] ?? [];
                      return RunCard(
                        run: run,
                        achievements: achievements,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => RunDetailScreen(run: run),
                          ),
                        ),
                        onDelete: () =>
                            _confirmDelete(context, provider, run.id),
                      );
                    },
                  ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const RunScreen()),
        ),
        icon: const Icon(Icons.play_arrow),
        label: const Text('Nova Corrida'),
      ),
    );
  }

  void _confirmDelete(BuildContext context, RunProvider provider, String id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir corrida?'),
        content: const Text('Esta ação não pode ser desfeita.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              provider.deleteRun(id);
            },
            child: const Text('Excluir', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class _AchievementsBar extends StatelessWidget {
  final List runs;
  final Map<String, List<AchievementType>> recordHolders;

  const _AchievementsBar({required this.runs, required this.recordHolders});

  @override
  Widget build(BuildContext context) {
    final tiles = AchievementType.values.map((type) {
      String? value;
      for (final entry in recordHolders.entries) {
        if (entry.value.contains(type)) {
          final run = runs.firstWhere((r) => r.id == entry.key, orElse: () => null);
          if (run == null) break;
          switch (type) {
            case AchievementType.bestPace:
              value = '${run.formattedPace} /km';
            case AchievementType.longestDistance:
              value = '${run.distanceKm.toStringAsFixed(2)} km';
            case AchievementType.longestDuration:
              value = run.formattedDuration;
          }
          break;
        }
      }
      return _AchievementTile(type: type, value: value ?? '--');
    }).toList();

    return Container(
      color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.4),
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: tiles,
      ),
    );
  }
}

class _AchievementTile extends StatelessWidget {
  final AchievementType type;
  final String value;

  const _AchievementTile({required this.type, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(type.icon, style: const TextStyle(fontSize: 24)),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        Text(type.label, style: const TextStyle(color: Colors.grey, fontSize: 11)),
      ],
    );
  }
}
