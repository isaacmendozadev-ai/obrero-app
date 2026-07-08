import 'package:flutter/foundation.dart';

import '../../../core/storage/backup_service.dart';
import '../models/app_settings.dart';
import '../repositories/settings_repository.dart';

/// Administra el estado de la configuración general de la aplicación.
class SettingsProvider extends ChangeNotifier {
  SettingsProvider({SettingsRepository? repository, BackupService? backupService})
      : _repository = repository ?? SettingsRepository(),
        _backupService = backupService ?? BackupService();

  final SettingsRepository _repository;
  final BackupService _backupService;

  AppSettings _settings = AppSettings();
  bool _isLoading = false;

  AppSettings get settings => _settings;
  bool get isLoading => _isLoading;

  Future<void> loadSettings() async {
    _isLoading = true;
    notifyListeners();
    _settings = await _repository.getSettings();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> updateSettings(AppSettings settings) async {
    await _repository.saveSettings(settings);
    _settings = settings;
    notifyListeners();
  }

  Future<String> exportBackup() {
    return _backupService.exportBackup();
  }

  Future<void> exportAndShareBackup() {
    return _backupService.exportAndShare();
  }

  Future<bool> restoreBackup() {
    return _backupService.restoreBackup();
  }

  Future<void> resetAllData() {
    return _backupService.resetAllData();
  }
}
