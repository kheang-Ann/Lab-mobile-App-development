import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => CartModel(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Undo in CartModel',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const ShopScreen(),
    );
  }
}

// ─────────────────────────────────────────────
// CART MODEL
// ─────────────────────────────────────────────

class CartModel extends ChangeNotifier {
  // ✅ Starter: List<String> for item names
  final List<String> _items = [];
  String? _lastAdded;

  // Read-only view for UI
  List<String> get items => List.unmodifiable(_items);

  int get totalItems => _items.length;

  // ✅ Starter: add() sets _lastAdded and notifies
  void add(String item) {
    _items.add(item);
    _lastAdded = item;
    notifyListeners();
  }

  // ✅ Requirement: Complete the undo() method
  void undo() {
    if (_lastAdded != null) {
      // Remove the last added item from the list
      _items.remove(_lastAdded);
      // Set _lastAdded back to null so canUndo becomes false
      _lastAdded = null;
    }
    notifyListeners();
  }

  // ✅ Starter: canUndo is true only when _lastAdded is not null
  bool get canUndo => _lastAdded != null;

  // ─── BONUS: Full undo stack using a List ────
  // Replaces _lastAdded with a stack so you can
  // undo multiple times in sequence
  //
  // final List<String> _undoStack = [];
  //
  // void add(String item) {
  //   _items.add(item);
  //   _undoStack.add(item);   // push onto stack
  //   notifyListeners();
  // }
  //
  // void undo() {
  //   if (_undoStack.isNotEmpty) {
  //     final last = _undoStack.removeLast(); // pop from stack
  //     _items.remove(last);
  //     notifyListeners();
  //   }
  // }
  //
  // bool get canUndo => _undoStack.isNotEmpty;
}

// ─────────────────────────────────────────────
// SAMPLE PRODUCTS
// ─────────────────────────────────────────────

const List<String> _products = [
  'Headphones',
  'Keyboard',
  'Mouse',
  'Monitor',
];

// ─────────────────────────────────────────────
// SHOP SCREEN
// ─────────────────────────────────────────────

class ShopScreen extends StatelessWidget {
  const ShopScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Shop'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          // ✅ Requirement: Add an "Undo" button to the AppBar
          // ✅ Requirement: Disable the button when canUndo is false
          IconButton(
            onPressed: cart.canUndo
                ? () => cart.undo() // enabled — calls undo
                : null,             // null disables the button automatically
            icon: const Icon(Icons.undo),
            tooltip: 'Undo last add',
          ),

          // Cart badge
          Stack(
            alignment: Alignment.center,
            children: [
              const Padding(
                padding: EdgeInsets.only(right: 16),
                child: Icon(Icons.shopping_cart),
              ),
              if (cart.totalItems > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${cart.totalItems}',
                      style: const TextStyle(
                        fontSize: 10,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: Row(
        children: [
          // ── Left: Product list ───────────────────────────
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Text(
                    'PRODUCTS',
                    style: TextStyle(
                      fontSize: 11,
                      letterSpacing: 2,
                      color: Colors.grey,
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: _products.length,
                    itemBuilder: (context, index) {
                      return ProductTile(name: _products[index]);
                    },
                  ),
                ),
              ],
            ),
          ),

          const VerticalDivider(width: 1),

          // ── Right: Cart panel ────────────────────────────
          const SizedBox(
            width: 200,
            child: CartPanel(),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// PRODUCT TILE
// ─────────────────────────────────────────────

class ProductTile extends StatelessWidget {
  final String name;

  const ProductTile({super.key, required this.name});

  @override
  Widget build(BuildContext context) {
    // read() — only calling add(), no rebuild needed
    final cart = context.read<CartModel>();

    return ListTile(
      title: Text(name),
      trailing: ElevatedButton(
        onPressed: () => cart.add(name),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.indigo,
          foregroundColor: Colors.white,
        ),
        child: const Text('Add'),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// CART PANEL
// ─────────────────────────────────────────────

class CartPanel extends StatelessWidget {
  const CartPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartModel>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            'CART',
            style: TextStyle(
              fontSize: 11,
              letterSpacing: 2,
              color: Colors.grey,
            ),
          ),
        ),

        Expanded(
          child: cart.items.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'Empty',
                    style: TextStyle(color: Colors.grey),
                  ),
                )
              : ListView.builder(
                  itemCount: cart.items.length,
                  itemBuilder: (context, index) {
                    final isLastAdded = cart.canUndo &&
                        index == cart.items.length - 1;

                    return ListTile(
                      title: Text(
                        cart.items[index],
                        style: TextStyle(
                          fontSize: 13,
                          // Highlight the last added item
                          color: isLastAdded
                              ? Colors.indigo
                              : null,
                          fontWeight: isLastAdded
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                      // Show undo hint on the last added item
                      trailing: isLastAdded
                          ? const Tooltip(
                              message: 'This can be undone',
                              child: Icon(
                                Icons.undo,
                                size: 16,
                                color: Colors.indigo,
                              ),
                            )
                          : null,
                    );
                  },
                ),
        ),

        // Undo status indicator
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          color: cart.canUndo
              ? Colors.indigo.withOpacity(0.08)
              : Colors.transparent,
          child: Row(
            children: [
              Icon(
                Icons.info_outline,
                size: 14,
                color: cart.canUndo ? Colors.indigo : Colors.grey,
              ),
              const SizedBox(width: 6),
              Text(
                cart.canUndo
                    ? 'canUndo: true'
                    : 'canUndo: false',
                style: TextStyle(
                  fontSize: 12,
                  color: cart.canUndo ? Colors.indigo : Colors.grey,
                ),
              ),
            ],
          ),
        ),

        const Divider(),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Items'),
              Text(
                '${cart.totalItems}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.indigo,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}