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
