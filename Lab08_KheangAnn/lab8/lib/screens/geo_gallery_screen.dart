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
    final mapsUri = Uri.parse('https://maps.google.com/?q=$lat,$lng');
    final browserUri = Uri.parse('https://www.google.com/maps/search/$lat,$lng');

    try {
      if (await canLaunchUrl(mapsUri)) {
        await launchUrl(mapsUri, mode: LaunchMode.externalApplication);
      } else if (await canLaunchUrl(browserUri)) {
        await launchUrl(browserUri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Cannot open map: $e')),
        );
      }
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
