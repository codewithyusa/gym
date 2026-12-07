import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../settings/presentation/providers/weight_unit_provider.dart';
import '../../../workouts/domain/entities/workout_record.dart';
import '../../../workouts/presentation/providers/history_controller.dart';

const _orange = Color(0xFFFF6A00);
const _card = Color(0xFF161616);
const _muted = Color(0xFF8A8A8A);

class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(historyProvider);
    return SafeArea(
      child: history.when(
        loading: () =>
            const Center(child: CircularProgressIndicator(color: _orange)),
        error: (e, _) => Center(child: Text('$e')),
        data: (r) => r.isEmpty ? const _Empty() : _Body(records: r),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty();
  @override
  Widget build(BuildContext context) => const Center(
        child: Text('Finish a workout to see your progress',
            style: TextStyle(color: _muted)),
      );
}

class _Body extends ConsumerWidget {
  final List<WorkoutRecord> records;
  const _Body({required this.records});

  int get _streak {
    DateTime day(DateTime d) => DateTime(d.year, d.month, d.day);
    final days = records.map((r) => day(r.date)).toSet();
    var d = day(DateTime.now());
    if (!days.contains(d)) d = DateTime(d.year, d.month, d.day - 1);
    var n = 0;
    while (days.contains(d)) {
      n++;
      d = DateTime(d.year, d.month, d.day - 1);
    }
    return n;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unit = ref.watch(weightUnitProvider);

    final totalVol = records.fold(0.0, (s, r) => s + r.volumeKg);
    final totalSec = records.fold(0, (s, r) => s + r.durationSeconds);
    final shownVol = unit.fromKg(totalVol);
    final volText = shownVol >= 1000
        ? '${(shownVol / 1000).toStringAsFixed(1)}k'
        : shownVol.round().toString();
    final timeText = totalSec >= 3600
        ? '${(totalSec / 3600).toStringAsFixed(1)}h'
        : '${totalSec ~/ 60}m';

    // last 7 days volume
    final now = DateTime.now();
    final days = List.generate(
        7, (i) => DateTime(now.year, now.month, now.day - (6 - i)));
    final vols = days
        .map((d) => records
            .where((r) =>
                r.date.year == d.year &&
                r.date.month == d.month &&
                r.date.day == d.day)
            .fold(0.0, (s, r) => s + r.volumeKg))
        .toList();
    final maxV = vols.fold(0.0, (a, b) => b > a ? b : a);

    // personal records (heaviest done set per exercise)
    final best = <String, (double, int)>{};
    for (final r in records) {
      for (final e in r.exercises) {
        for (final s in e.sets) {
          if (!s.done || s.weightKg <= 0) continue;
          final c = best[e.name];
          if (c == null ||
              s.weightKg > c.$1 ||
              (s.weightKg == c.$1 && s.reps > c.$2)) {
            best[e.name] = (s.weightKg, s.reps);
          }
        }
      }
    }
    final prs = best.entries.toList()
      ..sort((a, b) => b.value.$1.compareTo(a.value.$1));

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text('Progress',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
        const SizedBox(height: 16),
        Row(children: [
          _Stat('${records.length}', 'Workouts'),
          const SizedBox(width: 10),
          _Stat(volText, '${unit.label.toUpperCase()} lifted'),
          const SizedBox(width: 10),
          _Stat(timeText, 'Time'),
        ]),
        const SizedBox(height: 10),
        _Box(
          child: Row(children: [
            const Icon(Icons.local_fire_department, color: _orange),
            const SizedBox(width: 10),
            Text('$_streak day streak',
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w700)),
          ]),
        ),
        const SizedBox(height: 20),
        const Text('Last 7 days (volume)',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        _Box(
          child: SizedBox(
            height: 130,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < 7; i++)
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          height: maxV == 0 ? 4 : 4 + 90 * vols[i] / maxV,
                          margin: const EdgeInsets.symmetric(horizontal: 6),
                          decoration: BoxDecoration(
                            color: vols[i] > 0
                                ? _orange
                                : _orange.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text('MTWTFSS'[days[i].weekday - 1],
                            style: const TextStyle(
                                color: _muted, fontSize: 12)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        const Text('Personal records',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        if (prs.isEmpty)
          const Text('Log weights to see records',
              style: TextStyle(color: _muted)),
        for (final p in prs.take(8))
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _Box(
              child: Row(children: [
                const Icon(Icons.emoji_events, color: _orange, size: 20),
                const SizedBox(width: 10),
                Expanded(child: Text(p.key)),
                Text(
                  '${unit.format(p.value.$1)} × ${p.value.$2}',
                  style: const TextStyle(
                      color: _orange, fontWeight: FontWeight.w700),
                ),
              ]),
            ),
          ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  final String value, label;
  const _Stat(this.value, this.label);
  @override
  Widget build(BuildContext context) => Expanded(
        child: _Box(
          child: Column(children: [
            Text(value,
                style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: _orange)),
            const SizedBox(height: 2),
            Text(label,
                style: const TextStyle(color: _muted, fontSize: 12)),
          ]),
        ),
      );
}

class _Box extends StatelessWidget {
  final Widget child;
  const _Box({required this.child});
  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
            color: _card, borderRadius: BorderRadius.circular(14)),
        child: child,
      );
}