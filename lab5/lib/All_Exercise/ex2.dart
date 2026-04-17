import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(
    // ✅ Wrap app with ChangeNotifierProvider so CartModel
    // is accessible anywhere in the widget tree
    ChangeNotifierProvider(create: (_) => CartModel(), child: const MyApp()),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CartModel with Price',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      debugShowCheckedModeBanner: false,
      home: const ShopScreen(),
    );
  }
}

// ─────────────────────────────────────────────
// DATA MODEL
// ─────────────────────────────────────────────

class CartItem {
  final String name;
  final double price;
  int quantity;

  CartItem({required this.name, required this.price, this.quantity = 1});
}

class CartModel extends ChangeNotifier {
  final List<CartItem> _items = [];

  // Read-only view of items for the UI
  List<CartItem> get items => List.unmodifiable(_items);

  // ✅ Requirement: Verify totalPrice getter — fold sums all prices
  double get totalPrice =>
      _items.fold(0, (sum, item) => sum + (item.price * item.quantity));

  int get totalItems => _items.fold(0, (sum, item) => sum + item.quantity);
  // ✅ Add item and notify listeners to rebuild UI
  void add(CartItem item) {
    final index = _items.indexWhere((i) => i.name == item.name);

    (index != -1) ? _items[index].quantity += 1 : _items.add(item);
    notifyListeners();
  }
}

// ─────────────────────────────────────────────
// SCREEN
// ─────────────────────────────────────────────

// Sample products available in the shop
final List<CartItem> _products = [
  CartItem(name: 'Headphones', price: 79.99),
  CartItem(name: 'Keyboard', price: 49.99),
  CartItem(name: 'Mouse', price: 29.99),
  CartItem(name: 'Monitor', price: 299.99),
];

class ShopScreen extends StatelessWidget {
  const ShopScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // watch() rebuilds this widget whenever CartModel calls notifyListeners()
    final cart = context.watch<CartModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Shop'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          // Cart icon with item count badge
          Stack(
            alignment: Alignment.center,
            children: [
              const Padding(
                padding: EdgeInsets.only(right: 16),
                child: Icon(Icons.shopping_cart),
              ),
              if (cart.items.isNotEmpty)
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
                      style: const TextStyle(fontSize: 10, color: Colors.white),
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
                      final product = _products[index];
                      return ProductTile(product: product);
                    },
                  ),
                ),
              ],
            ),
          ),

          // Vertical divider between panels
          const VerticalDivider(width: 1),

          // ── Right: Cart panel ────────────────────────────
          SizedBox(width: 200, child: CartPanel()),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// PRODUCT TILE
// ─────────────────────────────────────────────

class ProductTile extends StatelessWidget {
  final CartItem product;

  const ProductTile({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    // read() is used here since we only call a method, no need to watch
    final cart = context.read<CartModel>();

    return ListTile(
      title: Text(product.name),
      // ✅ Requirement: Show individual item price in each tile
      // ✅ Requirement: Format as currency "\$24.99"
      subtitle: Text('\$${product.price.toStringAsFixed(2)}'),
      trailing: ElevatedButton(
        onPressed: () =>
            cart.add(CartItem(name: product.name, price: product.price)),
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
    // watch() so CartPanel rebuilds when items change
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

        // Cart items list
        Expanded(
          child: cart.items.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('Empty', style: TextStyle(color: Colors.grey)),
                )
              : ListView.builder(
                  itemCount: cart.items.length,
                  itemBuilder: (context, index) {
                    final item = cart.items[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      child: Text(
                        '${item.name} (x${item.quantity}) \$${(item.price * item.quantity).toStringAsFixed(2)}',
                        style: const TextStyle(fontSize: 13),
                      ),
                    );
                  },
                ),
        ),

        // ✅ Requirement: Display total in the cart UI footer
        const Divider(),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Total'),
              Text(
                '\$${cart.totalPrice.toStringAsFixed(2)}',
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
