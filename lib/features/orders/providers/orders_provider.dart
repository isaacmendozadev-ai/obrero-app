import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../models/customer.dart';
import '../models/order.dart';
import '../models/order_item.dart';
import '../repositories/orders_repository.dart';

/// Administra el estado de la pantalla de órdenes de pedido.
class OrdersProvider extends ChangeNotifier {
  OrdersProvider({OrdersRepository? repository}) : _repository = repository ?? OrdersRepository();

  final OrdersRepository _repository;
  final Uuid _uuid = const Uuid();

  List<Order> _orders = [];
  List<Customer> _customers = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Order> get orders => List.unmodifiable(_orders);
  List<Customer> get customers => List.unmodifiable(_customers);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadOrders() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _orders = await _repository.getAllOrders();
      _customers = await _repository.getAllCustomers();
    } catch (e) {
      _errorMessage = 'No se pudieron cargar las órdenes: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadCustomers() async {
    _customers = await _repository.getAllCustomers();
    notifyListeners();
  }

  Future<String> addCustomer(Customer customer) async {
    final id = await _repository.createCustomer(
      customer.copyWith(id: customer.id.isEmpty ? _uuid.v4() : customer.id),
    );
    await loadCustomers();
    return id;
  }

  Future<List<OrderItem>> getItemsForOrder(String orderId) {
    return _repository.getItemsForOrder(orderId);
  }

  Future<void> createOrder(Order order, List<OrderItem> items) async {
    final materialsCost = await _repository.calculateOrderMaterialsCost(items);
    final laborCost = items.fold<double>(0, (sum, item) => sum + item.laborCost * item.quantity);
    final totalPrice = items.fold<double>(0, (sum, item) => sum + item.subtotal);

    final finalOrder = order.copyWith(
      totalMaterialsCost: materialsCost,
      laborCost: laborCost,
      totalPrice: totalPrice,
    );

    await _repository.createOrder(finalOrder, items);
    await loadOrders();
  }

  Future<void> updateOrder(Order order, List<OrderItem> items) async {
    final materialsCost = await _repository.calculateOrderMaterialsCost(items);
    final laborCost = items.fold<double>(0, (sum, item) => sum + item.laborCost * item.quantity);
    final totalPrice = items.fold<double>(0, (sum, item) => sum + item.subtotal);

    final finalOrder = order.copyWith(
      totalMaterialsCost: materialsCost,
      laborCost: laborCost,
      totalPrice: totalPrice,
    );

    await _repository.updateOrder(finalOrder, items);
    await loadOrders();
  }

  Future<void> deleteOrder(String id) async {
    await _repository.deleteOrder(id);
    await loadOrders();
  }

  /// Cambia el estado de una orden. Si pasa a "en_produccion" descuenta
  /// automáticamente los materiales del inventario.
  Future<void> updateOrderStatus(String orderId, OrderStatus newStatus) async {
    await _repository.updateOrderStatus(orderId, newStatus);
    await loadOrders();
  }

  List<Order> get activeOrders => _orders
      .where((o) => o.status != OrderStatus.entregada && o.status != OrderStatus.rechazada)
      .toList();
}
