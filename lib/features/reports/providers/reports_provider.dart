import 'package:flutter/foundation.dart';

import '../../inventory/repositories/inventory_repository.dart';
import '../../losses/repositories/losses_repository.dart';
import '../../orders/models/order.dart';
import '../../orders/repositories/orders_repository.dart';
import '../../sales/repositories/sales_repository.dart';

/// Agrega información de los distintos módulos para mostrar reportes y
/// estadísticas generales del negocio.
class ReportsProvider extends ChangeNotifier {
  ReportsProvider({
    InventoryRepository? inventoryRepository,
    OrdersRepository? ordersRepository,
    SalesRepository? salesRepository,
    LossesRepository? lossesRepository,
  })  : _inventoryRepository = inventoryRepository ?? InventoryRepository(),
        _ordersRepository = ordersRepository ?? OrdersRepository(),
        _salesRepository = salesRepository ?? SalesRepository(),
        _lossesRepository = lossesRepository ?? LossesRepository();

  final InventoryRepository _inventoryRepository;
  final OrdersRepository _ordersRepository;
  final SalesRepository _salesRepository;
  final LossesRepository _lossesRepository;

  bool _isLoading = false;
  int _totalMaterials = 0;
  int _lowStockMaterials = 0;
  int _activeOrders = 0;
  double _monthlySales = 0;
  double _totalLossesQuantity = 0;
  Map<String, double> _salesByMonth = {};

  bool get isLoading => _isLoading;
  int get totalMaterials => _totalMaterials;
  int get lowStockMaterials => _lowStockMaterials;
  int get activeOrders => _activeOrders;
  double get monthlySales => _monthlySales;
  double get totalLossesQuantity => _totalLossesQuantity;
  Map<String, double> get salesByMonth => Map.unmodifiable(_salesByMonth);

  Future<void> loadReports() async {
    _isLoading = true;
    notifyListeners();

    final materials = await _inventoryRepository.getAllMaterials();
    _totalMaterials = materials.length;
    _lowStockMaterials = materials.where((m) => m.isLowStock).length;

    final orders = await _ordersRepository.getAllOrders();
    _activeOrders = orders
        .where((o) => o.status != OrderStatus.entregada && o.status != OrderStatus.rechazada)
        .length;

    final now = DateTime.now();
    final firstDayOfMonth = DateTime(now.year, now.month, 1);
    final firstDayOfNextMonth = DateTime(now.year, now.month + 1, 1);
    _monthlySales = await _salesRepository.getTotalSalesBetween(firstDayOfMonth, firstDayOfNextMonth);

    final losses = await _lossesRepository.getAllLosses();
    _totalLossesQuantity = losses.fold<double>(0, (sum, l) => sum + l.quantity);

    final sales = await _salesRepository.getAllSales();
    final Map<String, double> byMonth = {};
    for (final sale in sales) {
      final key = '${sale.date.year}-${sale.date.month.toString().padLeft(2, '0')}';
      byMonth.update(key, (value) => value + sale.total, ifAbsent: () => sale.total);
    }
    _salesByMonth = byMonth;

    _isLoading = false;
    notifyListeners();
  }
}
