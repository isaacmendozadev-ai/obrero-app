import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/stat_card.dart';
import '../models/sale.dart';
import '../providers/sales_provider.dart';
import 'sale_form_screen.dart';

/// Pantalla principal del módulo de ventas.
class SalesScreen extends StatefulWidget {
  const SalesScreen({super.key});

  static const routeName = '/sales';

  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SalesProvider>().loadSales();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ventas')),
      body: Consumer<SalesProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.sales.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          return RefreshIndicator(
            onRefresh: provider.loadSales,
            child: ListView(
              padding: const EdgeInsets.only(bottom: 80),
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: StatCard(
                    label: 'Ventas del mes',
                    value: CurrencyFormatter.format(provider.monthlyTotal),
                    icon: Icons.point_of_sale_outlined,
                  ),
                ),
                if (provider.sales.isEmpty)
                  const EmptyState(
                    message: 'Aún no tienes ventas registradas.',
                    icon: Icons.point_of_sale_outlined,
                  )
                else
                  ...provider.sales.map((sale) => _SaleTile(sale: sale)),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const SaleFormScreen()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Nueva venta'),
      ),
    );
  }
}

class _SaleTile extends StatelessWidget {
  const _SaleTile({required this.sale});

  final Sale sale;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.15),
          child: Icon(Icons.point_of_sale_outlined, color: Theme.of(context).colorScheme.primary),
        ),
        title: Text(sale.customerName ?? 'Venta de mostrador'),
        subtitle: Text(
          '${sale.paymentMethod ?? 'Sin especificar'} · ${DateFormatter.short(sale.date)}',
        ),
        trailing: Text(
          CurrencyFormatter.format(sale.total),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        onLongPress: () => context.read<SalesProvider>().deleteSale(sale.id),
      ),
    );
  }
}
