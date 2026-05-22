import 'dart:async';

import 'package:flutter/material.dart';

import '../models/cart_model.dart';
import '../services/firebase_service.dart';

class CartController extends ChangeNotifier {
  FirebaseService? _firebase;

  Map<String, CartItemModel> _items = {};
  String? _userId;
  StreamSubscription<Map<String, CartItemModel>>? _cartSub;

  Map<String, CartItemModel> get items => _items;

  int get itemCount {
    int total = 0;
    for (final cartItem in _items.values) {
      total += cartItem.quantity;
    }
    return total;
  }

  void bindUser(String? userId) {
    if (_userId == userId) return;
    _cartSub?.cancel();
    _userId = userId;
    _items = {};
    if (userId == null) {
      notifyListeners();
      return;
    }
    _firebase ??= FirebaseService.instance;
    _cartSub = _firebase!.watchCart(userId).listen((cart) {
      _items = cart;
      notifyListeners();
    });
  }

  Future<void> addItem(String productId) async {
    if (_userId == null) return;
    final qty = (_items[productId]?.quantity ?? 0) + 1;
    _firebase ??= FirebaseService.instance;
    await _firebase!.setCartItem(_userId!, productId, qty);
  }

  Future<void> removeItem(String productId) async {
    if (_userId == null) return;
    _firebase ??= FirebaseService.instance;
    await _firebase!.setCartItem(_userId!, productId, 0);
  }

  Future<void> updateQuantity(String productId, int quantity) async {
    if (_userId == null) return;
    _firebase ??= FirebaseService.instance;
    await _firebase!.setCartItem(_userId!, productId, quantity);
  }

  Future<void> clearCart() async {
    if (_userId == null) return;
    _firebase ??= FirebaseService.instance;
    await _firebase!.clearCart(_userId!);
  }

  @override
  void dispose() {
    _cartSub?.cancel();
    super.dispose();
  }
}
