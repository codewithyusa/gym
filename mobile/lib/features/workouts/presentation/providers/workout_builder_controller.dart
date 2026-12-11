import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/exercise.dart';
import '../../domain/entities/workout.dart';

class WorkoutBuilderState {
  final String name;
  final List<WorkoutExercise> items;

  const WorkoutBuilderState({this.name = '', this.items = const []});

  /// Name is optional, but if typed it needs at least 2 characters.
  bool get hasValidName {
    final n = name.trim();
    return n.isEmpty || n.length >= 2;
  }

  bool get canStart => items.isNotEmpty && hasValidName;

  WorkoutBuilderState copyWith({String? name, List<WorkoutExercise>? items}) =>
      WorkoutBuilderState(name: name ?? this.name, items: items ?? this.items);
}

class WorkoutBuilderController extends Notifier<WorkoutBuilderState> {
  @override
  WorkoutBuilderState build() => const WorkoutBuilderState();

  void setName(String value) => state = state.copyWith(name: value);

  void add(Exercise e) {
    if (state.items.any((i) => i.exercise.id == e.id)) return;
    state = state.copyWith(
      items: [...state.items, WorkoutExercise(exercise: e)],
    );
  }

  void remove(String id) {
    state = state.copyWith(
      items: state.items.where((i) => i.exercise.id != id).toList(),
    );
  }

  void update(String id, {int? sets, int? reps}) {
    state = state.copyWith(
      items: [
        for (final i in state.items)
          i.exercise.id == id ? i.copyWith(sets: sets, reps: reps) : i,
      ],
    );
  }

  Workout toWorkout() {
    final now = DateTime.now();
    final name = state.name.trim();
    return Workout(
      id: now.millisecondsSinceEpoch.toString(),
      name: name.isEmpty ? 'My workout' : name,
      exercises: state.items,
      createdAt: now,
    );
  }

  void reset() => state = const WorkoutBuilderState();
}

final workoutBuilderProvider =
    NotifierProvider<WorkoutBuilderController, WorkoutBuilderState>(
  WorkoutBuilderController.new,
);