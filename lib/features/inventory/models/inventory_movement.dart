/// Tipos de movimiento de inventario soportados.
enum InventoryMovementType { entrada, salida, ajuste }

extension InventoryMovementTypeX on InventoryMovementType {
  String get value => toString().split('.').last;

  static InventoryMovementType fromValue(String value) {
    return InventoryMovementType.values.firstWhere(
      (e) => e.value == value,
      orElse: () => InventoryMovementType.ajuste,
    );
  }
}

/// Representa un movimiento de inventario (entrada, salida o ajuste) de
/// un material específico.
class InventoryMovement {
  InventoryMovement({
    required this.id,
    required this.materialId,
    required this.type,
    required this.quantity,
    this.reason,
    required this.date,
    required this.createdAt,
  });

  final String id;
  final String materialId;
  final InventoryMovementType type;
  final double quantity;
  final String? reason;
  final DateTime date;
  final DateTime createdAt;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'material_id': materialId,
      'type': type.value,
      'quantity': quantity,
      'reason': reason,
      'date': date.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory InventoryMovement.fromMap(Map<String, dynamic> map) {
    return InventoryMovement(
      id: map['id'] as String,
      materialId: map['material_id'] as String,
      type: InventoryMovementTypeX.fromValue(map['type'] as String),
      quantity: (map['quantity'] as num?)?.toDouble() ?? 0,
      reason: map['reason'] as String?,
      date: DateTime.tryParse(map['date'] as String? ?? '') ?? DateTime.now(),
      createdAt: DateTime.tryParse(map['created_at'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
