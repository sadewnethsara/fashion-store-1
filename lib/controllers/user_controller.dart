import 'package:flutter/material.dart';

import '../services/firebase_service.dart';
import 'auth_controller.dart';

class UserController extends ChangeNotifier {
  FirebaseService? _firebase;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<bool> updateProfile(
    AuthController authController,
    String name,
    String address,
    String phone, {
    String? photoUrl,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      if (authController.currentUser == null) return false;

      final user = authController.currentUser!;
      final trimmedPhotoUrl = photoUrl?.trim();
      final updatedUser = user.copyWith(
        name: name.trim(),
        address: address.trim(),
        phone: phone.trim(),
        photoUrl: trimmedPhotoUrl != null && trimmedPhotoUrl.isNotEmpty
            ? trimmedPhotoUrl
            : user.photoUrl,
      );

      _firebase ??= FirebaseService.instance;
      await _firebase!.updateUserProfile(updatedUser);
      authController.updateLocalUser(updatedUser);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (_) {
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}
