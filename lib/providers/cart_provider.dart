
import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/cart_item.dart';
import '../models/product.dart';

class CartProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;

  List<CartItem> _items = [];

  List<CartItem> get items => _items;

  int get totalQuantity {
    return _items.fold(
      0,
          (sum, item) => sum + item.quantity,
    );
  }

  double get totalPrice {
    return _items.fold(
      0,
          (sum, item) => sum + item.totalPrice,
    );
  }

  Future<void> loadCart() async {
    final data = await _db.getCart();

    _items = data.map((e) {
      final product = Product(
        id: e['productId'],
        title: e['title'],
        price: (e['price'] as num).toDouble(),
        description: '',
        category: '',
        image: e['image'],
        rating: 0,
        ratingCount: 0,
      );

      return CartItem(
        product: product,
        quantity: e['quantity'],
      );
    }).toList();

    notifyListeners();
  }

  Future<void> addToCart(Product product) async {
    await _db.addToCart(product);

    await loadCart();
  }

  Future<void> increaseQuantity(int productId) async {
    final item = _items.firstWhere(
          (e) => e.product.id == productId,
    );

    await _db.updateQuantity(
      productId,
      item.quantity + 1,
    );

    await loadCart();
  }

  Future<void> decreaseQuantity(int productId) async {
    final item = _items.firstWhere(
          (e) => e.product.id == productId,
    );

    if (item.quantity > 1) {
      await _db.updateQuantity(
        productId,
        item.quantity - 1,
      );
    }

    await loadCart();
  }

  Future<void> removeItem(int productId) async {
    await _db.deleteCartItem(productId);

    await loadCart();
  }

  Future<void> clearCart() async {
    await _db.clearCart();

    await loadCart();
  }
}
