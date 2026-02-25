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
        width: 500,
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

              // 3. Adicionais
              _buildAddOnsSection(),
              
              const SizedBox(height: 20),

              // 4. Observações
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
            const Icon(Icons.local_fire_department, color: Colors.red, size: 24),
            const SizedBox(width: 8),
            Text(
              'PONTO DA CARNE (OBRIGATÓRIO)*',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: _meatPoint == null ? Colors.red : Colors.black87,
                fontSize: 18,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.red[50],
            border: Border.all(color: Colors.red[200]!),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Selecione obrigatoriamente:',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: Colors.red,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 12,
                children: ['Mal passado', 'Ao ponto', 'Bem passado'].map((point) {
                  final isSelected = _meatPoint == point;
                  return ChoiceChip(
                    label: Text(
                      point,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    selected: isSelected,
                    selectedColor: Colors.black,
                    checkmarkColor: Colors.red,
                    labelStyle: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                    onSelected: (selected) {
                      setState(() => _meatPoint = selected ? point : null);
                    },
                  );
                }).toList(),
              ),
              if (_meatPoint == null)
                Container(
                  margin: const EdgeInsets.only(top: 12),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.red[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '⚠ É OBRIGATÓRIO escolher o ponto da carne',
                    style: TextStyle(
                      color: Colors.red[800],
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAddOnsSection() {
    return Consumer<PosState>(
      builder: (context, state, child) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Adicionais:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Container(
              height: 150,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.green[200]!),
                borderRadius: BorderRadius.circular(8),
              ),
              child: state.addOns.isEmpty
                  ? const Center(
                      child: Text('Nenhum adicional cadastrado\nVá em Admin → Adicionais para cadastrar'),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(8),
                      itemCount: state.addOns.length,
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
                    );
                  },
                    ),
            ),
          ],
        );
      },
    );
  }

  void _addToCart() {
    final qty = int.tryParse(_qtyCtrl.text) ?? 0;
    
    // Validação Básica
    if (qty <= 0) {
      _showError('Quantidade inválida');
      return;
    }

    // VALIDAÇÃO OBRIGATÓRIA - PONTO DA CARNE PARA HAMBÚRGUER
    if (_isHamburger) {
      if (_meatPoint == null) {
        _showError('⚠ OBRIGATÓRIO: Escolha o ponto da carne para continuar');
        return;
      }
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
