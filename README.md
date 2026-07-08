# Obrero

**Obrero** es una aplicación móvil Android, offline-first, pensada para pequeños
emprendimientos de manufactura (bisutería, papelería, textiles, etc.) que
necesitan controlar su inventario de materiales, productos, órdenes de
pedido, producción, ventas y pérdidas — todo sin depender de internet ni de
servicios en la nube.

## Características principales

- **100% offline**: toda la información se guarda localmente en una base de
  datos SQLite (usando el paquete [`sqflite`](https://pub.dev/packages/sqflite)).
  No requiere servidor ni conexión a internet para funcionar.
- **Gestión de inventario**: registra materiales (hilos, telas, papel,
  pepas, etc.), controla el stock actual, define un stock mínimo y recibe
  alertas cuando un material está por agotarse.
- **Catálogo de productos**: define productos terminados (manillas,
  collares, camisetas, libretas, etc.) junto con la receta de materiales
  necesarios para fabricarlos y su costo de mano de obra.
- **Cálculo automático de precios**: el precio de venta sugerido se calcula
  con la fórmula `precio_venta = (materiales + mano_obra) * (1 + margen)`,
  donde el margen por defecto es 100%.
- **Órdenes de pedido**: crea órdenes para clientes con uno o más productos,
  y sigue su ciclo de vida a través de los estados: `borrador`, `enviada`,
  `aprobada`, `rechazada`, `en_produccion`, `terminada` y `entregada`. Al
  pasar una orden a `en_produccion`, los materiales necesarios se descuentan
  automáticamente del inventario.
- **Registro de producción**: lleva un historial de las unidades producidas
  de cada producto, asociadas o no a una orden.
- **Ventas**: registra ventas de mostrador o asociadas a una orden, con
  método de pago y totales mensuales.
- **Pérdidas**: registra pérdidas de materiales o productos terminados
  (dañados, vencidos, etc.), descontando automáticamente del inventario
  cuando corresponde.
- **Reportes**: un panel con estadísticas clave del negocio (materiales con
  stock bajo, órdenes activas, ventas del mes, pérdidas acumuladas).
- **Copias de seguridad**: exporta o restaura toda la base de datos local
  para respaldar la información del negocio.

## Arquitectura

El proyecto sigue una arquitectura por *features* (módulos verticales),
donde cada módulo contiene sus propios modelos, repositorios, providers de
estado y pantallas:

```
lib/
├── main.dart                # Punto de entrada de la app
├── app.dart                 # Configuración de MaterialApp, rutas y HomeScreen
├── core/
│   ├── database/            # Helper de SQLite y migraciones de esquema
│   ├── storage/              # Respaldo y restauración de datos
│   └── utils/                # Formateadores de moneda y fechas
├── features/
│   ├── inventory/             # Materiales y movimientos de inventario
│   ├── products/               # Catálogo de productos y recetas
│   ├── orders/                  # Clientes y órdenes de pedido
│   ├── production/               # Registro de producción
│   ├── sales/                      # Ventas
│   ├── losses/                      # Pérdidas de materiales/productos
│   ├── reports/                      # Estadísticas y reportes
│   └── settings/                      # Configuración y respaldo
└── shared/
    ├── widgets/                # Widgets reutilizables (tarjetas, estados vacíos)
    └── theme/                    # Tema visual de la app
```

Cada módulo sigue el mismo patrón:

- **models/**: clases inmutables con `toMap()` / `fromMap()` para
  persistencia en SQLite.
- **repositories/**: acceso a datos y lógica de negocio (por ejemplo,
  descuento automático de inventario).
- **providers/**: `ChangeNotifier` de [Provider](https://pub.dev/packages/provider)
  que exponen el estado a la interfaz de usuario.
- **screens/**: pantallas de Flutter que consumen los providers.

## Base de datos

La base de datos SQLite (`obrero.db`) contiene las siguientes tablas:

| Tabla | Descripción |
|---|---|
| `materials` | Materiales/insumos con stock, costo y unidad de medida |
| `inventory_movements` | Entradas, salidas y ajustes de inventario |
| `products` | Productos terminados con mano de obra y margen por defecto |
| `product_materials` | Receta de materiales por producto |
| `customers` | Clientes |
| `orders` | Órdenes de pedido |
| `order_items` | Productos y cantidades dentro de una orden |
| `production_records` | Historial de producción |
| `sales` | Ventas registradas |
| `loss_records` | Pérdidas de materiales o productos |
| `attachments` | Archivos adjuntos asociados a otras entidades |
| `settings` | Configuración general de la app (clave-valor) |

Al crear la base de datos por primera vez, se insertan datos de ejemplo
(materiales típicos de bisutería, textiles y papelería, y algunos productos
de muestra) para que la aplicación no se sienta vacía al primer uso.

## Requisitos

- [Flutter SDK](https://docs.flutter.dev/get-started/install) >= 3.16
- Dart SDK >= 3.0.0
- Android SDK (mínimo API 21, objetivo API 33)

## Cómo ejecutar el proyecto

```bash
flutter pub get
flutter run
```

## Cómo ejecutar las pruebas

```bash
flutter test
```

Las pruebas incluidas cubren:

- `test/core/pricing_test.dart`: la fórmula de cálculo de precio de venta.
- `test/features/inventory/inventory_test.dart`: el modelo `MaterialItem` y
  la lógica de alertas de stock bajo.
- `test/features/losses/losses_test.dart`: el modelo `LossRecord` y su
  serialización.

## Empaquetado para Android

```bash
flutter build apk --release
```

El paquete de la aplicación es `com.obrero.app`.

## Licencia

Este proyecto no tiene una licencia definida todavía.
