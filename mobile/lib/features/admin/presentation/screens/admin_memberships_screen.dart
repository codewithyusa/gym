import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/providers/dio_provider.dart';

const _orange = Color(0xFFFF6B00);

final adminMembershipsProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final res = await ref.read(dioProvider).get('/admin/memberships');
  final items = res.data['data']['items'] as List;
  return items.cast<Map<String, dynamic>>();
});

class AdminMembershipsScreen extends ConsumerWidget {
  const AdminMembershipsScreen({super.key});

  String _date(dynamic v) {
    final t = DateTime.tryParse('$v')?.toLocal();
    if (t == null) return '-';
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(t.day)}/${two(t.month)}/${t.year}';
  }

  Future<void> _cancel(
    BuildContext context,
    WidgetRef ref,
    Map<String, dynamic> m,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel membership?'),
        content: Text('${m['name']} will lose their ${m['plan']} plan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Keep'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Cancel plan'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ref.read(dioProvider).delete('/admin/memberships/${m['userId']}');
      ref.invalidate(adminMembershipsProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${m['name']} membership cancelled')),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not cancel membership')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(adminMembershipsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Memberships')),
      body: RefreshIndicator(
        color: _orange,
        onRefresh: () async => ref.invalidate(adminMembershipsProvider),
        child: async.when(
          loading: () =>
              const Center(child: CircularProgressIndicator(color: _orange)),
          error: (e, _) => ListView(
            children: const [
              SizedBox(height: 120),
              Center(child: Text('Could not load memberships')),
            ],
          ),
          data: (items) {
            if (items.isEmpty) {
              return ListView(
                children: const [
                  SizedBox(height: 120),
                  Center(child: Text('No active memberships')),
                ],
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (_, i) {
                final m = items[i];
                return ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: _orange,
                    child: Icon(Icons.card_membership, color: Colors.white),
                  ),
                  title: Text('${m['name']}  ·  ${m['plan']}'),
                  subtitle: Text(
                    '${m['memberId'] ?? '-'}  ·  started ${_date(m['start'])}',
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.cancel_outlined),
                    onPressed: () => _cancel(context, ref, m),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}