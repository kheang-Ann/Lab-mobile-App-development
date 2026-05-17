# Report: Flutter Advanced Application Development

### Name: Kheang Ann   
### ID: p20230027               

#
### Exercise 1

```
Theme & Language Preferences
Goal: Persist theme mode (light/dark/system) and language using SharedPreferences. Apply on app startup.

// lib/services/prefs_service.dart
class PrefsService {
  static const _keyTheme    = 'theme_mode'; // 'light' | 'dark' | 'system'
  static const _keyLanguage = 'language';   // 'en' | 'th' | 'ja'

  // TODO 1: implement setTheme(String mode) and getTheme() → default 'system'
  // TODO 2: implement setLanguage(String lang) and getLanguage() → default 'en'
}

// lib/main.dart
// TODO 3: In main(), load saved theme before runApp()
//   MaterialApp(
//     themeMode: ThemeMode.dark / ThemeMode.light / ThemeMode.system,
//     theme: ThemeData.light(), darkTheme: ThemeData.dark(),
//   )
// TODO 4: Build a SettingsScreen with DropdownButton for theme and language
//   Save selection on change, show SnackBar confirmation
```
**Solution**
```
    import 'package:shared_preferences/shared_preferences.dart';

class PrefsService {
  static const _keyTheme = 'theme_mode'; // 'light' | 'dark' | 'system'
  static const _keyLanguage = 'language'; // 'en' | 'km' | 'ja'

  // TODO 1: implement setTheme(String mode) and getTheme() → default 'system'
  
  /// Save theme mode to SharedPreferences
  static Future<void> setTheme(String mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyTheme, mode);
  }

  /// Get theme mode from SharedPreferences, default to 'system'
  static Future<String> getTheme() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyTheme) ?? 'system';
  }

  // TODO 2: implement setLanguage(String lang) and getLanguage() → default 'en'
  
  /// Save language to SharedPreferences
  static Future<void> setLanguage(String lang) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLanguage, lang);
  }

  /// Get language from SharedPreferences, default to 'en'
  static Future<String> getLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyLanguage) ?? 'en';
  }
}
```
```
import 'package:flutter/material.dart';
import '../services/prefs_service.dart';
import '../main.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _currentTheme = 'system';
  String _currentLanguage = 'en';

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final theme = await PrefsService.getTheme();
    String lang = await PrefsService.getLanguage();
    
    // Validate language to prevent DropdownButton crash
    const supportedLanguages = ['en', 'km', 'ja'];
    if (!supportedLanguages.contains(lang)) {
      lang = 'en';
    }

    setState(() {
      _currentTheme = theme;
      _currentLanguage = lang;
    });
  }

  void _updateTheme(String? newTheme) {
    if (newTheme == null) return;
    
    PrefsService.setTheme(newTheme);
    setState(() {
      _currentTheme = newTheme;
    });

    // Update global app state
    ThemeMode mode;
    switch (newTheme) {
      case 'light': mode = ThemeMode.light; break;
      case 'dark': mode = ThemeMode.dark; break;
      case 'system':
      default: mode = ThemeMode.system; break;
    }
    MyApp.of(context)?.updateTheme(mode);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Theme updated to $newTheme')),
    );
  }

  void _updateLanguage(String? newLang) {
    if (newLang == null) return;

    PrefsService.setLanguage(newLang);
    setState(() {
      _currentLanguage = newLang;
    });

    // Update global app state
    MyApp.of(context)?.updateLanguage(newLang);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Language updated to $newLang')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            title: const Text('Theme Mode'),
            trailing: DropdownButton<String>(
              value: _currentTheme,
              onChanged: _updateTheme,
              items: const [
                DropdownMenuItem(value: 'light', child: Text('Light')),
                DropdownMenuItem(value: 'dark', child: Text('Dark')),
                DropdownMenuItem(value: 'system', child: Text('System')),
              ],
            ),
          ),
          const Divider(),
          ListTile(
            title: const Text('Language'),
            trailing: DropdownButton<String>(
              value: _currentLanguage,
              onChanged: _updateLanguage,
              items: const [
                DropdownMenuItem(value: 'en', child: Text('English')),
                DropdownMenuItem(value: 'km', child: Text('Khmer')),
                DropdownMenuItem(value: 'ja', child: Text('Japanese')),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

```
![My Photo](![alt text](image.png))

#
### Exercise 2

```
Local SQLite Notes App
Goal: Full CRUD notes app backed by sqflite.

// lib/db/note_database.dart
// Table schema: id INTEGER PK, title TEXT, body TEXT, createdAt TEXT

class NoteDatabase {
  // TODO 1: implement _initDB() with CREATE TABLE notes (...)
  // TODO 2: implement insertNote(Map note) → returns rowId
  // TODO 3: implement getAllNotes() → List<Map<String, dynamic>>
  // TODO 4: implement updateNote(Map note) — match by id
  // TODO 5: implement deleteNote(int id)
}

// lib/screens/notes_screen.dart
// TODO 6: FutureBuilder showing list of notes from getAllNotes()
//   FAB opens a bottom sheet with title + body fields → insertNote on save
//   Long press a note → show dialog with Edit / Delete options
//   After each mutation, call setState to re-trigger the FutureBuilder
```
**Solution**
```
import 'package:flutter/material.dart';
import '../db/note_database.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({Key? key}) : super(key: key);

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  late Future<List<Map<String, dynamic>>> _notesFuture;

  @override
  void initState() {
    super.initState();
    _refreshNotes();
  }

  void _refreshNotes() {
    setState(() {
      _notesFuture = NoteDatabase.instance.getAllNotes();
    });
  }

  void _showNoteBottomSheet({Map<String, dynamic>? note}) {
    final titleController = TextEditingController(text: note?['title'] ?? '');
    final bodyController = TextEditingController(text: note?['body'] ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 16,
          right: 16,
          top: 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            TextField(
              controller: bodyController,
              decoration: const InputDecoration(labelText: 'Body'),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () async {
                final noteData = {
                  'title': titleController.text,
                  'body': bodyController.text,
                  'createdAt': DateTime.now().toIso8601String(),
                };

                if (note == null) {
                  await NoteDatabase.instance.insertNote(noteData);
                } else {
                  noteData['id'] = note['id'] as dynamic;
                  await NoteDatabase.instance.updateNote(noteData);
                }

                if (mounted) Navigator.pop(context);
                _refreshNotes();
              },
              child: Text(note == null ? 'Add Note' : 'Update Note'),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _showOptionsDialog(Map<String, dynamic> note) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Options'),
        content: const Text('Choose an action for this note.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _showNoteBottomSheet(note: note);
            },
            child: const Text('Edit'),
          ),
          TextButton(
            onPressed: () async {
              await NoteDatabase.instance.deleteNote(note['id']);
              if (mounted) Navigator.pop(context);
              _refreshNotes();
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notes')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _notesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No notes yet.'));
          }

          final notes = snapshot.data!;
          return ListView.builder(
            itemCount: notes.length,
            itemBuilder: (context, index) {
              final note = notes[index];
              return ListTile(
                title: Text(note['title']),
                subtitle: Text(note['body']),
                onLongPress: () => _showOptionsDialog(note),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showNoteBottomSheet(),
        child: const Icon(Icons.add),
      ),
    );
  }
}

```

![My Photo](![alt text](image-1.png))

#
### Exercise 3

```
Hive Shopping Cart
Goal: Build a shopping cart that persists items across app restarts using Hive.

// lib/models/cart_item.dart
@HiveType(typeId: 1)
class CartItem extends HiveObject {
  @HiveField(0) late String name;
  @HiveField(1) late double price;
  @HiveField(2) late int    quantity;
}
// Run: dart run build_runner build --delete-conflicting-outputs

// lib/services/cart_service.dart
class CartService {
  Box<CartItem> get _box => Hive.box<CartItem>('cart');

  // TODO 1: addItem(String name, double price) → add CartItem to box
  // TODO 2: removeItem(CartItem item) → item.delete()
  // TODO 3: incrementQty(CartItem item) → item.quantity++ + item.save()
  // TODO 4: totalPrice() → _box.values.fold(0.0, (sum, i) => sum + i.price * i.quantity)
}

// lib/screens/cart_screen.dart
// TODO 5: ValueListenableBuilder on box.listenable() to show reactive cart
//   Show item name, price × quantity, total at bottom, clear-cart button
```
**Solution**
```
import 'package:hive/hive.dart';

part 'cart_item.g.dart';

@HiveType(typeId: 1)
class CartItem extends HiveObject {
  @HiveField(0)
  late String name;

  @HiveField(1)
  late double price;

  @HiveField(2)
  late int quantity;

  CartItem({required this.name, required this.price, required this.quantity});
}

```
```
import 'package:hive/hive.dart';
import '../models/cart_item.dart';

class CartService {
  static const String boxName = 'cart';

  Box<CartItem> get _box => Hive.box<CartItem>(boxName);

  // TODO 1: addItem(String name, double price) → add CartItem to box
  Future<void> addItem(String name, double price) async {
    final newItem = CartItem(name: name, price: price, quantity: 1);
    await _box.add(newItem);
  }

  // TODO 2: removeItem(CartItem item) → item.delete()
  Future<void> removeItem(CartItem item) async {
    await item.delete();
  }

  // TODO 3: incrementQty(CartItem item) → item.quantity++ + item.save()
  Future<void> incrementQty(CartItem item) async {
    item.quantity++;
    await item.save();
  }

  // TODO 4: totalPrice() → _box.values.fold(0.0, (sum, i) => sum + i.price * i.quantity)
  double totalPrice() {
    return _box.values.fold(0.0, (sum, item) => sum + (item.price * item.quantity));
  }
  
  Future<void> clearCart() async {
    await _box.clear();
  }
}

```
![My Photo](![alt text](image-2.png))

#
### Exercise 4

```
Offline-First Post Cache
Goal: Display posts from a local Hive cache on launch, sync from JSONPlaceholder in background, show sync status.

// lib/services/post_cache_service.dart
class PostCacheService {
  Box<Post> get _box => Hive.box<Post>('posts');

  // TODO 1: getCachedPosts() → _box.values.toList()

  // TODO 2: syncPosts() → GET /posts?_limit=30
  //   Store each post with box.put(post.id, post)
  //   Return the count of new/updated items

  // TODO 3: clearCache() → _box.clear()
}

// lib/screens/post_cache_screen.dart
// TODO 4: initState:
//   - setState with cached posts (instant display)
//   - call syncPosts() async, show sync badge while running
//   - after sync, setState with updated posts + hide badge
// TODO 5: Pull-to-refresh: RefreshIndicator wrapping ListView
//   onRefresh: calls syncPosts() and updates state
```
**Solution**
```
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

```
```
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

```
![My Photo](![alt text](image-3.png))

#
### Exercise 5
```
Paginated Infinite Scroll with Cache
Goal: Combine infinite scroll with a Hive cache so the list shows instantly and new pages are stored locally.

// lib/services/cached_post_service.dart
class CachedPostService {
  final _box = Hive.box<Post>('paginated_posts');
  int  _page  = 1;
  bool hasMore = true;

  List<Post> getCached() => _box.values.toList();

  Future<void> loadNextPage() async {
    // TODO 1: GET /posts?_page=_page&_limit=10
    //   If response is empty → set hasMore = false
    //   Otherwise: box.put(post.id, post) for each post, _page++
  }

  Future<void> clearAndReset() async {
    // TODO 2: clear the box, reset _page to 1, hasMore to true
  }
}

// lib/screens/paginated_screen.dart
// TODO 3: initState: show cached posts immediately, load page 1 if cache empty
// TODO 4: ScrollController listener: trigger loadNextPage at 200px from bottom
// TODO 5: Show CircularProgressIndicator as last list item while loading
//         Show "No more posts" Text when hasMore == false
```
**Solution**
```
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

```
![My Photo](![alt text](image-4.png))

<div align="center">
  <a href="https://example.com">My Centered Link</a>
</div>
