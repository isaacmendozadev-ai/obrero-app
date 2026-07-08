import 'package:uuid/uuid.dart';

import '../../../core/database/database_helper.dart';
import '../models/production_record.dart';

/// Encapsula el acceso a datos de los registros de producción.
class ProductionRepository {
  ProductionRepository({DatabaseHelper? databaseHelper})
      : _databaseHelper = databaseHelper ?? DatabaseHelper.instance;

  final DatabaseHelper _databaseHelper;
  final Uuid _uuid = const Uuid();

  Future<List<ProductionRecord>> getAllRecords() async {
    final db = await _databaseHelper.database;
    final result = await db.query('production_records', orderBy: 'date DESC');
    return result.map(ProductionRecord.fromMap).toList();
  }

  Future<String> createRecord(ProductionRecord record) async {
    final db = await _databaseHelper.database;
    final id = record.id.isEmpty ? _uuid.v4() : record.id;
    await db.insert('production_records', record.copyWith(id: id).toMap());
    return id;
  }

  Future<void> deleteRecord(String id) async {
    final db = await _databaseHelper.database;
    await db.delete('production_records', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<ProductionRecord>> getRecordsForOrder(String orderId) async {
    final db = await _databaseHelper.database;
    final result = await db.query(
      'production_records',
      where: 'order_id = ?',
      whereArgs: [orderId],
      orderBy: 'date DESC',
    );
    return result.map(ProductionRecord.fromMap).toList();
  }
}
