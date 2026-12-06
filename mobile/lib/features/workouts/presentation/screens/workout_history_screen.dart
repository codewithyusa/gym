import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../settings/presentation/providers/weight_unit_provider.dart';
import '../providers/history_controller.dart';
import 'workout_summary_screen.dart';

const _orange = Color(0xFFFF6A00);
const _dark = Color(0xFF151515);

class WorkoutHistoryScreen extends ConsumerWidget {
  const WorkoutHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(historyProvider);
    final unit = ref.watch(weightUnitProvider);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text('HISTORY',
            style: GoogleFonts.bebasNeue(fontSize: 26, color: Colors.white)),
      ),
      body: history.when(
        loading: () =>
            const Center(child: CircularProgressIndicator(color: _orange)),
        error: (e, _) => const Center(
          child: Text('Could not load history',
              style: TextStyle(color: Colors.white54)),
        ),
        data: (list) {
          if (list.isEmpty) {
            return const Center(
              child: Text('No workouts yet. Finish one to see it here.',
                  style: TextStyle(color: Colors.white54)),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            itemCount: list.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (_, i) {
              final r = list[i];
              final sets = '${r.doneSets} ${r.doneSets == 1 ? 'set' : 'sets'}';
              return InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => WorkoutSummaryScreen(record: r),
                  ),
                ),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _dark,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(r.name,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700)),
                            const SizedBox(height: 4),
                            Text(r.dateLabel,
                                style: const TextStyle(
                                    color: Colors.white38, fontSize: 12)),
                            const SizedBox(height: 8),
                            Text(
                              '$sets  •  ${unit.formatVolume(r.volumeKg)}  •  ${r.durationLabel}',
                              style: const TextStyle(
                                  color: _orange, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right, color: _orange),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}