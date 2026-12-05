class RecordSet {
  final int reps;
  final double weightKg;
  final bool done;

  const RecordSet({
    required this.reps,
    required this.weightKg,
    required this.done,
  });

  Map<String, dynamic> toJson() =>
      {'reps': reps, 'weightKg': weightKg, 'done': done};

  factory RecordSet.fromJson(Map<String, dynamic> j) => RecordSet(
        reps: (j['reps'] as num).toInt(),
        weightKg: (j['weightKg'] as num).toDouble(),
        done: j['done'] as bool,
      );
}

class RecordExercise {
  final String name;
  final List<RecordSet> sets;

  const RecordExercise({required this.name, required this.sets});

  Map<String, dynamic> toJson() =>
      {'name': name, 'sets': sets.map((s) => s.toJson()).toList()};

  factory RecordExercise.fromJson(Map<String, dynamic> j) => RecordExercise(
        name: j['name'] as String,
        sets: (j['sets'] as List)
            .map((e) => RecordSet.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class WorkoutRecord {
  final String id, name;
  final DateTime date;
  final int durationSeconds;
  final List<RecordExercise> exercises;

  const WorkoutRecord({
    required this.id,
    required this.name,
    required this.date,
    required this.durationSeconds,
    required this.exercises,
  });

  int get totalSets => exercises.fold(0, (sum, e) => sum + e.sets.length);

  int get doneSets => exercises.fold(
      0, (sum, e) => sum + e.sets.where((s) => s.done).length);

  double get volumeKg => exercises.fold(
        0.0,
        (sum, e) =>
            sum +
            e.sets
                .where((s) => s.done)
                .fold(0.0, (v, s) => v + s.reps * s.weightKg),
      );

  String get durationLabel {
    final m = durationSeconds ~/ 60;
    final s = durationSeconds % 60;
    return m == 0 ? '${s}s' : '${m}m ${s.toString().padLeft(2, '0')}s';
  }

  String get volumeLabel {
    final n = volumeKg.round().toString();
    final grouped =
        n.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');
    return '$grouped kg';
  }

  String get dateLabel {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final hh = date.hour.toString().padLeft(2, '0');
    final mm = date.minute.toString().padLeft(2, '0');
    return '${months[date.month - 1]} ${date.day}, ${date.year} · $hh:$mm';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'date': date.toIso8601String(),
        'durationSeconds': durationSeconds,
        'exercises': exercises.map((e) => e.toJson()).toList(),
      };

  factory WorkoutRecord.fromJson(Map<String, dynamic> j) => WorkoutRecord(
        id: j['id'] as String,
        name: j['name'] as String,
        date: DateTime.parse(j['date'] as String),
        durationSeconds: (j['durationSeconds'] as num).toInt(),
        exercises: (j['exercises'] as List)
            .map((e) => RecordExercise.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}