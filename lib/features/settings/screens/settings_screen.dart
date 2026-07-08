import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/app_settings.dart';
import '../providers/settings_provider.dart';

/// Pantalla de configuración general y respaldo de datos.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  static const routeName = '/settings';

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final TextEditingController _businessNameController = TextEditingController();
  final TextEditingController _marginController = TextEditingController();
  bool _lowStockAlerts = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = context.read<SettingsProvider>();
      await provider.loadSettings();
      setState(() {
        _businessNameController.text = provider.settings.businessName;
        _marginController.text = (provider.settings.defaultMargin * 100).toString();
        _lowStockAlerts = provider.settings.lowStockAlertsEnabled;
      });
    });
  }

  @override
  void dispose() {
    _businessNameController.dispose();
    _marginController.dispose();
    super.dispose();
  }

  Future<void> _saveSettings() async {
    final provider = context.read<SettingsProvider>();
    final margin = (double.tryParse(_marginController.text) ?? 100) / 100;
    await provider.updateSettings(
      AppSettings(
        businessName: _businessNameController.text.trim(),
        defaultMargin: margin,
        lowStockAlertsEnabled: _lowStockAlerts,
      ),
    );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Configuración guardada')),
      );
    }
  }

  Future<void> _exportBackup() async {
    final provider = context.read<SettingsProvider>();
    try {
      await provider.exportAndShareBackup();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al exportar respaldo: $e')),
        );
      }
    }
  }

  Future<void> _restoreBackup() async {
    final provider = context.read<SettingsProvider>();
    final success = await provider.restoreBackup();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(success ? 'Respaldo restaurado' : 'No se seleccionó ningún archivo')),
      );
    }
  }

  Future<void> _confirmReset() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Borrar todos los datos'),
        content: const Text('Esta acción eliminará toda la información de la app. ¿Deseas continuar?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancelar')),
          TextButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Eliminar')),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await context.read<SettingsProvider>().resetAllData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Datos eliminados')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Configuración')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _businessNameController,
            decoration: const InputDecoration(labelText: 'Nombre del negocio'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _marginController,
            decoration: const InputDecoration(labelText: 'Margen de ganancia por defecto (%)'),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
          SwitchListTile(
            title: const Text('Alertas de stock bajo'),
            value: _lowStockAlerts,
            onChanged: (value) => setState(() => _lowStockAlerts = value),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: _saveSettings,
            child: const Text('Guardar configuración'),
          ),
          const Divider(height: 32),
          Text('Respaldo de datos', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _exportBackup,
            icon: const Icon(Icons.upload_outlined),
            label: const Text('Exportar respaldo'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _restoreBackup,
            icon: const Icon(Icons.download_outlined),
            label: const Text('Restaurar respaldo'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _confirmReset,
            style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
            icon: const Icon(Icons.delete_forever_outlined),
            label: const Text('Borrar todos los datos'),
          ),
        ],
      ),
    );
  }
}
