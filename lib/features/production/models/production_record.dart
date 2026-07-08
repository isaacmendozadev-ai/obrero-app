/// Registra la cantidad de un producto que fue fabricada en una fecha
/// determinada, opcionalmente asociada a una orden de pedido.
class ProductionRecord {
  ProductionRecord({
    required this.id,
    this.orderId,
    this.productId,
    this.quantityProduced = 0,
    this.notes,
    required this.date,
    required this.createdAt,
  });

  final String id;
  final String? orderId;
  final String? productId;
  final double quantityProduced;
  final String? notes;
  final DateTime date;
  final DateTime createdAt;

  ProductionRecord copyWith({
    String? id,
    String? orderId,
    String? productId,
    double? quantityProduced,
    String? notes,
    DateTime? date,
    DateTime? createdAt,
  }) {
    return ProductionRecord(
      id: id ?? this.id,
      orderId: orderId ?? this.orderId,
      productId: productId ?? this.productId,
      quantityProduced: quantityProduced ?? this.quantityProduced,
      notes: notes ?? this.notes,
      date: date ?? this.date,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'order_id': orderId,
      'product_id': productId,
      'quantity_produced': quantityProduced,
      'notes': notes,
      'date': date.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory ProductionRecord.fromMap(Map<String, dynamic> map) {
    return ProductionRecord(
      id: map['id'] as String,
      orderId: map['order_id'] as String?,
      productId: map['product_id'] as String?,
      quantityProduced: (map['quantity_produced'] as num?)?.toDouble() ?? 0,
      notes: map['notes'] as String?,
      date: DateTime.tryParse(map['date'] as String? ?? '') ?? DateTime.now(),
      createdAt: DateTime.tryParse(map['created_at'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
