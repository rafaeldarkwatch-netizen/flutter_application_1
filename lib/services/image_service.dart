import 'package:flutter/material.dart';

class ImageService {
  /// Obtém widget de imagem com fallback
  static Widget getImage(String? category, {double? width, double? height, BoxFit? fit}) {
    if (category == null || category.isEmpty) {
      return _getDefaultImage(category, width, height);
    }

    // Fallback para ícone - sempre Supabase agora
    return _getDefaultImage(category, width, height);
  }

  /// Imagem padrão com ícone por categoria
  static Widget _getDefaultImage(String? category, double? width, double? height) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        _getCategoryIcon(category),
        size: (width ?? 60) * 0.6,
        color: Colors.grey[400],
      ),
    );
  }

  static IconData _getCategoryIcon(String? category) {
    switch (category?.toLowerCase()) {
      case 'hamburguer':
      case 'hambúrguer':
        return Icons.fastfood;
      case 'bebidas':
      case 'bebida':
        return Icons.local_drink;
      case 'acompanhamentos':
      case 'acompanhamento':
        return Icons.restaurant;
      default:
        return Icons.fastfood;
    }
  }
}
