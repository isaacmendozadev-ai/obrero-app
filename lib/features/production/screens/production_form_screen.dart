import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../orders/providers/orders_provider.dart';
import '../../products/providers/products_provider.dart';
import '../models/production_record.dart';
import '../providers/production_provider.dart';

/// Formulario para registrar la producción de un producto, opcionalmente
/// asociada a una orden de pedido.
class ProductionFormScreen extends StatefulWidget {
  const ProductionFormScreen({super.key});

  @override
  State<ProductionFormScreen> createState() => _ProductionFormScreenState();
}

class _ProductionFormScreenState extends State<ProductionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final Uuid _uuid = const Uuid();
  final TextEditingController _quantityController = TextEditingController(text: '1');
  final TextEditingController _notesController = TextEditingController();

  String? _selectedProductId;
  String? _selectedOrderId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductsProvider>().loadProducts();
      context.read<OrdersProvider>().loadOrders();
    });
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final record = ProductionRecord(
      id: _uuid.v4(),
      orderId: _selectedOrderId,
      productId: _selectedProductId,
      quantityProduced: double.tryParse(_quantityController.text) ?? 0,
      notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
      date: DateTime.now(),
      createdAt: DateTime.now(),
    );

    await context.read<ProductionProvider>().addRecord(record);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final products = context.watch<ProductsProvider>().products;
    final orders = context.watch<OrdersProvider>().orders;

    return Scaffold(
      appBar: AppBar(title: const Text('Registrar producción')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButtonFormField<String>(
              value: _selectedProductId,
              decoration: const InputDecoration(labelText: 'Producto'),
              items: products.map((p) => DropdownMenuItem(value: p.id, child: Text(p.name))).toList(),
              onChanged: (value) => setState(() => _selectedProductId = value),
              validator: (value) => value == null ? 'Selecciona un producto' : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _selectedOrderId,
              decoration: const InputDecoration(labelText: 'Orden asociada (opcional)'),
              items: orders
                  .map((o) => DropdownMenuItem(value: o.id, child: Text('Orden ${o.id.substring(0, 8)}')))
                  .toList(),
              onChanged: (value) => setState(() => _selectedOrderId = value),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _quantityController,
              decoration: const InputDecoration(labelText: 'Cantidad producida'),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              validator: (value) {
                final parsed = double.tryParse(value ?? '');
                return (parsed == null || parsed <= 0) ? 'Ingresa una cantidad válida' : null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notesController,
              decoration: const InputDecoration(labelText: 'Notas (opcional)'),
              maxLines: 3,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _save,
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
  }
}
