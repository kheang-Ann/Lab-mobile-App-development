# Report: Flutter Advanced Application Development

### Name: Kheang Ann   
### ID: p20230027               
### Lab08

#
### Exercise 1

```
Custom Expandable Card
Goal: Build a reusable ExpandableCard widget that animates open/closed with AnimatedCrossFade.

// lib/widgets/expandable_card.dart
class ExpandableCard extends StatefulWidget {
  final String title;
  final Widget content;             // body shown when expanded
  const ExpandableCard({super.key, required this.title, required this.content});

  @override State<ExpandableCard> createState() => _ExpandableCardState();
}

class _ExpandableCardState extends State<ExpandableCard> {
  bool _open = false;

  // TODO 1: Build a Card with a Column containing:
  //   - ListTile (title + trailing animated chevron, rotates 180°)
  //   - AnimatedCrossFade(firstChild: SizedBox.shrink(),
  //                        secondChild: widget.content)
  // TODO 2: Use AnimatedRotation for the chevron (turns: _open ? 0.5 : 0)
  // TODO 3: Tapping the ListTile toggles _open with setState
  // TODO 4: Provide a duration of 250ms and Curves.easeInOut
}
```
**Solution**
```
// lib/widgets/expandable_card.dart
import 'package:flutter/material.dart';

/// Exercise 1: Custom Expandable Card
/// Animates open/closed with AnimatedCrossFade and a rotating chevron.
class ExpandableCard extends StatefulWidget {
  final String title;
  final Widget content; // body shown when expanded

  const ExpandableCard({
    super.key,
    required this.title,
    required this.content,
  });

  @override
  State<ExpandableCard> createState() => _ExpandableCardState();
}

class _ExpandableCardState extends State<ExpandableCard> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    // TODO 1: Card with Column → ListTile + AnimatedCrossFade
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          // TODO 3: Tapping the ListTile toggles _open with setState
          ListTile(
            title: Text(
              widget.title,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            // TODO 2: AnimatedRotation for the chevron (turns: _open ? 0.5 : 0)
            trailing: AnimatedRotation(
              turns: _open ? 0.5 : 0,
              // TODO 4: 250 ms + Curves.easeInOut
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
              child: const Icon(Icons.expand_more),
            ),
            onTap: () => setState(() => _open = !_open),
          ),
          // TODO 1 (cont.): AnimatedCrossFade between shrink and content
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: widget.content,
            ),
            crossFadeState:
                _open ? CrossFadeState.showSecond : CrossFadeState.showFirst,
            // TODO 4: 250 ms + Curves.easeInOut
            duration: const Duration(milliseconds: 250),
            firstCurve: Curves.easeInOut,
            secondCurve: Curves.easeInOut,
            sizeCurve: Curves.easeInOut,
          ),
        ],
      ),
    );
  }
}
```
(![alt text](image.png))
#
### Exercise 2
```
Hero Image Detail
Goal: Build a photo grid where tapping a thumbnail morphs it into a full-screen detail view using Hero.

// lib/screens/gallery_screen.dart
class GalleryScreen extends StatelessWidget {
  final List<String> imageUrls;     // any 12 sample image URLs
  const GalleryScreen({super.key, required this.imageUrls});

  // TODO 1: GridView.builder with crossAxisCount: 3
  // TODO 2: Wrap each Image.network in:
  //         Hero(tag: 'img-$index', child: Image.network(url, fit: BoxFit.cover))
  // TODO 3: On tap → Navigator.push to DetailScreen(url, tag: 'img-$index')
}

// lib/screens/detail_screen.dart
class DetailScreen extends StatelessWidget {
  final String url;
  final String tag;
  // TODO 4: Scaffold with InteractiveViewer wrapping the Hero(tag: tag, ...)
  // TODO 5: Add a close button that pops the route — Hero animates back
}
```
**Solution**
```
// lib/screens/gallery_screen.dart
import 'package:flutter/material.dart';
import 'detail_screen.dart';

/// Exercise 2: Hero Image Detail — photo grid
class GalleryScreen extends StatelessWidget {
  // 12 sample image URLs (via picsum.photos with stable seeds)
  final List<String> imageUrls;

  const GalleryScreen({super.key, required this.imageUrls});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Photo Gallery'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      // TODO 1: GridView.builder with crossAxisCount: 3
      body: GridView.builder(
        padding: const EdgeInsets.all(4),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 4,
          mainAxisSpacing: 4,
        ),
        itemCount: imageUrls.length,
        itemBuilder: (context, index) {
          final url = imageUrls[index];
          final tag = 'img-$index';

          return GestureDetector(
            // TODO 3: On tap → Navigator.push to DetailScreen
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DetailScreen(url: url, tag: tag),
                ),
              );
            },
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              // TODO 2: Wrap each Image.network in Hero
              child: Hero(
                tag: tag,
                child: Image.network(
                  url,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, progress) {
                    if (progress == null) return child;
                    return Container(
                      color: Colors.grey[200],
                      child: const Center(
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    );
                  },
                  errorBuilder: (context, error, stack) => Container(
                    color: Colors.grey[300],
                    child: const Icon(Icons.broken_image, color: Colors.grey),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// lib/screens/detail_screen.dart
import 'package:flutter/material.dart';

/// Exercise 2: Hero Image Detail — full-screen view
class DetailScreen extends StatelessWidget {
  final String url;
  final String tag;

  const DetailScreen({super.key, required this.url, required this.tag});

  @override
  Widget build(BuildContext context) {
    // TODO 4: Scaffold with InteractiveViewer wrapping the Hero
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Center(
            child: InteractiveViewer(
              minScale: 0.5,
              maxScale: 4.0,
              child: Hero(
                tag: tag,
                child: Image.network(
                  url,
                  fit: BoxFit.contain,
                  loadingBuilder: (context, child, progress) {
                    if (progress == null) return child;
                    return const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    );
                  },
                  errorBuilder: (context, error, stack) => const Icon(
                    Icons.broken_image,
                    color: Colors.white,
                    size: 64,
                  ),
                ),
              ),
            ),
          ),
          // TODO 5: Close button that pops the route — Hero animates back
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: CircleAvatar(
                backgroundColor: Colors.black54,
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

```
![alt text](image-1.png)
#
### Exercise 3
```
Selfie Camera Mini-App
class _SelfieScreenState
    extends State<SelfieScreen> {
  CameraController? _controller;
  String? _capturedPath;

  // TODO 1: In initState, find FRONT lens
  //   from availableCameras()
  // TODO 2: Init controller with
  //   ResolutionPreset.medium
  // TODO 3: Build:
  //   - if _capturedPath == null →
  //     CameraPreview + shutter button
  //   - else → Image.file + Retake/Save
  // TODO 4: On Save, copy file to docs dir
  //   and Navigator.pop with path
  // TODO 5: Dispose controller properly
}
```
**Solution**
```
// lib/screens/selfie_screen.dart
import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Exercise 3: Selfie Camera Mini-App
class SelfieScreen extends StatefulWidget {
  const SelfieScreen({super.key});

  @override
  State<SelfieScreen> createState() => _SelfieScreenState();
}

class _SelfieScreenState extends State<SelfieScreen> {
  CameraController? _controller;
  String? _capturedPath;
  bool _initializing = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  // TODO 1: In initState, find FRONT lens from availableCameras()
  // TODO 2: Init controller with ResolutionPreset.medium
  Future<void> _initCamera() async {
    try {
      final cameras = await availableCameras();
      final front = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );

      final controller = CameraController(
        front,
        ResolutionPreset.medium,
        enableAudio: false,
      );

      await controller.initialize();

      if (!mounted) return;
      setState(() {
        _controller = controller;
        _initializing = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _initializing = false;
      });
    }
  }

  Future<void> _takePicture() async {
    if (_controller == null || !_controller!.value.isInitialized) return;
    try {
      final xFile = await _controller!.takePicture();
      if (!mounted) return;
      setState(() => _capturedPath = xFile.path);
    } catch (e) {
      if (!mounted) return;
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  // TODO 4: On Save, copy file to docs dir and Navigator.pop with path
  Future<void> _savePhoto() async {
    if (_capturedPath == null) return;
    final docsDir = await getApplicationDocumentsDirectory();
    final fileName = 'selfie_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final savedPath = p.join(docsDir.path, fileName);
    await File(_capturedPath!).copy(savedPath);
    if (!mounted) return;
    // ignore: use_build_context_synchronously
    Navigator.pop(context, savedPath);
  }

  void _retake() {
    setState(() => _capturedPath = null);
  }

  // TODO 5: Dispose controller properly
  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // TODO 3: Build UI
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Selfie'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_initializing) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    if (_error != null) {
      return Center(
        child: Text(
          'Camera error:\n$_error',
          style: const TextStyle(color: Colors.white),
          textAlign: TextAlign.center,
        ),
      );
    }

    // TODO 3: if _capturedPath == null → CameraPreview + shutter button
    if (_capturedPath == null) {
      return Column(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: CameraPreview(_controller!),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: GestureDetector(
              onTap: _takePicture,
              child: Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 4),
                  color: Colors.white24,
                ),
                child: const Icon(Icons.camera_alt, color: Colors.white, size: 36),
              ),
            ),
          ),
        ],
      );
    }

    // TODO 3: else → Image.file + Retake / Save buttons
    return Column(
      children: [
        Expanded(
          child: Image.file(
            File(_capturedPath!),
            fit: BoxFit.contain,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 32),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              OutlinedButton.icon(
                onPressed: _retake,
                icon: const Icon(Icons.refresh, color: Colors.white),
                label: const Text('Retake', style: TextStyle(color: Colors.white)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.white),
                ),
              ),
              ElevatedButton.icon(
                onPressed: _savePhoto,
                icon: const Icon(Icons.save),
                label: const Text('Save'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

```
![alt text](image-2.png)
#
### Exercise 4
```
Live Compass (Magnetometer)
import 'dart:math' as math;
import 'package:sensors_plus/sensors_plus.dart';

class _CompassState extends State<CompassScreen> {
  double _heading = 0;          // radians
  StreamSubscription? _sub;

  // TODO 1: Subscribe to
  //   magnetometerEventStream() in initState
  //   heading = math.atan2(e.y, e.x);
  //   setState(() => _heading = heading);
  // TODO 2: Transform.rotate(angle: -_heading)
  //   wrapping an arrow Icon
  // TODO 3: Show heading in degrees:
  //   (h * 180 / pi).toStringAsFixed(0)
  // TODO 4: Cancel subscription in dispose()
  // TODO 5: Throttle ≤ 20 fps for smoothness
}
```
***Solution***
```
// lib/screens/compass_screen.dart
import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';

/// Exercise 4: Live Compass (Magnetometer)
class CompassScreen extends StatefulWidget {
  const CompassScreen({super.key});

  @override
  State<CompassScreen> createState() => _CompassState();
}

class _CompassState extends State<CompassScreen> {
  double _heading = 0; // radians
  StreamSubscription? _sub;

  // TODO 5: Throttle ≤ 20 fps (50 ms minimum between updates)
  DateTime _lastUpdate = DateTime.fromMillisecondsSinceEpoch(0);

  @override
  void initState() {
    super.initState();
    // TODO 1: Subscribe to magnetometerEventStream() in initState
    _sub = magnetometerEventStream().listen((MagnetometerEvent e) {
      final now = DateTime.now();
      // TODO 5: Throttle — skip if less than 50 ms since last update
      if (now.difference(_lastUpdate).inMilliseconds < 50) return;
      _lastUpdate = now;

      // heading = atan2(y, x)
      final heading = math.atan2(e.y, e.x);
      // TODO 1: setState to update heading
      setState(() => _heading = heading);
    });
  }

  // TODO 4: Cancel subscription in dispose()
  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // TODO 3: Show heading in degrees
    final degrees = (_heading * 180 / math.pi).toStringAsFixed(0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Compass'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // TODO 2: Transform.rotate wrapping an arrow Icon
            Transform.rotate(
              angle: -_heading,
              child: const Icon(
                Icons.navigation,
                size: 120,
                color: Colors.deepPurple,
              ),
            ),
            const SizedBox(height: 32),
            Text(
              '$degrees°',
              style: const TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _compassLabel(_heading),
              style: const TextStyle(fontSize: 20, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  /// Convert radians to cardinal direction label
  String _compassLabel(double rad) {
    final deg = (rad * 180 / math.pi + 360) % 360;
    if (deg < 22.5 || deg >= 337.5) return 'N';
    if (deg < 67.5) return 'NE';
    if (deg < 112.5) return 'E';
    if (deg < 157.5) return 'SE';
    if (deg < 202.5) return 'S';
    if (deg < 247.5) return 'SW';
    if (deg < 292.5) return 'W';
    return 'NW';
  }
}

```
![alt text](image-3.png)
#
### Exercise 5
```
Geo-Tagged Photo Gallery
Goal: Combine Week 7's Hive cache with Week 8's camera + location. Each tile shows the photo, coordinates, and a "View on Map" button.

// lib/screens/geo_gallery_screen.dart
class GeoGalleryScreen extends StatelessWidget {
  const GeoGalleryScreen({super.key});

  // TODO 1: ValueListenableBuilder on
  //   Hive.box<GeoPhoto>('photos').listenable()
  // TODO 2: ListView.builder of cards:
  //   - Image.file(File(photo.imagePath))
  //   - lat / lng (4 decimals)
  //   - Formatted DateTime
  //   - Button "View on Map"
  // TODO 3: Use url_launcher to open
  //   https://maps.google.com/?q=<lat>,<lng>
  // TODO 4: Long-press → AlertDialog
  //   "Delete this photo?" → photo.delete()
  // TODO 5: Empty state: Center with
  //   "No photos yet — tap + to capture"
}
```
**Solution**
```
// lib/screens/geo_gallery_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/geo_photo.dart';

/// Exercise 5: Geo-Tagged Photo Gallery
/// Combines Hive cache + camera + location.
class GeoGalleryScreen extends StatelessWidget {
  const GeoGalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Row(
          children: [
            const Text(
              'My Captures',
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
                fontSize: 22,
              ),
            ),
            const SizedBox(width: 12),
            // TODO 1: ValueListenableBuilder — badge shows count
            ValueListenableBuilder<Box<GeoPhoto>>(
              valueListenable:
                  Hive.box<GeoPhoto>('photos').listenable(),
              builder: (context, box, _) {
                return CircleAvatar(
                  radius: 14,
                  backgroundColor: Colors.indigo,
                  child: Text(
                    '${box.length}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_a_photo, color: Colors.indigo),
            onPressed: () => _captureGeoPhoto(context),
          ),
        ],
      ),
      // TODO 1: ValueListenableBuilder on Hive.box<GeoPhoto>('photos').listenable()
      body: ValueListenableBuilder<Box<GeoPhoto>>(
        valueListenable: Hive.box<GeoPhoto>('photos').listenable(),
        builder: (context, box, _) {
          final photos = box.values.toList().reversed.toList();

          // TODO 5: Empty state
          if (photos.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.photo_library_outlined,
                      size: 72, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'No photos yet — tap + to capture',
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                ],
              ),
            );
          }

          // TODO 2: ListView.builder of cards
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: photos.length,
            itemBuilder: (context, index) {
              final photo = photos[index];
              return _GeoPhotoCard(photo: photo, index: index);
            },
          );
        },
      ),
    );
  }

  /// Launch camera + location capture flow
  Future<void> _captureGeoPhoto(BuildContext context) async {
    // Navigate to capture screen (implemented in capture_screen.dart)
    await Navigator.pushNamed(context, '/capture');
  }
}

/// Individual geo-tagged photo card with staggered fade-in
class _GeoPhotoCard extends StatefulWidget {
  final GeoPhoto photo;
  final int index;

  const _GeoPhotoCard({required this.photo, required this.index});

  @override
  State<_GeoPhotoCard> createState() => _GeoPhotoCardState();
}

class _GeoPhotoCardState extends State<_GeoPhotoCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    // Staggered fade-in based on card index
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _fadeAnim = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeIn,
    );
    // Stagger delay: 80 ms per card
    Future.delayed(
      Duration(milliseconds: widget.index * 80),
      () {
        if (mounted) _animController.forward();
      },
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  // TODO 3: Open Google Maps URL
  Future<void> _viewOnMap() async {
    final lat = widget.photo.latitude;
    final lng = widget.photo.longitude;
    final uri = Uri.parse('https://maps.google.com/?q=$lat,$lng');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  // TODO 4: Long-press → AlertDialog "Delete this photo?"
  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete this photo?'),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await widget.photo.delete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final photo = widget.photo;
    final lat = photo.latitude.toStringAsFixed(4);
    final lng = photo.longitude.toStringAsFixed(4);
    final dt = photo.capturedAt;
    final dateStr =
        '${_monthName(dt.month)} ${dt.day}, ${dt.year} · '
        '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

    return FadeTransition(
      opacity: _fadeAnim,
      child: GestureDetector(
        // TODO 4: Long-press to delete
        onLongPress: () => _confirmDelete(context),
        child: Card(
          margin: const EdgeInsets.only(bottom: 20),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 3,
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // TODO 2: Image.file
              _buildPhotoArea(photo),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Row(
                  children: [
                    const Icon(Icons.location_pin,
                        color: Colors.redAccent, size: 18),
                    const SizedBox(width: 4),
                    Text(
                      '$lat, $lng',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
                child: Text(
                  dateStr,
                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: OutlinedButton(
                  onPressed: _viewOnMap,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.indigo,
                    side: const BorderSide(color: Colors.indigo),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  child: const Text('View on Map'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPhotoArea(GeoPhoto photo) {
    final file = File(photo.imagePath);
    if (file.existsSync()) {
      return SizedBox(
        height: 200,
        width: double.infinity,
        child: Image.file(file, fit: BoxFit.cover),
      );
    }
    // Placeholder gradient when file is missing (demo / emulator)
    final gradients = [
      [const Color(0xFF8B9FE8), const Color(0xFFA8B8F0)], // indigo-ish
      [const Color(0xFFFFB347), const Color(0xFFFF6B35)], // orange
      [const Color(0xFF56CCF2), const Color(0xFF2F80ED)], // blue
      [const Color(0xFF6FCF97), const Color(0xFF219653)], // green
    ];
    final grad = gradients[photo.hashCode.abs() % gradients.length];
    return Container(
      height: 200,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: grad,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: const Center(
        child: Icon(Icons.photo_camera, color: Colors.white54, size: 48),
      ),
    );
  }

  String _monthName(int month) {
    const names = [
      '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return names[month];
  }
}

```
![alt text](image-4.png)
#
<h1 align="center">
  <a href="https://github.com/kheang-Ann/Lab-mobile-App-development.git">Link to GITHUB</a>
</h1>
