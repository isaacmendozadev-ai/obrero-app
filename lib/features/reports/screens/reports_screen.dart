import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/currency_formatter.dart';
import '../../../shared/widgets/stat_card.dart';
import '../providers/reports_provider.dart';

/// Pantalla que muestra un resumen de estadísticas del negocio: stock,
/// órdenes activas, ventas del mes y pérdidas.
class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  static const routeName = '/reports';

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ReportsProvider>().loadReports();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reportes')),
      body: Consumer<ReportsProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return RefreshIndicator(
            onRefresh: provider.loadReports,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                StatCard(
                  label: 'Materiales registrados',
                  value: '${provider.totalMaterials}',
                  icon: Icons.inventory_2_outlined,
                ),
                const SizedBox(height: 12),
                StatCard(
                  label: 'Materiales con stock bajo',
                  value: '${provider.lowStockMaterials}',
                  icon: Icons.warning_amber_rounded,
                  color: Colors.red,
                ),
                const SizedBox(height: 12),
                StatCard(
                  label: 'Órdenes activas',
                  value: '${provider.activeOrders}',
                  icon: Icons.receipt_long_outlined,
                ),
                const SizedBox(height: 12),
                StatCard(
                  label: 'Ventas del mes',
                  value: CurrencyFormatter.format(provider.monthlySales),
                  icon: Icons.point_of_sale_outlined,
                ),
                const SizedBox(height: 12),
                StatCard(
                  label: 'Unidades perdidas (histórico)',
                  value: provider.totalLossesQuantity.toStringAsFixed(1),
                  icon: Icons.report_problem_outlined,
                  color: Colors.orange,
                ),
                const SizedBox(height: 24),
                Text('Ventas por mes', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                if (provider.salesByMonth.isEmpty)
                  const Text('Sin datos de ventas todavía.')
                else
                  ...provider.salesByMonth.entries.map(
                    (entry) => Card(
                      child: ListTile(
                        title: Text(entry.key),
                        trailing: Text(CurrencyFormatter.format(entry.value)),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
