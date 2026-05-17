import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'services/prefs_service.dart';
import 'screens/settings_screen.dart';
import 'screens/notes_screen.dart';
import 'screens/cart_screen.dart';
import 'screens/post_cache_screen.dart';
import 'screens/paginated_screen.dart';
import 'models/cart_item.dart';
import 'models/post.dart';
import 'services/cart_service.dart';
import 'services/post_cache_service.dart';
import 'services/cached_post_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Hive
  await Hive.initFlutter();
  
  // Register Hive Adapters
  Hive.registerAdapter(CartItemAdapter());
  Hive.registerAdapter(PostAdapter());
  
  // Open Hive Boxes
  await Hive.openBox<CartItem>(CartService.boxName);
  await Hive.openBox<Post>(PostCacheService.boxName);
  await Hive.openBox<Post>(CachedPostService.boxName);

  // Load saved theme preference
  final savedTheme = await PrefsService.getTheme();
  final themeMode = _stringToThemeMode(savedTheme);

  runApp(MyApp(initialThemeMode: themeMode));
}

/// Convert string to ThemeMode enum
ThemeMode _stringToThemeMode(String mode) {
  switch (mode) {
    case 'light':
      return ThemeMode.light;
    case 'dark':
      return ThemeMode.dark;
    case 'system':
    default:
      return ThemeMode.system;
  }
}

class MyApp extends StatefulWidget {
  final ThemeMode initialThemeMode;

  const MyApp({Key? key, required this.initialThemeMode}) : super(key: key);

  @override
  State<MyApp> createState() => _MyAppState();

  // Static method to access state from anywhere
  static _MyAppState? of(BuildContext context) =>
      context.findAncestorStateOfType<_MyAppState>();
}

class _MyAppState extends State<MyApp> {
  late ThemeMode _themeMode;
  late String _language;

  @override
  void initState() {
    super.initState();
    _themeMode = widget.initialThemeMode;
    _loadLanguage();
  }

  Future<void> _loadLanguage() async {
    final lang = await PrefsService.getLanguage();
    setState(() {
      _language = lang;
    });
  }

  void updateTheme(ThemeMode mode) {
    setState(() {
      _themeMode = mode;
    });
  }

  void updateLanguage(String lang) {
    setState(() {
      _language = lang;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Assignments',
      themeMode: _themeMode,
      theme: ThemeData.light(useMaterial3: true),
      darkTheme: ThemeData.dark(useMaterial3: true),
      home: const HomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Flutter Assignments'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildExerciseButton(
              context,
              'Ex 1: Theme & Language',
              Icons.settings,
              const SettingsScreen(),
              Colors.blue,
            ),
            const SizedBox(height: 16),
            _buildExerciseButton(
              context,
              'Ex 2: SQLite Notes App',
              Icons.note,
              const NotesScreen(),
              Colors.green,
            ),
            const SizedBox(height: 16),
            _buildExerciseButton(
              context,
              'Ex 3: Hive Shopping Cart',
              Icons.shopping_cart,
              const CartScreen(),
              Colors.orange,
            ),
            const SizedBox(height: 16),
            _buildExerciseButton(
              context,
              'Ex 4: Offline Post Cache',
              Icons.cloud_download,
              const PostCacheScreen(),
              Colors.purple,
            ),
            const SizedBox(height: 16),
            _buildExerciseButton(
              context,
              'Ex 5: Infinite Scroll + Cache',
              Icons.list,
              const PaginatedScreen(),
              Colors.red,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExerciseButton(
    BuildContext context,
    String title,
    IconData icon,
    Widget screen,
    Color color,
  ) {
    return ElevatedButton.icon(
      icon: Icon(icon, color: Colors.white),
      label: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => screen),
        );
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}