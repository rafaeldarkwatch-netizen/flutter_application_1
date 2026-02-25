import 'package:intl/intl.dart';

class Product {
  final String id;
  final String name;
  final double price;
  final String category; // nome da categoria (texto)
  final String description;
  final String? imageUrl; // photo_url -> image_url
  final List<Ingredient> ingredients;

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.category,
    required this.description,
    required this.imageUrl,
    required this.ingredients,
  });

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'].toString(),
      name: (map['name'] ?? '') as String,
      price: (map['price'] as num).toDouble(),
      category: (map['category'] ?? '') as String,
      description: (map['description'] ?? '') as String,
      imageUrl: map['image_url'] as String?,
      ingredients: (map['ingredients'] as List<dynamic>?)
          ?.map((i) => Ingredient.fromMap(i as Map<String, dynamic>))
          .toList() ?? [],
    );
  }

  Map<String, dynamic> toInsertMap() {
    return {
      'name': name,
      'price': price,
      'category': category,
      'description': description,
      'image_url': imageUrl,
    };
  }

  Map<String, dynamic> toUpdateMap() {
    return {
      'name': name,
      'price': price,
      'category': category,
      'description': description,
      'image_url': imageUrl,
    };
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'category': category,
      'description': description,
      'image_url': imageUrl,
      'ingredients': ingredients.map((i) => i.toMap()).toList(),
    };
  }
}

class Category {
  final int id;
  final String name;

  Category({required this.id, required this.name});

  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(
      id: (map['id'] as num).toInt(),
      name: (map['name'] ?? '') as String,
    );
  }

  Map<String, dynamic> toMap() => {'id': id, 'name': name};
}

class Ingredient {
  final int id;
  final String name;
  // Ingredientes não têm preço - são base do produto

  Ingredient({required this.id, required this.name});

  factory Ingredient.fromMap(Map<String, dynamic> map) {
    return Ingredient(
      id: (map['id'] as num).toInt(),
      name: (map['name'] ?? '') as String,
    );
  }

  Map<String, dynamic> toMap() => {'id': id, 'name': name};
}

class AddOn {
  final int id;
  final String name;
  final double price;

  AddOn({required this.id, required this.name, required this.price});

  factory AddOn.fromMap(Map<String, dynamic> map) {
    return AddOn(
      id: (map['id'] as num).toInt(),
      name: (map['name'] ?? '') as String,
      price: (map['price'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toMap() => {'id': id, 'name': name, 'price': price};
}

enum OrderType { balcao, entrega }

extension OrderTypeLabel on OrderType {
  String get label {
    switch (this) {
      case OrderType.balcao:
        return 'Balcão';
      case OrderType.entrega:
        return 'Entrega';
    }
  }
}

class CartItem {
  final Product product;
  int quantity;
  final String? meatPoint;
  final String? notes;
  final List<Ingredient> selectedIngredients; // Ingredientes removidos (sem custo)
  final List<AddOn> selectedAddOns; // Adicionais incluídos (com custo)
  double discountPercent; // 0.0 ou 10.0 (desconto sobre o lanche)

  CartItem({
    required this.product,
    required this.quantity,
    required this.meatPoint,
    required this.notes,
    required this.selectedIngredients,
    required this.selectedAddOns,
    this.discountPercent = 0.0,
  });

  bool get isHamburger {
    final c = product.category.toLowerCase();
    return c.contains('hamburguer') || c.contains('hamb\u00farguer');
  }

  double get discountValue {
    if (discountPercent <= 0) return 0.0;
    return (product.price * quantity) * (discountPercent / 100);
  }

  double get total {
    var base = product.price * quantity;
    // Aplica desconto apenas no valor do lanche (não nos adicionais)
    if (discountPercent > 0) {
      base -= base * (discountPercent / 100);
    }
    // Apenas adicionais têm custo
    final extra = selectedAddOns.fold(0.0, (sum, addon) => sum + addon.price);
    return base + extra;
  }
}

class OrderDraft {
  final int? orderId;
  final DateTime createdAt;
  final OrderType type;
  final String customerName;
  final String? address;
  final String paymentMethod;
  final List<CartItem> items;
  static const double deliveryFee = 5.0;

  OrderDraft({
    required this.orderId,
    required this.createdAt,
    required this.type,
    required this.customerName,
    required this.address,
    this.paymentMethod = 'Dinheiro',
    required this.items,
  });

  double get subtotal => items.fold(0.0, (sum, item) => sum + item.total);
  
  double get deliveryCost => type == OrderType.entrega ? deliveryFee : 0.0;
  
  double get total => subtotal + deliveryCost;

  String get formattedDate => DateFormat('dd/MM/yyyy HH:mm').format(createdAt);
}
