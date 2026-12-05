import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../data/datasources/workout_local_ds.dart';
import '../../domain/entities/exercise.dart';

final workoutLocalDsProvider = Provider((ref) => const WorkoutLocalDs());

final exerciseSearchProvider = StateProvider<String>((ref) => '');
final exerciseMuscleFilterProvider = StateProvider<MuscleGroup?>((ref) => null);

final filteredExercisesProvider = Provider<List<Exercise>>((ref) {
  final all = ref.watch(workoutLocalDsProvider).getExercises();
  final query = ref.watch(exerciseSearchProvider).trim().toLowerCase();
  final muscle = ref.watch(exerciseMuscleFilterProvider);

  return all.where((e) {
    final okMuscle = muscle == null || e.muscle == muscle;
    final okQuery = query.isEmpty || e.name.toLowerCase().contains(query);
    return okMuscle && okQuery;
  }).toList();
});