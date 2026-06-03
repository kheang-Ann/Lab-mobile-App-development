// lib/screens/expandable_card_screen.dart
import 'package:flutter/material.dart';
import '../widgets/expandable_card.dart';

/// Exercise 1 — host screen for the ExpandableCard widget demo
class ExpandableCardScreen extends StatelessWidget {
  const ExpandableCardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F2FF),
      appBar: AppBar(
        title: const Text('Expandable Cards'),
        backgroundColor: const Color(0xFF5C6BC0),
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 16),
        children: [
          ExpandableCard(
            title: 'What is Flutter?',
            content: const Text(
              'Flutter is Google\'s UI toolkit for building natively compiled '
              'applications for mobile, web, and desktop from a single codebase.',
            ),
          ),
          ExpandableCard(
            title: 'What is Dart?',
            content: const Text(  
              'Dart is a client-optimised language for fast apps on any platform. '
              'It is strongly typed, object-oriented, and compiles to native ARM code.',
            ),
          ),
          ExpandableCard(
            title: 'AnimatedCrossFade explained',
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text('AnimatedCrossFade transitions between two children:'),
                SizedBox(height: 8),
                Text('• firstChild  — shown when collapsed'),
                Text('• secondChild — shown when expanded'),
                Text('• crossFadeState controls which is visible'),
              ],
            ),
          ),
          ExpandableCard(
            title: 'AnimatedRotation chevron',
            content: const Text(
              'The trailing chevron uses AnimatedRotation with turns: 0.5 '
              'when open (180°) and turns: 0 when closed, animated over 250 ms '
              'with Curves.easeInOut.',
            ),
          ), 
        ],
      ),
    );
  }
}
