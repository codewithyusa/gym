enum MuscleGroup { chest, back, legs, shoulders, arms, core }

extension MuscleGroupLabel on MuscleGroup {
  String get label => name[0].toUpperCase() + name.substring(1);
}

class Exercise {
  final String id, name, equipment, difficulty;
  final MuscleGroup muscle;
  final List<String> steps;

  const Exercise({
    required this.id,
    required this.name,
    required this.muscle,
    required this.equipment,
    required this.difficulty,
    required this.steps,
  });
}