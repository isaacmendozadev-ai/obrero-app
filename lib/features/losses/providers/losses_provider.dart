import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../models/loss_record.dart';
import '../repositories/losses_repository.dart';

/// Administra el estado de la pantalla de pérdidas.
class LossesProvider extends ChangeNotifier {
  LossesProvider({LossesRepository? repository}) : _repository = repository ?? LossesRepository();

  final LossesRepository _repository;
  final Uuid _uuid = const Uuid();

  List<LossRecord> _losses = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<LossRecord> get losses => List.unmodifiable(_losses);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadLosses() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _losses = await _repository.getAllLosses();
    } catch (e) {
      _errorMessage = 'No se pudieron cargar las pérdidas: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addLoss(LossRecord loss) async {
    final newLoss = loss.copyWith(id: loss.id.isEmpty ? _uuid.v4() : loss.id);
    await _repository.createLoss(newLoss);
    await loadLosses();
  }

  Future<void> deleteLoss(String id) async {
    await _repository.deleteLoss(id);
    await loadLosses();
  }
}
