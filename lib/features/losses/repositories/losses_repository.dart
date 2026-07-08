import 'package:uuid/uuid.dart';

import '../../../core/database/database_helper.dart';
import '../../inventory/models/material_item.dart';
import '../models/loss_record.dart';

/// Encapsula el acceso a datos de los registros de pérdidas y su efecto
/// sobre el inventario de materiales.
class LossesRepository {
  LossesRepository({DatabaseHelper? databaseHelper})
      : _databaseHelper = databaseHelper ?? DatabaseHelper.instance;

  final DatabaseHelper _databaseHelper;
  final Uuid _uuid = const Uuid();

  Future<List<LossRecord>> getAllLosses() async {
    final db = await _databaseHelper.database;
    final result = await db.query('loss_records', orderBy: 'date DESC');
    return result.map(LossRecord.fromMap).toList();
  }

  /// Registra una pérdida. Si la pérdida es de un material, descuenta la
  /// cantidad perdida del stock actual.
  Future<String> createLoss(LossRecord loss) async {
    final db = await _databaseHelper.database;
    final id = loss.id.isEmpty ? _uuid.v4() : loss.id;
    final record = loss.copyWith(id: id);

    await db.transaction((txn) async {
      await txn.insert('loss_records', record.toMap());

      if (record.type == LossType.material && record.materialId != null) {
        final materialRows = await txn.query('materials', where: 'id = ?', whereArgs: [record.materialId]);
        if (materialRows.isNotEmpty) {
          final material = MaterialItem.fromMap(materialRows.first);
          final newStock = material.currentStock - record.quantity;
          await txn.update(
            'materials',
            {'current_stock': newStock, 'updated_at': DateTime.now().toIso8601String()},
            where: 'id = ?',
            whereArgs: [record.materialId],
          );
          await txn.insert('inventory_movements', {
            'id': _uuid.v4(),
            'material_id': record.materialId,
            'type': 'salida',
            'quantity': record.quantity,
            'reason': record.reason ?? 'Pérdida registrada',
            'date': record.date.toIso8601String(),
            'created_at': DateTime.now().toIso8601String(),
          });
        }
      }
    });

    return id;
  }

  Future<void> deleteLoss(String id) async {
    final db = await _databaseHelper.database;
    await db.delete('loss_records', where: 'id = ?', whereArgs: [id]);
  }
}
