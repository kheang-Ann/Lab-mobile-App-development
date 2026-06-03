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
