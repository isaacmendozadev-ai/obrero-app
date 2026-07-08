/// Representa un producto terminado que la empresa fabrica y vende
/// (manillas, camisetas, libretas, etc.).
class Product {
  Product({
    required this.id,
    required this.name,
    this.category,
    this.description,
    this.laborCostDefault = 0,
    this.marginDefault = 1.0,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final String? category;
  final String? description;
  final double laborCostDefault;

  /// Margen de ganancia por defecto, expresado como fracción. 1.0 = 100%.
  final double marginDefault;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Calcula el precio de venta sugerido a partir del costo de materiales
  /// y mano de obra, aplicando el margen configurado.
  ///
  /// Fórmula: precio_venta = (materiales + mano_obra) * (1 + margen)
  static double calculateSellingPrice({
    required double materialsCost,
    required double laborCost,
    required double margin,
  }) {
    return (materialsCost + laborCost) * (1 + margin);
  }

  Product copyWith({
    String? id,
    String? name,
    String? category,
    String? description,
    double? laborCostDefault,
    double? marginDefault,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      description: description ?? this.description,
      laborCostDefault: laborCostDefault ?? this.laborCostDefault,
      marginDefault: marginDefault ?? this.marginDefault,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'description': description,
      'labor_cost_default': laborCostDefault,
      'margin_default': marginDefault,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'] as String,
      name: map['name'] as String,
      category: map['category'] as String?,
      description: map['description'] as String?,
      laborCostDefault: (map['labor_cost_default'] as num?)?.toDouble() ?? 0,
      marginDefault: (map['margin_default'] as num?)?.toDouble() ?? 1.0,
      createdAt: DateTime.tryParse(map['created_at'] as String? ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(map['updated_at'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
