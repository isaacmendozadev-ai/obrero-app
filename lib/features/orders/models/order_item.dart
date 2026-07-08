/// Representa un producto y cantidad específicos dentro de una orden.
class OrderItem {
  OrderItem({
    required this.id,
    required this.orderId,
    this.productId,
    this.quantity = 1,
    this.unitPrice = 0,
    this.materialsCost = 0,
    this.laborCost = 0,
  });

  final String id;
  final String orderId;
  final String? productId;
  final double quantity;
  final double unitPrice;
  final double materialsCost;
  final double laborCost;

  double get subtotal => unitPrice * quantity;

  OrderItem copyWith({
    String? id,
    String? orderId,
    String? productId,
    double? quantity,
    double? unitPrice,
    double? materialsCost,
    double? laborCost,
  }) {
    return OrderItem(
      id: id ?? this.id,
      orderId: orderId ?? this.orderId,
      productId: productId ?? this.productId,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      materialsCost: materialsCost ?? this.materialsCost,
      laborCost: laborCost ?? this.laborCost,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'order_id': orderId,
      'product_id': productId,
      'quantity': quantity,
      'unit_price': unitPrice,
      'materials_cost': materialsCost,
      'labor_cost': laborCost,
    };
  }

  factory OrderItem.fromMap(Map<String, dynamic> map) {
    return OrderItem(
      id: map['id'] as String,
      orderId: map['order_id'] as String,
      productId: map['product_id'] as String?,
      quantity: (map['quantity'] as num?)?.toDouble() ?? 1,
      unitPrice: (map['unit_price'] as num?)?.toDouble() ?? 0,
      materialsCost: (map['materials_cost'] as num?)?.toDouble() ?? 0,
      laborCost: (map['labor_cost'] as num?)?.toDouble() ?? 0,
    );
  }
}
