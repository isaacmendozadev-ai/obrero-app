import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/date_formatter.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../products/models/product.dart';
import '../../products/providers/products_provider.dart';
import '../models/production_record.dart';
import '../providers/production_provider.dart';
import 'production_form_screen.dart';

/// Pantalla principal del módulo de producción.
class ProductionScreen extends StatefulWidget {
  const ProductionScreen({super.key});

  static const routeName = '/production';

  @override
  State<ProductionScreen> createState() => _ProductionScreenState();
}

class _ProductionScreenState extends State<ProductionScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductionProvider>().loadRecords();
      context.read<ProductsProvider>().loadProducts();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Producción')),
      body: Consumer<ProductionProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.records.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.records.isEmpty) {
            return EmptyState(
              message: 'Aún no has registrado producción.',
              icon: Icons.precision_manufacturing_outlined,
              actionLabel: 'Registrar producción',
              onAction: () => _openForm(context),
            );
          }

          return RefreshIndicator(
            onRefresh: provider.loadRecords,
            child: ListView.builder(
              padding: const EdgeInsets.only(bottom: 80),
              itemCount: provider.records.length,
              itemBuilder: (context, index) {
                final record = provider.records[index];
                return _ProductionTile(record: record);
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Registrar'),
      ),
    );
  }

  void _openForm(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const ProductionFormScreen()),
    );
  }
}

class _ProductionTile extends StatelessWidget {
  const _ProductionTile({required this.record});

  final ProductionRecord record;

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductsProvider>(
      builder: (context, productsProvider, _) {
        final product = productsProvider.products.cast<Product?>().firstWhere(
              (p) => p?.id == record.productId,
              orElse: () => null,
            );
        return Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.15),
              child: Icon(Icons.precision_manufacturing_outlined, color: Theme.of(context).colorScheme.primary),
            ),
            title: Text(product?.name ?? 'Producto eliminado'),
            subtitle: Text('${record.quantityProduced} unidades · ${DateFormatter.short(record.date)}'),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () => context.read<ProductionProvider>().deleteRecord(record.id),
            ),
          ),
        );
      },
    );
  }
}
