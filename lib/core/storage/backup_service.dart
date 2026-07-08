import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sqflite/sqflite.dart';

import '../database/database_helper.dart';

/// Servicio encargado de exportar e importar copias de seguridad de la
/// base de datos local, para que el usuario pueda respaldar su información
/// sin depender de un servidor externo.
class BackupService {
  BackupService({DatabaseHelper? databaseHelper})
      : _databaseHelper = databaseHelper ?? DatabaseHelper.instance;

  final DatabaseHelper _databaseHelper;

  /// Copia el archivo actual de la base de datos a la carpeta de documentos
  /// de la app y retorna la ruta del archivo generado.
  Future<String> exportBackup() async {
    // Aseguramos que la base de datos esté cerrada antes de copiar el archivo.
    final databasesPath = await getDatabasesPath();
    final dbFile = File(join(databasesPath, 'obrero.db'));

    if (!await dbFile.exists()) {
      throw Exception('No se encontró la base de datos para respaldar');
    }

    final documentsDir = await getApplicationDocumentsDirectory();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final backupPath = join(documentsDir.path, 'obrero_backup_$timestamp.db');

    await dbFile.copy(backupPath);
    return backupPath;
  }

  /// Comparte el archivo de respaldo generado usando las apps del sistema.
  Future<void> shareBackup(String path) async {
    await Share.shareXFiles([XFile(path)], text: 'Copia de seguridad de Obrero');
  }

  /// Genera y comparte una copia de seguridad en un solo paso.
  Future<void> exportAndShare() async {
    final path = await exportBackup();
    await shareBackup(path);
  }

  /// Permite al usuario seleccionar un archivo .db para restaurar la
  /// información de la app. Sobrescribe la base de datos actual.
  Future<bool> restoreBackup() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['db'],
    );

    if (result == null || result.files.single.path == null) {
      return false;
    }

    final selectedFile = File(result.files.single.path!);
    await _databaseHelper.close();

    final databasesPath = await getDatabasesPath();
    final targetPath = join(databasesPath, 'obrero.db');

    await selectedFile.copy(targetPath);
    // Reabrimos la base de datos para que los cambios sean efectivos.
    await _databaseHelper.database;
    return true;
  }

  /// Elimina todos los datos de la aplicación, dejando el esquema vacío.
  Future<void> resetAllData() async {
    final db = await _databaseHelper.database;
    final tables = [
      'attachments',
      'loss_records',
      'sales',
      'production_records',
      'order_items',
      'orders',
      'customers',
      'product_materials',
      'products',
      'inventory_movements',
      'materials',
      'settings',
    ];

    await db.transaction((txn) async {
      for (final table in tables) {
        await txn.delete(table);
      }
    });
  }
}
