import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../models/production_record.dart';
import '../repositories/production_repository.dart';

/// Administra el estado de la pantalla de producción.
class ProductionProvider extends ChangeNotifier {
  ProductionProvider({ProductionRepository? repository})
      : _repository = repository ?? ProductionRepository();

  final ProductionRepository _repository;
  final Uuid _uuid = const Uuid();

  List<ProductionRecord> _records = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<ProductionRecord> get records => List.unmodifiable(_records);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadRecords() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _records = await _repository.getAllRecords();
    } catch (e) {
      _errorMessage = 'No se pudieron cargar los registros de producción: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addRecord(ProductionRecord record) async {
    final newRecord = record.copyWith(id: record.id.isEmpty ? _uuid.v4() : record.id);
    await _repository.createRecord(newRecord);
    await loadRecords();
  }

  Future<void> deleteRecord(String id) async {
    await _repository.deleteRecord(id);
    await loadRecords();
  }
}
