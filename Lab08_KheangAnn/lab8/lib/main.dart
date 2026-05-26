// lib/main.dart
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'models/geo_photo.dart';
import 'screens/gallery_screen.dart';
import 'screens/geo_gallery_screen.dart';
import 'screens/compass_screen.dart';
import 'screens/selfie_screen.dart';
import 'screens/capture_screen.dart';
import 'screens/expandable_card_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(GeoPhotoAdapter());
  await Hive.openBox<GeoPhoto>('photos');
  runApp(const Lab8App());
}

class Lab8App extends StatelessWidget {
  const Lab8App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lab 8',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF5C6BC0)),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
      routes: {
        '/capture': (_) => const CaptureScreen(),
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Data model for each exercise card on the home screen
// ─────────────────────────────────────────────────────────────────────────────
class _ExerciseItem {
  final int number;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final WidgetBuilder destination;

  const _ExerciseItem({
    required this.number,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.destination,
  });
}

// ─────────────────────────────────────────────────────────────────────────────
// Home Screen
// ─────────────────────────────────────────────────────────────────────────────
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const List<String> _sampleImages = [
    'https://picsum.photos/seed/a1/400/400',
    'https://picsum.photos/seed/b2/400/400',
    'https://picsum.photos/seed/c3/400/400',
    'https://picsum.photos/seed/d4/400/400',
    'https://picsum.photos/seed/e5/400/400',
    'https://picsum.photos/seed/f6/400/400',
    'https://picsum.photos/seed/g7/400/400',
    'https://picsum.photos/seed/h8/400/400',
    'https://picsum.photos/seed/i9/400/400',
    'https://picsum.photos/seed/j10/400/400',
    'https://picsum.photos/seed/k11/400/400',
    'https://picsum.photos/seed/l12/400/400',
  ];

  List<_ExerciseItem> _exercises(BuildContext context) => [
        _ExerciseItem(
          number: 1,
          title: 'Expandable Card',
          subtitle: 'AnimatedCrossFade · AnimatedRotation',
          icon: Icons.expand_circle_down_outlined,
          color: const Color(0xFF5C6BC0), // indigo
          destination: (_) => const ExpandableCardScreen(),
        ),
        _ExerciseItem(
          number: 2,
          title: 'Hero Image Gallery',
          subtitle: 'Hero transition · InteractiveViewer',
          icon: Icons.photo_library_outlined,
          color: const Color(0xFF26A69A), // teal
          destination: (_) => GalleryScreen(imageUrls: _sampleImages),
        ),
        _ExerciseItem(
          number: 3,
          title: 'Selfie Camera',
          subtitle: 'CameraController · front lens',
          icon: Icons.camera_front_outlined,
          color: const Color(0xFFEF5350), // red
          destination: (_) => const SelfieScreen(),
        ),
        _ExerciseItem(
          number: 4,
          title: 'Live Compass',
          subtitle: 'Magnetometer · Transform.rotate',
          icon: Icons.explore_outlined,
          color: const Color(0xFFFF7043), // deep orange
          destination: (_) => const CompassScreen(),
        ),
        _ExerciseItem(
          number: 5,
          title: 'Geo-Tagged Gallery',
          subtitle: 'Hive · Camera · Location · Maps',
          icon: Icons.map_outlined,
          color: const Color(0xFF66BB6A), // green
          destination: (_) => const GeoGalleryScreen(),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final exercises = _exercises(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF0F2FF),
      body: CustomScrollView(
        slivers: [
          // ── Large collapsible app bar ──────────────────────────────────
          SliverAppBar(
            expandedHeight: 160,
            pinned: true,
            backgroundColor: const Color(0xFF3949AB),
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.fromLTRB(20, 0, 0, 16),
              title: const Text(
                'Lab 8',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                ),
              ),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF3949AB), Color(0xFF5C6BC0)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 24),
                    child: Opacity(
                      opacity: 0.15,
                      child: Icon(
                        Icons.science_outlined,
                        size: 120,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // ── Subtitle ──────────────────────────────────────────────────
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Text(
                'Choose an exercise',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.black45,
                  letterSpacing: 1.1,
                ),
              ),
            ),
          ),

          // ── Exercise cards ────────────────────────────────────────────
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) => _ExerciseCard(item: exercises[index]),
                childCount: exercises.length,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Individual exercise navigation card
// ─────────────────────────────────────────────────────────────────────────────
class _ExerciseCard extends StatelessWidget {
  final _ExerciseItem item;
  const _ExerciseCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        elevation: 2,
        shadowColor: item.color.withValues(alpha: 0.25),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: item.destination),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
            child: Row(
              children: [
                // Coloured icon badge
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: item.color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(item.icon, color: item.color, size: 28),
                ),
                const SizedBox(width: 16),

                // Text block
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Exercise number badge + title on same row
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: item.color,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'Ex ${item.number}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              item.title,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.subtitle,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),

                // Arrow
                Icon(Icons.arrow_forward_ios_rounded,
                    size: 16, color: Colors.grey[400]),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
