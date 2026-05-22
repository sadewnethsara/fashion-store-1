import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../models/product_model.dart';
import '../services/firebase_service.dart';

class ProductController extends ChangeNotifier {
  FirebaseService? _firebase;

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  List<ProductModel> _products = [];
  List<ProductModel> get products => _products;

  String _selectedCategory = 'All';
  String get selectedCategory => _selectedCategory;

  final List<String> categories = [
    'All',
    'Man',
    'Woman',
    'Shirts',
    'Pants',
    'Outfits',
  ];

  double _maxPrice = 200000;
  double get maxPrice => _maxPrice;

  String _sortBy = 'Newest';
  String get sortBy => _sortBy;

  StreamSubscription<List<ProductModel>>? _productsSub;
  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  ProductController({bool syncFromFirestore = true}) {
    if (syncFromFirestore) {
      _firebase = FirebaseService.instance;
      _listenProducts();
    } else {
      _isLoading = false;
    }
  }

  FirebaseService get _fb => _firebase!;

  void _listenProducts() {
    _isLoading = true;
    notifyListeners();
    _productsSub?.cancel();
    _productsSub = _fb.watchProducts().listen(
      (list) {
        _products = list;
        if (list.isNotEmpty) {
          final max = list.map((p) => p.price).reduce((a, b) => a > b ? a : b);
          _maxPrice = max.ceilToDouble() + 1000;
        }
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (e) {
        _errorMessage = e.toString();
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  Future<void> refreshProducts() async {
    _isLoading = true;
    notifyListeners();
    try {
      _firebase ??= FirebaseService.instance;
      _products = await _fb.fetchProducts();
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
    }
    _isLoading = false;
    notifyListeners();
  }

  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void applyFilters({double? maxPrice, String? sortBy}) {
    if (maxPrice != null) _maxPrice = maxPrice;
    if (sortBy != null) _sortBy = sortBy;
    notifyListeners();
  }

  List<ProductModel> get filteredProducts {
    List<ProductModel> results = List.from(_products);

    if (_selectedCategory != 'All') {
      results = results.where((p) => p.category == _selectedCategory).toList();
    }

    results = results.where((p) => p.price <= _maxPrice).toList();

    if (_sortBy == 'Price: Low to High') {
      results.sort((a, b) => a.price.compareTo(b.price));
    } else if (_sortBy == 'Price: High to Low') {
      results.sort((a, b) => b.price.compareTo(a.price));
    }

    return results;
  }

  ProductModel? getProductById(String id) {
    try {
      return _products.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  // ── Admin CRUD ───────────────────────────────────────────────────────

  Future<bool> addProduct(ProductModel product) async {
    try {
      _firebase ??= FirebaseService.instance;
      await _fb.addProduct(product);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateProduct(ProductModel product) async {
    try {
      _firebase ??= FirebaseService.instance;
      await _fb.updateProduct(product);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteProduct(String productId) async {
    try {
      await _fb.deleteProduct(productId);
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<String?> uploadProductImage(String productId, Uint8List bytes) async {
    try {
      _firebase ??= FirebaseService.instance;
      return await _fb.uploadProductImage(productId, bytes);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return null;
    }
  }

  @override
  void dispose() {
    _productsSub?.cancel();
    super.dispose();
  }
}
