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
