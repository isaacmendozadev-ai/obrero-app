import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../../core/utils/currency_formatter.dart';
import '../../inventory/models/material_item.dart';
import '../../inventory/providers/inventory_provider.dart';
import '../models/product.dart';
import '../models/product_material.dart';
import '../providers/products_provider.dart';

/// Formulario para crear o editar un producto, incluyendo la receta de
/// materiales necesarios para fabricarlo.
class ProductFormScreen extends StatefulWidget {
  const ProductFormScreen({super.key, this.product});

  final Product? product;

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final Uuid _uuid = const Uuid();

  late final TextEditingController _nameController;
  late final TextEditingController _categoryController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _laborCostController;
  late final TextEditingController _marginController;

  final List<_RecipeRow> _recipe = [];
  bool get _isEditing => widget.product != null;
  bool _loadingRecipe = true;

  @override
  void initState() {
    super.initState();
    final product = widget.product;
    _nameController = TextEditingController(text: product?.name ?? '');
    _categoryController = TextEditingController(text: product?.category ?? '');
    _descriptionController = TextEditingController(text: product?.description ?? '');
    _laborCostController = TextEditingController(text: product?.laborCostDefault.toString() ?? '0');
    _marginController = TextEditingController(text: ((product?.marginDefault ?? 1.0) * 100).toString());

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await context.read<InventoryProvider>().loadMaterials();
      if (_isEditing) {
        final existing = await context.read<ProductsProvider>().getMaterialsForProduct(widget.product!.id);
        setState(() {
          _recipe.addAll(existing.map((e) => _RecipeRow(materialId: e.materialId, quantity: e.quantityRequired)));
          _loadingRecipe = false;
        });
      } else {
        setState(() => _loadingRecipe = false);
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _categoryController.dispose();
    _descriptionController.dispose();
    _laborCostController.dispose();
    _marginController.dispose();
    super.dispose();
  }

  void _addRecipeRow(List<MaterialItem> materials) {
    if (materials.isEmpty) return;
    setState(() {
      _recipe.add(_RecipeRow(materialId: materials.first.id, quantity: 1));
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<ProductsProvider>();
    final now = DateTime.now();
    final marginPercent = double.tryParse(_marginController.text) ?? 100;

    final product = Product(
      id: widget.product?.id ?? _uuid.v4(),
      name: _nameController.text.trim(),
      category: _categoryController.text.trim().isEmpty ? null : _categoryController.text.trim(),
      description: _descriptionController.text.trim().isEmpty ? null : _descriptionController.text.trim(),
      laborCostDefault: double.tryParse(_laborCostController.text) ?? 0,
      marginDefault: marginPercent / 100,
      createdAt: widget.product?.createdAt ?? now,
      updatedAt: now,
    );

    final recipe = _recipe
        .where((row) => row.materialId != null)
        .map((row) => ProductMaterial(
              id: _uuid.v4(),
              productId: product.id,
              materialId: row.materialId!,
              quantityRequired: row.quantity,
            ))
        .toList();

    if (_isEditing) {
      await provider.updateProduct(product, recipe);
    } else {
      await provider.addProduct(product, recipe);
    }

    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final materials = context.watch<InventoryProvider>().materials;

    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Editar producto' : 'Nuevo producto')),
      body: _loadingRecipe
          ? const Center(child: CircularProgressIndicator())
          : Form(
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
                    controller: _descriptionController,
                    decoration: const InputDecoration(labelText: 'Descripción'),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _laborCostController,
                          decoration: const InputDecoration(labelText: 'Mano de obra'),
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _marginController,
                          decoration: const InputDecoration(labelText: 'Margen (%)'),
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Materiales requeridos', style: Theme.of(context).textTheme.titleMedium),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline),
                        onPressed: () => _addRecipeRow(materials),
                      ),
                    ],
                  ),
                  if (_recipe.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Text('No se han agregado materiales a la receta.'),
                    ),
                  ..._recipe.asMap().entries.map((entry) {
                    final index = entry.key;
                    final row = entry.value;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: DropdownButtonFormField<String>(
                              value: row.materialId,
                              decoration: const InputDecoration(labelText: 'Material'),
                              items: materials
                                  .map((m) => DropdownMenuItem(value: m.id, child: Text(m.name)))
                                  .toList(),
                              onChanged: (value) => setState(() => row.materialId = value),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            flex: 2,
                            child: TextFormField(
                              initialValue: row.quantity.toString(),
                              decoration: const InputDecoration(labelText: 'Cantidad'),
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              onChanged: (value) => row.quantity = double.tryParse(value) ?? 0,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => setState(() => _recipe.removeAt(index)),
                          ),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 24),
                  FutureBuilder<double>(
                    future: _isEditing
                        ? context.read<ProductsProvider>().calculateMaterialsCost(widget.product!.id)
                        : Future<double>.value(0),
                    builder: (context, snapshot) {
                      final laborCost = double.tryParse(_laborCostController.text) ?? 0;
                      final margin = (double.tryParse(_marginController.text) ?? 100) / 100;
                      final materialsCost = snapshot.data ?? 0;
                      final price = Product.calculateSellingPrice(
                        materialsCost: materialsCost,
                        laborCost: laborCost,
                        margin: margin,
                      );
                      return Card(
                        color: Theme.of(context).colorScheme.primary.withOpacity(0.08),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            'Precio de venta sugerido: ${CurrencyFormatter.format(price)}',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                      );
                    },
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

class _RecipeRow {
  _RecipeRow({this.materialId, required this.quantity});
  String? materialId;
  double quantity;
}
