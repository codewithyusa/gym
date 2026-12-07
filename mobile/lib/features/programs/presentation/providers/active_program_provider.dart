import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _prefKey = 'active_program';

/// Holds the id of the program the user started (null = none).
class ActiveProgramController extends Notifier<String?> {
  @override
  String? build() {
    _load();
    return null;
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    final id = p.getString(_prefKey);
    if (id != null) state = id;
  }

  Future<void> set(String? id) async {
    state = id;
    final p = await SharedPreferences.getInstance();
    if (id == null) {
      await p.remove(_prefKey);
    } else {
      await p.setString(_prefKey, id);
    }
  }
}

final activeProgramProvider =
    NotifierProvider<ActiveProgramController, String?>(
  ActiveProgramController.new,
);