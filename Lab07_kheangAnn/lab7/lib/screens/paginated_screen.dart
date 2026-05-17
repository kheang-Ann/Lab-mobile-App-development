import 'package:flutter/material.dart';
import '../models/post.dart';
import '../services/cached_post_service.dart';

class PaginatedScreen extends StatefulWidget {
  const PaginatedScreen({Key? key}) : super(key: key);

  @override
  State<PaginatedScreen> createState() => _PaginatedScreenState();
}

class _PaginatedScreenState extends State<PaginatedScreen> {
  final CachedPostService _service = CachedPostService();
  final ScrollController _scrollController = ScrollController();
  List<Post> _posts = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // TODO 3: initState: show cached posts immediately, load page 1 if cache empty
    _posts = _service.getCached();
    if (_posts.isEmpty) {
      _loadMore();
    }

    // TODO 4: ScrollController listener: trigger loadNextPage at 200px from bottom
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
        if (!_isLoading && _service.hasMore) {
          _loadMore();
        }
      }
    });
  }

  Future<void> _loadMore() async {
    setState(() => _isLoading = true);
    try {
      await _service.loadNextPage();
      if (mounted) {
        setState(() {
          _posts = _service.getCached();
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Load failed: $e')),
        );
      }
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Infinite Scroll + Cache'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () async {
              await _service.clearAndReset();
              setState(() {
                _posts = [];
              });
              _loadMore();
            },
          ),
        ],
      ),
      body: ListView.builder(
        controller: _scrollController,
        itemCount: _posts.length + (_service.hasMore ? 1 : 1),
        itemBuilder: (context, index) {
          if (index < _posts.length) {
            final post = _posts[index];
            return ListTile(
              title: Text(post.title, maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text(post.body, maxLines: 2, overflow: TextOverflow.ellipsis),
              leading: CircleAvatar(child: Text(post.id.toString())),
            );
          } else {
            // TODO 5: Show CircularProgressIndicator as last list item while loading
            //         Show "No more posts" Text when hasMore == false
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 32.0),
              child: Center(
                child: _service.hasMore
                    ? const CircularProgressIndicator()
                    : const Text('No more posts'),
              ),
            );
          }
        },
      ),
    );
  }
}
