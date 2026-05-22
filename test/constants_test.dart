import 'package:flutter_test/flutter_test.dart';
import 'package:nkz_fashion/core/constants.dart';

void main() {
  group('isAdminEmail', () {
    test('returns true for @admin.com emails', () {
      expect(isAdminEmail('nismal@admin.com'), isTrue);
      expect(isAdminEmail('  Admin@Admin.COM  '), isTrue);
    });

    test('returns false for regular emails', () {
      expect(isAdminEmail('user@gmail.com'), isFalse);
      expect(isAdminEmail('admin@company.com'), isFalse);
      expect(isAdminEmail(''), isFalse);
    });
  });
}
