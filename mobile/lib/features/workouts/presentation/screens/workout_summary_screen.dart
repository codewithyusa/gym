import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../settings/presentation/providers/weight_unit_provider.dart';
import '../../domain/entities/workout_record.dart';

const _orange = Color(0xFFFF6A00);
const _dark = Color(0xFF151515);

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
                _Stat(label: 'VOLUME', value: unit.formatVolume(record.volumeKg)),
              ],
            ),
            const SizedBox(height: 24),
            for (final ex in record.exercises)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _dark,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(ex.name,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700)),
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
                style: GoogleFonts.bebasNeue(fontSize: 26, color: Colors.white)),
            const SizedBox(height: 2),
            Text(label,
                style: const TextStyle(color: Colors.white38, fontSize: 11)),
          ],
        ),
      ),
    );
  }
}