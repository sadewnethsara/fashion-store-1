import 'package:flutter_test/flutter_test.dart';
import 'package:nkz_fashion/models/user_model.dart';

void main() {
  group('UserModel', () {
    test('fromJson and toJson round-trip', () {
      final user = UserModel(
        id: 'uid1',
        name: 'Jane',
        email: 'jane@test.com',
        address: '123 St',
        phone: '555',
        isAdmin: false,
        photoUrl: 'https://example.com/p.jpg',
      );

      final restored = UserModel.fromJson(user.toJson());
      expect(restored.id, user.id);
      expect(restored.name, user.name);
      expect(restored.email, user.email);
      expect(restored.isAdmin, false);
      expect(restored.photoUrl, user.photoUrl);
    });

    test('fromFirestore maps document fields', () {
      final user = UserModel.fromFirestore(
        {
          'name': 'Admin',
          'email': 'nismal@admin.com',
          'address': '',
          'phone': '',
          'isAdmin': true,
        },
        'abc123',
      );

      expect(user.id, 'abc123');
      expect(user.isAdmin, isTrue);
    });

    test('copyWith updates selected fields', () {
      final user = UserModel(
        id: '1',
        name: 'A',
        email: 'a@test.com',
        address: '',
        phone: '',
      );
      final updated = user.copyWith(name: 'B', isAdmin: true);
      expect(updated.name, 'B');
      expect(updated.isAdmin, isTrue);
      expect(updated.email, user.email);
    });
  });
}
