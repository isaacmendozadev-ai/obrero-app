/// Estados posibles del ciclo de vida de una orden de pedido.
enum OrderStatus { borrador, enviada, aprobada, rechazada, enProduccion, terminada, entregada }

extension OrderStatusX on OrderStatus {
  String get value {
    switch (this) {
      case OrderStatus.borrador:
        return 'borrador';
      case OrderStatus.enviada:
        return 'enviada';
      case OrderStatus.aprobada:
        return 'aprobada';
      case OrderStatus.rechazada:
        return 'rechazada';
      case OrderStatus.enProduccion:
        return 'en_produccion';
      case OrderStatus.terminada:
        return 'terminada';
      case OrderStatus.entregada:
        return 'entregada';
    }
  }

  String get label {
    switch (this) {
      case OrderStatus.borrador:
        return 'Borrador';
      case OrderStatus.enviada:
        return 'Enviada';
      case OrderStatus.aprobada:
        return 'Aprobada';
      case OrderStatus.rechazada:
        return 'Rechazada';
      case OrderStatus.enProduccion:
        return 'En producción';
      case OrderStatus.terminada:
        return 'Terminada';
      case OrderStatus.entregada:
        return 'Entregada';
    }
  }

  static OrderStatus fromValue(String value) {
    return OrderStatus.values.firstWhere(
      (e) => e.value == value,
      orElse: () => OrderStatus.borrador,
    );
  }
}

/// Representa una orden de pedido de uno o varios productos para un
/// cliente determinado.
class Order {
  Order({
    required this.id,
    this.customerId,
    this.status = OrderStatus.borrador,
    this.notes,
    this.estimatedDate,
    this.laborCost = 0,
    this.totalMaterialsCost = 0,
    this.totalPrice = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String? customerId;
  final OrderStatus status;
  final String? notes;
  final DateTime? estimatedDate;
  final double laborCost;
  final double totalMaterialsCost;
  final double totalPrice;
  final DateTime createdAt;
  final DateTime updatedAt;

  Order copyWith({
    String? id,
    String? customerId,
    OrderStatus? status,
    String? notes,
    DateTime? estimatedDate,
    double? laborCost,
    double? totalMaterialsCost,
    double? totalPrice,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Order(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      estimatedDate: estimatedDate ?? this.estimatedDate,
      laborCost: laborCost ?? this.laborCost,
      totalMaterialsCost: totalMaterialsCost ?? this.totalMaterialsCost,
      totalPrice: totalPrice ?? this.totalPrice,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'customer_id': customerId,
      'status': status.value,
      'notes': notes,
      'estimated_date': estimatedDate?.toIso8601String(),
      'labor_cost': laborCost,
      'total_materials_cost': totalMaterialsCost,
      'total_price': totalPrice,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory Order.fromMap(Map<String, dynamic> map) {
    return Order(
      id: map['id'] as String,
      customerId: map['customer_id'] as String?,
      status: OrderStatusX.fromValue(map['status'] as String? ?? 'borrador'),
      notes: map['notes'] as String?,
      estimatedDate: map['estimated_date'] != null
          ? DateTime.tryParse(map['estimated_date'] as String)
          : null,
      laborCost: (map['labor_cost'] as num?)?.toDouble() ?? 0,
      totalMaterialsCost: (map['total_materials_cost'] as num?)?.toDouble() ?? 0,
      totalPrice: (map['total_price'] as num?)?.toDouble() ?? 0,
      createdAt: DateTime.tryParse(map['created_at'] as String? ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(map['updated_at'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
