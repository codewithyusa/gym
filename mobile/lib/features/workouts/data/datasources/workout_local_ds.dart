import '../../domain/entities/exercise.dart';

class WorkoutLocalDs {
  const WorkoutLocalDs();

  List<Exercise> getExercises() => _exercises;
}

const _exercises = <Exercise>[
  Exercise(
    id: 'bench-press', name: 'Bench Press', muscle: MuscleGroup.chest,
    equipment: 'Barbell', difficulty: 'Intermediate',
    steps: [
      'Lie flat, feet on the floor, eyes under the bar.',
      'Lower the bar to mid-chest with control.',
      'Press up until your arms are straight.',
    ],
  ),
  Exercise(
    id: 'push-up', name: 'Push-up', muscle: MuscleGroup.chest,
    equipment: 'Bodyweight', difficulty: 'Beginner',
    steps: [
      'Hands under shoulders, body in a straight line.',
      'Lower your chest to just above the floor.',
      'Push back up without sagging your hips.',
    ],
  ),
  Exercise(
    id: 'pull-up', name: 'Pull-up', muscle: MuscleGroup.back,
    equipment: 'Pull-up bar', difficulty: 'Advanced',
    steps: [
      'Hang with an overhand grip, slightly wider than shoulders.',
      'Pull your chest toward the bar.',
      'Lower slowly to a full hang.',
    ],
  ),
  Exercise(
    id: 'barbell-row', name: 'Barbell Row', muscle: MuscleGroup.back,
    equipment: 'Barbell', difficulty: 'Intermediate',
    steps: [
      'Hinge at the hips with a flat back.',
      'Pull the bar to your lower ribs.',
      'Squeeze your shoulder blades, then lower.',
    ],
  ),
  Exercise(
    id: 'squat', name: 'Barbell Squat', muscle: MuscleGroup.legs,
    equipment: 'Barbell', difficulty: 'Intermediate',
    steps: [
      'Bar on upper back, feet shoulder-width apart.',
      'Sit down and back, knees over toes.',
      'Go to parallel or below, then drive up.',
    ],
  ),
  Exercise(
    id: 'deadlift', name: 'Deadlift', muscle: MuscleGroup.legs,
    equipment: 'Barbell', difficulty: 'Advanced',
    steps: [
      'Bar over mid-foot, grip just outside your legs.',
      'Brace your core and keep your back flat.',
      'Drive through the floor until you stand tall.',
    ],
  ),
  Exercise(
    id: 'overhead-press', name: 'Overhead Press', muscle: MuscleGroup.shoulders,
    equipment: 'Barbell', difficulty: 'Intermediate',
    steps: [
      'Bar at collarbone height, grip just outside shoulders.',
      'Press straight up, moving your head through.',
      'Lock out overhead, then lower with control.',
    ],
  ),
  Exercise(
    id: 'lateral-raise', name: 'Lateral Raise', muscle: MuscleGroup.shoulders,
    equipment: 'Dumbbells', difficulty: 'Beginner',
    steps: [
      'Stand with a dumbbell in each hand at your sides.',
      'Raise your arms out to shoulder height.',
      'Lower slowly without swinging.',
    ],
  ),
  Exercise(
    id: 'bicep-curl', name: 'Bicep Curl', muscle: MuscleGroup.arms,
    equipment: 'Dumbbells', difficulty: 'Beginner',
    steps: [
      'Elbows pinned to your sides, palms forward.',
      'Curl the weights up to your shoulders.',
      'Lower slowly to full extension.',
    ],
  ),
  Exercise(
    id: 'tricep-dip', name: 'Tricep Dip', muscle: MuscleGroup.arms,
    equipment: 'Bench', difficulty: 'Beginner',
    steps: [
      'Hands on a bench behind you, legs out front.',
      'Bend your elbows to about 90 degrees.',
      'Press back up until your arms are straight.',
    ],
  ),
  Exercise(
    id: 'plank', name: 'Plank', muscle: MuscleGroup.core,
    equipment: 'Bodyweight', difficulty: 'Beginner',
    steps: [
      'Forearms on the floor, elbows under shoulders.',
      'Keep your body in one straight line.',
      'Hold while breathing steadily.',
    ],
  ),
  Exercise(
    id: 'hanging-leg-raise', name: 'Hanging Leg Raise', muscle: MuscleGroup.core,
    equipment: 'Pull-up bar', difficulty: 'Advanced',
    steps: [
      'Hang from the bar with straight arms.',
      'Raise your legs to hip height or higher.',
      'Lower slowly without swinging.',
    ],
  ),
];