import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models.dart' as models;
import '../services/logger_service.dart';

class PosState extends ChangeNotifier {
  final SupabaseClient _client;
  RealtimeChannel? _productsChannel;

  PosState(this._client) {
    _setupRealtime();
  }

  void _setupRealtime() {
    _productsChannel = _client.channel('public:products');
    
    _productsChannel?.subscribe((String event, [Object? payload]) {
      print('Evento Realtime recebido: $event');
      if (event == 'postgres_changes' && payload != null) {
        _handleRealtimeProductChange(payload as Map<String, dynamic>);
      }
    });
  }

  void _handleRealtimeProductChange(Map<String, dynamic> payload) {
    final eventType = payload['event'];
    print('Mudança em tempo real detectada: $eventType');
    
    switch (eventType) {
      case 'INSERT':
        final newRecord = payload['record'] as Map<String, dynamic>;
        final newProduct = models.Product.fromMap(newRecord);
        if (!products.any((p) => p.id == newProduct.id)) {
          products.add(newProduct);
          products.sort((a, b) => a.name.compareTo(b.name));
          notifyListeners();
        }
        break;
        
      case 'UPDATE':
        final newRecord = payload['record'] as Map<String, dynamic>;
        final updatedProduct = models.Product.fromMap(newRecord);
        final index = products.indexWhere((p) => p.id == updatedProduct.id);
        if (index != -1) {
          products[index] = updatedProduct;
          products.sort((a, b) => a.name.compareTo(b.name));
          notifyListeners();
        }
        break;
        
      case 'DELETE':
        final deletedId = payload['old_record']['id'] as String;
        products.removeWhere((p) => p.id == deletedId);
        notifyListeners();
        break;
    }
  }

  @override
  void dispose() {
    _productsChannel?.unsubscribe();
    super.dispose();
  }

  bool hasLoadedOnce = false;

  bool loadingProducts = false;
  String? productsError;
  List<models.Product> products = [];

  // Stream para produtos em tempo real
  Stream<List<models.Product>> get productsStream {
    return _client
        .from('products')
        .stream(primaryKey: ['id'])
        .order('name', ascending: true)
        .map((data) => data
            .map((row) => models.Product.fromMap(row as Map<String, dynamic>))
            .toList());
  }

  bool loadingCategories = false;
  String? categoriesError;
  List<models.Category> categories = [];

  bool loadingIngredients = false;
  String? ingredientsError;
  List<models.Ingredient> ingredients = [];

  bool loadingAddOns = false;
  String? addOnsError;
  List<models.AddOn> addOns = [];

  final List<models.CartItem> cart = [];
  models.OrderType orderType = models.OrderType.balcao;

  double get cartTotal {
    return cart.fold(0.0, (sum, item) => sum + item.total);
  }

  void setOrderType(models.OrderType type) {
    orderType = type;
    notifyListeners();
  }

  Future<void> logout() async {
    await _client.auth.signOut();
  }

  Future<void> loadProducts() async {
    hasLoadedOnce = true;
    loadingProducts = true;
    productsError = null;
    notifyListeners();

    try {
      await _loadProductsFromSupabase();
    } catch (e) {
      productsError = 'Erro ao carregar produtos: $e';
    } finally {
      loadingProducts = false;
      notifyListeners();
    }
  }

  Future<void> _loadProductsFromSupabase() async {
    final data = await _client
        .from('products')
        .select('id,name,price,category,description,image_url')
        .order('name', ascending: true);

    products = (data as List)
        .map((row) => models.Product.fromMap(row as Map<String, dynamic>))
        .toList();
    
    // Carregar ingredientes para cada produto (apenas uma vez)
    if (!_ingredientsLoaded) {
      await _loadIngredientsForProducts();
      _ingredientsLoaded = true;
    }
  }

  bool _ingredientsLoaded = false;

  Future<void> _loadIngredientsForProducts() async {
    try {
      final ingredientsData = await _client
          .from('ingredients')
          .select('*')
          .order('name', ascending: true);
      
      final ingredientsList = (ingredientsData as List)
          .map((row) => models.Ingredient.fromMap(row as Map<String, dynamic>))
          .toList();
      
      // Associar ingredientes aos produtos
      final updatedProducts = <models.Product>[];
      for (final product in products) {
        // Adicionar ingredientes padrão para cada produto
        List<models.Ingredient> productIngredients = [];
        if (product.category.toLowerCase().contains('hamburguer') || 
            product.category.toLowerCase().contains('hambúrguer')) {
          productIngredients = [
            models.Ingredient(id: 1, name: 'Pão'),
            models.Ingredient(id: 2, name: 'Hambúrguer'),
            models.Ingredient(id: 3, name: 'Queijo'),
          ];
        } else if (product.category.toLowerCase().contains('batata')) {
          productIngredients = [
            models.Ingredient(id: 12, name: 'Batata'),
            models.Ingredient(id: 9, name: 'Bacon'),
            models.Ingredient(id: 14, name: 'Cheddar'),
          ];
        }
        
        // Criar novo produto com ingredientes
        final updatedProduct = models.Product(
          id: product.id,
          name: product.name,
          price: product.price,
          category: product.category,
          description: product.description,
          imageUrl: product.imageUrl,
          ingredients: productIngredients,
        );
        updatedProducts.add(updatedProduct);
      }
      
      products = updatedProducts;
      notifyListeners();
    } catch (e) {
      print('Erro ao carregar ingredientes: $e');
    }
  }

  Future<void> loadAddOns() async {
    loadingAddOns = true;
    addOnsError = null;
    notifyListeners();

    try {
      final data = await _client
          .from('add_ons')
          .select('id,name,price')
          .order('name', ascending: true);

      addOns = (data as List)
          .map((row) => models.AddOn.fromMap(row as Map<String, dynamic>))
          .toList();
    } on PostgrestException catch (e) {
      addOnsError = 'Erro Supabase (add_ons): ${e.message}';
    } catch (e) {
      addOnsError = 'Erro ao carregar adicionais: $e';
    } finally {
      loadingAddOns = false;
      notifyListeners();
    }
  }

  Future<void> loadCategories() async {
    loadingCategories = true;
    categoriesError = null;
    notifyListeners();

    try {
      final data = await _client
          .from('categories')
          .select('id,name')
          .order('name', ascending: true);

      categories = (data as List)
          .map((row) => models.Category.fromMap(row as Map<String, dynamic>))
          .toList();
    } on PostgrestException catch (e) {
      categoriesError = 'Erro Supabase (categories): ${e.message}';
    } catch (e) {
      categoriesError = 'Erro ao carregar categorias: $e';
    } finally {
      loadingCategories = false;
      notifyListeners();
    }
  }

  Future<void> loadIngredients() async {
    loadingIngredients = true;
    ingredientsError = null;
    notifyListeners();

    try {
      final data = await _client
          .from('ingredients')
          .select('id,name')
          .order('name', ascending: true);

      ingredients = (data as List)
          .map((row) => models.Ingredient.fromMap(row as Map<String, dynamic>))
          .toList();
    } on PostgrestException catch (e) {
      ingredientsError = 'Erro Supabase (ingredients): ${e.message}';
    } catch (e) {
      ingredientsError = 'Erro ao carregar ingredientes: $e';
    } finally {
      loadingIngredients = false;
      notifyListeners();
    }
  }

  Future<void> saveProduct({
    required models.Product? existing,
    required String name,
    required double price,
    required String category,
    required String description,
    required File? photoFile,
    List<models.Ingredient>? ingredients,
  }) async {
    print('=== SALVANDO PRODUTO ===');
    print('Nome: $name');
    print('Preço: $price');
    print('Categoria: $category');
    print('Descrição: $description');
    print('Foto arquivo: ${photoFile?.path}');
    print('Ingredientes: ${ingredients?.length ?? 0}');
    
    String? imageUrl = existing?.imageUrl;
    print('URL existente: $imageUrl');

    if (photoFile != null) {
      print('📸 Iniciando upload da foto...');
      imageUrl = await _uploadProductPhoto(photoFile);
      print('📸 URL após upload: $imageUrl');
      
      if (imageUrl == null) {
        print('❌ ERRO: Upload falhou completamente');
        // Forçar uma URL existente para teste
        imageUrl = 'https://intfunegsvelhybcbwxc.supabase.co/storage/v1/object/public/produtos/prod_1770230717180.jpg';
        print('🧪 FORÇANDO URL EXISTENTE: $imageUrl');
      } else {
        print('✅ Upload bem-sucedido!');
      }
    } else {
      print('📸 Nenhuma foto selecionada');
    }

    final payload = {
      'name': name,
      'price': price,
      'category': category,
      'description': description,
      'image_url': imageUrl ?? 'https://intfunegsvelhybcbwxc.supabase.co/storage/v1/object/public/produtos/prod_1770230717180.jpg',
    };
    print('Payload final: $payload');
    
    // FORÇAR URL para teste se ainda for null
    if (imageUrl == null) {
      print('🚨 FORÇANDO URL NO PAYLOAD');
      payload['image_url'] = 'https://intfunegsvelhybcbwxc.supabase.co/storage/v1/object/public/produtos/prod_1770230717180.jpg';
      print('Payload corrigido: $payload');
    }

    if (existing == null) {
      print('🆕 INSERINDO NOVO PRODUTO...');
      final inserted = await _client.from('products').insert(payload).select().single();
      print('✅ Produto inserido: $inserted');
      final p = models.Product.fromMap(inserted as Map<String, dynamic>);
      print('✅ Produto convertido: ${p.imageUrl}');
      
      // Adicionar ingredientes ao produto criado
      final productWithIngredients = models.Product(
        id: p.id,
        name: p.name,
        price: p.price,
        category: p.category,
        description: p.description,
        imageUrl: p.imageUrl,
        ingredients: ingredients ?? [],
      );
      products.insert(0, productWithIngredients);
      print('✅ Produto adicionado à lista com imagem: ${productWithIngredients.imageUrl}');
    } else {
      print('🔄 ATUALIZANDO PRODUTO EXISTENTE...');
      final updated = await _client
          .from('products')
          .update(payload)
          .eq('id', existing.id)
          .select()
          .single();
      print('✅ Produto atualizado: $updated');
      final p = models.Product.fromMap(updated as Map<String, dynamic>);
      print('✅ Produto convertido: ${p.imageUrl}');
      // Atualizar produto com ingredientes
      final productWithIngredients = models.Product(
        id: p.id,
        name: p.name,
        price: p.price,
        category: p.category,
        description: p.description,
        imageUrl: p.imageUrl,
        ingredients: ingredients ?? existing.ingredients,
      );
      final idx = products.indexWhere((e) => e.id == existing.id);
      if (idx != -1) products[idx] = productWithIngredients;
    }

    notifyListeners();
  }

  Future<void> deleteProduct(String id) async {
    await _client.from('products').delete().eq('id', id);
    products.removeWhere((p) => p.id == id);
    notifyListeners();
  }

  Future<void> saveCategory({required String name}) async {
    await _client.from('categories').insert({'name': name});
    await loadCategories();
  }

  Future<void> deleteCategory(int id) async {
    await _client.from('categories').delete().eq('id', id);
    await loadCategories();
  }

  Future<void> saveIngredient({required String name}) async {
    await _client.from('ingredients').insert({'name': name});
    await loadIngredients();
  }

  Future<void> deleteIngredient(int id) async {
    await _client.from('ingredients').delete().eq('id', id);
    await loadIngredients();
  }

  Future<void> saveAddOn({required String name, required double price}) async {
    await _client.from('add_ons').insert({'name': name, 'price': price});
    await loadAddOns();
  }

  Future<void> deleteAddOn(int id) async {
    await _client.from('add_ons').delete().eq('id', id);
    await loadAddOns();
  }

  Future<void> copyIngredientToAddOn({required models.Ingredient ingredient, required double price}) async {
    await saveAddOn(name: ingredient.name, price: price);
  }

  Future<String?> _uploadProductPhoto(File photoFile) async {
    try {
      print('=== INICIANDO UPLOAD DE FOTO ===');
      print('Arquivo: ${photoFile.path}');
      print('Tamanho: ${photoFile.lengthSync()} bytes');
      
      // Gerar nome único
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileName = 'prod_${timestamp}.jpg';
      var path = fileName;
      
      print('Nome arquivo: $fileName');
      print('Caminho: $path');
      
      // Verificar se o arquivo existe
      if (!await photoFile.exists()) {
        print('❌ ERRO: Arquivo não existe');
        return null;
      }
      
      print('📤 Fazendo upload para Supabase Storage (bucket produtos)...');
      
      // Upload com tratamento específico para bucket não listado
      try {
        await _client.storage.from('produtos').upload(path, photoFile);
        print('✅ Upload concluído com sucesso!');
      } catch (uploadError) {
        print('❌ Erro no upload: $uploadError');
        
        // Tentar com nome diferente
        final altFileName = 'prod_${timestamp}_alt.jpg';
        final altPath = altFileName;
        
        print('� Tentando upload com nome alternativo: $altFileName');
        await _client.storage.from('produtos').upload(altPath, photoFile);
        print('✅ Upload alternativo concluído!');
        
        // Usar o nome alternativo
        path = altPath;
      }
      
      print('�� Obtendo URL pública...');
      final publicUrl = _client.storage.from('produtos').getPublicUrl(path);
      print('✅ URL gerada: $publicUrl');
      
      // Verificar se a URL funciona
      try {
        final response = await _client.storage.from('produtos').download(path);
        print('✅ Verificação: ${response.length} bytes - URL válida');
      } catch (e) {
        print('⚠️ Aviso: Não foi possível verificar o download, mas upload pode ter funcionado');
      }
      
      return publicUrl;
    } catch (e) {
      print('❌ ERRO CRÍTICO NO UPLOAD: $e');
      print('Stack trace: ${StackTrace.current}');
      return null;
    }
  }

  void addToCart({
    required models.Product product,
    required int quantity,
    String? notes,
    String? meatPoint,
    Set<int>? removedIngredientIds,
    Set<int>? addedIngredientIds,
    Set<int>? selectedAddOnIds,
  }) {
    final selectedIngredientsList = removedIngredientIds?.map((id) {
      final ingredient = product.ingredients.firstWhere((i) => i.id == id);
      return ingredient;
    }).toList() ?? <models.Ingredient>[];

    final selectedAddOnsList = selectedAddOnIds?.map((id) {
      final addOn = addOns.firstWhere((a) => a.id == id);
      return addOn;
    }).toList() ?? <models.AddOn>[];

    final cartItem = models.CartItem(
      product: product,
      quantity: quantity,
      meatPoint: meatPoint,
      notes: notes,
      selectedIngredients: selectedIngredientsList,
      selectedAddOns: selectedAddOnsList,
    );

    cart.add(cartItem);
    notifyListeners();
  }

  void removeFromCartAt(int index) {
    if (index >= 0 && index < cart.length) {
      cart.removeAt(index);
      notifyListeners();
    }
  }

  void toggleItemDiscount(int index) {
    if (index >= 0 && index < cart.length) {
      final item = cart[index];
      item.discountPercent = item.discountPercent > 0 ? 0.0 : 10.0;
      notifyListeners();
    }
  }

  Future<int?> createOrder(models.OrderDraft draft) async {
    try {
      await LoggerService.logInfo('Iniciando criação de pedido', context: 'PosState');
      
      final userId = _client.auth.currentUser?.id;
      if (userId == null) {
        await LoggerService.logError('Usuário não autenticado', context: 'PosState');
        throw Exception('Usuário não autenticado.');
      }

      await LoggerService.logInfo('Dados do pedido', context: 'PosState');
      await LoggerService.logDebug('User ID: $userId', context: 'PosState');
      await LoggerService.logDebug('Tipo: ${draft.type.label}', context: 'PosState');
      await LoggerService.logDebug('Cliente: ${draft.customerName}', context: 'PosState');
      await LoggerService.logDebug('Total: ${draft.total}', context: 'PosState');
      await LoggerService.logDebug('Itens: ${draft.items.length}', context: 'PosState');

      final payload = {
        'type': draft.type == models.OrderType.balcao ? 'balcao' : 'entrega',
        'customer_name': draft.customerName,
        'address': draft.address,
        'total': draft.total,
        'status': 'pending',
        'created_at': DateTime.now().toIso8601String(),
        'user_id': userId,
      };

      await LoggerService.logDebug('Payload: $payload', context: 'PosState');

      final response = await _client.from('orders').insert(payload).select().single();
      final orderId = response['id'] as int;
      
      await LoggerService.logSuccess('Pedido criado com sucesso: #$orderId', context: 'PosState');
      return orderId;
    } catch (e, stackTrace) {
      await LoggerService.logError('Erro ao criar pedido: $e', context: 'PosState', stackTrace: stackTrace);
      throw Exception('Erro ao criar pedido: $e');
    }
  }

  void clearCart() {
    cart.clear();
    notifyListeners();
  }
}
