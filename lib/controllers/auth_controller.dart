import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/user_model.dart';
import '../services/firebase_service.dart';

class AuthController extends ChangeNotifier {
  FirebaseService? _firebase;

  UserModel? _currentUser;
  bool _isLoading = true;
  String? _errorMessage;
  StreamSubscription<User?>? _authSub;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _currentUser != null;
  bool get isAdmin => _currentUser?.isAdmin ?? false;
  String? get errorMessage => _errorMessage;

  AuthController({bool listenToAuth = true}) {
    if (listenToAuth) {
      _firebase = FirebaseService.instance;
      _init();
    } else {
      _isLoading = false;
    }
  }

  FirebaseService get _fb => _firebase!;

  Future<void> _init() async {
    _authSub = _fb.authStateChanges().listen(_onAuthStateChanged);
  }

  Future<void> _onAuthStateChanged(User? user) async {
    if (user == null) {
      _currentUser = null;
      _isLoading = false;
      notifyListeners();
      return;
    }
    try {
      _currentUser = await _fb.getCurrentUserProfile();
    } catch (_) {
      _currentUser = null;
    }
    _isLoading = false;
    notifyListeners();
  }

  void setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String? message) {
    _errorMessage = message;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    setLoading(true);
    _setError(null);
    try {
      _currentUser = await _fb.login(email: email, password: password);
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _setError(e.message ?? 'Login failed');
      return false;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      setLoading(false);
    }
  }

  Future<bool> signInWithGoogle() async {
    setLoading(true);
    _setError(null);
    try {
      _firebase ??= FirebaseService.instance;
      final user = await _fb.signInWithGoogle();
      if (user == null) return false;
      _currentUser = user;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _setError(e.message ?? 'Google sign-in failed');
      return false;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      setLoading(false);
    }
  }

  Future<bool> register(String name, String email, String password) async {
    setLoading(true);
    _setError(null);
    try {
      _firebase ??= FirebaseService.instance;
      _currentUser = await _fb.register(
        name: name,
        email: email,
        password: password,
      );
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _setError(e.message ?? 'Registration failed');
      return false;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      setLoading(false);
    }
  }

  Future<void> logout() async {
    setLoading(true);
    _firebase ??= FirebaseService.instance;
    await _fb.logout();
    _currentUser = null;
    notifyListeners();
    setLoading(false);
  }

  void updateLocalUser(UserModel user) {
    _currentUser = user;
    notifyListeners();
  }

  /// Sets user state without Firebase — for tests only.
  @visibleForTesting
  void setTestUser(UserModel user) {
    _currentUser = user;
    _isLoading = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }
}
