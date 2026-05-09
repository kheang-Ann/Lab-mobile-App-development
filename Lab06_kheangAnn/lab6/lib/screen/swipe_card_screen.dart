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
