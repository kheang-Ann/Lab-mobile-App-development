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
