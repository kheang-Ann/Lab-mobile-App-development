import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class InfiniteScreen extends StatefulWidget {
  const InfiniteScreen({super.key});

  @override
  State<InfiniteScreen> createState() => _InfiniteScreenState();
}

class _InfiniteScreenState extends State<InfiniteScreen> {
  final _scrollCtrl = ScrollController();
  final List<dynamic> _posts = [];
  int _page = 1;
  bool _loading = false;
  bool _hasMore = true;

  @override
  void initState() {
    super.initState();
    _loadMore();
    // TODO 1: Add scroll listener to _scrollCtrl
    _scrollCtrl.addListener(() {
      if (_scrollCtrl.position.pixels >= _scrollCtrl.position.maxScrollExtent - 200 &&
          !_loading &&
          _hasMore) {
        _loadMore();
      }
    });
  }

  Future<void> _loadMore() async {
    if (_loading || !_hasMore) return;

    setState(() {
      _loading = true;
    });

    try {
      final response = await http.get(
        Uri.parse('https://jsonplaceholder.typicode.com/posts?_page=$_page&_limit=10'),
      );

      if (response.statusCode == 200) {
        final List<dynamic> newPosts = jsonDecode(response.body);
        setState(() {
          _page++;
          _loading = false;
          if (newPosts.isEmpty) {
            _hasMore = false;
          } else {
            _posts.addAll(newPosts);
          }
        });
      } else {
        throw Exception('Failed to load posts');
      }
    } catch (e) {
      setState(() {
        _loading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Infinite Scroll Posts'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: ListView.builder(
        controller: _scrollCtrl,
        itemCount: _posts.length + (_hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index < _posts.length) {
            final post = _posts[index];
            return ListTile(
              leading: CircleAvatar(child: Text(post['id'].toString())),
              title: Text(
                post['title'],
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                post['body'],
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            );
          } else {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 32.0),
              child: Center(
                child: _hasMore 
                  ? const CircularProgressIndicator()
                  : const Text('No more posts to load'),
              ),
            );
          }
        },
      ),
    );
  }
}
