import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../inventory/models/material_item.dart';
import '../../inventory/providers/inventory_provider.dart';
import '../../products/providers/products_provider.dart';
import '../models/loss_record.dart';
import '../providers/losses_provider.dart';

/// Formulario para registrar una pérdida de material o producto.
class LossFormScreen extends StatefulWidget {
  const LossFormScreen({super.key});

  @override
  State<LossFormScreen> createState() => _LossFormScreenState();
}

class _LossFormScreenState extends State<LossFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final Uuid _uuid = const Uuid();
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _unitController = TextEditingController();
  final TextEditingController _reasonController = TextEditingController();

  LossType _type = LossType.material;
  String? _selectedEntityId;

  @override
  void dispose() {
    _quantityController.dispose();
    _unitController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final loss = LossRecord(
      id: _uuid.v4(),
      materialId: _type == LossType.material ? _selectedEntityId : null,
      productId: _type == LossType.producto ? _selectedEntityId : null,
      type: _type,
      quantity: double.tryParse(_quantityController.text) ?? 0,
      unit: _unitController.text.trim().isEmpty ? null : _unitController.text.trim(),
      reason: _reasonController.text.trim().isEmpty ? null : _reasonController.text.trim(),
      date: DateTime.now(),
      createdAt: DateTime.now(),
    );

    await context.read<LossesProvider>().addLoss(loss);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final materials = context.watch<InventoryProvider>().materials;
    final products = context.watch<ProductsProvider>().products;

    return Scaffold(
      appBar: AppBar(title: const Text('Registrar pérdida')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SegmentedButton<LossType>(
              segments: const [
                ButtonSegment(value: LossType.material, label: Text('Material')),
                ButtonSegment(value: LossType.producto, label: Text('Producto')),
              ],
              selected: {_type},
              onSelectionChanged: (selection) {
                setState(() {
                  _type = selection.first;
                  _selectedEntityId = null;
                });
              },
            ),
            const SizedBox(height: 12),
            if (_type == LossType.material)
              DropdownButtonFormField<String>(
                value: _selectedEntityId,
                decoration: const InputDecoration(labelText: 'Material'),
                items: materials.map((m) => DropdownMenuItem(value: m.id, child: Text(m.name))).toList(),
                onChanged: (value) => setState(() {
                  _selectedEntityId = value;
                  final material = materials.cast<MaterialItem?>().firstWhere(
                        (m) => m?.id == value,
                        orElse: () => null,
                      );
                  if (material != null) _unitController.text = material.unit;
                }),
                validator: (value) => value == null ? 'Selecciona un material' : null,
              )
            else
              DropdownButtonFormField<String>(
                value: _selectedEntityId,
                decoration: const InputDecoration(labelText: 'Producto'),
                items: products.map((p) => DropdownMenuItem(value: p.id, child: Text(p.name))).toList(),
                onChanged: (value) => setState(() => _selectedEntityId = value),
                validator: (value) => value == null ? 'Selecciona un producto' : null,
              ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _quantityController,
              decoration: const InputDecoration(labelText: 'Cantidad perdida'),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              validator: (value) {
                final parsed = double.tryParse(value ?? '');
                return (parsed == null || parsed <= 0) ? 'Ingresa una cantidad válida' : null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _unitController,
              decoration: const InputDecoration(labelText: 'Unidad'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _reasonController,
              decoration: const InputDecoration(labelText: 'Motivo (dañado, vencido, etc.)'),
              maxLines: 2,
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
