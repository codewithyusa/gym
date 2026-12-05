import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/history_local_ds.dart';
import '../../domain/entities/workout_record.dart';

final historyLocalDsProvider = Provider((ref) => HistoryLocalDs());

class HistoryController extends AsyncNotifier<List<WorkoutRecord>> {
  @override
  Future<List<WorkoutRecord>> build() =>
      ref.read(historyLocalDsProvider).load();

  Future<void> add(WorkoutRecord record) async {
    final current = await future;
    final next = [record, ...current];
    state = AsyncData(next);
    await ref.read(historyLocalDsProvider).save(next);
  }
}

final historyProvider =
    AsyncNotifierProvider<HistoryController, List<WorkoutRecord>>(
  HistoryController.new,
);