import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../products/models/product.dart';
import '../../products/providers/products_provider.dart';
import '../models/customer.dart';
import '../models/order.dart';
import '../models/order_item.dart';
import '../providers/orders_provider.dart';
import 'order_form_screen.dart';

/// Muestra el detalle completo de una orden, permite cambiar su estado y
/// editarla o eliminarla.
class OrderDetailScreen extends StatefulWidget {
  const OrderDetailScreen({super.key, required this.orderId});

  final String orderId;

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  List<OrderItem> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final items = await context.read<OrdersProvider>().getItemsForOrder(widget.orderId);
    if (mounted) {
      setState(() {
        _items = items;
        _loading = false;
      });
    }
  }

  Future<void> _changeStatus(Order order, OrderStatus newStatus) async {
    final confirmed = newStatus == OrderStatus.enProduccion
        ? await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Confirmar producción'),
              content: const Text(
                'Al pasar la orden a producción se descontarán automáticamente '
                'los materiales necesarios del inventario. ¿Deseas continuar?',
              ),
              actions: [
                TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancelar')),
                TextButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Confirmar')),
              ],
            ),
          )
        : true;

    if (confirmed != true) return;

    await context.read<OrdersProvider>().updateOrderStatus(order.id, newStatus);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Estado actualizado a ${newStatus.label}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ordersProvider = context.watch<OrdersProvider>();
    final order = ordersProvider.orders.cast<Order?>().firstWhere(
          (o) => o?.id == widget.orderId,
          orElse: () => null,
        );

    if (order == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Orden')),
        body: const Center(child: Text('Orden no encontrada')),
      );
    }

    final customer = ordersProvider.customers.cast<Customer?>().firstWhere(
          (c) => c?.id == order.customerId,
          orElse: () => null,
        );

    return Scaffold(
      appBar: AppBar(
        title: Text('Orden de ${customer?.name ?? "cliente sin asignar"}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => OrderFormScreen(order: order)),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
              await context.read<OrdersProvider>().deleteOrder(order.id);
              if (context.mounted) Navigator.of(context).pop();
            },
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Estado: ${order.status.label}', style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 8),
                        Text('Creada: ${DateFormatter.short(order.createdAt)}'),
                        if (order.notes != null) Text('Notas: ${order.notes}'),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: OrderStatus.values.map((status) {
                            final selected = status == order.status;
                            return ChoiceChip(
                              label: Text(status.label),
                              selected: selected,
                              onSelected: (_) => _changeStatus(order, status),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text('Productos', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                ..._items.map((item) => _OrderItemTile(item: item)),
                const SizedBox(height: 16),
                Card(
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.08),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Costo materiales: ${CurrencyFormatter.format(order.totalMaterialsCost)}'),
                        Text('Mano de obra: ${CurrencyFormatter.format(order.laborCost)}'),
                        Text(
                          'Total: ${CurrencyFormatter.format(order.totalPrice)}',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _OrderItemTile extends StatelessWidget {
  const _OrderItemTile({required this.item});

  final OrderItem item;

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductsProvider>(
      builder: (context, productsProvider, _) {
        final product = productsProvider.products.cast<Product?>().firstWhere(
              (p) => p?.id == item.productId,
              orElse: () => null,
            );
        return Card(
          child: ListTile(
            title: Text(product?.name ?? 'Producto eliminado'),
            subtitle: Text('${item.quantity} x ${CurrencyFormatter.format(item.unitPrice)}'),
            trailing: Text(CurrencyFormatter.format(item.subtotal)),
          ),
        );
      },
    );
  }
}
