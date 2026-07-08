import 'package:flutter_test/flutter_test.dart';
import 'package:obrero_app/features/inventory/models/inventory_movement.dart';
import 'package:obrero_app/features/inventory/models/material_item.dart';

void main() {
  group('MaterialItem', () {
    test('isLowStock es verdadero cuando el stock actual es menor o igual al mínimo', () {
      final material = MaterialItem(
        id: '1',
        name: 'Hilo',
        unit: 'metro',
        currentStock: 5,
        minStock: 10,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      expect(material.isLowStock, isTrue);
    });

    test('isLowStock es falso cuando el stock actual es mayor al mínimo', () {
      final material = MaterialItem(
        id: '1',
        name: 'Hilo',
        unit: 'metro',
        currentStock: 50,
        minStock: 10,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      expect(material.isLowStock, isFalse);
    });

    test('toMap y fromMap son inversos entre sí', () {
      final now = DateTime.now();
      final material = MaterialItem(
        id: '1',
        name: 'Pepas',
        category: 'Bisutería',
        unit: 'unidad',
        currentStock: 100,
        minStock: 20,
        unitCost: 50,
        sku: 'PEP-001',
        notes: 'Nota de prueba',
        createdAt: now,
        updatedAt: now,
      );

      final map = material.toMap();
      final restored = MaterialItem.fromMap(map);

      expect(restored.id, material.id);
      expect(restored.name, material.name);
      expect(restored.currentStock, material.currentStock);
      expect(restored.minStock, material.minStock);
      expect(restored.unitCost, material.unitCost);
      expect(restored.sku, material.sku);
    });

    test('copyWith actualiza únicamente los campos especificados', () {
      final material = MaterialItem(
        id: '1',
        name: 'Hilo',
        unit: 'metro',
        currentStock: 10,
        minStock: 5,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final updated = material.copyWith(currentStock: 20);

      expect(updated.currentStock, 20);
      expect(updated.name, material.name);
      expect(updated.unit, material.unit);
    });
  });

  group('InventoryMovement', () {
    test('convierte el tipo a partir del valor almacenado en base de datos', () {
      expect(InventoryMovementTypeX.fromValue('entrada'), InventoryMovementType.entrada);
      expect(InventoryMovementTypeX.fromValue('salida'), InventoryMovementType.salida);
      expect(InventoryMovementTypeX.fromValue('ajuste'), InventoryMovementType.ajuste);
    });

    test('valores desconocidos se mapean a ajuste por defecto', () {
      expect(InventoryMovementTypeX.fromValue('desconocido'), InventoryMovementType.ajuste);
    });

    test('toMap serializa correctamente el tipo de movimiento', () {
      final movement = InventoryMovement(
        id: '1',
        materialId: 'mat-1',
        type: InventoryMovementType.entrada,
        quantity: 10,
        date: DateTime.now(),
        createdAt: DateTime.now(),
      );

      expect(movement.toMap()['type'], 'entrada');
      expect(movement.toMap()['quantity'], 10);
    });
  });
}
