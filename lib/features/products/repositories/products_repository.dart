import 'package:uuid/uuid.dart';

import '../../../core/database/database_helper.dart';
import '../../inventory/models/material_item.dart';
import '../models/product.dart';
import '../models/product_material.dart';

/// Encapsula el acceso a datos de productos y sus recetas de materiales.
class ProductsRepository {
  ProductsRepository({DatabaseHelper? databaseHelper})
      : _databaseHelper = databaseHelper ?? DatabaseHelper.instance;

  final DatabaseHelper _databaseHelper;
  final Uuid _uuid = const Uuid();

  Future<List<Product>> getAllProducts() async {
    final db = await _databaseHelper.database;
    final result = await db.query('products', orderBy: 'name ASC');
    return result.map(Product.fromMap).toList();
  }

  Future<Product?> getProductById(String id) async {
    final db = await _databaseHelper.database;
    final result = await db.query('products', where: 'id = ?', whereArgs: [id]);
    if (result.isEmpty) return null;
    return Product.fromMap(result.first);
  }

  Future<String> createProduct(Product product) async {
    final db = await _databaseHelper.database;
    final id = product.id.isEmpty ? _uuid.v4() : product.id;
    await db.insert('products', product.copyWith(id: id).toMap());
    return id;
  }

  Future<void> updateProduct(Product product) async {
    final db = await _databaseHelper.database;
    await db.update(
      'products',
      product.copyWith(updatedAt: DateTime.now()).toMap(),
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  Future<void> deleteProduct(String id) async {
    final db = await _databaseHelper.database;
    await db.transaction((txn) async {
      await txn.delete('product_materials', where: 'product_id = ?', whereArgs: [id]);
      await txn.delete('products', where: 'id = ?', whereArgs: [id]);
    });
  }

  Future<List<ProductMaterial>> getMaterialsForProduct(String productId) async {
    final db = await _databaseHelper.database;
    final result = await db.query('product_materials', where: 'product_id = ?', whereArgs: [productId]);
    return result.map(ProductMaterial.fromMap).toList();
  }

  /// Reemplaza la receta completa de materiales de un producto.
  Future<void> setMaterialsForProduct(String productId, List<ProductMaterial> materials) async {
    final db = await _databaseHelper.database;
    await db.transaction((txn) async {
      await txn.delete('product_materials', where: 'product_id = ?', whereArgs: [productId]);
      for (final material in materials) {
        final id = material.id.isEmpty ? _uuid.v4() : material.id;
        await txn.insert('product_materials', material.copyWith(id: id, productId: productId).toMap());
      }
    });
  }

  /// Calcula el costo total de materiales necesarios para producir una
  /// cantidad determinada de un producto.
  Future<double> calculateMaterialsCost(String productId, {double quantity = 1}) async {
    final db = await _databaseHelper.database;
    final recipe = await getMaterialsForProduct(productId);
    double total = 0;

    for (final item in recipe) {
      final materialRows = await db.query('materials', where: 'id = ?', whereArgs: [item.materialId]);
      if (materialRows.isEmpty) continue;
      final material = MaterialItem.fromMap(materialRows.first);
      total += material.unitCost * item.quantityRequired * quantity;
    }

    return total;
  }
}
