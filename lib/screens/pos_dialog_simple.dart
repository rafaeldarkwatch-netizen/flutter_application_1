import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../state/pos_state.dart';

class AddToCartSimpleDialog extends StatefulWidget {
  final Product product;

  const AddToCartSimpleDialog({required this.product, super.key});

  @override
  State<AddToCartSimpleDialog> createState() => _AddToCartSimpleDialogState();
}

class _AddToCartSimpleDialogState extends State<AddToCartSimpleDialog> {
  final _qtyCtrl = TextEditingController(text: '1');
  final _notesCtrl = TextEditingController();
  String? _meatPoint;
  final Set<int> _removedIngredientIds = <int>{};
  final Set<int> _selectedAddOnIds = <int>{};

  @override
  void initState() {
    super.initState();
    // Carregar ingredientes e adicionais quando o diálogo abrir
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PosState>().loadIngredients();
      context.read<PosState>().loadAddOns();
    });
  }

  bool _isHamburger(String category) {
    final c = category.toLowerCase();
    return c.contains('hamburguer');
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final isHamburger = _isHamburger(product.category);

    return AlertDialog(
      title: Text(product.name),
      content: SizedBox(
        width: 450,
        height: 500,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Quantidade
              TextField(
                controller: _qtyCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Quantidade',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),

              // Ponto da carne (apenas hambúrguer)
              if (isHamburger) ...[
                const Text('Ponto da carne (obrigatório):'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: ['Mal passado', 'Ao ponto', 'Bem passado'].map((p) {
                    return ChoiceChip(
                      label: Text(p),
                      selected: _meatPoint == p,
                      onSelected: (v) => setState(() => _meatPoint = v ? p : null),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
              ],

              // Ingredientes para remover
              if (product.ingredients.isNotEmpty) ...[
                const Text(
                  'Ingredientes (remover se desejar):',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Container(
                  height: 150,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.red),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: product.ingredients.length,
                    itemBuilder: (context, index) {
                      final ingredient = product.ingredients[index];
                      final isKept = !_removedIngredientIds.contains(ingredient.id);
                      
                      return CheckboxListTile(
                        title: Text(ingredient.name),
                        subtitle: const Text('Ingrediente base'),
                        value: isKept,
                        onChanged: (value) {
                          setState(() {
                            if (value == true) {
                              _removedIngredientIds.remove(ingredient.id);
                            } else {
                              _removedIngredientIds.add(ingredient.id);
                            }
                          });
                        },
                        activeColor: Colors.red,
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
              ],

              // Adicionais
              Consumer<PosState>(
                builder: (context, state, child) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Adicionais:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        height: 150,
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.green),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: state.addOns.isEmpty
                            ? const Center(
                                child: Text('Nenhum adicional cadastrado'),
                              )
                            : ListView.builder(
                                padding: const EdgeInsets.all(8),
                                itemCount: state.addOns.length,
                                itemBuilder: (context, index) {
                                  final addOn = state.addOns[index];
                                  final isSelected = _selectedAddOnIds.contains(addOn.id);
                                  
                                  return CheckboxListTile(
                                    title: Text(addOn.name),
                                    subtitle: Text('R\$ ${addOn.price.toStringAsFixed(2)}'),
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
                                    activeColor: Colors.green,
                                  );
                                },
                              ),
                      ),
                    ],
                  );
                },
              ),

              // Observações
              const SizedBox(height: 12),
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
    final qty = int.tryParse(_qtyCtrl.text) ?? 1;
    if (qty <= 0) return;

    // Validar ponto da carne para hambúrguer
    if (_isHamburger(widget.product.category) && _meatPoint == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecione o ponto da carne'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    context.read<PosState>().addToCart(
      product: widget.product,
      quantity: qty,
      meatPoint: _meatPoint,
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      removedIngredientIds: _removedIngredientIds,
      selectedAddOnIds: _selectedAddOnIds,
    );

    Navigator.pop(context);
  }
}
