import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../shared/widgets/empty_state.dart';
import '../models/customer.dart';
import '../models/order.dart';
import '../providers/orders_provider.dart';
import 'order_detail_screen.dart';
import 'order_form_screen.dart';

/// Pantalla principal del módulo de órdenes de pedido.
class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  static const routeName = '/orders';

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OrdersProvider>().loadOrders();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Órdenes')),
      body: Consumer<OrdersProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.orders.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.orders.isEmpty) {
            return EmptyState(
              message: 'Aún no tienes órdenes registradas.',
              icon: Icons.receipt_long_outlined,
              actionLabel: 'Crear orden',
              onAction: () => _openForm(context),
            );
          }

          return RefreshIndicator(
            onRefresh: provider.loadOrders,
            child: ListView.builder(
              padding: const EdgeInsets.only(bottom: 80),
              itemCount: provider.orders.length,
              itemBuilder: (context, index) {
                final order = provider.orders[index];
                final customer = provider.customers
                    .cast<Customer?>()
                    .firstWhere((c) => c?.id == order.customerId, orElse: () => null);
                return _OrderTile(order: order, customer: customer);
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Nueva orden'),
      ),
    );
  }

  void _openForm(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const OrderFormScreen()),
    );
  }
}

class _OrderTile extends StatelessWidget {
  const _OrderTile({required this.order, this.customer});

  final Order order;
  final Customer? customer;

  Color _statusColor(BuildContext context, OrderStatus status) {
    switch (status) {
      case OrderStatus.borrador:
        return Colors.grey;
      case OrderStatus.enviada:
        return Colors.blue;
      case OrderStatus.aprobada:
        return Colors.teal;
      case OrderStatus.rechazada:
        return Colors.red;
      case OrderStatus.enProduccion:
        return Colors.orange;
      case OrderStatus.terminada:
        return Colors.indigo;
      case OrderStatus.entregada:
        return Colors.green;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _statusColor(context, order.status);
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.15),
          child: Icon(Icons.receipt_long_outlined, color: color),
        ),
        title: Text(customer?.name ?? 'Cliente sin asignar'),
        subtitle: Text(
          '${order.status.label} · ${CurrencyFormatter.format(order.totalPrice)}\n'
          '${DateFormatter.short(order.createdAt)}',
        ),
        isThreeLine: true,
        trailing: Chip(
          label: Text(order.status.label, style: const TextStyle(fontSize: 11)),
          backgroundColor: color.withOpacity(0.15),
        ),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => OrderDetailScreen(orderId: order.id)),
        ),
      ),
    );
  }
}
