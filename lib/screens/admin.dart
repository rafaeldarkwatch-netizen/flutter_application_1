import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';

import '../models.dart';
import '../state/pos_state.dart';
import 'categories.dart';
import 'ingredients_addons.dart';
import 'admin_printer.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> with TickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PosState>(
      builder: (context, state, child) {
        // Carregar categorias se necessário
        if (!state.loadingCategories && state.categories.isEmpty && state.categoriesError == null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            context.read<PosState>().loadCategories();
          });
        }

        return Scaffold(
          backgroundColor: const Color(0xFFF5F5F5),
          appBar: AppBar(
            title: const Text(
              'Painel Administrativo',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            backgroundColor: const Color(0xFFD32F2F),
            foregroundColor: Colors.white,
            elevation: 2,
            actions: [
              IconButton(
                onPressed: () => _openProductEditor(context),
                icon: const Icon(Icons.add),
                tooltip: 'Novo produto',
              ),
              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'categories') {
                    _openCategoriesManager(context);
                  } else if (value == 'ingredients_addons') {
                    _openIngredientsAddOnsManager(context);
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'categories',
                    child: Row(
                      children: const [
                        Icon(Icons.category, color: Colors.white),
                        SizedBox(width: 8),
                        Text('Categorias', style: TextStyle(color: Colors.white)),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'ingredients_addons',
                    child: Row(
                      children: const [
                        Icon(Icons.restaurant_menu, color: Colors.white),
                        SizedBox(width: 8),
                        Text('Ingredientes & Adicionais', style: TextStyle(color: Colors.white)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
            bottom: TabBar(
              controller: _tabController,
              indicatorColor: Colors.white,
              indicatorWeight: 3,
              labelColor: Colors.white70,
              labelStyle: const TextStyle(fontWeight: FontWeight.w600),
              unselectedLabelColor: Colors.white54,
              tabs: const [
                Tab(
                  icon: Icon(Icons.inventory_2),
                  text: 'Produtos',
                ),
                Tab(
                  icon: Icon(Icons.print),
                  text: 'Impressora',
                ),
                Tab(
                  icon: Icon(Icons.point_of_sale),
                  text: 'Fluxo de Caixa',
                ),
              ],
            ),
          ),
          body: TabBarView(
            controller: _tabController,
            children: [
              _ProductsTab(state: state),
              const AdminPrinterScreen(),
              const AdminPrinterScreen(), // Fluxo de Caixa está incluído no AdminPrinterScreen
            ],
          ),
        );
      },
    );
  }

  Future<void> _openProductEditor(BuildContext context) async {
    await showDialog(
      context: context,
      builder: (context) => _ProductDialog(),
    );
  }

  Future<void> _openCategoriesManager(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CategoriesScreen()),
    );
  }

  Future<void> _openIngredientsAddOnsManager(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const IngredientsAddOnsScreen()),
    );
  }
}

class _ProductsTab extends StatelessWidget {
  final PosState state;

  const _ProductsTab({required this.state});

  @override
  Widget build(BuildContext context) {
    return _Body(state: state);
  }
}

class _Body extends StatelessWidget {
  final PosState state;

  const _Body({required this.state});

  @override
  Widget build(BuildContext context) {
    if (state.loadingProducts) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.productsError != null) {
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
              state.productsError!,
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

    if (state.products.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inventory_2_outlined, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'Nenhum produto cadastrado',
              style: TextStyle(color: Colors.grey, fontSize: 16),
            ),
            SizedBox(height: 8),
            Text(
              'Clique no + para cadastrar',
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
      itemCount: state.products.length,
      itemBuilder: (context, i) {
        final p = state.products[i];
        return Card(
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          color: Colors.grey[850],
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => _openProductEditor(context, product: p),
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
                    child: p.imageUrl != null && p.imageUrl!.isNotEmpty
                        ? ClipRRect(
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                            child: Image.network(
                              p.imageUrl!,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              height: double.infinity,
                              loadingBuilder: (context, child, loadingProgress) {
                                if (loadingProgress == null) {
                                  print('✅ Imagem carregada com sucesso: ${p.imageUrl}');
                                  return child;
                                }
                                print('⏳ Carregando imagem: ${p.imageUrl}');
                                print('   Progresso: ${loadingProgress.cumulativeBytesLoaded}/${loadingProgress.expectedTotalBytes}');
                                return Center(
                                  child: CircularProgressIndicator(
                                    value: loadingProgress.expectedTotalBytes != null
                                        ? loadingProgress.cumulativeBytesLoaded /
                                            loadingProgress.expectedTotalBytes!
                                        : null,
                                    color: Colors.white,
                                  ),
                                );
                              },
                              errorBuilder: (ctx, error, stack) {
                                print('❌ ERRO AO CARREGAR IMAGEM: $error');
                                print('   URL: ${p.imageUrl}');
                                print('   Produto: ${p.name}');
                                print('   Stack: $stack');
                                return Container(
                                  width: double.infinity,
                                  height: double.infinity,
                                  color: Colors.grey[800],
                                  child: const Center(
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.fastfood, color: Colors.grey, size: 40),
                                        SizedBox(height: 8),
                                        Text('Falha na imagem', style: TextStyle(color: Colors.grey, fontSize: 12)),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          )
                        : Container(
                            width: double.infinity,
                            height: double.infinity,
                            color: Colors.grey[800],
                            child: const Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.fastfood, color: Colors.grey, size: 40),
                                  SizedBox(height: 8),
                                  Text('Sem imagem', style: TextStyle(color: Colors.grey, fontSize: 12)),
                                ],
                              ),
                            ),
                          ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          p.category,
                          style: TextStyle(
                            color: Colors.grey[400],
                            fontSize: 10,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          'R\$ ${p.price.toStringAsFixed(2)}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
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
  }

  Future<void> _openProductEditor(BuildContext context, {Product? product}) async {
    await showDialog(
      context: context,
      builder: (context) => _ProductDialog(product: product),
    );
  }
}

class _ProductDialog extends StatefulWidget {
  final Product? product;

  const _ProductDialog({this.product});

  @override
  State<_ProductDialog> createState() => _ProductDialogState();
}

class _ProductDialogState extends State<_ProductDialog> {
  final _nameCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _catCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  File? _pickedFile;
  bool _saving = false;
  final Set<int> _selectedIngredientIds = <int>{};

  @override
  void initState() {
    super.initState();
    if (widget.product != null) {
      _nameCtrl.text = widget.product!.name;
      _priceCtrl.text = widget.product!.price.toString();
      _catCtrl.text = widget.product!.category;
      _descCtrl.text = widget.product!.description;
      
      // Carregar ingredientes selecionados do produto existente
      for (final ingredient in widget.product!.ingredients) {
        _selectedIngredientIds.add(ingredient.id);
      }
    }
    
    // Carregar ingredientes disponíveis
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PosState>().loadIngredients();
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.product == null ? 'Novo Produto' : 'Editar Produto'),
      content: SizedBox(
        width: 400,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'Nome'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _priceCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Preço'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _catCtrl,
                decoration: const InputDecoration(labelText: 'Categoria'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _descCtrl,
                decoration: const InputDecoration(labelText: 'Descrição'),
                maxLines: 3,
              ),
              const SizedBox(height: 16),
              
              // Seção de Ingredientes
              Consumer<PosState>(
                builder: (context, state, child) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Ingredientes do Produto:',
                        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        height: 150,
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.blue),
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
                                  final isSelected = _selectedIngredientIds.contains(ingredient.id);
                                  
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
                                    value: isSelected,
                                    onChanged: (value) {
                                      setState(() {
                                        if (value == true) {
                                          _selectedIngredientIds.add(ingredient.id);
                                        } else {
                                          _selectedIngredientIds.remove(ingredient.id);
                                        }
                                      });
                                    },
                                    activeColor: Colors.blue,
                                    checkColor: Colors.white,
                                  );
                                },
                              ),
                      ),
                    ],
                  );
                },
              ),
              
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _pickImage,
                child: Text(_pickedFile == null ? 'Adicionar Foto' : 'Trocar Foto'),
              ),
              if (_pickedFile != null) ...[
                const SizedBox(height: 8),
                Container(
                  height: 100,
                  width: 100,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.file(_pickedFile!, fit: BoxFit.cover),
                  ),
                ),
              ],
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
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Salvar'),
        ),
      ],
    );
  }

  Future<void> _pickImage() async {
    try {
      print('=== SELECIONANDO IMAGEM ===');
      
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: false,
      );

      if (result != null && result.files.single.path != null) {
        final filePath = result.files.single.path!;
        final file = File(filePath);
        
        print('✅ Arquivo selecionado: $filePath');
        print('   Tamanho: ${file.lengthSync()} bytes');
        
        // Verificar se é uma imagem válida
        final fileSize = file.lengthSync();
        if (fileSize == 0) {
          print('❌ ERRO: Arquivo vazio');
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Arquivo selecionado está vazio'),
                backgroundColor: Colors.red,
              ),
            );
          }
          return;
        }
        
        if (fileSize > 10 * 1024 * 1024) { // 10MB
          print('❌ ERRO: Arquivo muito grande');
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Arquivo muito grande (máximo 10MB)'),
                backgroundColor: Colors.red,
              ),
            );
          }
          return;
        }
        
        setState(() {
          _pickedFile = file;
        });
        
        print('✅ Imagem definida com sucesso');
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Imagem selecionada com sucesso'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        print('⚠️ Nenhum arquivo selecionado');
      }
    } catch (e) {
      print('❌ ERRO AO SELECIONAR IMAGEM: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao selecionar imagem: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _save() async {
    print('=== SALVANDO PRODUTO ===');
    final name = _nameCtrl.text.trim();
    final price = double.tryParse(_priceCtrl.text);
    final description = _descCtrl.text.trim();

    print('Nome: $name');
    print('Preço: $price');
    print('Descrição: $description');
    print('Categoria: ${_catCtrl.text.trim()}');
    print('Tem foto: ${_pickedFile != null}');
    if (_pickedFile != null) {
      print('Caminho foto: ${_pickedFile!.path}');
      print('Tamanho foto: ${_pickedFile!.lengthSync()} bytes');
    }

    if (name.isEmpty || _catCtrl.text.trim().isEmpty || price == null) {
      print('❌ ERRO: Preencha nome, categoria e preço');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Preencha nome, categoria e preço.')),
      );
      return;
    }

    setState(() => _saving = true);

    try {
      print('🔄 Obtendo ingredientes selecionados...');
      // Obter ingredientes selecionados
      final selectedIngredients = context.read<PosState>()
          .ingredients
          .where((ingredient) => _selectedIngredientIds.contains(ingredient.id))
          .toList();
      
      print('✅ Ingredientes selecionados: ${selectedIngredients.length}');
      
      print('🚀 Chamando saveProduct...');
      await context.read<PosState>().saveProduct(
        existing: widget.product,
        name: name,
        price: price,
        category: _catCtrl.text.trim(),
        description: description,
        photoFile: _pickedFile,
        ingredients: selectedIngredients,
      );
      
      print('✅ Produto salvo com sucesso!');
      
      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      print('❌ ERRO AO SALVAR PRODUTO: $e');
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao salvar: $e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}
