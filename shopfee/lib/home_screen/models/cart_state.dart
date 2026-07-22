import 'package:flutter/material.dart';
import 'package:shopfee/home_screen/models/home_data.dart';

class CartItem {
  final MenuItem item;
  final int quantity;
  final int totalPrice;

  // ✨ الجديد
  final String variant;
  final String size;
  final String sugar;
  final String ice;

  const CartItem({
    required this.item,
    required this.quantity,
    required this.totalPrice,
    required this.variant,
    required this.size,
    required this.sugar,
    required this.ice,
  });
}


class CartState extends ChangeNotifier {
  static final CartState _instance = CartState._internal();
  factory CartState() => _instance;
  CartState._internal();

  final List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);

  int get totalItems => _items.fold(0, (sum, i) => sum + i.quantity);

  int get totalPrice => _items.fold(0, (sum, i) => sum + i.totalPrice);

  // آخر item أضيف (للـ bar)
  CartItem? get lastAdded => _items.isEmpty ? null : _items.last;
  void removeItemAt(int index) {
    _items.removeAt(index);
    notifyListeners();
  }

  void addItem(
      MenuItem item,
      int quantity,
      int totalPrice,
      String variant,
      String size,
      String sugar,
      String ice,
      ) {
    _items.add(CartItem(
      item: item,
      quantity: quantity,
      totalPrice: totalPrice,
      variant: variant,
      size: size,
      sugar: sugar,
      ice: ice,
    ));

    notifyListeners();
  }

}