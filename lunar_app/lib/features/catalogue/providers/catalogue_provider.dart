// lib/features/catalogue/providers/catalogue_provider.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/product_model.dart';

// ── All products — no where clause, filter in Dart ───────────────────────────
final productsProvider = StreamProvider<List<ProductModel>>((ref) {
  return FirebaseFirestore.instance
      .collection('products')
      .snapshots()
      .map((snap) {
        debugPrint('Products snap: ${snap.docs.length} docs');
        final list = snap.docs
            .map((d) {
              debugPrint('Product doc: ${d.id} data: ${d.data()}');
              return ProductModel.fromMap(d.data(), d.id);
            })
            .where((p) => p.available)
            .toList();
        debugPrint('Available products: ${list.length}');
        return list;
      });
});

// ── Products by category — filter in Dart ────────────────────────────────────
final productsByCategoryProvider =
    StreamProvider.family<List<ProductModel>, String>(
        (ref, category) {
  return FirebaseFirestore.instance
      .collection('products')
      .snapshots()
      .map((snap) {
        final all = snap.docs
            .map((d) => ProductModel.fromMap(d.data(), d.id))
            .where((p) => p.available)
            .toList();

        if (category == 'all') return all;

        return all
            .where((p) =>
                p.category.toLowerCase() ==
                category.toLowerCase())
            .toList();
      });
});

// ── Single product ────────────────────────────────────────────────────────────
final singleProductProvider =
    StreamProvider.family<ProductModel?, String>(
        (ref, productId) {
  return FirebaseFirestore.instance
      .collection('products')
      .doc(productId)
      .snapshots()
      .map((doc) => doc.exists
          ? ProductModel.fromMap(doc.data()!, doc.id)
          : null);
});

// ── Search query ──────────────────────────────────────────────────────────────
final searchQueryProvider =
    StateProvider<String>((ref) => '');

// ── Selected category ─────────────────────────────────────────────────────────
final selectedCategoryProvider =
    StateProvider<String>((ref) => 'all');

// ── Filtered products ─────────────────────────────────────────────────────────
final filteredProductsProvider =
    Provider<AsyncValue<List<ProductModel>>>((ref) {
  final query    = ref.watch(searchQueryProvider).toLowerCase().trim();
  final category = ref.watch(selectedCategoryProvider);
  final products =
      ref.watch(productsByCategoryProvider(category));

  return products.whenData((list) {
    if (query.isEmpty) return list;
    return list.where((p) {
      return p.name.toLowerCase().contains(query) ||
          p.category.toLowerCase().contains(query) ||
          p.description.toLowerCase().contains(query);
    }).toList();
  });
});