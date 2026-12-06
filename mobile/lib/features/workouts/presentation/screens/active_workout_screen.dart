import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../settings/presentation/providers/weight_unit_provider.dart';
import '../../domain/entities/workout_record.dart';
import '../providers/active_workout_controller.dart';
import '../providers/history_controller.dart';
import '../providers/rest_timer_controller.dart';
import '../providers/workout_builder_controller.dart';
import '../widgets/rest_timer.dart';
import '../widgets/set_row.dart';
import 'workout_summary_screen.dart';

const _orange = Color(0xFFFF6A00);
const _dark = Color(0xFF151515);
const _restSeconds = 90;

class ActiveWorkoutScreen extends ConsumerWidget {
  const ActiveWorkoutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(activeWorkoutProvider);
    if (s == null) return const Scaffold(backgroundColor: Colors.black);

    final controller = ref.read(activeWorkoutProvider.notifier);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => _confirmDiscard(context, ref),
        ),
        title: Column(
          children: [
            Text(s.workout.name.toUpperCase(),
                style: GoogleFonts.bebasNeue(fontSize: 22, color: Colors.white)),
            _Elapsed(since: s.startedAt),
          ],
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: s.totalSets == 0 ? 0 : s.doneSets / s.totalSets,
                minHeight: 6,
                backgroundColor: _dark,
                color: _orange,
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              children: [
                for (var ex = 0; ex < s.workout.exercises.length; ex++)
                  Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: _dark,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s.workout.exercises[ex].exercise.name,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.w700)),
                        const SizedBox(height: 2),
                        Text(
                          'Target: ${s.workout.exercises[ex].sets} x ${s.workout.exercises[ex].reps}',
                          style: const TextStyle(
                              color: Colors.white38, fontSize: 12),
                        ),
                        const SizedBox(height: 12),
                        _HeaderRow(),
                        const SizedBox(height: 6),
                        for (var i = 0; i < s.logs[ex].length; i++)
                          SetRow(
                            key: ValueKey('set-$ex-$i'),
                            number: i + 1,
                            log: s.logs[ex][i],
                            onWeight: (v) => controller.setWeight(ex, i, v),
                            onReps: (v) => controller.setReps(ex, i, v),
                            onToggle: () {
                              final done = controller.toggleDone(ex, i);
                              if (done) {
                                ref
                                    .read(restTimerProvider.notifier)
                                    .start(_restSeconds);
                              }
                            },
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const RestTimer(),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: SizedBox(
                height: 54,
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => _finish(context, ref, s),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _orange,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    'FINISH  ${s.doneSets}/${s.totalSets} SETS',
                    style: GoogleFonts.bebasNeue(fontSize: 22, letterSpacing: 1),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _finish(
    BuildContext context,
    WidgetRef ref,
    ActiveWorkoutState s,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    if (s.doneSets == 0) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Complete at least one set first')),
      );
      return;
    }

    // Read everything from ref before any await.
    final history = ref.read(historyProvider.notifier);
    final active = ref.read(activeWorkoutProvider.notifier);
    final builder = ref.read(workoutBuilderProvider.notifier);
    final rest = ref.read(restTimerProvider.notifier);

    final record = WorkoutRecord(
      id: s.workout.id,
      name: s.workout.name,
      date: s.startedAt,
      durationSeconds: DateTime.now().difference(s.startedAt).inSeconds,
      exercises: [
        for (var i = 0; i < s.workout.exercises.length; i++)
          RecordExercise(
            name: s.workout.exercises[i].exercise.name,
            sets: [
              for (final l in s.logs[i])
                RecordSet(reps: l.reps, weightKg: l.weightKg, done: l.done),
            ],
          ),
      ],
    );

    rest.skip();
    builder.reset();
    await history.add(record);

    navigator.pushReplacement(
      MaterialPageRoute(
        builder: (_) => WorkoutSummaryScreen(record: record, fromFinish: true),
      ),
    );
    active.clear();
  }

  Future<void> _confirmDiscard(BuildContext context, WidgetRef ref) async {
    final navigator = Navigator.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: _dark,
        title: const Text('Discard workout?',
            style: TextStyle(color: Colors.white)),
        content: const Text('Your logged sets will be lost.',
            style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep going'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Discard', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (ok == true) {
      ref.read(restTimerProvider.notifier).skip();
      ref.read(activeWorkoutProvider.notifier).clear();
      navigator.pop();
    }
  }
}

class _HeaderRow extends ConsumerWidget {
  const _HeaderRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unit = ref.watch(weightUnitProvider);
    const style = TextStyle(color: Colors.white38, fontSize: 11);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          const SizedBox(width: 32, child: Text('SET', style: style)),
          Expanded(
            child: Center(
              child: Text(unit.label.toUpperCase(), style: style),
            ),
          ),
          const SizedBox(width: 10),
          const Expanded(child: Center(child: Text('REPS', style: style))),
          const SizedBox(width: 10),
          const SizedBox(width: 40),
        ],
      ),
    );
  }
}

class _Elapsed extends StatefulWidget {
  final DateTime since;
  const _Elapsed({required this.since});

  @override
  State<_Elapsed> createState() => _ElapsedState();
}

class _ElapsedState extends State<_Elapsed> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final secs = DateTime.now().difference(widget.since).inSeconds;
    final mm = (secs ~/ 60).toString().padLeft(2, '0');
    final ss = (secs % 60).toString().padLeft(2, '0');
    return Text('$mm:$ss',
        style: const TextStyle(color: _orange, fontSize: 12));
  }
}