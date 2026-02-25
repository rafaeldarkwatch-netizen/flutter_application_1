import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/app_state.dart';
import '../services/image_service.dart';
import '../services/print_service.dart';

class BalcaoScreen extends StatefulWidget {
  const BalcaoScreen({super.key});

  @override
  State<BalcaoScreen> createState() => _BalcaoScreenState();
}

class _BalcaoScreenState extends State<BalcaoScreen> {
  final _customerNameCtrl = TextEditingController();
  final _obsCtrl = TextEditingController();
  String _selectedCategory = 'Todos';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppState>().loadProducts();
      context.read<AppState>().loadAddOns();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, state, child) {
        return Scaffold(
          appBar: AppBar(
            title: Text(
              'PDV - Balcão',
              style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
            ),
            backgroundColor: Colors.red[600],
            foregroundColor: Colors.white,
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: () {
                  state.loadProducts();
                  state.loadAddOns();
                },
              ),
              IconButton(
                icon: const Icon(Icons.print),
                onPressed: () => _printOrder(context),
              ),
            ],
          ),
          body: Row(
            children: [
              // Catálogo de produtos
              Expanded(
                flex: 2,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Filtros
                      SizedBox(
                        height: 50,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: ['Todos', 'Hambúrguer', 'Batata recheada', 'Bebidas', 'Acompanhamentos', 'Mexicano']
                              .map((category) => Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: FilterChip(
                                  label: Text(category),
                                  selected: _selectedCategory == category,
                                  onSelected: (selected) {
                                    setState(() {
                                      _selectedCategory = selected ? category : 'Todos';
                                    });
                                  },
                                  backgroundColor: _selectedCategory == category ? Colors.red[600] : null,
                                  labelStyle: TextStyle(
                                    color: _selectedCategory == category ? Colors.white : Colors.black,
                                  ),
                                ),
                              ))
                              .toList(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Grid de produtos
                      Expanded(
                        child: GridView.builder(
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            childAspectRatio: 0.8,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                          ),
                          itemCount: _filterProducts(state.products).length,
                          itemBuilder: (ctx, i) {
                            final product = _filterProducts(state.products)[i];
                            return ProductCard(
                              product: product,
                              onTap: () => _addToCart(context, product),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Carrinho e informações
              Expanded(
                flex: 1,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    border: Border(left: BorderSide(color: Colors.grey[300]!)),
                  ),
                  child: Column(
                    children: [
                      // Header do carrinho
                      Container(
                        padding: const EdgeInsets.all(16),
                        color: Colors.red[600],
                        child: Row(
                          children: [
                            Icon(Icons.shopping_cart, color: Colors.white),
                            const SizedBox(width: 8),
                            Text(
                              'Carrinho',
                              style: GoogleFonts.poppins(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              'R\$ ${state.cartTotal.toStringAsFixed(2)}',
                              style: GoogleFonts.poppins(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Items do carrinho
                      Expanded(
                        child: state.cartItems.isEmpty
                            ? Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.shopping_cart_outlined, size: 64, color: Colors.grey[400]),
                                    const SizedBox(height: 16),
                                    Text(
                                      'Carrinho vazio',
                                      style: GoogleFonts.poppins(
                                        fontSize: 16,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                  const SizedBox(height: 16),
                                    ElevatedButton.icon(
                                      onPressed: () => _showCustomerDialog(context),
                                      icon: const Icon(Icons.person_add),
                                      label: const Text('Iniciar Pedido'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.red[600],
                                        foregroundColor: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : ListView.builder(
                                padding: const EdgeInsets.all(16),
                                itemCount: state.cartItems.length,
                                itemBuilder: (ctx, i) {
                                  final item = state.cartItems[i];
                                  return CartItemCard(
                                    item: item,
                                    onRemove: () => state.removeFromCart(item),
                                  );
                                },
                              ),
                      ),
                      // Ações
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border(top: BorderSide(color: Colors.grey[300]!)),
                        ),
                        child: Column(
                          children: [
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () => _showCustomerDialog(context),
                                  icon: const Icon(Icons.person),
                                  label: const Text('Dados Cliente'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red[600],
                                    foregroundColor: Colors.white,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () => state.clearCart(),
                                  icon: const Icon(Icons.clear_all),
                                  label: const Text('Limpar'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.orange,
                                    foregroundColor: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: () => _finalizeOrder(context),
                              icon: const Icon(Icons.check_circle),
                              label: Text(
                                'Finalizar Pedido (R\$ ${state.cartTotal.toStringAsFixed(2)})',
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                ),
                              ),
                            ),
                          ),
                        ],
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

  List<Product> _filterProducts(List<Product> products) {
    if (_selectedCategory == 'Todos') {
      return products;
    }
    return products.where((p) => p.category == _selectedCategory).toList();
  }

  void _addToCart(BuildContext context, Product product) {
    final cartItem = CartItem(
      product: product,
      quantity: 1,
      obs: '',
      selectedAddOns: [],
      removedIngredients: [],
      point: null,
    );
    context.read<AppState>().addToCart(cartItem);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${product.name} adicionado ao carrinho!'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _showCustomerDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Dados do Cliente'),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _customerNameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nome do Cliente *',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _obsCtrl,
                decoration: const InputDecoration(
                  labelText: 'Observações',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              if (_customerNameCtrl.text.isEmpty) {
                ScaffoldMessenger.of(ctx).showSnackBar(
                  const SnackBar(content: Text('Digite o nome do cliente')),
                );
                return;
              }
              Navigator.pop(ctx);
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _finalizeOrder(BuildContext context) {
    if (_customerNameCtrl.text.isEmpty) {
      _showCustomerDialog(context);
      return;
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmar Pedido'),
        content: Text(
          'Deseja finalizar o pedido no valor de R\$ ${context.read<AppState>().cartTotal.toStringAsFixed(2)}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              await context.read<AppState>().createOrder(
                customerName: _customerNameCtrl.text,
                type: 'Balcão',
                obs: _obsCtrl.text,
                items: context.read<AppState>().cartItems,
              );
              Navigator.pop(ctx);
              ScaffoldMessenger.of(ctx).showSnackBar(
                const SnackBar(
                  content: Text('Pedido criado com sucesso!'),
                  backgroundColor: Colors.green,
                ),
              );
              _customerNameCtrl.clear();
              _obsCtrl.clear();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );
  }

  void _printOrder(BuildContext context) async {
    final state = context.read<AppState>();
    if (state.cartItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Carrinho vazio!')),
      );
      return;
    }

    final orderData = {
      'number': DateTime.now().millisecondsSinceEpoch,
      'customerName': _customerNameCtrl.text,
      'type': 'Balcão',
      'obs': _obsCtrl.text,
      'items': state.cartItems.map((item) => {
        return {
          'name': item.product.name,
          'quantity': item.quantity,
          'price': item.product.price.toStringAsFixed(2),
          'obs': item.obs,
        };
      }).toList(),
      'totalFinal': state.cartTotal,
    };

    final success = await PrintService.printOrder(orderData: orderData);
    
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cupom impresso com sucesso!'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Erro ao imprimir cupom!'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}

class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;

  const ProductCard({
    super.key,
    required this.product,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Column(
          children: [
            Expanded(
              flex: 3,
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                  color: Colors.grey[100],
                ),
                child: ImageService.getProductImage(
                  product.imageName,
                  category: product.category,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      product.category,
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        color: Colors.grey[600],
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'R\$ ${product.price.toStringAsFixed(2)}',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.red[600],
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
  }
}

class CartItemCard extends StatelessWidget {
  final CartItem item;
  final VoidCallback onRemove;

  const CartItemCard({
    super.key,
    required this.item,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: ImageService.getProductImage(
          item.product.imageName,
          category: item.product.category,
          width: 50,
          height: 50,
        ),
        title: Text(
          item.product.name,
          style: GoogleFonts.poppins(fontSize: 14),
        ),
        subtitle: Text(
          'Qty: ${item.quantity}',
          style: GoogleFonts.poppins(fontSize: 12),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'R\$ ${item.totalPrice.toStringAsFixed(2)}',
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.red[600],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: onRemove,
            ),
          ],
        ),
      ),
    );
  }
}
