import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// ✅ Requirement: Wrap AppRoot with Provider<Color>.value at root
// Change this value to see ALL consumers update instantly
void main() => runApp(
      Provider<Color>.value(
        value: Colors.indigo, // ← change this to update everywhere
        child: const AppRoot(),
      ),
    );

// ─────────────────────────────────────────────
// APP ROOT
// ✅ No color param — just launches MaterialApp
// ─────────────────────────────────────────────

class AppRoot extends StatelessWidget {
  const AppRoot({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Replace Prop Drilling',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true),
      home: const Screen(), // ✅ No color passed down
    );
  }
}

// ─────────────────────────────────────────────
// BEFORE vs AFTER comparison
//
// BEFORE (prop drilling):
//   AppRoot(color) → Screen(color)
//     → Section(color) → Card(color)
//         → Text(color: color)
//
// AFTER (Provider):
//   AppRoot()  → Screen()
//     → Section() → CardWidget()
//         → DeepText()  ← reads Color here only
// ─────────────────────────────────────────────

// ─────────────────────────────────────────────
// SCREEN
// ✅ Requirement: No color param — intermediate widget simplified
// ─────────────────────────────────────────────

class Screen extends StatelessWidget {
  const Screen({super.key}); // ✅ No color parameter

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Prop Drilling → Provider')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // BEFORE/AFTER labels
            _ComparisonHeader(),
            const SizedBox(height: 24),
            const Section(), // ✅ No color passed
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// COMPARISON HEADER — shows before/after visually
// ─────────────────────────────────────────────

class _ComparisonHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // ✅ Requirement: Read Color directly — no prop needed
    final color = context.watch<Color>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // BEFORE row
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.red.shade50,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.red.shade200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'BEFORE — Prop Drilling',
                style: TextStyle(
                  fontSize: 11,
                  letterSpacing: 1,
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'AppRoot(color) → Screen(color) → Section(color) → Card(color) → Text(color: color)',
                style: TextStyle(fontSize: 12, color: Colors.red),
              ),
            ],
          ),
        ),

        const SizedBox(height: 8),

        // AFTER row
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.green.shade50,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.green.shade200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'AFTER — Provider',
                style: TextStyle(
                  fontSize: 11,
                  letterSpacing: 1,
                  color: Colors.green,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              RichText(
                text: TextSpan(
                  style: const TextStyle(fontSize: 12, color: Colors.green),
                  children: [
                    const TextSpan(text: 'AppRoot() → Screen() → Section() → Card() → '),
                    TextSpan(
                      text: 'Text(color: context.watch<Color>())',
                      style: TextStyle(
                        color: color, // ✅ live color from Provider
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
// SECTION
// ✅ Requirement: No color param — intermediate widget simplified
// ─────────────────────────────────────────────

class Section extends StatelessWidget {
  const Section({super.key}); // ✅ No color parameter

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'SECTION',
          style: TextStyle(
            fontSize: 11,
            letterSpacing: 2,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 8),
        const CardWidget(), // ✅ No color passed
      ],
    );
  }
}

// ─────────────────────────────────────────────
// CARD WIDGET
// ✅ Requirement: No color param — intermediate widget simplified
// ─────────────────────────────────────────────

class CardWidget extends StatelessWidget {
  const CardWidget({super.key}); // ✅ No color parameter

  @override
  Widget build(BuildContext context) {
    // ✅ Read color here to style the card border
    final color = context.watch<Color>();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        border: Border.all(color: color.withOpacity(0.4), width: 1.5),
        borderRadius: BorderRadius.circular(12),
        color: color.withOpacity(0.05),
      ),
      child: const DeepText(), // ✅ No color passed
    );
  }
}

// ─────────────────────────────────────────────
// DEEP TEXT
// ✅ Requirement: Read Color directly in the Text widget
// ✅ Requirement: color: context.watch<Color>()
// ─────────────────────────────────────────────

class DeepText extends StatelessWidget {
  const DeepText({super.key}); // ✅ No color parameter

  @override
  Widget build(BuildContext context) {
    // ✅ Requirement: Read Color directly — no prop needed
    final color = context.watch<Color>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Hello from deep Text widget!',
          // ✅ Requirement: color: context.watch<Color>()
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w500,
            color: color,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Color read via context.watch<Color>() — no prop drilling needed.',
          style: TextStyle(fontSize: 13, color: color.withOpacity(0.7)),
        ),
      ],
    );
  }
}