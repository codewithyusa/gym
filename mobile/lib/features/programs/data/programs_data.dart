import '../../workouts/data/datasources/preset_workouts.dart';

/// A multi-week plan: which workout to do on which weekday (1 = Mon ... 7 = Sun).
/// Days that are not in [schedule] are rest days.
class Program {
  const Program({
    required this.id,
    required this.title,
    required this.weeks,
    required this.level,
    required this.description,
    required this.image,
    required this.schedule,
  });

  final String id, title, level, description, image;
  final int weeks;
  final Map<int, PresetWorkout> schedule;

  int get daysPerWeek => schedule.length;
  String get meta => '$weeks weeks · $level';

  PresetWorkout? workoutOn(int weekday) => schedule[weekday];
}

const _fullBody = PresetWorkout(
  title: 'Full body',
  short: 'Full',
  focus: 'Full body',
  level: 'Beginner',
  minutes: 45,
  plan: [
    (id: 'squat', sets: 3, reps: 8),
    (id: 'bench-press', sets: 3, reps: 8),
    (id: 'barbell-row', sets: 3, reps: 8),
    (id: 'overhead-press', sets: 3, reps: 10),
    (id: 'plank', sets: 3, reps: 30),
  ],
);

const _upper = PresetWorkout(
  title: 'Upper body',
  short: 'Upper',
  focus: 'Chest, back & arms',
  level: 'Intermediate',
  minutes: 50,
  plan: [
    (id: 'bench-press', sets: 4, reps: 8),
    (id: 'barbell-row', sets: 4, reps: 8),
    (id: 'overhead-press', sets: 3, reps: 10),
    (id: 'pull-up', sets: 3, reps: 8),
    (id: 'bicep-curl', sets: 3, reps: 12),
    (id: 'tricep-dip', sets: 3, reps: 12),
  ],
);

const _lower = PresetWorkout(
  title: 'Lower body',
  short: 'Lower',
  focus: 'Legs & core',
  level: 'Intermediate',
  minutes: 40,
  plan: [
    (id: 'squat', sets: 4, reps: 8),
    (id: 'deadlift', sets: 3, reps: 5),
    (id: 'plank', sets: 3, reps: 30),
    (id: 'hanging-leg-raise', sets: 3, reps: 10),
  ],
);

final programs = <Program>[
  Program(
    id: 'strength-foundations',
    title: 'Strength foundations',
    weeks: 8,
    level: 'Beginner',
    description:
        'Three full-body sessions a week to build a strength base with the main lifts.',
    image: 'assets/images/program1.jpg',
    schedule: {1: _fullBody, 3: _fullBody, 5: _fullBody},
  ),
  Program(
    id: 'hypertrophy-split',
    title: 'Hypertrophy split',
    weeks: 12,
    level: 'Intermediate',
    description:
        'Push, Pull, Legs twice a week for muscle growth. Six training days, one rest day.',
    image: 'assets/images/program2.jpg',
    schedule: {
      1: presetWorkouts[0],
      2: presetWorkouts[1],
      3: presetWorkouts[2],
      4: presetWorkouts[0],
      5: presetWorkouts[1],
      6: presetWorkouts[2],
    },
  ),
  Program(
    id: 'fat-loss',
    title: 'Fat loss plan',
    weeks: 6,
    level: 'All levels',
    description:
        'Four sessions a week mixing full-body and upper/lower days to burn more and keep muscle.',
    image: 'assets/images/program3.jpg',
    schedule: {1: _fullBody, 2: _upper, 4: _lower, 6: _fullBody},
  ),
];

Program? programById(String? id) {
  for (final p in programs) {
    if (p.id == id) return p;
  }
  return null;
}