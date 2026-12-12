import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/widgets/shimmer_box.dart';
import '../../../../shared/widgets/state_view.dart';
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
        loading: () => const _ProgressSkeleton(),
        error: (e, _) => StateView(
          icon: Icons.error_outline_rounded,
          title: 'Could not load progress',
          message: 'Check your connection and try again.',
          actionLabel: 'Retry',
          onAction: () => ref.invalidate(historyProvider),
        ),
        data: (r) => r.isEmpty
            ? const StateView(
                icon: Icons.show_chart_rounded,
                title: 'No progress yet',
                message: 'Finish a workout to see your progress.',
              )
            : _Body(records: r),
      ),
    );
  }
}

class _ProgressSkeleton extends StatelessWidget {
  const _ProgressSkeleton();

  @override
  Widget build(BuildContext context) => ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: const [
          ShimmerBox(height: 32, width: 140),
          SizedBox(height: 16),
          Row(children: [
            Expanded(child: ShimmerBox(height: 76)),
            SizedBox(width: 10),
            Expanded(child: ShimmerBox(height: 76)),
            SizedBox(width: 10),
            Expanded(child: ShimmerBox(height: 76)),
          ]),
          SizedBox(height: 10),
          ShimmerBox(height: 52),
          SizedBox(height: 20),
          ShimmerBox(height: 160),
          SizedBox(height: 20),
          ShimmerBox(height: 200),
        ],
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

    return RefreshIndicator(
      color: _orange,
      onRefresh: () {
        ref.invalidate(historyProvider);
        return ref.read(historyProvider.future);
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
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
          _WeightChart(records: records),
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
      ),
    );
  }
}

/// Heaviest completed set per session, for one chosen exercise.
class _WeightChart extends ConsumerStatefulWidget {
  final List<WorkoutRecord> records;
  const _WeightChart({required this.records});

  @override
  ConsumerState<_WeightChart> createState() => _WeightChartState();
}

class _WeightChartState extends ConsumerState<_WeightChart> {
  String? _selected;

  /// Exercise name -> best weight (kg) per session, oldest first.
  Map<String, List<double>> _series() {
    final sorted = [...widget.records]
      ..sort((a, b) => a.date.compareTo(b.date));
    final out = <String, List<double>>{};
    for (final r in sorted) {
      for (final e in r.exercises) {
        var top = 0.0;
        for (final s in e.sets) {
          if (s.done && s.weightKg > top) top = s.weightKg;
        }
        if (top > 0) out.putIfAbsent(e.name, () => []).add(top);
      }
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final unit = ref.watch(weightUnitProvider);
    final series = _series();

    if (series.isEmpty) {
      return const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Weight over time',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          SizedBox(height: 10),
          Text('Log weights to see your chart',
              style: TextStyle(color: _muted)),
        ],
      );
    }

    final names = series.keys.toList()
      ..sort((a, b) => series[b]!.length.compareTo(series[a]!.length));
    final name = series.containsKey(_selected) ? _selected! : names.first;
    final kg = series[name]!;
    final values = kg.map(unit.fromKg).toList();
    final delta = kg.last - kg.first;
    final sign = delta > 0 ? '+' : (delta < 0 ? '-' : '');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Weight over time',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        SizedBox(
          height: 38,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: names.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final on = names[i] == name;
              return ChoiceChip(
                label: Text(names[i]),
                selected: on,
                onSelected: (_) => setState(() => _selected = names[i]),
                selectedColor: _orange,
                backgroundColor: _card,
                labelStyle: TextStyle(
                  color: on ? Colors.black : Colors.white70,
                  fontWeight: FontWeight.w600,
                ),
                side: BorderSide.none,
                showCheckmark: false,
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        _Box(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(unit.format(kg.last),
                      style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: _orange)),
                  const SizedBox(width: 10),
                  if (kg.length > 1)
                    Text('$sign${unit.format(delta.abs())} since first',
                        style: TextStyle(
                            color: delta >= 0 ? Colors.greenAccent : _muted,
                            fontSize: 13)),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 140,
                width: double.infinity,
                child: CustomPaint(painter: _LinePainter(values)),
              ),
              const SizedBox(height: 6),
              Text(
                  '${kg.length} session${kg.length == 1 ? '' : 's'} · heaviest set each time',
                  style: const TextStyle(color: _muted, fontSize: 12)),
            ],
          ),
        ),
      ],
    );
  }
}

class _LinePainter extends CustomPainter {
  final List<double> values;
  _LinePainter(this.values);

  @override
  void paint(Canvas canvas, Size size) {
    const pad = 8.0;
    final minV = values.fold(values.first, (a, b) => b < a ? b : a);
    final maxV = values.fold(values.first, (a, b) => b > a ? b : a);
    final range = maxV - minV;

    final grid = Paint()
      ..color = Colors.white10
      ..strokeWidth = 1;
    for (var i = 0; i < 3; i++) {
      final y = pad + (size.height - 2 * pad) * i / 2;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }

    Offset point(int i) {
      final x = values.length == 1
          ? size.width / 2
          : pad + (size.width - 2 * pad) * i / (values.length - 1);
      final y = range == 0
          ? size.height / 2
          : size.height -
              pad -
              (values[i] - minV) / range * (size.height - 2 * pad);
      return Offset(x, y);
    }

    if (values.length > 1) {
      final path = Path()..moveTo(point(0).dx, point(0).dy);
      for (var i = 1; i < values.length; i++) {
        path.lineTo(point(i).dx, point(i).dy);
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = _orange
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      );
    }

    final dot = Paint()..color = _orange;
    final hole = Paint()..color = _card;
    for (var i = 0; i < values.length; i++) {
      canvas.drawCircle(point(i), 5, dot);
      canvas.drawCircle(point(i), 2.5, hole);
    }
  }

  @override
  bool shouldRepaint(_LinePainter old) => old.values != values;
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
            Text(label, style: const TextStyle(color: _muted, fontSize: 12)),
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