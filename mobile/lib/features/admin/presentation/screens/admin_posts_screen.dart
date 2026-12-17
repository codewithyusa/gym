import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/admin_provider.dart';

const _orange = Color(0xFFFF6A00);
const _surface = Color(0xFF141416);
const _line = Color(0xFF232326);

class AdminPostsScreen extends ConsumerWidget {
  const AdminPostsScreen({super.key});

  Future<void> _delete(
      BuildContext context, WidgetRef ref, AdminPost p) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF151515),
        title: const Text('Delete post?',
            style: TextStyle(color: Colors.white)),
        content: Text('Post by ${p.author} will be removed.',
            style: const TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await deleteAdminPost(ref, p.id);
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not delete post')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final posts = ref.watch(adminPostsProvider);
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(backgroundColor: Colors.black, title: const Text('Posts')),
      body: posts.when(
        loading: () =>
            const Center(child: CircularProgressIndicator(color: _orange)),
        error: (e, _) => const Center(
            child: Text('Could not load posts',
                style: TextStyle(color: Colors.white54))),
        data: (list) => list.isEmpty
            ? const Center(
                child:
                    Text('No posts', style: TextStyle(color: Colors.white54)))
            : ListView.separated(
                padding: const EdgeInsets.all(20),
                itemCount: list.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (_, i) {
                  final p = list[i];
                  return Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: _surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: _line),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(p.author,
                                  style: const TextStyle(
                                      color: _orange,
                                      fontWeight: FontWeight.w700)),
                              const SizedBox(height: 4),
                              Text(p.content,
                                  style: const TextStyle(color: Colors.white)),
                              const SizedBox(height: 4),
                              Text('${p.likes} likes',
                                  style: const TextStyle(
                                      color: Colors.white38, fontSize: 12)),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline_rounded,
                              color: Color(0xFFFF5252)),
                          onPressed: () => _delete(context, ref, p),
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }
}