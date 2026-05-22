import 'package:flutter_test/flutter_test.dart';
import 'package:nkz_fashion/models/product_model.dart';

void main() {
  group('ProductModel', () {
    test('fromJson and toJson round-trip', () {
      final product = ProductModel(
        id: 'p1',
        name: 'Shirt',
        description: 'Cotton shirt',
        price: 2500,
        category: 'Shirts',
        imageUrl: 'https://example.com/shirt.jpg',
        images: ['https://example.com/shirt.jpg'],
        rating: 4.2,
        reviews: 10,
      );

      final restored = ProductModel.fromJson(product.toJson());
      expect(restored.id, product.id);
      expect(restored.name, product.name);
      expect(restored.price, product.price);
      expect(restored.images, product.images);
    });

    test('fromFirestore uses document id', () {
      final product = ProductModel.fromFirestore(
        {
          'name': 'Dress',
          'description': 'Summer',
          'price': 4500,
          'category': 'Woman',
          'imageUrl': 'https://example.com/dress.jpg',
          'images': <String>[],
        },
        'doc-id',
      );

      expect(product.id, 'doc-id');
      expect(product.category, 'Woman');
    });
  });
}
