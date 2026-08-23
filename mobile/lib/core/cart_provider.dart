import 'package:flutter/material.dart';

class CartItem {
  final Map<String, dynamic> product;
  final String size;
  final String sugarLevel;
  final String iceLevel;
  final List<String> addOns;
  int quantity;
  final String note;

  CartItem({
    required this.product,
    required this.size,
    this.sugarLevel = '100%',
    this.iceLevel = 'Normal Ice',
    required this.addOns,
    this.quantity = 1,
    this.note = '',
  });

  int get price {
    int base = (product['price'] as num).toInt();
    int sizePrice = 0;
    if (size == 'M') sizePrice = 3000;
    if (size == 'L') sizePrice = 6000;

    int addOnPrice = addOns.length * 5000;
    return base + sizePrice + addOnPrice;
  }

  int get totalPrice => price * quantity;
}

class CartProvider extends ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);

  int get totalItemCount {
    return _items.fold(0, (sum, item) => sum + item.quantity);
  }

  void addToCart(CartItem newItem) {
    // Check if identical item (same product ID, size, sugar, ice, add-ons)
    final existingIndex = _items.indexWhere((item) =>
        item.product['id'] == newItem.product['id'] &&
        item.size == newItem.size &&
        item.sugarLevel == newItem.sugarLevel &&
        item.iceLevel == newItem.iceLevel &&
        _areListsEqual(item.addOns, newItem.addOns));

    if (existingIndex != -1) {
      _items[existingIndex].quantity += newItem.quantity;
    } else {
      _items.add(newItem);
    }
    notifyListeners();
  }

  bool _areListsEqual(List<String> list1, List<String> list2) {
    if (list1.length != list2.length) return false;
    final set1 = Set.from(list1);
    final set2 = Set.from(list2);
    return set1.containsAll(set2) && set2.containsAll(set1);
  }

  void removeFromCart(int index) {
    if (index >= 0 && index < _items.length) {
      _items.removeAt(index);
      notifyListeners();
    }
  }

  void updateCartItem(int index, CartItem updatedItem) {
    if (index >= 0 && index < _items.length) {
      _items[index] = updatedItem;
      notifyListeners();
    }
  }

  void incrementQty(int index) {
    if (index >= 0 && index < _items.length) {
      _items[index].quantity++;
      notifyListeners();
    }
  }

  void decrementQty(int index) {
    if (index >= 0 && index < _items.length) {
      if (_items[index].quantity > 1) {
        _items[index].quantity--;
      } else {
        _items.removeAt(index);
      }
      notifyListeners();
    }
  }

  int get total {
    return _items.fold(0, (sum, item) => sum + item.totalPrice);
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}
