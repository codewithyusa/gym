import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/notification_service.dart';
import '../../../../shared/providers/dio_provider.dart';
import '../../../../shared/providers/user_data_sync.dart';
import '../../../membership/presentation/providers/membership_provider.dart';
import '../../../trainers/presentation/providers/bookings_provider.dart';
import '../../data/datasources/history_local_ds.dart';
import '../../data/datasources/history_remote_ds.dart';
import '../../domain/entities/workout_record.dart';

final historyLocalDsProvider = Provider((ref) => HistoryLocalDs());

final historyRemoteDsProvider =
    Provider((ref) => HistoryRemoteDs(ref.read(dioProvider)));

class HistoryController extends AsyncNotifier<List<WorkoutRecord>> {
  @override
  Future<List<WorkoutRecord>> build() async {
    final local = await ref.read(historyLocalDsProvider).load();
    unawaited(_sync(local));
    unawaited(_notify(local));
    unawaited(ref.read(userDataSyncProvider).pull().then((_) {
      ref.invalidate(bookingsProvider);
      ref.invalidate(membershipProvider);
    }).catchError((_) {}));
    return local;
  }

  Future<void> add(WorkoutRecord record) async {
    final current = await future;
    final next = [record, ...current];
    state = AsyncData(next);
    await ref.read(historyLocalDsProvider).save(next);
    unawaited(_push(record));
    unawaited(_notify(next));
  }

  Future<void> _notify(List<WorkoutRecord> records) async {
    final now = DateTime.now();
    final today = records.any((r) =>
        r.date.year == now.year &&
        r.date.month == now.month &&
        r.date.day == now.day);
    await NotificationService.instance.rescheduleAll(workedOutToday: today);
  }

  Future<void> _push(WorkoutRecord record) async {
    try {
      await ref.read(historyRemoteDsProvider).push(record);
    } catch (_) {
      // Offline or logged out: it will upload on the next app start.
    }
  }

  Future<void> _sync(List<WorkoutRecord> local) async {
    try {
      final remote = ref.read(historyRemoteDsProvider);
      final server = await remote.fetchAll();
      final current = state.value ?? local;
      final serverIds = server.map((r) => r.id).toSet();
      final pending =
          current.where((r) => !serverIds.contains(r.id)).toList();
      if (pending.isNotEmpty) await remote.pushMany(pending);

      final byId = {for (final r in [...server, ...current]) r.id: r};
      final merged = byId.values.toList()
        ..sort((a, b) => b.date.compareTo(a.date));
      await ref.read(historyLocalDsProvider).save(merged);
      state = AsyncData(merged);
    } catch (_) {
      // Keep working from the local copy.
    }
  }
}

final historyProvider =
    AsyncNotifierProvider<HistoryController, List<WorkoutRecord>>(
  HistoryController.new,
);