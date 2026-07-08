/// Representa una venta registrada, ya sea asociada a una orden de pedido
/// o como venta directa (mostrador).
class Sale {
  Sale({
    required this.id,
    this.orderId,
    this.customerName,
    this.paymentMethod,
    this.total = 0,
    required this.date,
    this.notes,
    required this.createdAt,
  });

  final String id;
  final String? orderId;
  final String? customerName;
  final String? paymentMethod;
  final double total;
  final DateTime date;
  final String? notes;
  final DateTime createdAt;

  Sale copyWith({
    String? id,
    String? orderId,
    String? customerName,
    String? paymentMethod,
    double? total,
    DateTime? date,
    String? notes,
    DateTime? createdAt,
  }) {
    return Sale(
      id: id ?? this.id,
      orderId: orderId ?? this.orderId,
      customerName: customerName ?? this.customerName,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      total: total ?? this.total,
      date: date ?? this.date,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'order_id': orderId,
      'customer_name': customerName,
      'payment_method': paymentMethod,
      'total': total,
      'date': date.toIso8601String(),
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Sale.fromMap(Map<String, dynamic> map) {
    return Sale(
      id: map['id'] as String,
      orderId: map['order_id'] as String?,
      customerName: map['customer_name'] as String?,
      paymentMethod: map['payment_method'] as String?,
      total: (map['total'] as num?)?.toDouble() ?? 0,
      date: DateTime.tryParse(map['date'] as String? ?? '') ?? DateTime.now(),
      notes: map['notes'] as String?,
      createdAt: DateTime.tryParse(map['created_at'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
