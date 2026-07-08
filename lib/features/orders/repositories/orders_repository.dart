import 'package:uuid/uuid.dart';

import '../../../core/database/database_helper.dart';
import '../../inventory/repositories/inventory_repository.dart';
import '../../products/repositories/products_repository.dart';
import '../models/customer.dart';
import '../models/order.dart';
import '../models/order_item.dart';

/// Encapsula el acceso a datos de órdenes, ítems y clientes, además de la
/// lógica de negocio relacionada (descuento de inventario al producir).
class OrdersRepository {
  OrdersRepository({
    DatabaseHelper? databaseHelper,
    InventoryRepository? inventoryRepository,
    ProductsRepository? productsRepository,
  })  : _databaseHelper = databaseHelper ?? DatabaseHelper.instance,
        _inventoryRepository = inventoryRepository ?? InventoryRepository(),
        _productsRepository = productsRepository ?? ProductsRepository();

  final DatabaseHelper _databaseHelper;
  final InventoryRepository _inventoryRepository;
  final ProductsRepository _productsRepository;
  final Uuid _uuid = const Uuid();

  // ----- Customers -----

  Future<List<Customer>> getAllCustomers() async {
    final db = await _databaseHelper.database;
    final result = await db.query('customers', orderBy: 'name ASC');
    return result.map(Customer.fromMap).toList();
  }

  Future<String> createCustomer(Customer customer) async {
    final db = await _databaseHelper.database;
    final id = customer.id.isEmpty ? _uuid.v4() : customer.id;
    await db.insert('customers', customer.copyWith(id: id).toMap());
    return id;
  }

  // ----- Orders -----

  Future<List<Order>> getAllOrders() async {
    final db = await _databaseHelper.database;
    final result = await db.query('orders', orderBy: 'created_at DESC');
    return result.map(Order.fromMap).toList();
  }

  Future<Order?> getOrderById(String id) async {
    final db = await _databaseHelper.database;
    final result = await db.query('orders', where: 'id = ?', whereArgs: [id]);
    if (result.isEmpty) return null;
    return Order.fromMap(result.first);
  }

  Future<List<OrderItem>> getItemsForOrder(String orderId) async {
    final db = await _databaseHelper.database;
    final result = await db.query('order_items', where: 'order_id = ?', whereArgs: [orderId]);
    return result.map(OrderItem.fromMap).toList();
  }

  Future<String> createOrder(Order order, List<OrderItem> items) async {
    final db = await _databaseHelper.database;
    final id = order.id.isEmpty ? _uuid.v4() : order.id;
    final now = DateTime.now();

    await db.transaction((txn) async {
      await txn.insert('orders', order.copyWith(id: id, createdAt: now, updatedAt: now).toMap());
      for (final item in items) {
        final itemId = item.id.isEmpty ? _uuid.v4() : item.id;
        await txn.insert('order_items', item.copyWith(id: itemId, orderId: id).toMap());
      }
    });

    return id;
  }

  Future<void> updateOrder(Order order, List<OrderItem> items) async {
    final db = await _databaseHelper.database;
    await db.transaction((txn) async {
      await txn.update(
        'orders',
        order.copyWith(updatedAt: DateTime.now()).toMap(),
        where: 'id = ?',
        whereArgs: [order.id],
      );
      await txn.delete('order_items', where: 'order_id = ?', whereArgs: [order.id]);
      for (final item in items) {
        final itemId = item.id.isEmpty ? _uuid.v4() : item.id;
        await txn.insert('order_items', item.copyWith(id: itemId, orderId: order.id).toMap());
      }
    });
  }

  Future<void> deleteOrder(String id) async {
    final db = await _databaseHelper.database;
    await db.transaction((txn) async {
      await txn.delete('order_items', where: 'order_id = ?', whereArgs: [id]);
      await txn.delete('orders', where: 'id = ?', whereArgs: [id]);
    });
  }

  /// Actualiza únicamente el estado de una orden. Si el nuevo estado es
  /// "en_produccion", descuenta automáticamente los materiales necesarios
  /// del inventario según la receta de cada producto.
  Future<void> updateOrderStatus(String orderId, OrderStatus newStatus) async {
    final db = await _databaseHelper.database;
    final order = await getOrderById(orderId);
    if (order == null) return;

    final wasInProduction = order.status == OrderStatus.enProduccion;
    final movingToProduction = newStatus == OrderStatus.enProduccion && !wasInProduction;

    await db.update(
      'orders',
      {'status': newStatus.value, 'updated_at': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [orderId],
    );

    if (movingToProduction) {
      await _deductMaterialsForOrder(orderId);
    }
  }

  Future<void> _deductMaterialsForOrder(String orderId) async {
    final items = await getItemsForOrder(orderId);
    final Map<String, double> totalsByMaterial = {};

    for (final item in items) {
      if (item.productId == null) continue;
      final recipe = await _productsRepository.getMaterialsForProduct(item.productId!);
      for (final ingredient in recipe) {
        final needed = ingredient.quantityRequired * item.quantity;
        totalsByMaterial.update(
          ingredient.materialId,
          (value) => value + needed,
          ifAbsent: () => needed,
        );
      }
    }

    if (totalsByMaterial.isNotEmpty) {
      await _inventoryRepository.deductMaterials(
        totalsByMaterial,
        reason: 'Producción de orden $orderId',
      );
    }
  }

  /// Calcula costos de materiales, precio total y actualiza la orden.
  Future<double> calculateOrderMaterialsCost(List<OrderItem> items) async {
    double total = 0;
    for (final item in items) {
      if (item.productId == null) {
        total += item.materialsCost;
        continue;
      }
      final cost = await _productsRepository.calculateMaterialsCost(item.productId!, quantity: item.quantity);
      total += cost;
    }
    return total;
  }
}
