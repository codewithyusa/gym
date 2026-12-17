import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/providers/dio_provider.dart';

const _orange = Color(0xFFFF6B00);

final adminCheckinsProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final res = await ref
      .read(dioProvider)
      .get('/admin/checkins', queryParameters: {'limit': 50});
  final items = res.data['data']['items'] as List;
  return items.cast<Map<String, dynamic>>();
});

class AdminCheckinsScreen extends ConsumerWidget {
  const AdminCheckinsScreen({super.key});

  String _fmt(String iso) {
    final t = DateTime.tryParse(iso)?.toLocal();
    if (t == null) return iso;
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(t.day)}/${two(t.month)}/${t.year}  ${two(t.hour)}:${two(t.minute)}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(adminCheckinsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Check-ins')),
      body: RefreshIndicator(
        color: _orange,
        onRefresh: () async => ref.invalidate(adminCheckinsProvider),
        child: async.when(
          loading: () =>
              const Center(child: CircularProgressIndicator(color: _orange)),
          error: (e, _) => ListView(
            children: const [
              SizedBox(height: 120),
              Center(child: Text('Could not load check-ins')),
            ],
          ),
          data: (items) {
            if (items.isEmpty) {
              return ListView(
                children: const [
                  SizedBox(height: 120),
                  Center(child: Text('No check-ins yet')),
                ],
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (_, i) {
                final c = items[i];
                final user = c['user'] as Map<String, dynamic>?;
                return ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: _orange,
                    child: Icon(Icons.login, color: Colors.white),
                  ),
                  title: Text(user?['name'] ?? c['memberId']),
                  subtitle: Text('${c['memberId']}  ·  ${_fmt(c['createdAt'])}'),
                );
              },
            );
          },
        ),
      ),
    );
  }
}