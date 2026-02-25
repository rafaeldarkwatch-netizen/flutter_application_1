import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../state/pos_state.dart';
import '../services/printer_service.dart';
import '../services/receipt_printer.dart';
import '../widgets/printer_selector_dialog.dart';
import 'pos_dialog_final.dart';
import 'admin.dart';

class ShellScreen extends StatefulWidget {
  const ShellScreen({super.key});

  @override
  State<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends State<ShellScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final destinations = <NavigationRailDestination>[
      const NavigationRailDestination(icon: Icon(Icons.point_of_sale), label: Text('PDV')),
      const NavigationRailDestination(icon: Icon(Icons.inventory_2_outlined), label: Text('Admin')),
    ];

    final pages = <Widget>[
      const PosScreen(),
      AdminScreen(),
    ];

    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: _index,
            destinations: destinations,
            onDestinationSelected: (i) => setState(() => _index = i),
            trailing: Expanded(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.refresh),
                        onPressed: () async {
                          final state = context.read<PosState>();
                          await state.loadProducts();
                        },
                        tooltip: 'Atualizar produtos',
                      ),
                      IconButton(
                        icon: const Icon(Icons.print),
                        onPressed: () async {
                          final success = await PrinterService.testPrint(null);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(success ? 'Teste de impressão realizado com sucesso!' : 'Falha no teste de impressão'),
                                backgroundColor: success ? Colors.green : Colors.red,
                              ),
                            );
                          }
                        },
                        tooltip: 'Testar impressão',
                      ),
                      IconButton(
                        icon: const Icon(Icons.logout),
                        onPressed: () async {
                          await context.read<PosState>().logout();
                        },
                        tooltip: 'Sair',
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const VerticalDivider(width: 1),
          Expanded(
            child: IndexedStack(
              index: _index,
              children: [
                pages[0],
                pages[1],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class PosScreen extends StatefulWidget {
  const PosScreen({super.key});

  @override
  State<PosScreen> createState() => _PosScreenState();
}

class _PosScreenState extends State<PosScreen> with TickerProviderStateMixin {
  String _selectedCategory = 'Todos';

  @override
  Widget build(BuildContext context) {
    return Consumer<PosState>(
      builder: (context, state, child) {
        final currency = NumberFormat.simpleCurrency(locale: 'pt_BR');

        if (!state.hasLoadedOnce) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            context.read<PosState>().loadProducts();
          });
        }

        // Obter categorias únicas dos produtos
        final products = state.products;
        final categories = ['Todos', ...{for (var p in products) p.category}.toList()];

        return Scaffold(
          backgroundColor: const Color(0xFFF5F5F5),
          appBar: AppBar(
            title: const Text('PDV', style: TextStyle(fontWeight: FontWeight.bold)),
            backgroundColor: const Color(0xFFD32F2F),
            foregroundColor: Colors.white,
            elevation: 2,
            actions: [
              IconButton(
                onPressed: () => _showPrinterSelector(context),
                icon: const Icon(Icons.print),
                tooltip: 'Selecionar Impressora',
              ),
              IconButton(
                onPressed: state.loadingProducts ? null : state.loadProducts,
                icon: const Icon(Icons.refresh),
                tooltip: 'Atualizar produtos',
              ),
            ],
          ),
          body: Row(
            children: [
              Expanded(
                flex: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      // Abas de Categorias
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.category_outlined, color: Color(0xFFD32F2F)),
                                const SizedBox(width: 8),
                                const Text(
                                  'Categorias',
                                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                                ),
                                const Spacer(),
                                // Indicador de produtos filtrados
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFD32F2F).withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    _selectedCategory == 'Todos' 
                                        ? '${products.length} produtos'
                                        : '${products.where((p) => p.category == _selectedCategory).length} produtos',
                                    style: const TextStyle(
                                      color: Color(0xFFD32F2F),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                if (state.productsError != null)
                                  Flexible(
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: Colors.red.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        state.productsError!,
                                        style: const TextStyle(color: Colors.red, fontSize: 11),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            // Abas de categorias
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: categories.map((category) {
                                  final isSelected = _selectedCategory == category;
                                  return Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: FilterChip(
                                      label: Text(category),
                                      selected: isSelected,
                                      onSelected: (selected) {
                                        setState(() {
                                          _selectedCategory = category;
                                        });
                                      },
                                      backgroundColor: Colors.grey[200],
                                      selectedColor: const Color(0xFFD32F2F),
                                      labelStyle: TextStyle(
                                        color: isSelected ? Colors.white : Colors.black87,
                                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                      ),
                                      checkmarkColor: Colors.white,
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: StreamBuilder<List<Product>>(
                          stream: state.productsStream,
                          builder: (context, snapshot) {
                            if (snapshot.connectionState == ConnectionState.waiting) {
                              return const Center(child: CircularProgressIndicator());
                            }
                            
                            if (snapshot.hasError) {
                              return Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.error, color: Colors.red[400], size: 48),
                                    const SizedBox(height: 16),
                                    Text(
                                      'Erro ao carregar produtos',
                                      style: TextStyle(color: Colors.red[400]),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      snapshot.error.toString(),
                                      style: TextStyle(color: Colors.red[300], fontSize: 12),
                                      textAlign: TextAlign.center,
                                    ),
                                    const SizedBox(height: 16),
                                    ElevatedButton(
                                      onPressed: () => state.loadProducts(),
                                      child: const Text('Tentar novamente'),
                                    ),
                                  ],
                                ),
                              );
                            }
                            
                            final products = snapshot.data ?? [];
                            
                            // Aplicar filtro de categoria
                            final displayProducts = _selectedCategory == 'Todos' 
                                ? products 
                                : products.where((p) => p.category == _selectedCategory).toList();
                            
                            if (displayProducts.isEmpty) {
                              return Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.inventory_2_outlined, size: 64, color: Colors.grey),
                                    const SizedBox(height: 16),
                                    Text(
                                      _selectedCategory == 'Todos' 
                                          ? 'Nenhum produto cadastrado'
                                          : 'Nenhum produto em "${_selectedCategory}"',
                                      style: const TextStyle(color: Colors.grey, fontSize: 16),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Vá em Admin para cadastrar produtos',
                                      style: TextStyle(color: Colors.grey, fontSize: 12),
                                    ),
                                  ],
                                ),
                              );
                            }
                            
                            return GridView.builder(
                              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 4,
                                childAspectRatio: 0.78,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                              ),
                              itemCount: displayProducts.length,
                              itemBuilder: (context, i) {
                                final p = displayProducts[i];
                                return Card(
                                  elevation: 4,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  color: Colors.grey[850],
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(12),
                                    onTap: () => _addToCart(context, p),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          flex: 3,
                                          child: Container(
                                            width: double.infinity,
                                            decoration: BoxDecoration(
                                              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                                              color: Colors.grey[700],
                                            ),
                                            child: p.imageUrl != null
                                                ? Image.network(
                                                    p.imageUrl!,
                                                    fit: BoxFit.cover,
                                                    errorBuilder: (_, __, ___) => const Icon(
                                                      Icons.fastfood,
                                                      size: 40,
                                                      color: Colors.grey,
                                                    ),
                                                  )
                                                : const Icon(
                                                    Icons.fastfood,
                                                    size: 40,
                                                    color: Colors.grey,
                                                  ),
                                          ),
                                        ),
                                        Expanded(
                                          flex: 2,
                                          child: Padding(
                                            padding: const EdgeInsets.all(8),
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              children: [
                                                Flexible(
                                                  child: Text(
                                                    p.name,
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                      fontWeight: FontWeight.bold,
                                                      fontSize: 12,
                                                    ),
                                                    maxLines: 2,
                                                    overflow: TextOverflow.ellipsis,
                                                  ),
                                                ),
                                                Text(
                                                  'R\$ ${p.price.toStringAsFixed(2)}',
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 14,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                flex: 1,
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 10,
                        offset: Offset(-2, 0),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: const BoxDecoration(
                          color: Color(0xFFD32F2F),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.shopping_cart_outlined, color: Colors.white, size: 20),
                            const SizedBox(width: 8),
                            const Text(
                              'Carrinho',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '${state.cart.length}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: state.cart.isEmpty
                            ? const Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.shopping_cart_outlined, size: 48, color: Colors.grey),
                                    SizedBox(height: 8),
                                    Text('Carrinho vazio', style: TextStyle(color: Colors.grey)),
                                  ],
                                ),
                              )
                            : ListView.builder(
                                padding: const EdgeInsets.all(12),
                                itemCount: state.cart.length,
                                itemBuilder: (context, i) {
                                  final item = state.cart[i];
                                  return Card(
                                    elevation: 2,
                                    margin: const EdgeInsets.only(bottom: 8),
                                    child: ListTile(
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                      title: Text(
                                        '${item.quantity}x ${item.product.name}',
                                        style: const TextStyle(fontWeight: FontWeight.w600),
                                      ),
                                      subtitle: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          if (item.meatPoint != null)
                                            Text('Ponto: ${item.meatPoint}', style: const TextStyle(fontSize: 12)),
                                          
                                          // Ingredientes removidos (sempre mostrar quando houver)
                                          ...(() {
                                            if (item.product.ingredients.isEmpty) return <Widget>[];

                                            final selectedIds = item.selectedIngredients.map((e) => e.id).toSet();
                                            final removedIngredients = item.product.ingredients
                                                .where((ing) => !selectedIds.contains(ing.id))
                                                .toList();
                                            if (removedIngredients.isEmpty) return <Widget>[];

                                            return [
                                              Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  const Text('Removidos:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.red)),
                                                  ...removedIngredients
                                                      .map((ing) => Text(
                                                            '• ${ing.name} (removido)',
                                                            style: const TextStyle(fontSize: 11, color: Colors.red),
                                                          ))
                                                      .toList(),
                                                ],
                                              ),
                                            ];
                                          })(),
                                          
                                          // Adicionais
                                          if (item.selectedAddOns.isNotEmpty)
                                            Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                const Text('Adicionais:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.green)),
                                                ...item.selectedAddOns.map((add) => 
                                                  Text(
                                                    '• ${add.name} (+R\$ ${add.price.toStringAsFixed(2)})',
                                                    style: const TextStyle(fontSize: 11, color: Colors.green),
                                                  )
                                                ).toList(),
                                              ],
                                            ),
                                          
                                          if (item.notes != null && item.notes!.trim().isNotEmpty)
                                            Text(item.notes!, style: const TextStyle(fontSize: 12)),
                                        ],
                                      ),
                                      trailing: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        crossAxisAlignment: CrossAxisAlignment.end,
                                        children: [
                                          Text(
                                            'R\$ ${item.total.toStringAsFixed(2)}',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFFD32F2F),
                                            ),
                                          ),
                                          IconButton(
                                            tooltip: 'Remover',
                                            onPressed: () => state.removeFromCartAt(i),
                                            icon: const Icon(Icons.delete_outline, size: 20),
                                            visualDensity: VisualDensity.compact,
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.grey[50],
                          border: Border(top: BorderSide(color: Colors.grey[200]!)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Total',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  currency.format(state.cartTotal),
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFFD32F2F),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              height: 48,
                              child: ElevatedButton.icon(
                                onPressed: state.cart.isEmpty
                                    ? null
                                    : () async {
                                        final order = await _openCheckout(context);
                                        if (order == null) return;

                                        if (!context.mounted) return;
                                        final posState = context.read<PosState>();

                                        int? orderId;
                                        try {
                                          orderId = await posState.createOrder(order);
                                        } catch (e) {
                                          if (!context.mounted) return;
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(content: Text('Não foi possível salvar no Supabase: $e')),
                                          );
                                        }

                                        if (!context.mounted) return;

                                        final orderToPrint = OrderDraft(
                                          orderId: orderId,
                                          createdAt: order.createdAt,
                                          type: order.type,
                                          customerName: order.customerName,
                                          address: order.address,
                                          paymentMethod: order.paymentMethod,
                                          items: order.items,
                                        );

                                        try {
                                          // Imprimir via PDF direto na impressora (estilo iFood)
                                          print('🖨️ Iniciando impressão PDF estilo iFood...');
                                          final success = await ReceiptPrinter.printOrder(orderToPrint);
                                          
                                          if (success) {
                                            print('✅ Impressão realizada com sucesso!');
                                            if (context.mounted) {
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                SnackBar(
                                                  content: Text(orderId != null 
                                                      ? 'Comanda impressa! Pedido #$orderId salvo.'
                                                      : 'Comanda impressa! (Erro ao salvar pedido)'),
                                                  backgroundColor: orderId != null ? Colors.green : Colors.orange,
                                                ),
                                              );
                                            }
                                          } else {
                                            print('❌ Falha na impressão');
                                            if (context.mounted) {
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                const SnackBar(
                                                  content: Text('Falha ao imprimir comanda'),
                                                  backgroundColor: Colors.red,
                                                ),
                                              );
                                            }
                                          }
                                          
                                          // Limpar carrinho após impressão
                                          if (context.mounted) context.read<PosState>().clearCart();
                                        } catch (e) {
                                          print('❌ Erro na impressão: $e');
                                          if (context.mounted) {
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              SnackBar(content: Text('Erro ao imprimir: $e')),
                                            );
                                          }
                                        }
                                      },
                                icon: const Icon(Icons.print),
                                label: const Text('Finalizar e Imprimir'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFD32F2F),
                                  foregroundColor: Colors.white,
                                  elevation: 4,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _openAddToCart(BuildContext context, Product product) async {
    showDialog(
      context: context,
      builder: (ctx) => AddToCartDialog(product: product),
    );
  }

  void _addToCart(BuildContext context, Product product) {
    _openAddToCart(context, product);
  }

  Future<OrderDraft?> _openCheckout(BuildContext context) async {
    return showDialog<OrderDraft>(
      context: context,
      builder: (ctx) => _CheckoutDialog(),
    );
  }

  Future<void> _showPrinterSelector(BuildContext context) async {
    showDialog(
      context: context,
      builder: (ctx) => const PrinterSelectorDialog(),
    );
  }

}

class _AddToCartDialog extends StatefulWidget {
  final Product product;

  const _AddToCartDialog({required this.product});

  @override
  State<_AddToCartDialog> createState() => _AddToCartDialogState();
}

class _AddToCartDialogState extends State<_AddToCartDialog> {
  final _qtyCtrl = TextEditingController(text: '1');
  final _notesCtrl = TextEditingController();
  String? _meatPoint;
  final Set<int> _removedIngredientIds = <int>{};
  final Set<int> _addedIngredientIds = <int>{};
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

  bool _isHamburger(String category) {
    final c = _norm(category);
    return c.contains('hamburguer');
  }

  bool _isBatataRecheada(String category) {
    final c = _norm(category);
    return c.contains('batata recheada');
  }

  String _norm(String s) {
    var t = s.toLowerCase();
    const from = 'áàâãäéèêëíìîïóòôõöúùûüç';
    const to = 'aaaaaeeeeiiiiooooouuuuc';
    for (var i = 0; i < from.length; i++) {
      t = t.replaceAll(from[i], to[i]);
    }
    return t;
  }

  bool _shouldShowIngredientAdditions(String category) {
    return _isBatataRecheada(category);
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final isHamburger = _isHamburger(product.category);
    final isBatata = _isBatataRecheada(product.category);

    return AlertDialog(
      title: Text(product.name),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: _qtyCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Quantidade', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              if (isHamburger) ...[
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Ponto da carne (obrigatório):', style: TextStyle(fontWeight: FontWeight.w600)),
                ),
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
              Consumer<PosState>(
                builder: (context, state, child) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Seção de Ingredientes para Remover
                      if (product.ingredients.isNotEmpty) ...[
                        const Text(
                          'Ingredientes (remover se desejar):',
                          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.red),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            children: product.ingredients.map((ingredient) {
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
                            }).toList(),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                      
                      // Ingredientes para adicionar (somente Batata Recheada)
                      if (_shouldShowIngredientAdditions(product.category)) ...[
                        const Text(
                          'Ingredientes (adicionar se desejar):',
                          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          height: 200,
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.orange),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: state.ingredients.isEmpty
                              ? const Center(
                                  child: Text(
                                    'Nenhum ingrediente cadastrado\nVá em Admin → Ingredientes para cadastrar',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(color: Colors.grey),
                                  ),
                                )
                              : ListView.builder(
                                  padding: const EdgeInsets.all(8),
                                  itemCount: state.ingredients.length,
                                  itemBuilder: (context, index) {
                                    final ingredient = state.ingredients[index];

                                    // Não oferecer o que já é ingrediente do produto
                                    if (product.ingredients.any((pIng) => pIng.id == ingredient.id)) {
                                      return const SizedBox.shrink();
                                    }

                                    final isSelected = _addedIngredientIds.contains(ingredient.id);
                                    return CheckboxListTile(
                                      title: Text(
                                        ingredient.name,
                                        style: const TextStyle(color: Colors.white),
                                      ),
                                      subtitle: Text(
                                        'Sem custo',
                                        style: TextStyle(
                                          color: Colors.grey[300],
                                          fontSize: 12,
                                        ),
                                      ),
                                      value: isSelected,
                                      onChanged: (value) {
                                        setState(() {
                                          if (value == true) {
                                            _addedIngredientIds.add(ingredient.id);
                                          } else {
                                            _addedIngredientIds.remove(ingredient.id);
                                          }
                                        });
                                      },
                                      activeColor: Colors.orange,
                                      checkColor: Colors.white,
                                    );
                                  },
                                ),
                        ),
                        const SizedBox(height: 16),
                      ],

                      // Adicionais (sempre com valor)
                      const Text(
                        'Adicionais (selecionar se desejar):',
                        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        height: 200,
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.green),
                          borderRadius: BorderRadius.circular(8),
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
                                        color: Colors.grey[300],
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
                    ],
                  );
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _notesCtrl,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'Observações',
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              if (isBatata)
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Regra: Batata Recheada NÃO altera o preço. O total será sempre o valor base do produto.',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
        ElevatedButton(
          onPressed: () {
            final state = context.read<PosState>();
            final qty = int.tryParse(_qtyCtrl.text.trim()) ?? 0;
            if (qty <= 0) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Quantidade inválida.')));
              return;
            }
            if (isHamburger && _meatPoint == null) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Selecione o ponto da carne.')));
              return;
            }

            // Ingredientes finais do item: base do produto menos os removidos, + (somente batata) os adicionados
            final selectedIngredientsList = <Ingredient>[];
            for (final baseIng in product.ingredients) {
              if (!_removedIngredientIds.contains(baseIng.id)) {
                selectedIngredientsList.add(baseIng);
              }
            }

            if (_shouldShowIngredientAdditions(product.category)) {
              for (final ing in state.ingredients) {
                if (_addedIngredientIds.contains(ing.id)) {
                  selectedIngredientsList.add(ing);
                }
              }
            }

            // Adicionais selecionados (com valor)
            final selectedAddOnsList = <AddOn>[];
            for (final addOn in state.addOns) {
              if (_selectedAddOnIds.contains(addOn.id)) {
                selectedAddOnsList.add(addOn);
              }
            }

            context.read<PosState>().addToCart(
                  product: product,
                  quantity: qty,
                  meatPoint: _meatPoint,
                  notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
                  removedIngredientIds: _removedIngredientIds,
                  selectedAddOnIds: _selectedAddOnIds,
                );
            Navigator.pop(context);
          },
          child: const Text('Adicionar'),
        ),
      ],
    );
  }
}

class _CheckoutDialog extends StatefulWidget {
  @override
  State<_CheckoutDialog> createState() => _CheckoutDialogState();
}

class _CheckoutDialogState extends State<_CheckoutDialog> {
  final _customerCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  OrderType _orderType = OrderType.balcao;
  String _paymentMethod = 'Dinheiro';

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Finalizar Pedido'),
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Seletor de tipo de pedido
            Row(
              children: [
                const Text('Tipo:'),
                const SizedBox(width: 10),
                Expanded(
                  child: SegmentedButton<OrderType>(
                    segments: const [
                      ButtonSegment<OrderType>(
                        value: OrderType.balcao,
                        label: Text('Balcão'),
                        icon: Icon(Icons.store),
                      ),
                      ButtonSegment<OrderType>(
                        value: OrderType.entrega,
                        label: Text('Entrega'),
                        icon: Icon(Icons.delivery_dining),
                      ),
                    ],
                    selected: {_orderType},
                    onSelectionChanged: (Set<OrderType> newSelection) {
                      setState(() {
                        _orderType = newSelection.first;
                      });
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Nome do cliente (sempre obrigatório)
            TextField(
              controller: _customerCtrl,
              decoration: InputDecoration(
                labelText: 'Nome do Cliente',
                hintText: 'Digite o nome',
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.person),
              ),
            ),
            const SizedBox(height: 12),
            
            // Endereço (apenas para entrega)
            if (_orderType == OrderType.entrega) ...[
              TextField(
                controller: _addressCtrl,
                decoration: const InputDecoration(
                  labelText: 'Endereço de Entrega',
                  hintText: 'Rua, número, bairro...',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.location_on),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 12),
            ],
            
            // Taxa de entrega (apenas para entrega)
            if (_orderType == OrderType.entrega) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.black,
                  border: Border.all(color: Colors.white),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.delivery_dining, color: Colors.white),
                    const SizedBox(width: 8),
                    const Text(
                      'Taxa de entrega:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'R\$ 5,00',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
            
            // Desconto 10% em hambúrgueres
            Consumer<PosState>(
              builder: (context, state, _) {
                final hamburgerItems = <int>[];
                for (int i = 0; i < state.cart.length; i++) {
                  if (state.cart[i].isHamburger) hamburgerItems.add(i);
                }
                if (hamburgerItems.isEmpty) return const SizedBox.shrink();

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text('Desconto 10% (Hambúrgueres):', style: TextStyle(fontWeight: FontWeight.w600)),
                    ),
                    const SizedBox(height: 8),
                    ...hamburgerItems.map((i) {
                      final item = state.cart[i];
                      final hasDiscount = item.discountPercent > 0;
                      final discountVal = item.discountValue;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${item.quantity}x ${item.product.name}',
                                    style: const TextStyle(fontSize: 13),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  if (hasDiscount)
                                    Text(
                                      '-R\$ ${discountVal.toStringAsFixed(2)}',
                                      style: const TextStyle(fontSize: 12, color: Colors.green, fontWeight: FontWeight.bold),
                                    ),
                                ],
                              ),
                            ),
                            ElevatedButton.icon(
                              onPressed: () => state.toggleItemDiscount(i),
                              icon: Icon(hasDiscount ? Icons.check_circle : Icons.percent, size: 16),
                              label: Text(hasDiscount ? '10% ON' : '10%'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: hasDiscount ? Colors.green : Colors.grey[700],
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                minimumSize: const Size(0, 32),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                    const SizedBox(height: 12),
                  ],
                );
              },
            ),

            // Forma de pagamento
            const Align(
              alignment: Alignment.centerLeft,
              child: Text('Forma de Pagamento:', style: TextStyle(fontWeight: FontWeight.w600)),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: ['Dinheiro', 'Cart\u00e3o', 'Pix'].map((method) {
                final isSelected = _paymentMethod == method;
                return ChoiceChip(
                  label: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        method == 'Dinheiro' ? Icons.money
                            : method == 'Cart\u00e3o' ? Icons.credit_card
                            : Icons.qr_code,
                        size: 16,
                        color: isSelected ? Colors.white : null,
                      ),
                      const SizedBox(width: 4),
                      Text(method),
                    ],
                  ),
                  selected: isSelected,
                  onSelected: (v) => setState(() => _paymentMethod = method),
                  selectedColor: const Color(0xFFD32F2F),
                  labelStyle: TextStyle(color: isSelected ? Colors.white : null),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),

            // Observações gerais
            TextField(
              controller: _notesCtrl,
              decoration: const InputDecoration(
                labelText: 'Observações',
                hintText: 'Ex: Sem cebola, ponto da carne...',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.edit_note),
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
          onPressed: _createOrder,
          child: const Text('Finalizar Pedido'),
        ),
      ],
    );
  }

  Future<void> _createOrder() async {
    final customerName = _customerCtrl.text.trim();
    if (customerName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Informe o nome do cliente')),
      );
      return;
    }

    // Validação específica para entrega
    if (_orderType == OrderType.entrega) {
      final address = _addressCtrl.text.trim();
      if (address.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Informe o endereço de entrega')),
        );
        return;
      }
    }

    final cart = context.read<PosState>().cart;
    if (cart.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Carrinho vazio')),
      );
      return;
    }

    // Define o tipo de pedido no PosState
    context.read<PosState>().setOrderType(_orderType);

    final order = OrderDraft(
      customerName: customerName,
      address: _orderType == OrderType.entrega ? _addressCtrl.text.trim() : null,
      type: _orderType,
      paymentMethod: _paymentMethod,
      items: cart,
      orderId: null,
      createdAt: DateTime.now(),
    );

    // Retorna o OrderDraft para o código principal
    Navigator.pop(context, order);
  }
}
