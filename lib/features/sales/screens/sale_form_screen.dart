import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../orders/providers/orders_provider.dart';
import '../models/sale.dart';
import '../providers/sales_provider.dart';

const List<String> _paymentMethods = ['Efectivo', 'Transferencia', 'Tarjeta', 'Otro'];

/// Formulario para registrar una nueva venta.
class SaleFormScreen extends StatefulWidget {
  const SaleFormScreen({super.key});

  @override
  State<SaleFormScreen> createState() => _SaleFormScreenState();
}

class _SaleFormScreenState extends State<SaleFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final Uuid _uuid = const Uuid();
  final TextEditingController _customerController = TextEditingController();
  final TextEditingController _totalController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  String? _selectedOrderId;
  String _paymentMethod = _paymentMethods.first;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OrdersProvider>().loadOrders();
    });
  }

  @override
  void dispose() {
    _customerController.dispose();
    _totalController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final sale = Sale(
      id: _uuid.v4(),
      orderId: _selectedOrderId,
      customerName: _customerController.text.trim().isEmpty ? null : _customerController.text.trim(),
      paymentMethod: _paymentMethod,
      total: double.tryParse(_totalController.text) ?? 0,
      date: DateTime.now(),
      notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
      createdAt: DateTime.now(),
    );

    await context.read<SalesProvider>().addSale(sale);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<OrdersProvider>().orders;

    return Scaffold(
      appBar: AppBar(title: const Text('Nueva venta')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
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
              controller: _customerController,
              decoration: const InputDecoration(labelText: 'Nombre del cliente'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _paymentMethod,
              decoration: const InputDecoration(labelText: 'Método de pago'),
              items: _paymentMethods.map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
              onChanged: (value) => setState(() => _paymentMethod = value ?? _paymentMethod),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _totalController,
              decoration: const InputDecoration(labelText: 'Total de la venta'),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              validator: (value) {
                final parsed = double.tryParse(value ?? '');
                return (parsed == null || parsed <= 0) ? 'Ingresa un total válido' : null;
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
              child: const Text('Guardar venta'),
            ),
          ],
        ),
      ),
    );
  }
}
