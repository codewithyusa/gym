import 'exercise.dart';

class WorkoutExercise {
  final Exercise exercise;
  final int sets;
  final int reps;

  const WorkoutExercise({
    required this.exercise,
    this.sets = 3,
    this.reps = 10,
  });

  WorkoutExercise copyWith({int? sets, int? reps}) => WorkoutExercise(
        exercise: exercise,
        sets: sets ?? this.sets,
        reps: reps ?? this.reps,
      );
}

class Workout {
  final String id, name;
  final List<WorkoutExercise> exercises;
  final DateTime createdAt;

  const Workout({
    required this.id,
    required this.name,
    required this.exercises,
    required this.createdAt,
  });
}