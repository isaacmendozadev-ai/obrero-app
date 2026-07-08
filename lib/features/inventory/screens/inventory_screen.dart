import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/currency_formatter.dart';
import '../../../shared/widgets/empty_state.dart';
import '../models/material_item.dart';
import '../providers/inventory_provider.dart';
import 'inventory_movement_screen.dart';
import 'material_form_screen.dart';

/// Pantalla principal del módulo de inventario, lista todos los
/// materiales registrados y permite gestionar el stock.
class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  static const routeName = '/inventory';

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<InventoryProvider>().loadMaterials();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Inventario')),
      body: Consumer<InventoryProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.materials.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.materials.isEmpty) {
            return EmptyState(
              message: 'Aún no tienes materiales registrados.',
              icon: Icons.inventory_2_outlined,
              actionLabel: 'Agregar material',
              onAction: () => _openForm(context),
            );
          }

          return RefreshIndicator(
            onRefresh: provider.loadMaterials,
            child: ListView.builder(
              padding: const EdgeInsets.only(bottom: 80),
              itemCount: provider.materials.length,
              itemBuilder: (context, index) {
                final material = provider.materials[index];
                return _MaterialTile(material: material);
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo material'),
      ),
    );
  }

  void _openForm(BuildContext context, {MaterialItem? material}) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => MaterialFormScreen(material: material)),
    );
  }
}

class _MaterialTile extends StatelessWidget {
  const _MaterialTile({required this.material});

  final MaterialItem material;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: material.isLowStock
              ? Colors.red.withOpacity(0.15)
              : Theme.of(context).colorScheme.primary.withOpacity(0.15),
          child: Icon(
            material.isLowStock ? Icons.warning_amber_rounded : Icons.inventory_2_outlined,
            color: material.isLowStock ? Colors.red : Theme.of(context).colorScheme.primary,
          ),
        ),
        title: Text(material.name),
        subtitle: Text(
          '${material.currentStock.toStringAsFixed(1)} ${material.unit} · '
          '${CurrencyFormatter.format(material.unitCost)} c/u',
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'edit') {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => MaterialFormScreen(material: material)),
              );
            } else if (value == 'movement') {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => InventoryMovementScreen(material: material)),
              );
            } else if (value == 'delete') {
              context.read<InventoryProvider>().deleteMaterial(material.id);
            }
          },
          itemBuilder: (context) => const [
            PopupMenuItem(value: 'movement', child: Text('Registrar movimiento')),
            PopupMenuItem(value: 'edit', child: Text('Editar')),
            PopupMenuItem(value: 'delete', child: Text('Eliminar')),
          ],
        ),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => InventoryMovementScreen(material: material)),
        ),
      ),
    );
  }
}
