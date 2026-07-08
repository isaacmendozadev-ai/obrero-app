import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../models/sale.dart';
import '../repositories/sales_repository.dart';

/// Administra el estado de la pantalla de ventas.
class SalesProvider extends ChangeNotifier {
  SalesProvider({SalesRepository? repository}) : _repository = repository ?? SalesRepository();

  final SalesRepository _repository;
  final Uuid _uuid = const Uuid();

  List<Sale> _sales = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Sale> get sales => List.unmodifiable(_sales);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  double get monthlyTotal {
    final now = DateTime.now();
    return _sales
        .where((s) => s.date.year == now.year && s.date.month == now.month)
        .fold<double>(0, (sum, s) => sum + s.total);
  }

  Future<void> loadSales() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _sales = await _repository.getAllSales();
    } catch (e) {
      _errorMessage = 'No se pudieron cargar las ventas: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addSale(Sale sale) async {
    final newSale = sale.copyWith(id: sale.id.isEmpty ? _uuid.v4() : sale.id);
    await _repository.createSale(newSale);
    await loadSales();
  }

  Future<void> deleteSale(String id) async {
    await _repository.deleteSale(id);
    await loadSales();
  }
}
