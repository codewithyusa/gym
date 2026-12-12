import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/providers/dio_provider.dart';
import '../../../../shared/widgets/state_view.dart';

const _orange = Color(0xFFFF6A00);
const _surface = Color(0xFF141416);
const _line = Color(0xFF232326);

String _ago(String iso) {
  final t = DateTime.tryParse(iso)?.toLocal();
  if (t == null) return '';
  final d = DateTime.now().difference(t);
  if (d.inMinutes < 1) return 'now';
  if (d.inMinutes < 60) return '${d.inMinutes}m';
  if (d.inHours < 24) return '${d.inHours}h';
  return '${d.inDays}d';
}

class CommunityScreen extends ConsumerStatefulWidget {
  const CommunityScreen({super.key});

  @override
  ConsumerState<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends ConsumerState<CommunityScreen> {
  final _c = TextEditingController();
  List<Map<String, dynamic>> _posts = [];
  bool _loading = true;
  bool _sending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final res = await ref.read(dioProvider).get('/community/posts');
      if (!mounted) return;
      setState(() {
        _posts = (res.data as List)
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
        _loading = false;
        _error = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Could not load posts';
      });
    }
  }

  Future<void> _retry() async {
    setState(() => _loading = true);
    await _load();
  }

  Future<void> _post() async {
    final text = _c.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() => _sending = true);
    try {
      final res = await ref
          .read(dioProvider)
          .post('/community/posts', data: {'content': text});
      if (!mounted) return;
      setState(() {
        _posts.insert(0, Map<String, dynamic>.from(res.data as Map));
        _c.clear();
      });
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not post')),
        );
      }
    }
    if (mounted) setState(() => _sending = false);
  }

  Future<void> _like(int i) async {
    try {
      final res = await ref
          .read(dioProvider)
          .post('/community/posts/${_posts[i]['id']}/like');
      if (!mounted) return;
      final m = Map<String, dynamic>.from(res.data as Map);
      setState(() {
        _posts[i]['liked'] = m['liked'];
        _posts[i]['likes'] = m['likes'];
      });
    } catch (_) {}
  }

  Future<void> _delete(int i) async {
    try {
      await ref.read(dioProvider).delete('/community/posts/${_posts[i]['id']}');
      if (!mounted) return;
      setState(() => _posts.removeAt(i));
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Community')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextField(
                    controller: _c,
                    minLines: 1,
                    maxLines: 3,
                    maxLength: 500,
                    decoration: const InputDecoration(
                      hintText: 'Share your progress...',
                      counterText: '',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: _orange,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  onPressed: _sending ? null : _post,
                  child: const Text('Post'),
                ),
              ],
            ),
          ),
          Expanded(child: _body()),
        ],
      ),
    );
  }

  Widget _body() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator(color: _orange));
    }
    if (_error != null) {
      return StateView(
        icon: Icons.wifi_off_rounded,
        title: 'Could not load posts',
        message: 'Check your connection and try again.',
        actionLabel: 'Retry',
        onAction: _retry,
      );
    }
    if (_posts.isEmpty) {
      return const StateView(
        icon: Icons.forum_outlined,
        title: 'No posts yet',
        message: 'Be the first to share your progress.',
      );
    }
    return RefreshIndicator(
      color: _orange,
      onRefresh: _load,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        itemCount: _posts.length,
        itemBuilder: (_, i) => _PostCard(
          post: _posts[i],
          onLike: () => _like(i),
          onDelete: () => _delete(i),
        ),
      ),
    );
  }
}

class _PostCard extends StatelessWidget {
  final Map<String, dynamic> post;
  final VoidCallback onLike;
  final VoidCallback onDelete;

  const _PostCard({
    required this.post,
    required this.onLike,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final author = post['author'] as String? ?? '?';
    final liked = post['liked'] == true;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: const Color(0xFF1C1C1F),
                child: Text(
                  author.isEmpty ? '?' : author[0].toUpperCase(),
                  style: const TextStyle(color: _orange),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  author,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                _ago(post['createdAt'] as String? ?? ''),
                style: const TextStyle(color: Colors.white38, fontSize: 12),
              ),
              if (post['mine'] == true)
                IconButton(
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: Colors.white38,
                    size: 20,
                  ),
                  onPressed: onDelete,
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            post['content'] as String? ?? '',
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 8),
          InkWell(
            onTap: onLike,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  liked
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: liked ? _orange : Colors.white38,
                  size: 20,
                ),
                const SizedBox(width: 6),
                Text(
                  '${post['likes'] ?? 0}',
                  style: const TextStyle(color: Colors.white54),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}