import 'package:flutter_test/flutter_test.dart';
import 'package:obrero_app/features/products/models/product.dart';

void main() {
  group('Cálculo de precio de venta', () {
    test('aplica la fórmula (materiales + mano_obra) * (1 + margen)', () {
      final price = Product.calculateSellingPrice(
        materialsCost: 1000,
        laborCost: 2000,
        margin: 1.0,
      );

      // (1000 + 2000) * (1 + 1.0) = 3000 * 2 = 6000
      expect(price, 6000);
    });

    test('retorna el costo base cuando el margen es 0', () {
      final price = Product.calculateSellingPrice(
        materialsCost: 1500,
        laborCost: 500,
        margin: 0,
      );

      expect(price, 2000);
    });

    test('calcula correctamente con márgenes fraccionarios', () {
      final price = Product.calculateSellingPrice(
        materialsCost: 4000,
        laborCost: 1000,
        margin: 0.5,
      );

      // (4000 + 1000) * 1.5 = 7500
      expect(price, 7500);
    });

    test('el margen por defecto de un producto nuevo es 100%', () {
      final product = Product(
        id: '1',
        name: 'Producto de prueba',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      expect(product.marginDefault, 1.0);
    });
  });
}
