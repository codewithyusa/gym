import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../settings/presentation/providers/weight_unit_provider.dart';
import '../../domain/entities/workout_record.dart';
import '../providers/history_controller.dart';

const _orange = Color(0xFFFF6A00);
const _dark = Color(0xFF151515);

double _bestWeight(RecordExercise ex) => ex.sets
    .where((s) => s.done)
    .fold(0.0, (m, s) => s.weightKg > m ? s.weightKg : m);

/// Exercise name -> new best weight, only where it beats earlier sessions.
Map<String, double> _findPrs(
  WorkoutRecord record,
  List<WorkoutRecord> history,
) {
  final prevBest = <String, double>{};
  for (final r in history) {
    if (!r.date.isBefore(record.date)) continue;
    for (final ex in r.exercises) {
      final best = _bestWeight(ex);
      if (best > (prevBest[ex.name] ?? 0)) prevBest[ex.name] = best;
    }
  }

  final prs = <String, double>{};
  for (final ex in record.exercises) {
    final best = _bestWeight(ex);
    final prev = prevBest[ex.name];
    if (prev != null && best > prev) prs[ex.name] = best;
  }
  return prs;
}

class WorkoutSummaryScreen extends ConsumerWidget {
  final WorkoutRecord record;
  final bool fromFinish;

  const WorkoutSummaryScreen({
    super.key,
    required this.record,
    this.fromFinish = false,
  });

  void _done(BuildContext context) {
    if (fromFinish) {
      Navigator.of(context).popUntil((r) => r.isFirst);
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unit = ref.watch(weightUnitProvider);
    final history = ref.watch(historyProvider).value ?? const [];
    final prs = _findPrs(record, history);

    return PopScope(
      canPop: !fromFinish,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _done(context);
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          elevation: 0,
          automaticallyImplyLeading: !fromFinish,
          title: Text(
            fromFinish ? 'WORKOUT COMPLETE' : 'WORKOUT SUMMARY',
            style: GoogleFonts.bebasNeue(fontSize: 26, color: Colors.white),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Text(record.name.toUpperCase(),
                style: GoogleFonts.bebasNeue(
                    fontSize: 40, height: 1, color: Colors.white)),
            const SizedBox(height: 4),
            Text(record.dateLabel,
                style: const TextStyle(color: Colors.white54)),
            const SizedBox(height: 20),
            Row(
              children: [
                _Stat(label: 'TIME', value: record.durationLabel),
                const SizedBox(width: 10),
                _Stat(
                    label: 'SETS',
                    value: '${record.doneSets}/${record.totalSets}'),
                const SizedBox(width: 10),
                _Stat(
                    label: 'VOLUME',
                    value: unit.formatVolume(record.volumeKg)),
              ],
            ),
            if (prs.isNotEmpty) ...[
              const SizedBox(height: 14),
              _PrBanner(count: prs.length),
            ],
            const SizedBox(height: 24),
            for (final ex in record.exercises)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _dark,
                  borderRadius: BorderRadius.circular(14),
                  border: prs.containsKey(ex.name)
                      ? Border.all(color: _orange.withValues(alpha: 0.6))
                      : null,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(ex.name,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700)),
                        ),
                        if (prs.containsKey(ex.name))
                          _PrBadge(label: unit.format(prs[ex.name]!)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    if (!ex.sets.any((s) => s.done))
                      const Text('No sets completed',
                          style: TextStyle(color: Colors.white38)),
                    for (var i = 0; i < ex.sets.length; i++)
                      if (ex.sets[i].done)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 40,
                                child: Text('${i + 1}',
                                    style: GoogleFonts.bebasNeue(
                                        fontSize: 20, color: _orange)),
                              ),
                              Text(
                                '${unit.format(ex.sets[i].weightKg)}  ×  ${ex.sets[i].reps}',
                                style: const TextStyle(
                                    color: Colors.white70, fontSize: 15),
                              ),
                            ],
                          ),
                        ),
                  ],
                ),
              ),
          ],
        ),
        bottomNavigationBar: fromFinish
            ? SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                  child: SizedBox(
                    height: 54,
                    child: ElevatedButton(
                      onPressed: () => _done(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _orange,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text('DONE',
                          style: GoogleFonts.bebasNeue(
                              fontSize: 22, letterSpacing: 1)),
                    ),
                  ),
                ),
              )
            : null,
      ),
    );
  }
}

class _PrBanner extends StatelessWidget {
  final int count;
  const _PrBanner({required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: _orange.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _orange),
      ),
      child: Row(
        children: [
          const Icon(Icons.emoji_events_rounded, color: _orange),
          const SizedBox(width: 10),
          Text(
            count == 1 ? 'NEW PERSONAL RECORD!' : '$count NEW PERSONAL RECORDS!',
            style: GoogleFonts.bebasNeue(
                fontSize: 22, letterSpacing: 1, color: _orange),
          ),
        ],
      ),
    );
  }
}

class _PrBadge extends StatelessWidget {
  final String label;
  const _PrBadge({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: _orange,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        'PR  $label',
        style: const TextStyle(
          color: Colors.black,
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label, value;
  const _Stat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: _dark,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Text(value,
                style:
                    GoogleFonts.bebasNeue(fontSize: 26, color: Colors.white)),
            const SizedBox(height: 2),
            Text(label,
                style: const TextStyle(color: Colors.white38, fontSize: 11)),
          ],
        ),
      ),
    );
  }
}