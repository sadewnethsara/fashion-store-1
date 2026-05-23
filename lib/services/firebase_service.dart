import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_sign_in/google_sign_in.dart';

import '../core/constants.dart';
import '../models/cart_model.dart';
import '../models/order_model.dart';
import '../models/product_model.dart';
import '../models/user_model.dart';

class FirebaseService {
  FirebaseService._();
  static final FirebaseService instance = FirebaseService._();

  FirebaseAuth? _authCache;
  FirebaseFirestore? _dbCache;
  GoogleSignIn? _googleSignIn;

  FirebaseAuth get _auth => _authCache ??= FirebaseAuth.instance;
  FirebaseAuth get auth => _auth;
  FirebaseFirestore get _db => _dbCache ??= FirebaseFirestore.instance;

  User? get currentFirebaseUser => _auth.currentUser;

  CollectionReference<Map<String, dynamic>> get _users =>
      _db.collection('users');
  CollectionReference<Map<String, dynamic>> get _products =>
      _db.collection('products');
  CollectionReference<Map<String, dynamic>> get _orders =>
      _db.collection('orders');

  Future<void> initialize() async {
    // Firestore offline persistence is enabled by default on mobile.
  }

  // ── Auth ─────────────────────────────────────────────────────────────

  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final uid = cred.user!.uid;
    final admin = isAdminEmail(email);
    final user = UserModel(
      id: uid,
      name: name.trim(),
      email: email.trim().toLowerCase(),
      address: '',
      phone: '',
      isAdmin: admin,
    );
    await _users.doc(uid).set(user.toFirestore());
    return user;
  }

  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    return _loadOrCreateUserDoc(cred.user!);
  }

  /// Returns `null` if the user cancelled the Google sign-in flow.
  Future<UserModel?> signInWithGoogle() async {
    if (kIsWeb) {
      return _signInWithGoogleWeb();
    }
    return _signInWithGoogleMobile();
  }

  /// Web: use Firebase Auth popup (no google_sign_in plugin required).
  Future<UserModel?> _signInWithGoogleWeb() async {
    try {
      final cred = await _auth.signInWithPopup(GoogleAuthProvider());
      final user = cred.user;
      if (user == null) return null;
      return _loadOrCreateUserDoc(user);
    } on FirebaseAuthException catch (e) {
      if (e.code == 'popup-closed-by-user' ||
          e.code == 'cancelled-popup-request') {
        return null;
      }
      rethrow;
    }
  }

  /// Android / iOS: native Google Sign-In → Firebase credential.
  Future<UserModel?> _signInWithGoogleMobile() async {
    _googleSignIn ??= GoogleSignIn();
    final googleUser = await _googleSignIn!.signIn();
    if (googleUser == null) return null;

    final googleAuth = await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );
    final cred = await _auth.signInWithCredential(credential);
    return _loadOrCreateUserDoc(cred.user!);
  }

  Future<void> logout() async {
    await _auth.signOut();
    if (!kIsWeb) {
      await _googleSignIn?.signOut();
    }
  }

  Stream<User?> authStateChanges() => _auth.authStateChanges();

  Future<UserModel?> getCurrentUserProfile() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    return _loadOrCreateUserDoc(user);
  }

  Future<UserModel> _loadOrCreateUserDoc(User firebaseUser) async {
    final doc = await _users.doc(firebaseUser.uid).get();
    if (doc.exists && doc.data() != null) {
      var model = UserModel.fromFirestore(doc.data()!, doc.id);
      final updates = <String, dynamic>{};

      if (isAdminEmail(model.email) && !model.isAdmin) {
        updates['isAdmin'] = true;
        model = model.copyWith(isAdmin: true);
      }
      if (model.photoUrl == null &&
          firebaseUser.photoURL != null &&
          firebaseUser.photoURL!.isNotEmpty) {
        updates['photoUrl'] = firebaseUser.photoURL;
        model = model.copyWith(photoUrl: firebaseUser.photoURL);
      }
      if (updates.isNotEmpty) {
        await _users.doc(doc.id).update(updates);
      }
      return model;
    }
    final admin = isAdminEmail(firebaseUser.email ?? '');
    final user = UserModel(
      id: firebaseUser.uid,
      name: firebaseUser.displayName ?? 'User',
      email: (firebaseUser.email ?? '').toLowerCase(),
      address: '',
      phone: '',
      isAdmin: admin,
      photoUrl: firebaseUser.photoURL,
    );
    await _users.doc(firebaseUser.uid).set(user.toFirestore());
    return user;
  }

  // ── User profile ─────────────────────────────────────────────────────

  Future<UserModel> updateUserProfile(UserModel user) async {
    await _users.doc(user.id).update(user.toFirestore());
    return user;
  }

  // ── Products ─────────────────────────────────────────────────────────

  Stream<List<ProductModel>> watchProducts() {
    return _products.orderBy('createdAt', descending: true).snapshots().map(
      (snap) => snap.docs
          .map((d) => ProductModel.fromFirestore(d.data(), d.id))
          .toList(),
    );
  }

  Future<List<ProductModel>> fetchProducts() async {
    final snap = await _products.orderBy('createdAt', descending: true).get();
    return snap.docs
        .map((d) => ProductModel.fromFirestore(d.data(), d.id))
        .toList();
  }

  Future<void> addProduct(ProductModel product) async {
    final data = product.toFirestore();
    data['createdAt'] = FieldValue.serverTimestamp();
    if (product.id.isEmpty) {
      await _products.add(data);
    } else {
      await _products.doc(product.id).set(data);
    }
  }

  Future<void> updateProduct(ProductModel product) async {
    await _products.doc(product.id).update(product.toFirestore());
  }

  Future<void> deleteProduct(String productId) async {
    await _products.doc(productId).delete();
  }

  // ── Cart (persisted per user) ────────────────────────────────────────

  CollectionReference<Map<String, dynamic>> _cartRef(String uid) =>
      _users.doc(uid).collection('cart');

  Stream<Map<String, CartItemModel>> watchCart(String uid) {
    return _cartRef(uid).snapshots().map((snap) {
      final map = <String, CartItemModel>{};
      for (final doc in snap.docs) {
        map[doc.id] = CartItemModel.fromJson(doc.data());
      }
      return map;
    });
  }

  Future<void> setCartItem(String uid, String productId, int quantity) async {
    if (quantity <= 0) {
      await _cartRef(uid).doc(productId).delete();
    } else {
      await _cartRef(uid).doc(productId).set({
        'productId': productId,
        'quantity': quantity,
      });
    }
  }

  Future<void> clearCart(String uid) async {
    final snap = await _cartRef(uid).get();
    final batch = _db.batch();
    for (final doc in snap.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  // ── Orders ───────────────────────────────────────────────────────────

  Future<void> placeOrder(OrderModel order) async {
    final data = order.toFirestore();
    data['createdAt'] = FieldValue.serverTimestamp();
    await _orders.doc(order.orderId).set(data);
  }

  Stream<List<OrderModel>> watchUserOrders(String userId) {
    return _orders
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((d) => OrderModel.fromFirestore(d.data(), d.id))
              .toList(),
        );
  }

  Stream<List<OrderModel>> watchAllOrders() {
    return _orders
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((d) => OrderModel.fromFirestore(d.data(), d.id))
              .toList(),
        );
  }

  Future<void> updateOrderStatus(String orderId, String status) async {
    await _orders.doc(orderId).update({'status': status});
  }
}
