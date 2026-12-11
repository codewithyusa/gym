import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/set_log.dart';
import '../../domain/entities/workout.dart';
import '../../domain/entities/workout_record.dart';
import 'history_controller.dart';

class ActiveWorkoutState {
  final Workout workout;
  final List<List<SetLog>> logs;
  final DateTime startedAt;

  const ActiveWorkoutState({
    required this.workout,
    required this.logs,
    required this.startedAt,
  });

  int get totalSets => logs.fold(0, (sum, l) => sum + l.length);
  int get doneSets =>
      logs.fold(0, (sum, l) => sum + l.where((s) => s.done).length);

  ActiveWorkoutState copyWith({List<List<SetLog>>? logs}) => ActiveWorkoutState(
        workout: workout,
        logs: logs ?? this.logs,
        startedAt: startedAt,
      );
}

class ActiveWorkoutController extends Notifier<ActiveWorkoutState?> {
  @override
  ActiveWorkoutState? build() => null;

  void start(Workout w) {
    final last = _lastWeights(ref.read(historyProvider).value ?? []);
    state = ActiveWorkoutState(
      workout: w,
      logs: [
        for (final e in w.exercises)
          List.generate(e.sets, (i) {
            final prev = last[e.exercise.name];
            final kg =
                prev == null ? 0.0 : (i < prev.length ? prev[i] : prev.last);
            return SetLog(reps: e.reps, weightKg: kg);
          }),
      ],
      startedAt: DateTime.now(),
    );
  }

  /// Weights from the most recent session that included each exercise.
  Map<String, List<double>> _lastWeights(List<WorkoutRecord> records) {
    final sorted = [...records]..sort((a, b) => b.date.compareTo(a.date));
    final out = <String, List<double>>{};
    for (final r in sorted) {
      for (final ex in r.exercises) {
        if (out.containsKey(ex.name)) continue;
        final w = [
          for (final s in ex.sets)
            if (s.done && s.weightKg > 0) s.weightKg,
        ];
        if (w.isNotEmpty) out[ex.name] = w;
      }
    }
    return out;
  }

  void _updateSet(int ex, int set, SetLog Function(SetLog) change) {
    final s = state;
    if (s == null) return;
    final logs = [
      for (var i = 0; i < s.logs.length; i++)
        i == ex
            ? [
                for (var j = 0; j < s.logs[i].length; j++)
                  j == set ? change(s.logs[i][j]) : s.logs[i][j],
              ]
            : s.logs[i],
    ];
    state = s.copyWith(logs: logs);
  }

  void setWeight(int ex, int set, double value) =>
      _updateSet(ex, set, (l) => l.copyWith(weightKg: value));

  void setReps(int ex, int set, int value) =>
      _updateSet(ex, set, (l) => l.copyWith(reps: value));

  /// Returns true if the set is now marked done.
  bool toggleDone(int ex, int set) {
    var nowDone = false;
    _updateSet(ex, set, (l) {
      nowDone = !l.done;
      return l.copyWith(done: nowDone);
    });
    return nowDone;
  }

  void clear() => state = null;
}

final activeWorkoutProvider =
    NotifierProvider<ActiveWorkoutController, ActiveWorkoutState?>(
  ActiveWorkoutController.new,
);