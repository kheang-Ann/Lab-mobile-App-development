import 'package:flutter/material.dart';
import '../models/post.dart';
import '../services/post_cache_service.dart';

class PostCacheScreen extends StatefulWidget {
  const PostCacheScreen({Key? key}) : super(key: key);

  @override
  State<PostCacheScreen> createState() => _PostCacheScreenState();
}

class _PostCacheScreenState extends State<PostCacheScreen> {
  final PostCacheService _service = PostCacheService();
  List<Post> _posts = [];
  bool _isSyncing = false;

  @override
  void initState() {
    super.initState();
    // TODO 4: initState:
    //   - setState with cached posts (instant display)
    _posts = _service.getCachedPosts();
    //   - call syncPosts() async, show sync badge while running
    _syncData();
  }

  Future<void> _syncData() async {
    setState(() => _isSyncing = true);
    try {
      await _service.syncPosts();
      //   - after sync, setState with updated posts + hide badge
      if (mounted) {
        setState(() {
          _posts = _service.getCachedPosts();
          _isSyncing = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSyncing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Sync failed: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Offline Post Cache'),
        actions: [
          if (_isSyncing)
            const Center(
              child: Padding(
                padding: EdgeInsets.only(right: 16.0),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                ),
              ),
            ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
              await _service.clearCache();
              setState(() => _posts = []);
            },
          ),
        ],
      ),
      // TODO 5: Pull-to-refresh: RefreshIndicator wrapping ListView
      body: RefreshIndicator(
        onRefresh: _syncData,
        child: _posts.isEmpty && !_isSyncing
            ? const Center(child: Text('No posts cached.'))
            : ListView.builder(
                itemCount: _posts.length,
                itemBuilder: (context, index) {
                  final post = _posts[index];
                  return ListTile(
                    title: Text(post.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Text(post.body, maxLines: 2, overflow: TextOverflow.ellipsis),
                    leading: CircleAvatar(child: Text(post.id.toString())),
                  );
                },
              ),
      ),
    );
  }
}
