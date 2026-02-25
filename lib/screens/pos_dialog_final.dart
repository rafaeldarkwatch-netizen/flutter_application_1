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
  
  // Usando Set para performance O(1) na busca
  final Set<int> _removedIngredientIds = <int>{};
  final Set<int> _selectedAddOnIds = <int>{};

  @override
  void initState() {
    super.initState();
    // Carrega dependências após o build inicial
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<PosState>().loadIngredients();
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

  // --- Helpers de Lógica de Negócio ---
  
  bool get _isHamburger => 
      widget.product.category.toLowerCase().contains('hamburguer') || 
      widget.product.category.toLowerCase().contains('hambúrguer');

  bool get _isStuffedPotato => 
      widget.product.category.toLowerCase().contains('batata recheada');

  @override
  Widget build(BuildContext context) {
    final product = widget.product;

    return AlertDialog(
      title: Row(
        children: [
          Expanded(child: Text(product.name)),
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.pop(context),
          )
        ],
      ),
      content: SizedBox(
        width: 500, // Largura um pouco maior para desktop
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Seção de Quantidade
              _buildQuantitySection(),
              const Divider(height: 30),

              // 2. Seção Ponto da Carne (Condicional)
              if (_isHamburger) ...[
                _buildMeatPointSection(),
                const Divider(height: 30),
              ],

              // 3. Seção Ingredientes (Remover)
              if (product.ingredients.isNotEmpty) ...[
                _buildIngredientsSection(product),
                const SizedBox(height: 20),
              ],

              // 4. Seção Adicionais (Adicionar)
              _buildAddOnsSection(),
              
              const SizedBox(height: 20),

              // 5. Observações
              TextField(
                controller: _notesCtrl,
                decoration: const InputDecoration(
                  labelText: 'Observações Gerais',
                  hintText: 'Ex: Sem sal, cortar ao meio...',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.edit_note),
                ),
                maxLines: 2,
              ),
            ],
          ),
        ),
      ),
      actions: [
        OutlinedButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton.icon(
          onPressed: _addToCart,
          icon: const Icon(Icons.add_shopping_cart),
          label: const Text('ADICIONAR AO PEDIDO'),
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
          ),
        ),
      ],
    );
  }

  // --- Widgets Modulares ---

  Widget _buildQuantitySection() {
    return Row(
      children: [
        const Text('Quantidade:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(width: 15),
        SizedBox(
          width: 100,
          child: TextField(
            controller: _qtyCtrl,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            decoration: const InputDecoration(
              contentPadding: EdgeInsets.symmetric(horizontal: 10),
              border: OutlineInputBorder(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMeatPointSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.local_fire_department, color: Colors.red, size: 20),
            const SizedBox(width: 8),
            Text(
              'PONTO DA CARNE (OBRIGATÓRIO)*',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: _meatPoint == null ? Colors.red : Colors.black87,
                fontSize: 16,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          children: ['Mal passado', 'Ao ponto', 'Bem passado'].map((point) {
            final isSelected = _meatPoint == point;
            return ChoiceChip(
              label: Text(point),
              selected: isSelected,
              selectedColor: Colors.black,
              checkmarkColor: Colors.white,
              labelStyle: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
              onSelected: (selected) {
                setState(() => _meatPoint = selected ? point : null);
              },
            );
          }).toList(),
        ),
        if (_meatPoint == null)
          Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Text(
              'Selecione uma opção para continuar',
              style: TextStyle(color: Colors.red.shade300, fontSize: 12),
            ),
          ),
      ],
    );
  }

  Widget _buildIngredientsSection(Product product) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Ingredientes (Desmarque para remover):', 
            style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Container(
          height: 150,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(8),
          ),
          child: ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: product.ingredients.length,
            itemBuilder: (context, index) {
              final ingredient = product.ingredients[index];
              // Lógica: Se NÃO está na lista de removidos, está "checkado"
              final isKept = !_removedIngredientIds.contains(ingredient.id);

              return CheckboxListTile(
                title: Text(ingredient.name),
                subtitle: Text(_isStuffedPotato 
                    ? 'Incluso (sem custo adicional)' 
                    : 'Item padrão', 
                    style: const TextStyle(fontSize: 12, color: Colors.grey)),
                value: isKept,
                activeColor: Colors.green,
                checkColor: Colors.white,
                onChanged: (value) {
                  setState(() {
                    if (value == true) {
                      _removedIngredientIds.remove(ingredient.id); // Mantém
                    } else {
                      _removedIngredientIds.add(ingredient.id); // Remove
                    }
                  });
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildAddOnsSection() {
    return Consumer<PosState>(
      builder: (context, state, child) {
        if (state.addOns.isEmpty) return const SizedBox();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Adicionais:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Container(
              constraints: const BoxConstraints(maxHeight: 200), // Altura máxima dinâmica
              decoration: BoxDecoration(
                border: Border.all(color: Colors.green.shade200),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Scrollbar(
                thumbVisibility: true,
                child: ListView.separated(
                  shrinkWrap: true,
                  padding: const EdgeInsets.all(4),
                  itemCount: state.addOns.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final addOn = state.addOns[index];
                    final isSelected = _selectedAddOnIds.contains(addOn.id);
                    
                    // LÓGICA DA BATATA RECHEADA:
                    // Se for batata, mostra "Grátis". Se não, mostra preço.
                    final priceText = _isStuffedPotato 
                        ? 'Incluso (Sem custo extra)' 
                        : 'R\$ ${addOn.price.toStringAsFixed(2)}';
                    
                    final priceStyle = _isStuffedPotato
                        ? const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)
                        : const TextStyle(color: Colors.white, fontWeight: FontWeight.bold);

                    return CheckboxListTile(
                      title: Text(addOn.name),
                      subtitle: Text(priceText, style: priceStyle),
                      value: isSelected,
                      activeColor: Colors.green,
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
              ),
            ),
          ],
        );
      },
    );
  }

  // --- Actions ---

  void _addToCart() {
    final qty = int.tryParse(_qtyCtrl.text) ?? 0;
    
    // Validação Básica
    if (qty <= 0) {
      _showError('Quantidade inválida');
      return;
    }

    // Validação Hambúrguer
    if (_isHamburger && _meatPoint == null) {
      _showError('Por favor, escolha o ponto da carne.');
      return;
    }

    // Nota sobre a Batata:
    // A lógica visual já mostra "Grátis". 
    // Certifique-se que o método `addToCart` do PosState trate o preço 0 
    // se o produto for categoria 'Batata Recheada' ou passe o preço zerado.
    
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

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
