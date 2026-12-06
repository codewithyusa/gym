import '../../domain/entities/workout.dart';
import 'workout_local_ds.dart';

/// A ready-made workout that can be started in one tap from Home.
class PresetWorkout {
  const PresetWorkout({
    required this.title,
    required this.short,
    required this.focus,
    required this.level,
    required this.minutes,
    required this.plan,
  });

  final String title, short, focus, level;
  final int minutes;
  final List<({String id, int sets, int reps})> plan;

  String get meta => '$minutes min · ${plan.length} exercises · $level';

  Workout build() {
    final all = {
      for (final e in const WorkoutLocalDs().getExercises()) e.id: e,
    };
    final now = DateTime.now();
    return Workout(
      id: now.millisecondsSinceEpoch.toString(),
      name: title,
      exercises: [
        for (final p in plan)
          if (all[p.id] != null)
            WorkoutExercise(exercise: all[p.id]!, sets: p.sets, reps: p.reps),
      ],
      createdAt: now,
    );
  }
}

const presetWorkouts = <PresetWorkout>[
  PresetWorkout(
    title: 'Push day',
    short: 'Push',
    focus: 'Chest & shoulders',
    level: 'Intermediate',
    minutes: 45,
    plan: [
      (id: 'bench-press', sets: 4, reps: 8),
      (id: 'overhead-press', sets: 3, reps: 10),
      (id: 'lateral-raise', sets: 3, reps: 12),
      (id: 'tricep-dip', sets: 3, reps: 12),
      (id: 'push-up', sets: 3, reps: 15),
    ],
  ),
  PresetWorkout(
    title: 'Pull day',
    short: 'Pull',
    focus: 'Back & biceps',
    level: 'Intermediate',
    minutes: 45,
    plan: [
      (id: 'pull-up', sets: 3, reps: 8),
      (id: 'barbell-row', sets: 4, reps: 8),
      (id: 'deadlift', sets: 3, reps: 5),
      (id: 'bicep-curl', sets: 3, reps: 12),
      (id: 'hanging-leg-raise', sets: 3, reps: 10),
    ],
  ),
  PresetWorkout(
    title: 'Leg day',
    short: 'Legs',
    focus: 'Legs & core',
    level: 'Intermediate',
    minutes: 40,
    plan: [
      (id: 'squat', sets: 4, reps: 8),
      (id: 'deadlift', sets: 3, reps: 5),
      (id: 'plank', sets: 3, reps: 30),
      (id: 'hanging-leg-raise', sets: 3, reps: 10),
    ],
  ),
];

/// Rotates Push, Pull, Legs through the week.
PresetWorkout todayPreset() =>
    presetWorkouts[(DateTime.now().weekday - 1) % presetWorkouts.length];