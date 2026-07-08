import 'package:uuid/uuid.dart';

import '../../../core/database/database_helper.dart';
import '../models/inventory_movement.dart';
import '../models/material_item.dart';

/// Encapsula todo el acceso a datos relacionado con materiales y
/// movimientos de inventario.
class InventoryRepository {
  InventoryRepository({DatabaseHelper? databaseHelper})
      : _databaseHelper = databaseHelper ?? DatabaseHelper.instance;

  final DatabaseHelper _databaseHelper;
  final Uuid _uuid = const Uuid();

  Future<List<MaterialItem>> getAllMaterials() async {
    final db = await _databaseHelper.database;
    final result = await db.query('materials', orderBy: 'name ASC');
    return result.map(MaterialItem.fromMap).toList();
  }

  Future<MaterialItem?> getMaterialById(String id) async {
    final db = await _databaseHelper.database;
    final result = await db.query('materials', where: 'id = ?', whereArgs: [id]);
    if (result.isEmpty) return null;
    return MaterialItem.fromMap(result.first);
  }

  Future<List<MaterialItem>> getLowStockMaterials() async {
    final materials = await getAllMaterials();
    return materials.where((m) => m.isLowStock).toList();
  }

  Future<String> createMaterial(MaterialItem material) async {
    final db = await _databaseHelper.database;
    final id = material.id.isEmpty ? _uuid.v4() : material.id;
    final now = DateTime.now();
    await db.insert('materials', material.copyWith(id: id, createdAt: now, updatedAt: now).toMap());
    return id;
  }

  Future<void> updateMaterial(MaterialItem material) async {
    final db = await _databaseHelper.database;
    await db.update(
      'materials',
      material.copyWith(updatedAt: DateTime.now()).toMap(),
      where: 'id = ?',
      whereArgs: [material.id],
    );
  }

  Future<void> deleteMaterial(String id) async {
    final db = await _databaseHelper.database;
    await db.delete('materials', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<InventoryMovement>> getMovementsForMaterial(String materialId) async {
    final db = await _databaseHelper.database;
    final result = await db.query(
      'inventory_movements',
      where: 'material_id = ?',
      whereArgs: [materialId],
      orderBy: 'date DESC',
    );
    return result.map(InventoryMovement.fromMap).toList();
  }

  Future<List<InventoryMovement>> getAllMovements() async {
    final db = await _databaseHelper.database;
    final result = await db.query('inventory_movements', orderBy: 'date DESC');
    return result.map(InventoryMovement.fromMap).toList();
  }

  /// Registra un movimiento de inventario y actualiza el stock actual del
  /// material correspondiente de forma transaccional.
  Future<void> registerMovement(InventoryMovement movement) async {
    final db = await _databaseHelper.database;
    await db.transaction((txn) async {
      final materialRows = await txn.query('materials', where: 'id = ?', whereArgs: [movement.materialId]);
      if (materialRows.isEmpty) {
        throw Exception('Material no encontrado');
      }
      final material = MaterialItem.fromMap(materialRows.first);

      double newStock;
      switch (movement.type) {
        case InventoryMovementType.entrada:
          newStock = material.currentStock + movement.quantity;
          break;
        case InventoryMovementType.salida:
          newStock = material.currentStock - movement.quantity;
          break;
        case InventoryMovementType.ajuste:
          newStock = movement.quantity;
          break;
      }

      await txn.insert('inventory_movements', movement.toMap());
      await txn.update(
        'materials',
        {'current_stock': newStock, 'updated_at': DateTime.now().toIso8601String()},
        where: 'id = ?',
        whereArgs: [movement.materialId],
      );
    });
  }

  /// Descuenta cantidades de varios materiales a la vez, usado cuando una
  /// orden pasa a estado "en_produccion".
  Future<void> deductMaterials(Map<String, double> quantitiesByMaterialId, {String? reason}) async {
    final db = await _databaseHelper.database;
    final now = DateTime.now();
    await db.transaction((txn) async {
      for (final entry in quantitiesByMaterialId.entries) {
        final materialRows = await txn.query('materials', where: 'id = ?', whereArgs: [entry.key]);
        if (materialRows.isEmpty) continue;
        final material = MaterialItem.fromMap(materialRows.first);
        final newStock = material.currentStock - entry.value;

        await txn.insert('inventory_movements', {
          'id': _uuid.v4(),
          'material_id': entry.key,
          'type': InventoryMovementType.salida.value,
          'quantity': entry.value,
          'reason': reason ?? 'Consumo de producción',
          'date': now.toIso8601String(),
          'created_at': now.toIso8601String(),
        });

        await txn.update(
          'materials',
          {'current_stock': newStock, 'updated_at': now.toIso8601String()},
          where: 'id = ?',
          whereArgs: [entry.key],
        );
      }
    });
  }
}
