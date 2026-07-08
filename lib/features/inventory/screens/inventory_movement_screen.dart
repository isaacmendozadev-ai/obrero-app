import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/date_formatter.dart';
import '../models/inventory_movement.dart';
import '../models/material_item.dart';
import '../providers/inventory_provider.dart';

/// Pantalla para ver el historial de movimientos de un material y
/// registrar nuevas entradas, salidas o ajustes de stock.
class InventoryMovementScreen extends StatefulWidget {
  const InventoryMovementScreen({super.key, required this.material});

  final MaterialItem material;

  @override
  State<InventoryMovementScreen> createState() => _InventoryMovementScreenState();
}

class _InventoryMovementScreenState extends State<InventoryMovementScreen> {
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _reasonController = TextEditingController();
  InventoryMovementType _selectedType = InventoryMovementType.entrada;
  List<InventoryMovement> _movements = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadMovements();
  }

  Future<void> _loadMovements() async {
    final provider = context.read<InventoryProvider>();
    final movements = await provider.getMovementsForMaterial(widget.material.id);
    if (mounted) {
      setState(() {
        _movements = movements;
        _loading = false;
      });
    }
  }

  Future<void> _registerMovement() async {
    final quantity = double.tryParse(_quantityController.text);
    if (quantity == null || quantity <= 0) return;

    final provider = context.read<InventoryProvider>();
    await provider.registerMovement(
      materialId: widget.material.id,
      type: _selectedType,
      quantity: quantity,
      reason: _reasonController.text.trim().isEmpty ? null : _reasonController.text.trim(),
    );

    _quantityController.clear();
    _reasonController.clear();
    await _loadMovements();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Movimiento registrado')),
      );
    }
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.material.name)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Stock actual: ${widget.material.currentStock} ${widget.material.unit}'),
                    const SizedBox(height: 12),
                    SegmentedButton<InventoryMovementType>(
                      segments: const [
                        ButtonSegment(value: InventoryMovementType.entrada, label: Text('Entrada')),
                        ButtonSegment(value: InventoryMovementType.salida, label: Text('Salida')),
                        ButtonSegment(value: InventoryMovementType.ajuste, label: Text('Ajuste')),
                      ],
                      selected: {_selectedType},
                      onSelectionChanged: (selection) {
                        setState(() => _selectedType = selection.first);
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _quantityController,
                      decoration: InputDecoration(
                        labelText: _selectedType == InventoryMovementType.ajuste
                            ? 'Nuevo stock'
                            : 'Cantidad',
                      ),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _reasonController,
                      decoration: const InputDecoration(labelText: 'Motivo (opcional)'),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: _registerMovement,
                      child: const Text('Registrar movimiento'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _movements.isEmpty
                    ? const Center(child: Text('Sin movimientos registrados'))
                    : ListView.builder(
                        itemCount: _movements.length,
                        itemBuilder: (context, index) {
                          final movement = _movements[index];
                          return ListTile(
                            leading: Icon(_iconFor(movement.type)),
                            title: Text('${movement.type.value} · ${movement.quantity} ${widget.material.unit}'),
                            subtitle: Text(movement.reason ?? DateFormatter.dateTime(movement.date)),
                            trailing: Text(DateFormatter.short(movement.date)),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  IconData _iconFor(InventoryMovementType type) {
    switch (type) {
      case InventoryMovementType.entrada:
        return Icons.arrow_downward;
      case InventoryMovementType.salida:
        return Icons.arrow_upward;
      case InventoryMovementType.ajuste:
        return Icons.tune;
    }
  }
}
