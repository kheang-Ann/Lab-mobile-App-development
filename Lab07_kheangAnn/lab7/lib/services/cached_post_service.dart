import 'dart:convert';
import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;
import '../models/post.dart';

class CachedPostService {
  static const String boxName = 'paginated_posts';
  final _box = Hive.box<Post>(boxName);
  int _page = 1;
  bool hasMore = true;

  List<Post> getCached() => _box.values.toList();

  Future<void> loadNextPage() async {
    if (!hasMore) return;

    final response = await http.get(
      Uri.parse('https://jsonplaceholder.typicode.com/posts?_page=$_page&_limit=10'),
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      
      if (data.isEmpty) {
        hasMore = false;
      } else {
        // TODO 1: GET /posts?_page=_page&_limit=10
        //   If response is empty → set hasMore = false
        //   Otherwise: box.put(post.id, post) for each post, _page++
        for (var json in data) {
          final post = Post.fromJson(json);
          await _box.put(post.id, post);
        }
        _page++;
      }
    } else {
      throw Exception('Failed to load next page');
    }
  }

  Future<void> clearAndReset() async {
    // TODO 2: clear the box, reset _page to 1, hasMore to true
    await _box.clear();
    _page = 1;
    hasMore = true;
  }
}
