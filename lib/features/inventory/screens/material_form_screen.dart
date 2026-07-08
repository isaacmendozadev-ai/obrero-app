import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../models/material_item.dart';
import '../providers/inventory_provider.dart';

/// Formulario para crear o editar un material de inventario.
class MaterialFormScreen extends StatefulWidget {
  const MaterialFormScreen({super.key, this.material});

  final MaterialItem? material;

  @override
  State<MaterialFormScreen> createState() => _MaterialFormScreenState();
}

class _MaterialFormScreenState extends State<MaterialFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final Uuid _uuid = const Uuid();

  late final TextEditingController _nameController;
  late final TextEditingController _categoryController;
  late final TextEditingController _unitController;
  late final TextEditingController _stockController;
  late final TextEditingController _minStockController;
  late final TextEditingController _costController;
  late final TextEditingController _skuController;
  late final TextEditingController _notesController;

  bool get _isEditing => widget.material != null;

  @override
  void initState() {
    super.initState();
    final material = widget.material;
    _nameController = TextEditingController(text: material?.name ?? '');
    _categoryController = TextEditingController(text: material?.category ?? '');
    _unitController = TextEditingController(text: material?.unit ?? 'unidad');
    _stockController = TextEditingController(text: material?.currentStock.toString() ?? '0');
    _minStockController = TextEditingController(text: material?.minStock.toString() ?? '0');
    _costController = TextEditingController(text: material?.unitCost.toString() ?? '0');
    _skuController = TextEditingController(text: material?.sku ?? '');
    _notesController = TextEditingController(text: material?.notes ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _categoryController.dispose();
    _unitController.dispose();
    _stockController.dispose();
    _minStockController.dispose();
    _costController.dispose();
    _skuController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<InventoryProvider>();
    final now = DateTime.now();
    final material = MaterialItem(
      id: widget.material?.id ?? _uuid.v4(),
      name: _nameController.text.trim(),
      category: _categoryController.text.trim().isEmpty ? null : _categoryController.text.trim(),
      unit: _unitController.text.trim(),
      currentStock: double.tryParse(_stockController.text) ?? 0,
      minStock: double.tryParse(_minStockController.text) ?? 0,
      unitCost: double.tryParse(_costController.text) ?? 0,
      sku: _skuController.text.trim().isEmpty ? null : _skuController.text.trim(),
      notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
      createdAt: widget.material?.createdAt ?? now,
      updatedAt: now,
    );

    if (_isEditing) {
      await provider.updateMaterial(material);
    } else {
      await provider.addMaterial(material);
    }

    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Editar material' : 'Nuevo material')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Nombre'),
              validator: (value) => (value == null || value.trim().isEmpty) ? 'Ingresa un nombre' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _categoryController,
              decoration: const InputDecoration(labelText: 'Categoría'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _unitController,
              decoration: const InputDecoration(labelText: 'Unidad de medida (metro, unidad, etc.)'),
              validator: (value) => (value == null || value.trim().isEmpty) ? 'Ingresa una unidad' : null,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _stockController,
                    decoration: const InputDecoration(labelText: 'Stock actual'),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _minStockController,
                    decoration: const InputDecoration(labelText: 'Stock mínimo'),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _costController,
              decoration: const InputDecoration(labelText: 'Costo unitario'),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _skuController,
              decoration: const InputDecoration(labelText: 'SKU / código (opcional)'),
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
