import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'dio_provider.dart';

/// SharedPreferences keys that are backed up to the server.
const syncedKeys = <String>[
  'class_bookings',
  'nutrition_log',
  'calorie_goal',
  'trainer_bookings',
  'membership_plan',
  'membership_start',
  'member_id',
];

/// Keys where the server decides: if the server has no value (for example an
/// admin cancelled the plan), the local copy is removed instead of re-uploaded.
const serverAuthoritativeKeys = <String>{
  'membership_plan',
  'membership_start',
};

final userDataSyncProvider =
    Provider((ref) => UserDataSync(ref.read(dioProvider)));

class UserDataSync {
  UserDataSync(this._dio);
  final Dio _dio;

  /// Server wins when it has a value. If it has none, local data is uploaded,
  /// except for server-authoritative keys, which are removed locally.
  Future<void> pull() async {
    try {
      final res = await _dio.get('/sync');
      final p = await SharedPreferences.getInstance();
      final server = <String, dynamic>{};
      for (final e in res.data as List) {
        final m = Map<String, dynamic>.from(e as Map);
        server[m['key'] as String] = m['value'];
      }
      for (final k in syncedKeys) {
        if (server.containsKey(k)) {
          await _writeLocal(p, k, server[k]);
        } else if (serverAuthoritativeKeys.contains(k)) {
          await p.remove(k);
        } else if (p.get(k) != null) {
          await push(k);
        }
      }
    } catch (_) {
      // Offline or logged out: keep the local copy.
    }
  }

  Future<void> push(String key) async {
    try {
      final p = await SharedPreferences.getInstance();
      final v = p.get(key);
      if (v == null) {
        await _dio.delete('/sync/$key');
        return;
      }
      await _dio.put('/sync/$key', data: {'value': v});
    } catch (_) {
      // Offline or logged out: it uploads on the next app start.
    }
  }

  Future<void> _writeLocal(SharedPreferences p, String k, dynamic v) async {
    if (v is List) {
      await p.setStringList(k, v.map((e) => e.toString()).toList());
    } else if (v is int) {
      await p.setInt(k, v);
    } else if (v is double) {
      await p.setDouble(k, v);
    } else if (v is bool) {
      await p.setBool(k, v);
    } else if (v is String) {
      await p.setString(k, v);
    }
  }
}