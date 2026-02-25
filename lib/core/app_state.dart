import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:path/path.dart' as path;

// --- MODELOS DE DADOS ---
class Product {
  final String id;
  final String name;
  final double price;
  final String category;
  final String? imageName;
  final List<String> ingredients;
  final String? imageUrl;
  final bool isActive;
  final DateTime createdAt;

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.category,
    this.imageName,
    this.ingredients = const [],
    this.imageUrl,
    this.isActive = true,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as String,
      name: json['name'] as String,
      price: (json['price'] as num).toDouble(),
      category: json['category'] as String,
      imageName: json['image_name'] as String?,
      ingredients: List<String>.from(json['ingredients'] ?? []),
      imageUrl: json['image_url'] as String?,
      isActive: json['is_active'] as bool? ?? true,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'category': category,
      'image_name': imageName,
      'ingredients': ingredients,
      'image_url': imageUrl,
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

class AddOn {
  final String id;
  final String name;
  final double price;
  final DateTime createdAt;

  AddOn({
    required this.id,
    required this.name,
    required this.price,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory AddOn.fromJson(Map<String, dynamic> json) {
    return AddOn(
      id: json['id'] as String,
      name: json['name'] as String,
      price: (json['price'] as num).toDouble(),
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

class Order {
  final String id;
  final int number;
  final DateTime date;
  final List<Map<String, dynamic>> items;
  final double totalFinal;
  final double deliveryFee;
  final String type;
  final String customerName;
  final String status;
  final String? address;
  final String? phone;
  final String userId;

  Order({
    required this.id,
    required this.number,
    required this.date,
    required this.items,
    required this.totalFinal,
    this.deliveryFee = 0.0,
    required this.type,
    required this.customerName,
    this.status = 'Pendente',
    this.address,
    this.phone,
    required this.userId,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'] as String,
      number: json['number'] as int,
      date: DateTime.parse(json['date'] as String),
      items: List<Map<String, dynamic>>.from(json['items']),
      totalFinal: (json['total_final'] as num).toDouble(),
      deliveryFee: (json['delivery_fee'] as num?)?.toDouble() ?? 0.0,
      type: json['type'] as String,
      customerName: json['customer_name'] as String,
      status: json['status'] as String? ?? 'Pendente',
      address: json['address'] as String?,
      phone: json['phone'] as String?,
      userId: json['user_id'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'number': number,
      'date': date.toIso8601String(),
      'items': items,
      'total_final': totalFinal,
      'delivery_fee': deliveryFee,
      'type': type,
      'customer_name': customerName,
      'status': status,
      'address': address,
      'phone': phone,
      'user_id': userId,
    };
  }
}

class CartItem {
  final Product product;
  final int quantity;
  final String? obs;
  final List<String> selectedAddOns;
  final List<String> removedIngredients;
  final String? point;

  CartItem({
    required this.product,
    required this.quantity,
    this.obs,
    this.selectedAddOns = const [],
    this.removedIngredients = const [],
    this.point,
  });

  Map<String, dynamic> toJson() {
    return {
      'product': product.toJson(),
      'quantity': quantity,
      'obs': obs,
      'selected_add_ons': selectedAddOns,
      'removed_ingredients': removedIngredients,
      'point': point,
    };
  }

  double get totalPrice {
    double total = product.price * quantity;
    // Adicionar preço dos adicionais
    return total;
  }
}

// --- ESTADO GLOBAL ---
class AppState extends ChangeNotifier {
  // Supabase client
  late SupabaseClient _supabaseClient;
  bool _isConnected = false;
  String _connectionStatus = 'Desconectado';
  
  // Dados
  List<Product> _products = [];
  List<AddOn> _addOns = [];
  List<Order> _orders = [];
  List<CartItem> _cartItems = [];
  
  // Configurações
  double _deliveryFee = 5.0;
  String _orderType = 'Balcão';
  String _storeStatus = 'Aberto';
  
  // Imagens
  List<String> _availableImages = [];
  
  // Getters
  List<Product> get products => _products;
  List<AddOn> get addOns => _addOns;
  List<Order> get orders => _orders;
  List<CartItem> get cartItems => _cartItems;
  double get cartTotal => _cartItems.fold(0.0, (sum, item) => sum + item.totalPrice);
  bool get isConnected => _isConnected;
  String get connectionStatus => _connectionStatus;
  double get deliveryFee => _deliveryFee;
  String get orderType => _orderType;
  String get storeStatus => _storeStatus;
  List<String> get availableImages => _availableImages;

  // Inicialização
  Future<void> initialize() async {
    try {
      _supabaseClient = Supabase.instance.client;
      await _loadInitialData();
      _isConnected = true;
      _connectionStatus = 'Conectado';
      notifyListeners();
    } catch (e) {
      _isConnected = false;
      _connectionStatus = 'Erro: ${e.toString()}';
      notifyListeners();
    }
  }

  // Métodos de Produtos
  Future<void> loadProducts() async {
    try {
      final response = await _supabaseClient.from('products').select().order('created_at');
      if (response.error == null) {
        _products = (response.data as List)
            .map((json) => Product.fromJson(json))
            .toList();
        notifyListeners();
      }
    } catch (e) {
      print('Erro ao carregar produtos: $e');
    }
  }

  Future<void> addProduct(Product product) async {
    try {
      await _supabaseClient.from('products').insert(product.toJson());
      _products.add(product);
      notifyListeners();
    } catch (e) {
      print('Erro ao adicionar produto: $e');
    }
  }

  Future<void> updateProduct(Product product) async {
    try {
      await _supabaseClient
          .from('products')
          .update(product.toJson())
          .eq('id', product.id);
      final index = _products.indexWhere((p) => p.id == product.id);
      if (index != -1) {
        _products[index] = product;
        notifyListeners();
      }
    } catch (e) {
      print('Erro ao atualizar produto: $e');
    }
  }

  Future<void> deleteProduct(String productId) async {
    try {
      await _supabaseClient.from('products').delete().eq('id', productId);
      _products.removeWhere((p) => p.id == productId);
      notifyListeners();
    } catch (e) {
      print('Erro ao excluir produto: $e');
    }
  }

  // Métodos de Adicionais
  Future<void> loadAddOns() async {
    try {
      final response = await _supabaseClient.from('add_ons').select().order('created_at');
      if (response.error == null) {
        _addOns = (response.data as List)
            .map((json) => AddOn.fromJson(json))
            .toList();
        notifyListeners();
      }
    } catch (e) {
      print('Erro ao carregar adicionais: $e');
    }
  }

  Future<void> addAddOn(AddOn addOn) async {
    try {
      await _supabaseClient.from('add_ons').insert(addOn.toJson());
      _addOns.add(addOn);
      notifyListeners();
    } catch (e) {
      print('Erro ao adicionar adicional: $e');
    }
  }

  Future<void> updateAddOn(AddOn addOn) async {
    try {
      await _supabaseClient
          .from('add_ons')
          .update(addOn.toJson())
          .eq('id', addOn.id);
      final index = _addOns.indexWhere((a) => a.id == addOn.id);
      if (index != -1) {
        _addOns[index] = addOn;
        notifyListeners();
      }
    } catch (e) {
      print('Erro ao atualizar adicional: $e');
    }
  }

  Future<void> deleteAddOn(String addOnId) async {
    try {
      await _supabaseClient.from('add_ons').delete().eq('id', addOnId);
      _addOns.removeWhere((a) => a.id == addOnId);
      notifyListeners();
    } catch (e) {
      print('Erro ao excluir adicional: $e');
    }
  }

  // Métodos de Pedidos
  Future<void> loadOrders() async {
    try {
      final response = await _supabaseClient
          .from('orders')
          .select()
          .order('date', ascending: false);
      if (response.error == null) {
        _orders = (response.data as List)
            .map((json) => Order.fromJson(json))
            .toList();
        notifyListeners();
      }
    } catch (e) {
      print('Erro ao carregar pedidos: $e');
    }
  }

  Future<void> createOrder({
    required String customerName,
    required String type,
    String? address,
    String? phone,
    required List<CartItem> items,
  }) async {
    try {
      final order = Order(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        number: _orders.length + 1,
        date: DateTime.now(),
        items: items.map((item) => item.toJson()).toList(),
        totalFinal: cartTotal + (type == 'Delivery' ? _deliveryFee : 0),
        deliveryFee: type == 'Delivery' ? _deliveryFee : 0,
        type: type,
        customerName: customerName,
        address: address,
        phone: phone,
        userId: 'current_user',
      );

      await _supabaseClient.from('orders').insert(order.toJson());
      _orders.insert(0, order);
      
      // Limpar carrinho
      _cartItems.clear();
      notifyListeners();
      
      // Fazer backup automático
      await _createBackup();
    } catch (e) {
      print('Erro ao criar pedido: $e');
    }
  }

  Future<void> updateOrderStatus(String orderId, String status) async {
    try {
      await _supabaseClient
          .from('orders')
          .update({'status': status})
          .eq('id', orderId);
      final index = _orders.indexWhere((o) => o.id == orderId);
      if (index != -1) {
        _orders[index] = Order.fromJson(
          {..._orders[index].toJson(), 'status': status}
        );
        notifyListeners();
      }
    } catch (e) {
      print('Erro ao atualizar status do pedido: $e');
    }
  }

  // Métodos do Carrinho
  void addToCart(CartItem item) {
    _cartItems.add(item);
    notifyListeners();
  }

  void removeFromCart(CartItem item) {
    _cartItems.remove(item);
    notifyListeners();
  }

  void clearCart() {
    _cartItems.clear();
    notifyListeners();
  }

  void updateOrderType(String type) {
    _orderType = type;
    notifyListeners();
  }

  void updateDeliveryFee(double fee) {
    _deliveryFee = fee;
    notifyListeners();
  }

  void toggleStoreStatus() {
    _storeStatus = _storeStatus == 'Aberto' ? 'Fechado' : 'Aberto';
    notifyListeners();
  }

  // Métodos de Imagens
  Future<void> loadAvailableImages() async {
    try {
      // Buscar imagens na pasta DOC
      final docDir = Directory('C:\\Hamburgueria\\flutter_application_1\\DOC\\images');
      if (await docDir.exists()) {
        final files = await docDir.list().toList();
        _availableImages.clear();
        
        for (final file in files) {
          if (file is File && _isImageFile(file.path)) {
          _availableImages.add(file.path);
        }
      }
      notifyListeners();
    } catch (e) {
      print('Erro ao carregar imagens: $e');
    }
  }

  Future<String?> selectImage() async {
    try {
      // Abrir seletor de arquivos
      // Em Windows, vamos usar um método simplificado
      return await _showImageSelector();
    } catch (e) {
      print('Erro ao selecionar imagem: $e');
      return null;
    }
  }

  Future<String?> _showImageSelector() async {
    // Implementar seletor de imagens simplificado
    // Por enquanto, retorna a primeira imagem disponível
    if (_availableImages.isNotEmpty) {
      return _availableImages.first;
    }
    return null;
  }

  bool _isImageFile(String path) {
    final extension = path.extension(path).toLowerCase();
    return ['.jpg', '.jpeg', '.png', '.gif', '.bmp', '.webp'].contains(extension);
  }

  // Métodos de Backup
  Future<void> _createBackup() async {
    try {
      final backupDir = Directory('C:\\Hamburgueria\\flutter_application_1\\DOC\\backups');
      if (!await backupDir.exists()) {
        await backupDir.create(recursive: true);
      }

      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final backupFile = File('${backupDir.path}\\backup_$timestamp.json');

      final backupData = {
        'timestamp': timestamp,
        'products': _products.map((p) => p.toJson()).toList(),
        'addOns': _addOns.map((a) => a.toJson()).toList(),
        'orders': _orders.map((o) => o.toJson()).toList(),
        'cartItems': _cartItems.map((item) => item.toJson()).toList(),
        'settings': {
          'deliveryFee': _deliveryFee,
          'orderType': _orderType,
          'storeStatus': _storeStatus,
        },
        'images': _availableImages,
      };

      await backupFile.writeAsString(
        const JsonEncoder.withIndent(2).convert(backupData)
      );
    } catch (e) {
      print('Erro ao criar backup: $e');
    }
  }

  Future<void> restoreBackup(String backupPath) async {
    try {
      final backupFile = File(backupPath);
      if (!await backupFile.exists()) {
        throw Exception('Arquivo de backup não encontrado');
      }

      final content = await backupFile.readAsString();
      final backupData = jsonDecode(content) as Map<String, dynamic>;

      // Restaurar dados
      if (backupData['products'] != null) {
        _products = (backupData['products'] as List)
            .map((json) => Product.fromJson(json))
            .toList();
      }

      if (backupData['addOns'] != null) {
        _addOns = (backupData['addOns'] as List)
            .map((json) => AddOn.fromJson(json))
            .toList();
      }

      if (backupData['orders'] != null) {
        _orders = (backupData['orders'] as List)
            .map((json) => Order.fromJson(json))
            .toList();
      }

      if (backupData['cartItems'] != null) {
        _cartItems = (backupData['cartItems'] as List)
            .map((json) => CartItem(
              product: Product.fromJson(json['product']),
              quantity: json['quantity'],
              obs: json['obs'],
              selectedAddOns: List<String>.from(json['selected_add_ons'] ?? []),
              removedIngredients: List<String>.from(json['removed_ingredients'] ?? []),
              point: json['point'],
            ))
            .toList();
      }

      if (backupData['settings'] != null) {
        final settings = backupData['settings'] as Map<String, dynamic>;
        _deliveryFee = (settings['deliveryFee'] as num?)?.toDouble() ?? 5.0;
        _orderType = settings['orderType'] as String? ?? 'Balcão';
        _storeStatus = settings['storeStatus'] as String? ?? 'Aberto';
      }

      if (backupData['images'] != null) {
        _availableImages = List<String>.from(backupData['images']);
      }

      notifyListeners();
    } catch (e) {
      print('Erro ao restaurar backup: $e');
    }
  }

  // Carregamento inicial
  Future<void> _loadInitialData() async {
    await Future.wait([
      loadProducts(),
      loadAddOns(),
      loadOrders(),
      loadAvailableImages(),
    ]);
  }

  // Limpeza
  @override
  void dispose() {
    _supabaseClient.dispose();
    super.dispose();
  }
}
