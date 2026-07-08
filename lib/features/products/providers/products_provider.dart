import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../models/product.dart';
import '../models/product_material.dart';
import '../repositories/products_repository.dart';

/// Administra el estado de la pantalla de productos.
class ProductsProvider extends ChangeNotifier {
  ProductsProvider({ProductsRepository? repository})
      : _repository = repository ?? ProductsRepository();

  final ProductsRepository _repository;
  final Uuid _uuid = const Uuid();

  List<Product> _products = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Product> get products => List.unmodifiable(_products);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadProducts() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _products = await _repository.getAllProducts();
    } catch (e) {
      _errorMessage = 'No se pudieron cargar los productos: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addProduct(Product product, List<ProductMaterial> recipe) async {
    final now = DateTime.now();
    final id = product.id.isEmpty ? _uuid.v4() : product.id;
    final newProduct = product.copyWith(id: id, createdAt: now, updatedAt: now);
    await _repository.createProduct(newProduct);
    await _repository.setMaterialsForProduct(id, recipe);
    await loadProducts();
  }

  Future<void> updateProduct(Product product, List<ProductMaterial> recipe) async {
    await _repository.updateProduct(product);
    await _repository.setMaterialsForProduct(product.id, recipe);
    await loadProducts();
  }

  Future<void> deleteProduct(String id) async {
    await _repository.deleteProduct(id);
    await loadProducts();
  }

  Future<List<ProductMaterial>> getMaterialsForProduct(String productId) {
    return _repository.getMaterialsForProduct(productId);
  }

  Future<double> calculateMaterialsCost(String productId, {double quantity = 1}) {
    return _repository.calculateMaterialsCost(productId, quantity: quantity);
  }
}
