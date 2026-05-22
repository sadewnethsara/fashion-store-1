import 'package:flutter_test/flutter_test.dart';
import 'package:nkz_fashion/models/cart_model.dart';

void main() {
  group('CartItemModel', () {
    test('fromJson and toJson round-trip', () {
      final item = CartItemModel(productId: 'p1', quantity: 3);
      final restored = CartItemModel.fromJson(item.toJson());
      expect(restored.productId, 'p1');
      expect(restored.quantity, 3);
    });
  });
}
