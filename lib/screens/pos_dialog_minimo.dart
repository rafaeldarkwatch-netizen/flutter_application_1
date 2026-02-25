import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../state/pos_state.dart';

class AddToCartDialog extends StatefulWidget {
  final Product product;

  const AddToCartDialog({required this.product, super.key});

  @override
  State<AddToCartDialog> createState() => _AddToCartDialogState();
}

class _AddToCartDialogState extends State<AddToCartDialog> {
  final _qtyCtrl = TextEditingController(text: '1');
  final _notesCtrl = TextEditingController();
  
  String? _meatPoint;
  final Set<int> _selectedAddOnIds = <int>{};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<PosState>().loadAddOns();
      }
    });
  }

  @override
  void dispose() {
    _qtyCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  bool get _isHamburger => 
      widget.product.category.toLowerCase().contains('hamburguer') || 
      widget.product.category.toLowerCase().contains('hambúrguer');

  bool get _isStuffedPotato => 
      widget.product.category.toLowerCase().contains('batata recheada');

  @override
  Widget build(BuildContext context) {
    final product = widget.product;

    return AlertDialog(
      title: Text(product.name),
      content: SizedBox(
        width: 400,
        height: 300,
        child: Column(
          children: [
            TextField(
              controller: _qtyCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Quantidade',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            
            if (_isHamburger) ...[
              const Text('Ponto da carne (obrigatório):'),
              const SizedBox(height: 5),
              Wrap(
                children: ['Mal passado', 'Ao ponto', 'Bem passado'].map((point) {
                  final isSelected = _meatPoint == point;
                  return ChoiceChip(
                    label: Text(point),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() => _meatPoint = selected ? point : null);
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 10),
            ],
            
            Consumer<PosState>(
              builder: (context, state, child) {
                return Column(
                  children: [
                    const Text('Adicionais:'),
                    const SizedBox(height: 5),
                    Container(
                      height: 100,
                      child: state.addOns.isEmpty
                          ? const Center(child: Text('Nenhum adicional'))
                          : ListView.builder(
                              shrinkWrap: true,
                              itemCount: state.addOns.length,
                              itemBuilder: (context, index) {
                                final addOn = state.addOns[index];
                                final isSelected = _selectedAddOnIds.contains(addOn.id);
                                
                                return CheckboxListTile(
                                  title: Text(addOn.name),
                                  subtitle: Text(_isStuffedPotato 
                                      ? 'Incluso' 
                                      : 'R\$ ${addOn.price.toStringAsFixed(2)}'),
                                  value: isSelected,
                                  onChanged: (value) {
                                    setState(() {
                                      if (value == true) {
                                        _selectedAddOnIds.add(addOn.id);
                                      } else {
                                        _selectedAddOnIds.remove(addOn.id);
                                      }
                                    });
                                  },
                                );
                              },
                            ),
                          ],
                    ],
                  ],
                );
              },
            ),
            
            TextField(
              controller: _notesCtrl,
              decoration: const InputDecoration(
                labelText: 'Observações',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: _addToCart,
          child: const Text('Adicionar'),
        ),
      ],
    );
  }

  void _addToCart() {
    final qty = int.tryParse(_qtyCtrl.text) ?? 0;
    
    if (qty <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Quantidade inválida')),
      );
      return;
    }

    if (_isHamburger && _meatPoint == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecione o ponto da carne')),
      );
      return;
    }

    context.read<PosState>().addToCart(
      product: widget.product,
      quantity: qty,
      meatPoint: _meatPoint,
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      removedIngredientIds: {},
      selectedAddOnIds: _selectedAddOnIds,
    );

    Navigator.pop(context);
  }
}
