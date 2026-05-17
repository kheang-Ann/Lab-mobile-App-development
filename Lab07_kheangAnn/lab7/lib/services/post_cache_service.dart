import 'dart:convert';
import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;
import '../models/post.dart';

class PostCacheService {
  static const String boxName = 'posts';

  Box<Post> get _box => Hive.box<Post>(boxName);

  // TODO 1: getCachedPosts() → _box.values.toList()
  List<Post> getCachedPosts() {
    return _box.values.toList();
  }

  // TODO 2: syncPosts() → GET /posts?_limit=30
  //   Store each post with box.put(post.id, post)
  //   Return the count of new/updated items
  Future<int> syncPosts() async {
    final response = await http.get(Uri.parse('https://jsonplaceholder.typicode.com/posts?_limit=30'));
    
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      final List<Post> posts = data.map((json) => Post.fromJson(json)).toList();
      
      int updatedCount = 0;
      for (var post in posts) {
        await _box.put(post.id, post);
        updatedCount++;
      }
      return updatedCount;
    } else {
      throw Exception('Failed to load posts');
    }
  }

  // TODO 3: clearCache() → _box.clear()
  Future<void> clearCache() async {
    await _box.clear();
  }
}
