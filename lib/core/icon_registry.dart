import 'package:flutter/material.dart';

class IconRegistry {
  static IconData fromKey(String key) {
    switch (key) {
      case 'shopping_cart':
        return Icons.shopping_cart;
      case 'directions_bus':
        return Icons.directions_bus;
      case 'receipt_long':
        return Icons.receipt_long;
      case 'movie':
        return Icons.movie;
      case 'health_and_safety':
        return Icons.health_and_safety;
      case 'home':
        return Icons.home;
      case 'payments':
        return Icons.payments;
      case 'category':
      default:
        return Icons.category;
    }
  }
}
