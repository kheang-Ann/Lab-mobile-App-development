import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Counter with History',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      debugShowCheckedModeBanner: false,
      home: const CounterScreen(),
    );
  }
}

class CounterScreen extends StatefulWidget {
  const CounterScreen({super.key});

  @override
  State<CounterScreen> createState() => _CounterScreenState();
}

class _CounterScreenState extends State<CounterScreen> {
  int _value = 0;
  final List<int> _history = [];

  void _change(int delta) {
    setState(() {
      _value += delta;
      _history.add(_value); // ✅ append current value to history
    });
  }

  void _reset() {
    setState(() {
      _value = 0;        // ✅ reset counter to 0
      _history.clear();  // ✅ clear history on reset
    });
  }

  @override
  Widget build(BuildContext context) {
    final blue = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Counter with History'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // ── Counter display ──────────────────────────────
            const Text(
              'COUNTER',
              style: TextStyle(
                fontSize: 11,
                letterSpacing: 2,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '$_value',
              style: TextStyle(
                fontSize: 64,
                fontWeight: FontWeight.w500,
                color: blue,
              ),
            ),
            const SizedBox(height: 12),

            // ── Buttons ──────────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                OutlinedButton(
                  onPressed: () => _change(-1), // ✅ decrement
                  style: OutlinedButton.styleFrom(
                    shape: const CircleBorder(),
                    padding: const EdgeInsets.all(14),
                    foregroundColor: blue,
                    side: BorderSide(color: blue),
                  ),
                  child: const Icon(Icons.remove),
                ),
                const SizedBox(width: 16),
                TextButton(
                  onPressed: _reset, // ✅ calls _reset, not _change
                  child: const Text('Reset', style: TextStyle(fontSize: 16)),
                ),
                const SizedBox(width: 16),
                OutlinedButton(
                  onPressed: () => _change(1), // ✅ increment
                  style: OutlinedButton.styleFrom(
                    shape: const CircleBorder(),
                    padding: const EdgeInsets.all(14),
                    foregroundColor: blue,
                    side: BorderSide(color: blue),
                  ),
                  child: const Icon(Icons.add),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // ── History label ────────────────────────────────
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'CHANGE HISTORY',
                style: TextStyle(
                  fontSize: 11,
                  letterSpacing: 2,
                  color: Colors.grey,
                ),
              ),
            ),
            const SizedBox(height: 8),

            // ── Scrollable history list ───────────────────────
            Expanded(
              child: _history.isEmpty
                  ? const Center(
                      child: Text(
                        'No changes yet',
                        style: TextStyle(color: Colors.grey),
                      ),
                    )
                  : ListView.builder(
                      itemCount: _history.length,
                      itemBuilder: (context, index) {
                        return ListTile(
                          // ✅ Format: "Step 1: 1", "Step 2: 2", …
                          title: Text('Step ${index + 1}: ${_history[index]}'),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}