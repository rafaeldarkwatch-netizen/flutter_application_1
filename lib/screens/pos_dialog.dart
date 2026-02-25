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

  bool _isBatataRecheada(String category) {
    final c = category.toLowerCase();
    return c.contains('batata recheada');
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final isHamburger = _isHamburger(product.category);
    final isBatata = _isBatataRecheada(product.category);

    return Dialog(
      child: Container(
        width: 500,
        height: 600,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.grey[900],
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Expanded(
                  child: Text(
                    product.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close, color: Colors.white),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Quantidade
            TextField(
              controller: _qtyCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Quantidade',
                labelStyle: TextStyle(color: Colors.white),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.white),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.blue),
                ),
              ),
              style: const TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 16),

            // Ponto da carne (apenas hambúrguer)
            if (isHamburger) ...[
              const Text(
                'Ponto da carne (obrigatório):',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: ['Mal passado', 'Ao ponto', 'Bem passado'].map((p) {
                  return ChoiceChip(
                    label: Text(p),
                    selected: _meatPoint == p,
                    onSelected: (v) => setState(() => _meatPoint = v ? p : null),
                    backgroundColor: Colors.grey[700],
                    selectedColor: Colors.blue,
                    labelStyle: const TextStyle(color: Colors.white),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
            ],

            // Ingredientes para remover
            if (product.ingredients.isNotEmpty) ...[
              const Text(
                'Ingredientes (remover se desejar):',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.red),
                    borderRadius: BorderRadius.circular(8),
                    color: Colors.grey[800],
                  ),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: product.ingredients.length,
                    itemBuilder: (context, index) {
                      final ingredient = product.ingredients[index];
                      final isKept = !_removedIngredientIds.contains(ingredient.id);
                      
                      return CheckboxListTile(
                        title: Text(
                          ingredient.name,
                          style: const TextStyle(color: Colors.white),
                        ),
                        subtitle: Text(
                          'Ingrediente base',
                          style: TextStyle(
                            color: Colors.grey[300],
                            fontSize: 12,
                          ),
                        ),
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
                        checkColor: Colors.white,
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Adicionais
            Consumer<PosState>(
              builder: (context, state, child) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Adicionais:',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.green),
                          borderRadius: BorderRadius.circular(8),
                          color: Colors.grey[800],
                        ),
                        child: state.addOns.isEmpty
                            ? const Center(
                                child: Text(
                                  'Nenhum adicional cadastrado\nVá em Admin → Adicionais para cadastrar',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: Colors.grey),
                                ),
                              )
                            : ListView.builder(
                                padding: const EdgeInsets.all(8),
                                itemCount: state.addOns.length,
                                itemBuilder: (context, index) {
                                  final addOn = state.addOns[index];
                                  final isSelected = _selectedAddOnIds.contains(addOn.id);
                                  
                                  return CheckboxListTile(
                                    title: Text(
                                      addOn.name,
                                      style: const TextStyle(color: Colors.white),
                                    ),
                                    subtitle: Text(
                                      'R\$ ${addOn.price.toStringAsFixed(2)}',
                                      style: TextStyle(
                                        color: Colors.green[300],
                                        fontSize: 12,
                                      ),
                                    ),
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
                                    checkColor: Colors.white,
                                  );
                                },
                              ),
                      ),
                    ),
                  ],
                );
              },
            ),

            // Observações
            const SizedBox(height: 16),
            TextField(
              controller: _notesCtrl,
              decoration: const InputDecoration(
                labelText: 'Observações',
                labelStyle: TextStyle(color: Colors.white),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.white),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.blue),
                ),
              ),
              style: const TextStyle(color: Colors.white),
              maxLines: 2,
            ),
            const SizedBox(height: 16),

            // Botões
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey[600],
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Cancelar'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _addToCart,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Adicionar'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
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

    // Obter ingredientes selecionados para remoção
    final selectedIngredientsList = _removedIngredientIds.map((id) {
      final ingredient = widget.product.ingredients.firstWhere((i) => i.id == id);
      return ingredient;
    }).toList();

    // Obter adicionais selecionados
    final selectedAddOnsList = _selectedAddOnIds.map((id) {
      final addOn = context.read<PosState>().addOns.firstWhere((a) => a.id == id);
      return addOn;
    }).toList();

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
