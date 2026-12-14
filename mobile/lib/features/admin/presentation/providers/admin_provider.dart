import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/providers/dio_provider.dart';

class AdminUser {
  AdminUser(this.id, this.name, this.email, this.role);
  final String id, name, email, role;

  factory AdminUser.fromJson(Map<String, dynamic> j) => AdminUser(
        j['id'] as String,
        j['name'] as String,
        j['email'] as String,
        j['role'] as String,
      );
}

/// Null when the user is not an admin (request fails with 403).
final adminStatsProvider =
    FutureProvider.autoDispose<Map<String, dynamic>?>((ref) async {
  try {
    final res = await ref.read(dioProvider).get('/admin/stats');
    return Map<String, dynamic>.from(res.data['data'] as Map);
  } catch (_) {
    return null;
  }
});

final adminUsersProvider = FutureProvider.autoDispose
    .family<List<AdminUser>, String>((ref, search) async {
  final res = await ref
      .read(dioProvider)
      .get('/admin/users', queryParameters: {'search': search, 'limit': 50});
  final items = res.data['data']['items'] as List;
  return items
      .map((e) => AdminUser.fromJson(Map<String, dynamic>.from(e as Map)))
      .toList();
});

Future<void> setUserRole(WidgetRef ref, String id, String role) async {
  await ref.read(dioProvider).patch('/admin/users/$id/role', data: {'role': role});
  ref.invalidate(adminUsersProvider);
  ref.invalidate(adminStatsProvider);
}