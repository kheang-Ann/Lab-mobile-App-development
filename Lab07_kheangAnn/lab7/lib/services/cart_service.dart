import 'package:hive/hive.dart';
import '../models/cart_item.dart';

class CartService {
  static const String boxName = 'cart';

  Box<CartItem> get _box => Hive.box<CartItem>(boxName);

  // TODO 1: addItem(String name, double price) → add CartItem to box
  Future<void> addItem(String name, double price) async {
    final newItem = CartItem(name: name, price: price, quantity: 1);
    await _box.add(newItem);
  }

  // TODO 2: removeItem(CartItem item) → item.delete()
  Future<void> removeItem(CartItem item) async {
    await item.delete();
  }

  // TODO 3: incrementQty(CartItem item) → item.quantity++ + item.save()
  Future<void> incrementQty(CartItem item) async {
    item.quantity++;
    await item.save();
  }

  // TODO 4: totalPrice() → _box.values.fold(0.0, (sum, i) => sum + i.price * i.quantity)
  double totalPrice() {
    return _box.values.fold(0.0, (sum, item) => sum + (item.price * item.quantity));
  }
  
  Future<void> clearCart() async {
    await _box.clear();
  }
}
