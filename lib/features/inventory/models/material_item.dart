/// Representa un material o insumo utilizado en la manufactura de
/// productos (hilos, telas, papel, etc.).
class MaterialItem {
  MaterialItem({
    required this.id,
    required this.name,
    this.category,
    required this.unit,
    this.currentStock = 0,
    this.minStock = 0,
    this.unitCost = 0,
    this.sku,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final String? category;
  final String unit;
  final double currentStock;
  final double minStock;
  final double unitCost;
  final String? sku;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Indica si el material está por debajo o igual al stock mínimo
  /// configurado, para alertar al usuario.
  bool get isLowStock => currentStock <= minStock;

  MaterialItem copyWith({
    String? id,
    String? name,
    String? category,
    String? unit,
    double? currentStock,
    double? minStock,
    double? unitCost,
    String? sku,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return MaterialItem(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      unit: unit ?? this.unit,
      currentStock: currentStock ?? this.currentStock,
      minStock: minStock ?? this.minStock,
      unitCost: unitCost ?? this.unitCost,
      sku: sku ?? this.sku,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'unit': unit,
      'current_stock': currentStock,
      'min_stock': minStock,
      'unit_cost': unitCost,
      'sku': sku,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory MaterialItem.fromMap(Map<String, dynamic> map) {
    return MaterialItem(
      id: map['id'] as String,
      name: map['name'] as String,
      category: map['category'] as String?,
      unit: map['unit'] as String,
      currentStock: (map['current_stock'] as num?)?.toDouble() ?? 0,
      minStock: (map['min_stock'] as num?)?.toDouble() ?? 0,
      unitCost: (map['unit_cost'] as num?)?.toDouble() ?? 0,
      sku: map['sku'] as String?,
      notes: map['notes'] as String?,
      createdAt: DateTime.tryParse(map['created_at'] as String? ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(map['updated_at'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
