/// Relaciona un producto con los materiales y cantidades necesarias para
/// fabricar una unidad de dicho producto (receta / lista de materiales).
class ProductMaterial {
  ProductMaterial({
    required this.id,
    required this.productId,
    required this.materialId,
    required this.quantityRequired,
  });

  final String id;
  final String productId;
  final String materialId;
  final double quantityRequired;

  ProductMaterial copyWith({
    String? id,
    String? productId,
    String? materialId,
    double? quantityRequired,
  }) {
    return ProductMaterial(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      materialId: materialId ?? this.materialId,
      quantityRequired: quantityRequired ?? this.quantityRequired,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'product_id': productId,
      'material_id': materialId,
      'quantity_required': quantityRequired,
    };
  }

  factory ProductMaterial.fromMap(Map<String, dynamic> map) {
    return ProductMaterial(
      id: map['id'] as String,
      productId: map['product_id'] as String,
      materialId: map['material_id'] as String,
      quantityRequired: (map['quantity_required'] as num?)?.toDouble() ?? 0,
    );
  }
}
