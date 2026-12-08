import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../shared/providers/user_data_sync.dart';

const _key = 'trainer_bookings';

class Booking {
  const Booking({required this.trainerId, required this.when});

  final String trainerId;
  final DateTime when;

  String get encoded => '$trainerId|${when.toIso8601String()}';

  static Booking? decode(String s) {
    final i = s.indexOf('|');
    if (i < 0) return null;
    final when = DateTime.tryParse(s.substring(i + 1));
    if (when == null) return null;
    return Booking(trainerId: s.substring(0, i), when: when);
  }
}

/// Upcoming trainer sessions, saved locally (past ones are dropped on load).
class BookingsController extends Notifier<List<Booking>> {
  @override
  List<Booking> build() {
    _load();
    return const [];
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    final now = DateTime.now();
    final list = (p.getStringList(_key) ?? [])
        .map(Booking.decode)
        .whereType<Booking>()
        .where((b) => b.when.isAfter(now))
        .toList()
      ..sort((a, b) => a.when.compareTo(b.when));
    state = list;
  }

  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setStringList(_key, state.map((b) => b.encoded).toList());
    ref.read(userDataSyncProvider).push(_key);
  }

  bool exists(Booking b) => state.any((x) => x.encoded == b.encoded);

  Future<void> add(Booking b) async {
    state = [...state, b]..sort((a, c) => a.when.compareTo(c.when));
    await _save();
  }

  Future<void> cancel(Booking b) async {
    state = state.where((x) => x.encoded != b.encoded).toList();
    await _save();
  }
}

final bookingsProvider =
    NotifierProvider<BookingsController, List<Booking>>(
  BookingsController.new,
);