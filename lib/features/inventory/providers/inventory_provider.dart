import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../models/inventory_movement.dart';
import '../models/material_item.dart';
import '../repositories/inventory_repository.dart';

/// Administra el estado de la pantalla de inventario y expone acciones
/// para modificar materiales y registrar movimientos.
class InventoryProvider extends ChangeNotifier {
  InventoryProvider({InventoryRepository? repository})
      : _repository = repository ?? InventoryRepository();

  final InventoryRepository _repository;
  final Uuid _uuid = const Uuid();

  List<MaterialItem> _materials = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<MaterialItem> get materials => List.unmodifiable(_materials);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<MaterialItem> get lowStockMaterials =>
      _materials.where((m) => m.isLowStock).toList();

  Future<void> loadMaterials() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _materials = await _repository.getAllMaterials();
    } catch (e) {
      _errorMessage = 'No se pudieron cargar los materiales: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addMaterial(MaterialItem material) async {
    final now = DateTime.now();
    final newMaterial = material.copyWith(
      id: material.id.isEmpty ? _uuid.v4() : material.id,
      createdAt: now,
      updatedAt: now,
    );
    await _repository.createMaterial(newMaterial);
    await loadMaterials();
  }

  Future<void> updateMaterial(MaterialItem material) async {
    await _repository.updateMaterial(material);
    await loadMaterials();
  }

  Future<void> deleteMaterial(String id) async {
    await _repository.deleteMaterial(id);
    await loadMaterials();
  }

  Future<void> registerMovement({
    required String materialId,
    required InventoryMovementType type,
    required double quantity,
    String? reason,
  }) async {
    final movement = InventoryMovement(
      id: _uuid.v4(),
      materialId: materialId,
      type: type,
      quantity: quantity,
      reason: reason,
      date: DateTime.now(),
      createdAt: DateTime.now(),
    );
    await _repository.registerMovement(movement);
    await loadMaterials();
  }

  Future<List<InventoryMovement>> getMovementsForMaterial(String materialId) {
    return _repository.getMovementsForMaterial(materialId);
  }
}
