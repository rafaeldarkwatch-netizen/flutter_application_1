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
    return c.contains('batata');
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final isHamburger = _isHamburger(product.category);
    final isBatata = _isBatataRecheada(product.category);

    return AlertDialog(
      title: Text(product.name),
      content: SizedBox(
        width: 450,
        height: 550,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Nome do produto
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Produto:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                    Text(
                      product.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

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
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.orange[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.orange),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Ponto da carne:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.orange,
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
                            backgroundColor: Colors.orange[100],
                            selectedColor: Colors.orange,
                            labelStyle: const TextStyle(color: Colors.white),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],

              // Ingredientes que vai
              if (product.ingredients.isNotEmpty) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Ingredientes que vai:',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.red,
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Para batata recheada, não adiciona valor nos ingredientes
                      if (isBatata)
                        const Text(
                          '(Batata Recheada - ingredientes sem custo adicional)',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      const SizedBox(height: 8),
                      Container(
                        height: 120,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: Colors.grey[300]!),
                        ),
                        child: ListView.builder(
                          padding: const EdgeInsets.all(8),
                          itemCount: product.ingredients.length,
                          itemBuilder: (context, index) {
                            final ingredient = product.ingredients[index];
                            final isKept = !_removedIngredientIds.contains(ingredient.id);
                            
                            return CheckboxListTile(
                              title: Text(ingredient.name),
                              subtitle: isBatata 
                                ? const Text('Sem custo adicional')
                                : const Text('Ingrediente base'),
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
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],

              // Adicionar adicional
              Consumer<PosState>(
                builder: (context, state, child) {
                  return Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.green[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.green),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Adicionar adicional:',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          height: 120,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: Colors.grey[300]!),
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
                    ),
                  );
                },
              ),

              // Observações
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.purple[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.purple),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Observações:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.purple,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _notesCtrl,
                      decoration: const InputDecoration(
                        hintText: 'Anotações especiais...',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 2,
                    ),
                  ],
                ),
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
