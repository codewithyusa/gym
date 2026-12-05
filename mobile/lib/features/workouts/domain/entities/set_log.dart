class SetLog {
  final int reps;
  final double weightKg;
  final bool done;

  const SetLog({this.reps = 0, this.weightKg = 0, this.done = false});

  SetLog copyWith({int? reps, double? weightKg, bool? done}) => SetLog(
        reps: reps ?? this.reps,
        weightKg: weightKg ?? this.weightKg,
        done: done ?? this.done,
      );
}