// lib/features/catalogue/models/product_model.dart

import 'package:cloud_firestore/cloud_firestore.dart';

class ProductModel {
  final String id;
  final String name;
  final String description;
  final String category;
  final String imageUrl;
  final double price;
  final String grossWeight;
  final String netWeight;
  final bool available;
  final DateTime createdAt;

  const ProductModel({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.imageUrl,
    required this.price,
    required this.grossWeight,
    required this.netWeight,
    required this.available,
    required this.createdAt,
  });

  // ── Helper getters ────────────────────────────────────────────────────────
  String get categoryName =>
      category.isNotEmpty
          ? category[0].toUpperCase() + category.substring(1)
          : '';

  String get categoryId => category;

  double get currentPrice => price;

  String get unit => 'gram';

  bool get isAvailable => available;

  // Single imageUrl as list for backwards compat
  List<String> get imageUrls =>
      imageUrl.isNotEmpty ? [imageUrl] : [];

  // ── Factory ───────────────────────────────────────────────────────────────
  factory ProductModel.fromMap(
      Map<String, dynamic> map, String docId) {
    String safeString(dynamic val) {
      if (val == null) return '';
      if (val is String) return val;
      return val.toString();
    }

    return ProductModel(
      id:          docId,
      name:        safeString(map['name']),
      description: safeString(map['description']),
      category:    safeString(map['category']),
      imageUrl:    safeString(map['imageUrl']),
      price: double.tryParse(
              map['price']?.toString() ?? '0') ??
          0,
      grossWeight: safeString(map['grossWeight']),
      netWeight:   safeString(map['netWeight']),
      available:   map['available'] as bool? ?? true,
      createdAt: map['createdAt'] is Timestamp
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
        'name':        name,
        'description': description,
        'category':    category,
        'imageUrl':    imageUrl,
        'price':       price.toString(),
        'grossWeight': grossWeight,
        'netWeight':   netWeight,
        'available':   available,
        'createdAt':   createdAt.toIso8601String(),
      };
}
