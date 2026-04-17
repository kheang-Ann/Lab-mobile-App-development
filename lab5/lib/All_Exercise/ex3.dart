import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(
    // ✅ Requirement: MultiProvider to register both models
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CartModel()),
        // ✅ Requirement: Register WishlistModel with MultiProvider
        ChangeNotifierProvider(create: (_) => WishlistModel()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MultiProvider + WishlistModel',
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
// DATA MODELS
// ─────────────────────────────────────────────

class CartItem {
  final String name;
  final double price;
  int quantity;

  CartItem({required this.name, required this.price, this.quantity = 1});
}

class CartModel extends ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);

  double get totalPrice =>
      _items.fold(0, (sum, item) => sum + (item.price * item.quantity));

  int get totalItems => _items.fold(0, (sum, item) => sum + item.quantity);

  void add(CartItem item) {
    final index = _items.indexWhere((i) => i.name == item.name);
    (index != -1) ? _items[index].quantity += 1 : _items.add(item);
    notifyListeners();
  }
}

// ✅ Requirement: Create WishlistModel extends ChangeNotifier
class WishlistModel extends ChangeNotifier {
  // ✅ Requirement: stores a List<String> of item names
  final List<String> _items = [];

  List<String> get items => List.unmodifiable(_items);

  int get count => _items.length;

  // ✅ Requirement: void add(String item)
  void add(String item) {
    _items.add(item);
    notifyListeners();
  }

  // ✅ Requirement: void remove(String item)
  void remove(String item) {
    _items.remove(item);
    notifyListeners();
  }

  // ✅ Requirement: bool isWishlisted(String item)
  bool isWishlisted(String item) => _items.contains(item);
}

// ─────────────────────────────────────────────
// SCREEN
// ─────────────────────────────────────────────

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
    final cart = context.watch<CartModel>();
    // ✅ Watch wishlist to update badge count in AppBar
    final wishlist = context.watch<WishlistModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Shop'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          // ✅ Requirement: Wishlist badge (second badge)
          _AppBarBadge(
            icon: Icons.favorite,
            count: wishlist.count,
            badgeColor: Colors.pink,
          ),
          // Cart badge (kept from Exercise 2)
          _AppBarBadge(
            icon: Icons.shopping_cart,
            count: cart.totalItems,
            badgeColor: Colors.red,
          ),
          const SizedBox(width: 8),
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
                      return ProductTile(product: _products[index]);
                    },
                  ),
                ),
              ],
            ),
          ),

          const VerticalDivider(width: 1),

          // ── Right: Cart panel ────────────────────────────
          SizedBox(width: 200, child: CartPanel()),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// REUSABLE APPBAR BADGE WIDGET
// ─────────────────────────────────────────────

class _AppBarBadge extends StatelessWidget {
  final IconData icon;
  final int count;
  final Color badgeColor;

  const _AppBarBadge({
    required this.icon,
    required this.count,
    required this.badgeColor,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Icon(icon),
        ),
        if (count > 0)
          Positioned(
            right: 0,
            top: 8,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: badgeColor,
                shape: BoxShape.circle,
              ),
              child: Text(
                '$count',
                style: const TextStyle(fontSize: 10, color: Colors.white),
              ),
            ),
          ),
      ],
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
    final cart = context.read<CartModel>();
    // ✅ watch() because tile must rebuild when heart icon toggles
    final wishlist = context.watch<WishlistModel>();

    final wishlisted = wishlist.isWishlisted(product.name);

    return ListTile(
      title: Text(
        product.name,
        style: const TextStyle(
          fontSize: 15.0,
          fontWeight: FontWeight.bold,
        ),
      ),
      subtitle: Text(
        '\$${product.price.toStringAsFixed(2)}',
        style: const TextStyle(
          fontSize: 12.0,
          color: Colors.grey,
        ),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ✅ Requirement: Wishlist toggle button on each ProductTile
          IconButton(
            onPressed: () {
              wishlisted
                  ? wishlist.remove(product.name)
                  : wishlist.add(product.name);
            },
            icon: Icon(
              wishlisted ? Icons.favorite : Icons.favorite_border,
              color: wishlisted ? Colors.red : Colors.grey,
            ),
            tooltip: wishlisted ? 'Remove from wishlist' : 'Add to wishlist',
          ),
          // Add to cart button (kept from Exercise 2)
          ElevatedButton(
            onPressed: () =>
                cart.add(CartItem(name: product.name, price: product.price)),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.indigo,
              foregroundColor: Colors.white,
            ),
            child: const Text('Add'),
          ),
        ],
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
                        '${item.name} (x${item.quantity})  \$${(item.price * item.quantity).toStringAsFixed(2)}',
                        style: const TextStyle(fontSize: 13),
                      ),
                    );
                  },
                ),
        ),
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
