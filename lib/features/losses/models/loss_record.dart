/// Tipo de pérdida registrada: de material crudo o de producto terminado.
enum LossType { material, producto }

extension LossTypeX on LossType {
  String get value => toString().split('.').last;

  String get label => this == LossType.material ? 'Material' : 'Producto';

  static LossType fromValue(String value) {
    return LossType.values.firstWhere(
      (e) => e.value == value,
      orElse: () => LossType.material,
    );
  }
}

/// Representa una pérdida de material o producto (dañado, vencido,
/// desperdiciado, etc.).
class LossRecord {
  LossRecord({
    required this.id,
    this.materialId,
    this.productId,
    required this.type,
    this.quantity = 0,
    this.unit,
    this.reason,
    required this.date,
    required this.createdAt,
  });

  final String id;
  final String? materialId;
  final String? productId;
  final LossType type;
  final double quantity;
  final String? unit;
  final String? reason;
  final DateTime date;
  final DateTime createdAt;

  LossRecord copyWith({
    String? id,
    String? materialId,
    String? productId,
    LossType? type,
    double? quantity,
    String? unit,
    String? reason,
    DateTime? date,
    DateTime? createdAt,
  }) {
    return LossRecord(
      id: id ?? this.id,
      materialId: materialId ?? this.materialId,
      productId: productId ?? this.productId,
      type: type ?? this.type,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      reason: reason ?? this.reason,
      date: date ?? this.date,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'material_id': materialId,
      'product_id': productId,
      'type': type.value,
      'quantity': quantity,
      'unit': unit,
      'reason': reason,
      'date': date.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory LossRecord.fromMap(Map<String, dynamic> map) {
    return LossRecord(
      id: map['id'] as String,
      materialId: map['material_id'] as String?,
      productId: map['product_id'] as String?,
      type: LossTypeX.fromValue(map['type'] as String? ?? 'material'),
      quantity: (map['quantity'] as num?)?.toDouble() ?? 0,
      unit: map['unit'] as String?,
      reason: map['reason'] as String?,
      date: DateTime.tryParse(map['date'] as String? ?? '') ?? DateTime.now(),
      createdAt: DateTime.tryParse(map['created_at'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
