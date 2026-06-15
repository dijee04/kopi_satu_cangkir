import 'package:flutter/material.dart';

class CartItem {
  final Map<String, dynamic> product;
  final String size;
  final List<String> addOns;
  int quantity;
  final String note;

  CartItem({
    required this.product,
    required this.size,
    required this.addOns,
    this.quantity = 1,
    this.note = '',
  });

  int get price {
    int base = product['price'];
    // Add logic for size price if needed, e.g. M +5000
    int addOnPrice = addOns.length * 5000; // Mock add-on price
    return (base + addOnPrice);
  }

  int get totalPrice => price * quantity;
}

class CartProvider extends ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => _items;

  void addToCart(CartItem item) {
    _items.add(item);
    notifyListeners();
  }

  void removeFromCart(int index) {
    _items.removeAt(index);
    notifyListeners();
  }
  
  void incrementQty(int index) {
      _items[index].quantity++;
      notifyListeners();
  }

  void decrementQty(int index) {
      if (_items[index].quantity > 1) {
          _items[index].quantity--;
      }
      notifyListeners();
  }

  int get total {
    return _items.fold(0, (sum, item) => sum + item.totalPrice);
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}
