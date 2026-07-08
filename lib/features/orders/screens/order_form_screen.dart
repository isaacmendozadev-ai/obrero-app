import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../products/models/product.dart';
import '../../products/providers/products_provider.dart';
import '../models/customer.dart';
import '../models/order.dart';
import '../models/order_item.dart';
import '../providers/orders_provider.dart';

/// Formulario para crear o editar una orden de pedido, incluyendo la
/// selección de cliente y los productos solicitados.
class OrderFormScreen extends StatefulWidget {
  const OrderFormScreen({super.key, this.order});

  final Order? order;

  @override
  State<OrderFormScreen> createState() => _OrderFormScreenState();
}

class _OrderFormScreenState extends State<OrderFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final Uuid _uuid = const Uuid();

  final TextEditingController _notesController = TextEditingController();
  final TextEditingController _newCustomerController = TextEditingController();

  String? _selectedCustomerId;
  final List<_OrderItemRow> _items = [];
  bool _loading = true;
  bool get _isEditing => widget.order != null;

  @override
  void initState() {
    super.initState();
    _notesController.text = widget.order?.notes ?? '';
    _selectedCustomerId = widget.order?.customerId;

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await context.read<OrdersProvider>().loadCustomers();
      await context.read<ProductsProvider>().loadProducts();

      if (_isEditing) {
        final items = await context.read<OrdersProvider>().getItemsForOrder(widget.order!.id);
        setState(() {
          _items.addAll(items.map((i) => _OrderItemRow(
                productId: i.productId,
                quantity: i.quantity,
                unitPrice: i.unitPrice,
                materialsCost: i.materialsCost,
                laborCost: i.laborCost,
              )));
          _loading = false;
        });
      } else {
        setState(() => _loading = false);
      }
    });
  }

  @override
  void dispose() {
    _notesController.dispose();
    _newCustomerController.dispose();
    super.dispose();
  }

  void _addItemRow(List<Product> products) {
    if (products.isEmpty) return;
    final product = products.first;
    setState(() {
      _items.add(_OrderItemRow(
        productId: product.id,
        quantity: 1,
        unitPrice: 0,
        materialsCost: 0,
        laborCost: product.laborCostDefault,
      ));
    });
  }

  Future<void> _createCustomer() async {
    final name = _newCustomerController.text.trim();
    if (name.isEmpty) return;
    final id = await context.read<OrdersProvider>().addCustomer(
          Customer(id: _uuid.v4(), name: name, createdAt: DateTime.now()),
        );
    setState(() {
      _selectedCustomerId = id;
      _newCustomerController.clear();
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Agrega al menos un producto a la orden')),
      );
      return;
    }

    final provider = context.read<OrdersProvider>();
    final now = DateTime.now();
    final order = Order(
      id: widget.order?.id ?? _uuid.v4(),
      customerId: _selectedCustomerId,
      status: widget.order?.status ?? OrderStatus.borrador,
      notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
      createdAt: widget.order?.createdAt ?? now,
      updatedAt: now,
    );

    final items = _items
        .where((row) => row.productId != null)
        .map((row) => OrderItem(
              id: _uuid.v4(),
              orderId: order.id,
              productId: row.productId,
              quantity: row.quantity,
              unitPrice: row.unitPrice,
              materialsCost: row.materialsCost,
              laborCost: row.laborCost,
            ))
        .toList();

    if (_isEditing) {
      await provider.updateOrder(order, items);
    } else {
      await provider.createOrder(order, items);
    }

    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final customers = context.watch<OrdersProvider>().customers;
    final products = context.watch<ProductsProvider>().products;

    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Editar orden' : 'Nueva orden')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  DropdownButtonFormField<String>(
                    value: _selectedCustomerId,
                    decoration: const InputDecoration(labelText: 'Cliente'),
                    items: customers
                        .map((c) => DropdownMenuItem(value: c.id, child: Text(c.name)))
                        .toList(),
                    onChanged: (value) => setState(() => _selectedCustomerId = value),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _newCustomerController,
                          decoration: const InputDecoration(labelText: 'Nuevo cliente (opcional)'),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.person_add_alt_1),
                        onPressed: _createCustomer,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _notesController,
                    decoration: const InputDecoration(labelText: 'Notas'),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Productos', style: Theme.of(context).textTheme.titleMedium),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline),
                        onPressed: () => _addItemRow(products),
                      ),
                    ],
                  ),
                  if (_items.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Text('Agrega productos a la orden.'),
                    ),
                  ..._items.asMap().entries.map((entry) {
                    final index = entry.key;
                    final row = entry.value;
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: DropdownButtonFormField<String>(
                                    value: row.productId,
                                    decoration: const InputDecoration(labelText: 'Producto'),
                                    items: products
                                        .map((p) => DropdownMenuItem(value: p.id, child: Text(p.name)))
                                        .toList(),
                                    onChanged: (value) => setState(() => row.productId = value),
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline),
                                  onPressed: () => setState(() => _items.removeAt(index)),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    initialValue: row.quantity.toString(),
                                    decoration: const InputDecoration(labelText: 'Cantidad'),
                                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                    onChanged: (value) => row.quantity = double.tryParse(value) ?? 1,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: TextFormField(
                                    initialValue: row.unitPrice.toString(),
                                    decoration: const InputDecoration(labelText: 'Precio unitario'),
                                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                    onChanged: (value) => row.unitPrice = double.tryParse(value) ?? 0,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _save,
                    child: const Text('Guardar orden'),
                  ),
                ],
              ),
            ),
    );
  }
}

class _OrderItemRow {
  _OrderItemRow({
    this.productId,
    required this.quantity,
    required this.unitPrice,
    required this.materialsCost,
    required this.laborCost,
  });

  String? productId;
  double quantity;
  double unitPrice;
  double materialsCost;
  double laborCost;
}
