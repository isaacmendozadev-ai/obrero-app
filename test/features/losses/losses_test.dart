import 'package:flutter_test/flutter_test.dart';
import 'package:obrero_app/features/losses/models/loss_record.dart';

void main() {
  group('LossRecord', () {
    test('LossTypeX convierte correctamente el valor almacenado', () {
      expect(LossTypeX.fromValue('material'), LossType.material);
      expect(LossTypeX.fromValue('producto'), LossType.producto);
    });

    test('valores desconocidos se mapean a material por defecto', () {
      expect(LossTypeX.fromValue('otro'), LossType.material);
    });

    test('label retorna el texto correcto para cada tipo', () {
      expect(LossType.material.label, 'Material');
      expect(LossType.producto.label, 'Producto');
    });

    test('toMap y fromMap son inversos entre sí para pérdidas de material', () {
      final now = DateTime.now();
      final loss = LossRecord(
        id: '1',
        materialId: 'mat-1',
        type: LossType.material,
        quantity: 5,
        unit: 'metro',
        reason: 'Dañado por humedad',
        date: now,
        createdAt: now,
      );

      final map = loss.toMap();
      final restored = LossRecord.fromMap(map);

      expect(restored.id, loss.id);
      expect(restored.materialId, loss.materialId);
      expect(restored.type, loss.type);
      expect(restored.quantity, loss.quantity);
      expect(restored.unit, loss.unit);
      expect(restored.reason, loss.reason);
    });

    test('toMap y fromMap son inversos entre sí para pérdidas de producto', () {
      final now = DateTime.now();
      final loss = LossRecord(
        id: '2',
        productId: 'prod-1',
        type: LossType.producto,
        quantity: 2,
        unit: 'unidad',
        date: now,
        createdAt: now,
      );

      final map = loss.toMap();
      final restored = LossRecord.fromMap(map);

      expect(restored.productId, loss.productId);
      expect(restored.materialId, isNull);
      expect(restored.type, LossType.producto);
    });

    test('copyWith actualiza únicamente los campos especificados', () {
      final loss = LossRecord(
        id: '1',
        materialId: 'mat-1',
        type: LossType.material,
        quantity: 5,
        date: DateTime.now(),
        createdAt: DateTime.now(),
      );

      final updated = loss.copyWith(quantity: 10, reason: 'Robo');

      expect(updated.quantity, 10);
      expect(updated.reason, 'Robo');
      expect(updated.materialId, loss.materialId);
    });
  });
}
