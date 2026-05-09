# Report: Flutter Advanced Application Development

### Name: Kheang Ann   
### ID: p20230027               

#
**Exercises 1 - 6: Forms, CRUD, Search, Infinite Scroll, GraphQL & Gestures**

#
### Exercise 1
```  
Registration Form
Goal: Complete a registration form with full validation and success screen.

// lib/screens/register_screen.dart
enum Skill { beginner, intermediate, advanced }

class _RegisterState extends State<RegisterScreen> {
  final _formKey   = GlobalKey<FormState>();
  final _nameCtrl  = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl  = TextEditingController();
  Skill _level     = Skill.beginner;
  bool  _agreed    = false;

  @override
  void dispose() {
    _nameCtrl.dispose(); _emailCtrl.dispose(); _passCtrl.dispose();
    super.dispose();
  }

  // TODO 1: Build a Form with TextFormField for name, email, password
  // TODO 2: Add Radio buttons for Skill level (use RadioListTile)
  // TODO 3: Add Checkbox for Terms agreement
  // TODO 4: On valid submit + _agreed == true → navigate to SuccessScreen
}  
```

**Solution**
```
import 'package:flutter/material.dart';

enum Skill { beginner, intermediate, advanced }

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  Skill _level = Skill.beginner;
  bool _agreed = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      if (!_agreed) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please agree to the terms and conditions')),
        );
        return;
      }

      // If valid and agreed, navigate to SuccessScreen
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => SuccessScreen(
            name: _nameCtrl.text,
            email: _emailCtrl.text,
            level: _level,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Register'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // TODO 1: Build a Form with TextFormField for name, email, password
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _emailCtrl,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your email';
                  }
                  if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                    return 'Please enter a valid email address';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _passCtrl,
                decoration: const InputDecoration(
                  labelText: 'Password',
                  border: OutlineInputBorder(),
                ),
                obscureText: true,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your password';
                  }
                  if (value.length < 6) {
                    return 'Password must be at least 6 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              const Text(
                'Skill Level',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              // TODO 2: Add Radio buttons for Skill level (use RadioListTile)
              RadioListTile<Skill>(
                title: const Text('Beginner'),
                value: Skill.beginner,
                groupValue: _level,
                onChanged: (Skill? value) {
                  setState(() {
                    _level = value!;
                  });
                },
              ),
              RadioListTile<Skill>(
                title: const Text('Intermediate'),
                value: Skill.intermediate,
                groupValue: _level,
                onChanged: (Skill? value) {
                  setState(() {
                    _level = value!;
                  });
                },
              ),
              RadioListTile<Skill>(
                title: const Text('Advanced'),
                value: Skill.advanced,
                groupValue: _level,
                onChanged: (Skill? value) {
                  setState(() {
                    _level = value!;
                  });
                },
              ),
              const SizedBox(height: 16),
              // TODO 3: Add Checkbox for Terms agreement
              CheckboxListTile(
                title: const Text('I agree to the Terms and Conditions'),
                value: _agreed,
                onChanged: (bool? value) {
                  setState(() {
                    _agreed = value ?? false;
                  });
                },
                controlAffinity: ListTileControlAffinity.leading,
              ),
              const SizedBox(height: 24),
              // TODO 4: On valid submit + _agreed == true → navigate to SuccessScreen
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _submitForm,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16.0),
                    child: Text('Register'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SuccessScreen extends StatelessWidget {
  final String name;
  final String email;
  final Skill level;

  const SuccessScreen({
    super.key,
    required this.name,
    required this.email,
    required this.level,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Registration Successful'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.check_circle_outline,
                color: Colors.green,
                size: 100,
              ),
              const SizedBox(height: 24),
              const Text(
                'Success!',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Text('Welcome, $name!', style: const TextStyle(fontSize: 18)),
              Text('Email: $email'),
              Text('Skill Level: ${level.name}'),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Back to Registration'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

```  
#  
### Exercise 2
```
CRUD Todos
Goal: Implement full CRUD using JSONPlaceholder — fetch, create, delete.

// lib/services/todo_service.dart
class TodoService {
  static const _base = 'https://jsonplaceholder.typicode.com';

  // TODO 1: implement getAll() → GET /todos?_limit=20 → List<Todo>
  Future<List<Todo>> getAll() async { throw UnimplementedError(); }

  // TODO 2: implement create(title) → POST /todos → Todo
  Future<Todo> create(String title) async { throw UnimplementedError(); }

  // TODO 3: implement delete(id) → DELETE /todos/:id
  Future<void> delete(int id) async { throw UnimplementedError(); }
}

// lib/screens/crud_screen.dart
// TODO 4: Build a screen with:
//   - TextField + Add button at the top
//   - FutureBuilder showing list of todos
//   - Dismissible for swipe-to-delete
//   - Refresh list after each create/delete
```   
**Solution**  
```
\\ todo_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:lab6/models/todo.dart';

class TodoService {
  static const _base = 'https://jsonplaceholder.typicode.com';

  // TODO 1: implement getAll() → GET /todos?_limit=20 → List<Todo>
  Future<List<Todo>> getAll() async {
    final response = await http.get(Uri.parse('$_base/todos?_limit=20'));
    if (response.statusCode == 200) {
      List<dynamic> body = jsonDecode(response.body);
      return body.map((dynamic item) => Todo.fromJson(item)).toList();
    } else {
      throw Exception('Failed to load todos');
    }
  }

  // TODO 2: implement create(title) → POST /todos → Todo
  Future<Todo> create(String title) async {
    final response = await http.post(
      Uri.parse('$_base/todos'),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode({
        'title': title,
        'userId': 1,
        'completed': false,
      }),
    );
    if (response.statusCode == 201) {
      return Todo.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to create todo');
    }
  }

  // TODO 3: implement delete(id) → DELETE /todos/:id
  Future<void> delete(int id) async {
    final response = await http.delete(Uri.parse('$_base/todos/$id'));
    if (response.statusCode != 200) {
      throw Exception('Failed to delete todo');
    }
  }
}
```  
```
\\ crud_screen.dart  
import 'package:flutter/material.dart';
import 'package:lab6/models/todo.dart';
import 'package:lab6/services/todo_service.dart';

class CrudScreen extends StatefulWidget {
  const CrudScreen({super.key});

  @override
  State<CrudScreen> createState() => _CrudScreenState();
}

class _CrudScreenState extends State<CrudScreen> {
  final TodoService _todoService = TodoService();
  late Future<List<Todo>> _todoFuture;
  final TextEditingController _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _refreshTodos();
  }

  void _refreshTodos() {
    setState(() {
      _todoFuture = _todoService.getAll();
    });
  }

  Future<void> _createTodo() async {
    if (_controller.text.isEmpty) return;
    try {
      await _todoService.create(_controller.text);
      _controller.clear();
      _refreshTodos();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Todo created successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error creating todo: $e')),
        );
      }
    }
  }

  Future<void> _deleteTodo(int id) async {
    try {
      await _todoService.delete(id);
      _refreshTodos();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Todo deleted successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error deleting todo: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('CRUD Todos'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: 'Enter todo title',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _createTodo,
                  child: const Text('Add'),
                ),
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Todo>>(
              future: _todoFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('No todos found'));
                }

                final todos = snapshot.data!;
                return ListView.builder(
                  itemCount: todos.length,
                  itemBuilder: (context, index) {
                    final todo = todos[index];
                    return Dismissible(
                      key: Key(todo.id.toString()),
                      background: Container(
                        color: Colors.red,
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      direction: DismissDirection.endToStart,
                      onDismissed: (direction) {
                        _deleteTodo(todo.id);
                      },
                      child: ListTile(
                        title: Text(todo.title),
                        subtitle: Text('Status: ${todo.completed ? 'Done' : 'Pending'}'),
                        leading: CircleAvatar(
                          child: Text(todo.id.toString()),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}

```
```
\\ todo.dart
class Todo {
  final int userId;
  final int id;
  final String title;
  final bool completed;

  Todo({
    required this.userId,
    required this.id,
    required this.title,
    required this.completed,
  });

  factory Todo.fromJson(Map<String, dynamic> json) {
    return Todo(
      userId: json['userId'] ?? 0,
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      completed: json['completed'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'id': id,
      'title': title,
      'completed': completed,
    };
  }
}

```
#
### Exercise 3  
```
Search with Debounce
Goal: Build a search bar that filters a list from an API, debounced by 400 ms.

// lib/screens/search_screen.dart
class _SearchState extends State<SearchScreen> {
  final _ctrl   = TextEditingController();
  Timer? _debounce;
  List<dynamic> _results = [];

  void _onSearch(String query) {
    _debounce?.cancel();
    // TODO 1: Start a Timer(400ms) that calls _fetch(query)
  }

  Future<void> _fetch(String query) async {
    // TODO 2: GET https://jsonplaceholder.typicode.com/posts?q=<query>
    // Update _results with setState
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: TextField(
      controller: _ctrl,
      onChanged: _onSearch,
      decoration: const InputDecoration(hintText: 'Search posts...'),
    )),
    // TODO 3: Show _results in a ListView, or empty-state widget if empty
  );
}
```
**Solution** 
```
import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _ctrl = TextEditingController();
  Timer? _debounce;
  List<dynamic> _results = [];
  bool _isLoading = false;

  void _onSearch(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (query.isNotEmpty) {
        _fetch(query);
      } else {
        setState(() {
          _results = [];
        });
      }
    });
  }

  Future<void> _fetch(String query) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final response = await http.get(
        Uri.parse('https://jsonplaceholder.typicode.com/posts?q=$query'),
      );

      if (response.statusCode == 200) {
        setState(() {
          _results = jsonDecode(response.body);
          _isLoading = false;
        });
      } else {
        throw Exception('Failed to load results');
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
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
    _ctrl.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _ctrl,
          onChanged: _onSearch,
          decoration: const InputDecoration(
            hintText: 'Search posts...',
            border: InputBorder.none,
            hintStyle: TextStyle(color: Colors.white70),
          ),
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _results.isEmpty
              ? Center(
                  child: Text(
                    _ctrl.text.isEmpty
                        ? 'Start typing to search...'
                        : 'No results found',
                    style: const TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                )
              : ListView.builder(
                  itemCount: _results.length,
                  itemBuilder: (context, index) {
                    final post = _results[index];
                    return ListTile(
                      title: Text(
                        post['title'],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        post['body'],
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      leading: CircleAvatar(
                        child: Text(post['id'].toString()),
                      ),
                    );
                  },
                ),
    );
  }
}

```
#
### Exercise 4 
```
Infinite Scroll List
Goal: Build a paginated list that auto-loads more posts when scrolled to the bottom.

// lib/screens/infinite_screen.dart
class _InfiniteState extends State<InfiniteScreen> {
  final _scrollCtrl = ScrollController();
  final List<Map<String, dynamic>> _posts = [];
  int  _page    = 1;
  bool _loading = false;
  bool _hasMore = true;

  @override
  void initState() {
    super.initState();
    _loadMore();
    // TODO 1: Add scroll listener to _scrollCtrl
    //   When pixels >= maxScrollExtent - 200 && !_loading && _hasMore → _loadMore()
  }

  Future<void> _loadMore() async {
    // TODO 2: GET /posts?_page=_page&_limit=10
    //   Append results to _posts, increment _page
    //   If result is empty, set _hasMore = false
  }

  @override
  Widget build(BuildContext context) {
    // TODO 3: ListView.builder with _posts.length + (_loading ? 1 : 0) items
    //   Last item = CircularProgressIndicator when _loading
    return const Placeholder();
  }
}
```  
**Solution**
```
\\ infinite_screen.dart 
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

```
#
### Exercise 5  
```
GraphQL Character Browser
Goal: Use graphql_flutter to query and display Rick & Morty characters.

// lib/screens/graphql_screen.dart
// Free API: https://rickandmortyapi.com/graphql

const getCharacters = r'''
  query GetCharacters($page: Int!) {
    characters(page: $page) {
      info { count  pages  next }
      results { id  name  status  species  image }
    }
  }
''';

// TODO 1: Wrap MyApp with GraphQLProvider in main.dart
//   link: HttpLink('https://rickandmortyapi.com/graphql')
//   cache: GraphQLCache(store: HiveStore())

// TODO 2: Build a Query widget using getCharacters with variables: {'page': 1}
//   - Show CircularProgressIndicator while loading
//   - Show error text if result.hasException
//   - Render results as ListView of ListTiles
//     leading: CircleAvatar with NetworkImage(char['image'])
//     title:   char['name']
//     subtitle: '${char['status']} · ${char['species']}'

// TODO 3 (Bonus): Add a "Next Page" button using setState to increment page
```
**Solution**
```
\\graphql_screen.dart
import 'package:flutter/material.dart';
import 'package:graphql_flutter/graphql_flutter.dart';

const String getCharacters = r'''
  query GetCharacters($page: Int!) {
    characters(page: $page) {
      info {
        count
        pages
        next
      }
      results {
        id
        name
        status
        species
        image
      }
    }
  }
''';

class GraphQLScreen extends StatefulWidget {
  const GraphQLScreen({super.key});

  @override
  State<GraphQLScreen> createState() => _GraphQLScreenState();
}

class _GraphQLScreenState extends State<GraphQLScreen> {
  int _currentPage = 1;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rick & Morty Characters'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Text(
                'Page $_currentPage',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
      body: Query(
        options: QueryOptions(
          document: gql(getCharacters),
          variables: {
            'page': _currentPage,
          },
        ),
        builder: (QueryResult result, {VoidCallback? refetch, FetchMore? fetchMore}) {
          if (result.hasException) {
            return Center(child: Text(result.exception.toString()));
          }

          if (result.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final characters = result.data?['characters']['results'] as List<dynamic>?;

          if (characters == null || characters.isEmpty) {
            return const Center(child: Text('No characters found'));
          }

          return ListView.builder(
            itemCount: characters.length,
            itemBuilder: (context, index) {
              final character = characters[index];
              return ListTile(
                leading: CircleAvatar(
                  backgroundImage: NetworkImage(character['image']),
                ),
                title: Text(character['name']),
                subtitle: Text('${character['status']} · ${character['species']}'),
              );
            },
          );
        },
      ),
      bottomNavigationBar: Query(
        options: QueryOptions(
          document: gql(getCharacters),
          variables: {
            'page': _currentPage,
          },
        ),
        builder: (QueryResult result, {VoidCallback? refetch, FetchMore? fetchMore}) {
          final info = result.data?['characters']['info'];
          final bool hasNextPage = info?['next'] != null;

          return Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: _currentPage > 1
                      ? () {
                          setState(() {
                            _currentPage--;
                          });
                        }
                      : null,
                  child: const Text('Previous Page'),
                ),
                ElevatedButton(
                  onPressed: hasNextPage
                      ? () {
                          setState(() {
                            _currentPage++;
                          });
                        }
                      : null,
                  child: const Text('Next Page'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

```  
#
### Exercise 6  
```
Swipe Gesture Card
Goal: Build a swipeable card that shows different actions on left/right swipe.

// lib/screens/swipe_card_screen.dart
class _SwipeState extends State<SwipeCardScreen> {
  String _action = 'Swipe the card!';
  Color  _color  = Colors.blue;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: GestureDetector(
        onHorizontalDragEnd: (details) {
          // TODO 1: if velocity < 0 (swipe left)
          //         → _action = 'Skipped ✗', _color = red
          // TODO 2: if velocity > 0 (swipe right)
          //         → _action = 'Liked ✓', _color = green
        },
        onDoubleTap: () {
          // TODO 3: _action = 'Super Liked ★', _color = amber
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: 300, height: 200,
          decoration: BoxDecoration(
              color: _color, borderRadius: BorderRadius.circular(20)),
          child: Center(child: Text(_action,
              style: const TextStyle(color: Colors.white, fontSize: 22))),
        ),
      ),
    ),
  );
}
```
**Solution**
```
\\ swipe_card_screen.dart 
import 'package:flutter/material.dart';

class SwipeCardScreen extends StatefulWidget {
  const SwipeCardScreen({super.key});

  @override
  State<SwipeCardScreen> createState() => _SwipeCardScreenState();
}

class _SwipeCardScreenState extends State<SwipeCardScreen> {
  String _action = 'Swipe the card!';
  Color _color = Colors.blue;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Swipe Gesture Card'),
          backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        ),
        body: Center(
          child: GestureDetector(
            onHorizontalDragEnd: (details) {
              // TODO 1: if velocity < 0 (swipe left)
              //         → _action = 'Skipped ✗', _color = red
              if (details.primaryVelocity! < 0) {
                setState(() {
                  _action = 'Skipped ✗';
                  _color = Colors.red;
                });
              }
              // TODO 2: if velocity > 0 (swipe right)
              //         → _action = 'Liked ✓', _color = green
              else if (details.primaryVelocity! > 0) {
                setState(() {
                  _action = 'Liked ✓';
                  _color = Colors.green;
                });
              }
            },
            onDoubleTap: () {
              // TODO 3: _action = 'Super Liked ★', _color = amber
              setState(() {
                _action = 'Super Liked ★';
                _color = Colors.amber;
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 300,
              height: 200,
              decoration: BoxDecoration(
                color: _color,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.2),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  _action,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}

```