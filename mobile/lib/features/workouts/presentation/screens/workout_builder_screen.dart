import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../domain/entities/exercise.dart';
import '../../domain/entities/workout.dart';
import '../providers/active_workout_controller.dart';
import '../providers/exercise_list_controller.dart';
import '../providers/workout_builder_controller.dart';
import 'active_workout_screen.dart';

const _orange = Color(0xFFFF6A00);
const _dark = Color(0xFF151515);

class WorkoutBuilderScreen extends ConsumerWidget {
  const WorkoutBuilderScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(workoutBuilderProvider);
    final controller = ref.read(workoutBuilderProvider.notifier);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text('BUILD WORKOUT',
            style: GoogleFonts.bebasNeue(fontSize: 26, color: Colors.white)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          TextField(
            onChanged: controller.setName,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Workout name (e.g. Push day)',
              hintStyle: const TextStyle(color: Colors.white38),
              errorText: state.hasValidName ? null : 'Use at least 2 characters',
              filled: true,
              fillColor: _dark,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 20),
          if (state.items.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: Text('No exercises yet. Add your first one.',
                    style: TextStyle(color: Colors.white54)),
              ),
            ),
          for (final item in state.items) _ItemCard(item: item),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => _openPicker(context),
            icon: const Icon(Icons.add, color: _orange),
            label: const Text('Add exercise',
                style: TextStyle(color: _orange, fontWeight: FontWeight.w600)),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              side: const BorderSide(color: _orange),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 54,
            child: ElevatedButton(
              onPressed: state.canStart
                  ? () {
                      final w = controller.toWorkout();
                      ref.read(activeWorkoutProvider.notifier).start(w);
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const ActiveWorkoutScreen(),
                        ),
                      );
                    }
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: _orange,
                foregroundColor: Colors.black,
                disabledBackgroundColor: _dark,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text('START WORKOUT',
                  style: GoogleFonts.bebasNeue(fontSize: 22, letterSpacing: 1)),
            ),
          ),
        ],
      ),
    );
  }

  void _openPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: _dark,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => const _Picker(),
    );
  }
}

class _ItemCard extends ConsumerWidget {
  final WorkoutExercise item;
  const _ItemCard({required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(workoutBuilderProvider.notifier);
    final id = item.exercise.id;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _dark,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(item.exercise.name,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600)),
              ),
              IconButton(
                onPressed: () => controller.remove(id),
                icon: const Icon(Icons.close, color: Colors.white38),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _Stepper(
                  label: 'Sets',
                  value: item.sets,
                  onChanged: (v) => controller.update(id, sets: v),
                  min: 1,
                  max: 10,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _Stepper(
                  label: 'Reps',
                  value: item.reps,
                  onChanged: (v) => controller.update(id, reps: v),
                  min: 1,
                  max: 50,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  final String label;
  final int value, min, max;
  final ValueChanged<int> onChanged;

  const _Stepper({
    required this.label,
    required this.value,
    required this.onChanged,
    required this.min,
    required this.max,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: value > min ? () => onChanged(value - 1) : null,
            icon: const Icon(Icons.remove, size: 18),
            color: _orange,
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('$value',
                  style:
                      GoogleFonts.bebasNeue(fontSize: 24, color: Colors.white)),
              Text(label,
                  style: const TextStyle(color: Colors.white38, fontSize: 11)),
            ],
          ),
          IconButton(
            onPressed: value < max ? () => onChanged(value + 1) : null,
            icon: const Icon(Icons.add, size: 18),
            color: _orange,
          ),
        ],
      ),
    );
  }
}

class _Picker extends ConsumerWidget {
  const _Picker();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(workoutLocalDsProvider).getExercises();
    final chosen = ref
        .watch(workoutBuilderProvider)
        .items
        .map((i) => i.exercise.id)
        .toSet();
    final controller = ref.read(workoutBuilderProvider.notifier);

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.7,
      child: Column(
        children: [
          const SizedBox(height: 16),
          Text('ADD EXERCISES',
              style: GoogleFonts.bebasNeue(fontSize: 24, color: Colors.white)),
          Expanded(
            child: ListView.builder(
              itemCount: all.length,
              itemBuilder: (_, i) {
                final e = all[i];
                final added = chosen.contains(e.id);
                return ListTile(
                  title:
                      Text(e.name, style: const TextStyle(color: Colors.white)),
                  subtitle: Text(e.muscle.label,
                      style: const TextStyle(color: Colors.white54)),
                  trailing: Icon(
                    added ? Icons.check_circle : Icons.add_circle_outline,
                    color: added ? _orange : Colors.white38,
                  ),
                  onTap: () =>
                      added ? controller.remove(e.id) : controller.add(e),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}