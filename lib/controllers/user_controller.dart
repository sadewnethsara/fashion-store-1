import 'dart:typed_data';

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
    Uint8List? photoBytes,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      if (authController.currentUser == null) return false;

      var user = authController.currentUser!;
      String? photoUrl = user.photoUrl;

      if (photoBytes != null) {
        _firebase ??= FirebaseService.instance;
        photoUrl = await _firebase!.uploadProfilePhoto(user.id, photoBytes);
      }

      final updatedUser = user.copyWith(
        name: name.trim(),
        address: address.trim(),
        phone: phone.trim(),
        photoUrl: photoUrl,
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
