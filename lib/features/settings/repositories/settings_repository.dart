import 'package:sqflite/sqflite.dart';

import '../../../core/database/database_helper.dart';
import '../models/app_settings.dart';

/// Encapsula el acceso a la tabla `settings`, almacenada como pares
/// clave-valor.
class SettingsRepository {
  SettingsRepository({DatabaseHelper? databaseHelper})
      : _databaseHelper = databaseHelper ?? DatabaseHelper.instance;

  final DatabaseHelper _databaseHelper;

  Future<AppSettings> getSettings() async {
    final db = await _databaseHelper.database;
    final rows = await db.query('settings');
    final map = <String, String>{
      for (final row in rows) row['key'] as String: row['value'] as String? ?? '',
    };
    return AppSettings.fromKeyValueMap(map);
  }

  Future<void> saveSettings(AppSettings settings) async {
    final db = await _databaseHelper.database;
    final map = settings.toKeyValueMap();

    await db.transaction((txn) async {
      for (final entry in map.entries) {
        await txn.insert(
          'settings',
          {'key': entry.key, 'value': entry.value},
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }
}
