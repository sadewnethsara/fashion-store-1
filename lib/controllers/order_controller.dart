import 'dart:async';

import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../models/cart_model.dart';
import '../models/order_model.dart';
import '../services/firebase_service.dart';

class OrderController extends ChangeNotifier {
  FirebaseService? _firebase;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  List<OrderModel> _orders = [];
  List<OrderModel> get orders => _orders;

  StreamSubscription<List<OrderModel>>? _ordersSub;
  String? _userId;
  bool _adminMode = false;

  void bindUser(String? userId, {bool adminMode = false}) {
    if (_userId == userId && _adminMode == adminMode) return;
    _ordersSub?.cancel();
    _userId = userId;
    _adminMode = adminMode;
    _orders = [];

    if (userId == null && !adminMode) {
      notifyListeners();
      return;
    }

    _firebase ??= FirebaseService.instance;
    final stream = adminMode
        ? _firebase!.watchAllOrders()
        : _firebase!.watchUserOrders(userId!);

    _ordersSub = stream.listen((list) {
      _orders = list;
      notifyListeners();
    });
  }

  Future<bool> placeOrder(
    String userId,
    List<CartItemModel> items,
    double totalPrice,
    String deliveryDetails,
  ) async {
    _isLoading = true;
    notifyListeners();

    try {
      const uuid = Uuid();
      final newOrder = OrderModel(
        orderId: uuid.v4(),
        userId: userId,
        items: items,
        totalPrice: totalPrice,
        date: DateTime.now(),
        deliveryDetails: deliveryDetails,
      );
      _firebase ??= FirebaseService.instance;
      await _firebase!.placeOrder(newOrder);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (_) {
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateOrderStatus(String orderId, String status) async {
    try {
      _firebase ??= FirebaseService.instance;
      await _firebase!.updateOrderStatus(orderId, status);
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  void dispose() {
    _ordersSub?.cancel();
    super.dispose();
  }
}
