import 'package:flutter_test/flutter_test.dart';
import 'package:nkz_fashion/models/cart_model.dart';
import 'package:nkz_fashion/models/order_model.dart';

void main() {
  group('OrderModel', () {
    test('fromJson and toJson round-trip', () {
      final order = OrderModel(
        orderId: 'order-1',
        userId: 'user-1',
        items: [CartItemModel(productId: 'p1', quantity: 2)],
        totalPrice: 5000,
        date: DateTime(2025, 5, 23),
        deliveryDetails: '123 Main St',
        status: 'processing',
      );

      final restored = OrderModel.fromJson(order.toJson());
      expect(restored.orderId, order.orderId);
      expect(restored.userId, order.userId);
      expect(restored.items.length, 1);
      expect(restored.totalPrice, 5000);
      expect(restored.status, 'processing');
    });

    test('toFirestore includes required fields', () {
      final order = OrderModel(
        orderId: 'o1',
        userId: 'u1',
        items: [CartItemModel(productId: 'p1', quantity: 1)],
        totalPrice: 100,
        date: DateTime(2025, 1, 1),
        deliveryDetails: 'Addr',
      );

      final data = order.toFirestore();
      expect(data['userId'], 'u1');
      expect(data['status'], 'processing');
      expect((data['items'] as List).length, 1);
    });
  });
}
