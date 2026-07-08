import 'package:uuid/uuid.dart';

import '../../../core/database/database_helper.dart';
import '../models/sale.dart';

/// Encapsula el acceso a datos de las ventas registradas.
class SalesRepository {
  SalesRepository({DatabaseHelper? databaseHelper})
      : _databaseHelper = databaseHelper ?? DatabaseHelper.instance;

  final DatabaseHelper _databaseHelper;
  final Uuid _uuid = const Uuid();

  Future<List<Sale>> getAllSales() async {
    final db = await _databaseHelper.database;
    final result = await db.query('sales', orderBy: 'date DESC');
    return result.map(Sale.fromMap).toList();
  }

  Future<String> createSale(Sale sale) async {
    final db = await _databaseHelper.database;
    final id = sale.id.isEmpty ? _uuid.v4() : sale.id;
    await db.insert('sales', sale.copyWith(id: id).toMap());
    return id;
  }

  Future<void> deleteSale(String id) async {
    final db = await _databaseHelper.database;
    await db.delete('sales', where: 'id = ?', whereArgs: [id]);
  }

  /// Retorna el total vendido en un rango de fechas, útil para reportes.
  Future<double> getTotalSalesBetween(DateTime start, DateTime end) async {
    final db = await _databaseHelper.database;
    final result = await db.query(
      'sales',
      where: 'date BETWEEN ? AND ?',
      whereArgs: [start.toIso8601String(), end.toIso8601String()],
    );
    return result.fold<double>(0, (sum, row) => sum + ((row['total'] as num?)?.toDouble() ?? 0));
  }
}
