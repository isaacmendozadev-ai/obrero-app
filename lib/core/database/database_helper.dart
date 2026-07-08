import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

import 'migrations.dart';

/// Punto único de acceso a la base de datos SQLite local de la app.
///
/// Sigue el patrón singleton para asegurar que solo exista una conexión
/// abierta a la base de datos durante el ciclo de vida de la app.
class DatabaseHelper {
  DatabaseHelper._internal();

  static final DatabaseHelper instance = DatabaseHelper._internal();

  static Database? _database;

  static const String _dbName = 'obrero.db';

  /// Retorna la instancia abierta de la base de datos, abriéndola si es
  /// necesario.
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, _dbName);

    return openDatabase(
      path,
      version: Migrations.currentVersion,
      onCreate: (db, version) async {
        await Migrations.createV1(db);
        await seedData(db);
      },
      onUpgrade: Migrations.upgrade,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
    );
  }

  /// Cierra la conexión actual de la base de datos. Útil en pruebas.
  Future<void> close() async {
    final db = _database;
    if (db != null) {
      await db.close();
      _database = null;
    }
  }

  /// Inserta datos de ejemplo (materiales y productos) para que la app no
  /// se sienta vacía al primer uso.
  Future<void> seedData(Database db) async {
    const uuid = Uuid();
    final now = DateTime.now().toIso8601String();

    final materials = <Map<String, dynamic>>[
      {'name': 'Hilos de colores', 'category': 'Bisutería', 'unit': 'metro', 'current_stock': 100.0, 'min_stock': 20.0, 'unit_cost': 200.0},
      {'name': 'Pepas', 'category': 'Bisutería', 'unit': 'unidad', 'current_stock': 500.0, 'min_stock': 50.0, 'unit_cost': 50.0},
      {'name': 'Terminales dorados', 'category': 'Bisutería', 'unit': 'unidad', 'current_stock': 200.0, 'min_stock': 30.0, 'unit_cost': 150.0},
      {'name': 'Dijes corazón', 'category': 'Bisutería', 'unit': 'unidad', 'current_stock': 150.0, 'min_stock': 20.0, 'unit_cost': 300.0},
      {'name': 'Hilo elastizado', 'category': 'Bisutería', 'unit': 'metro', 'current_stock': 80.0, 'min_stock': 15.0, 'unit_cost': 180.0},
      {'name': 'Tela algodón', 'category': 'Textil', 'unit': 'metro', 'current_stock': 40.0, 'min_stock': 10.0, 'unit_cost': 12000.0},
      {'name': 'Botones', 'category': 'Textil', 'unit': 'unidad', 'current_stock': 300.0, 'min_stock': 40.0, 'unit_cost': 100.0},
      {'name': 'Papel bond A4', 'category': 'Papelería', 'unit': 'unidad', 'current_stock': 1000.0, 'min_stock': 100.0, 'unit_cost': 50.0},
      {'name': 'Espiral metálico', 'category': 'Papelería', 'unit': 'unidad', 'current_stock': 150.0, 'min_stock': 20.0, 'unit_cost': 400.0},
    ];

    final materialIds = <String, String>{};

    for (final material in materials) {
      final id = uuid.v4();
      materialIds[material['name'] as String] = id;
      await db.insert('materials', {
        'id': id,
        'name': material['name'],
        'category': material['category'],
        'unit': material['unit'],
        'current_stock': material['current_stock'],
        'min_stock': material['min_stock'],
        'unit_cost': material['unit_cost'],
        'sku': null,
        'notes': null,
        'created_at': now,
        'updated_at': now,
      });
    }

    final products = <Map<String, dynamic>>[
      {
        'name': 'Manilla simple',
        'category': 'Bisutería',
        'description': 'Manilla básica de hilo con dije',
        'labor_cost_default': 2000.0,
        'requirements': {'Hilos de colores': 0.5, 'Dijes corazón': 1.0, 'Terminales dorados': 2.0},
      },
      {
        'name': 'Collar multicolor',
        'category': 'Bisutería',
        'description': 'Collar tejido con pepas de varios colores',
        'labor_cost_default': 4000.0,
        'requirements': {'Hilos de colores': 1.2, 'Pepas': 30.0, 'Terminales dorados': 2.0},
      },
      {
        'name': 'Pulsera pepas',
        'category': 'Bisutería',
        'description': 'Pulsera elástica de pepas de colores',
        'labor_cost_default': 1500.0,
        'requirements': {'Hilo elastizado': 0.3, 'Pepas': 15.0},
      },
      {
        'name': 'Camiseta básica',
        'category': 'Textil',
        'description': 'Camiseta de algodón con botones',
        'labor_cost_default': 8000.0,
        'requirements': {'Tela algodón': 1.5, 'Botones': 3.0},
      },
      {
        'name': 'Libreta A5',
        'category': 'Papelería',
        'description': 'Libreta anillada tamaño A5',
        'labor_cost_default': 1200.0,
        'requirements': {'Papel bond A4': 40.0, 'Espiral metálico': 1.0},
      },
    ];

    for (final product in products) {
      final productId = uuid.v4();
      await db.insert('products', {
        'id': productId,
        'name': product['name'],
        'category': product['category'],
        'description': product['description'],
        'labor_cost_default': product['labor_cost_default'],
        'margin_default': 1.0,
        'created_at': now,
        'updated_at': now,
      });

      final requirements = product['requirements'] as Map<String, double>;
      for (final entry in requirements.entries) {
        final materialId = materialIds[entry.key];
        if (materialId == null) continue;
        await db.insert('product_materials', {
          'id': uuid.v4(),
          'product_id': productId,
          'material_id': materialId,
          'quantity_required': entry.value,
        });
      }
    }
  }
}
