import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/date_formatter.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../inventory/providers/inventory_provider.dart';
import '../../products/providers/products_provider.dart';
import '../models/loss_record.dart';
import '../providers/losses_provider.dart';
import 'loss_form_screen.dart';

/// Pantalla principal del módulo de pérdidas.
class LossesScreen extends StatefulWidget {
  const LossesScreen({super.key});

  static const routeName = '/losses';

  @override
  State<LossesScreen> createState() => _LossesScreenState();
}

class _LossesScreenState extends State<LossesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<LossesProvider>().loadLosses();
      context.read<InventoryProvider>().loadMaterials();
      context.read<ProductsProvider>().loadProducts();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pérdidas')),
      body: Consumer<LossesProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.losses.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.losses.isEmpty) {
            return EmptyState(
              message: 'No se han registrado pérdidas.',
              icon: Icons.report_problem_outlined,
              actionLabel: 'Registrar pérdida',
              onAction: () => _openForm(context),
            );
          }

          return RefreshIndicator(
            onRefresh: provider.loadLosses,
            child: ListView.builder(
              padding: const EdgeInsets.only(bottom: 80),
              itemCount: provider.losses.length,
              itemBuilder: (context, index) {
                final loss = provider.losses[index];
                return _LossTile(loss: loss);
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Registrar pérdida'),
      ),
    );
  }

  void _openForm(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const LossFormScreen()),
    );
  }
}

class _LossTile extends StatelessWidget {
  const _LossTile({required this.loss});

  final LossRecord loss;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.red.withOpacity(0.15),
          child: const Icon(Icons.report_problem_outlined, color: Colors.red),
        ),
        title: Text('${loss.type.label} · ${loss.quantity} ${loss.unit ?? ''}'),
        subtitle: Text('${loss.reason ?? 'Sin motivo'} · ${DateFormatter.short(loss.date)}'),
        onLongPress: () => context.read<LossesProvider>().deleteLoss(loss.id),
      ),
    );
  }
}
