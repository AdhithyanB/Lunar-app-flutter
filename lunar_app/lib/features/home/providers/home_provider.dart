// lib/features/home/providers/home_provider.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// ── Banners ───────────────────────────────────────────────────────────────────
final bannersProvider =
    StreamProvider<List<Map<String, dynamic>>>((ref) {
  return FirebaseFirestore.instance
      .collection('banners')
      .snapshots()
      .map((snap) {
    final docs =
        snap.docs.map((d) => d.data()).toList();
    docs.sort((a, b) =>
        ((a['order'] as num?) ?? 0)
            .compareTo((b['order'] as num?) ?? 0));
    return docs;
  });
});

// ── Categories ────────────────────────────────────────────────────────────────
final categoriesProvider =
    StreamProvider<List<Map<String, dynamic>>>((ref) {
  return FirebaseFirestore.instance
      .collection('categories')
      .snapshots()
      .map((snap) {
    final docs = snap.docs
        .map((d) => {'id': d.id, ...d.data()})
        .toList();
    docs.sort((a, b) =>
        ((a['order'] as num?) ?? 0)
            .compareTo((b['order'] as num?) ?? 0));
    return docs;
  });
});

// ── Gold Price ────────────────────────────────────────────────────────────────
final goldPriceProvider =
    StreamProvider<Map<String, dynamic>>((ref) {
  return FirebaseFirestore.instance
      .collection('goldPrice')
      .snapshots()
      .map((snap) {
    if (snap.docs.isEmpty) {
      return <String, dynamic>{
        'pricePerGram22k': 0,
        'pricePerGram24k': 0,
        'pricePerSovereign': 0,
        'date': '',
      };
    }
    final docs =
        snap.docs.map((d) => d.data()).toList();
    docs.sort((a, b) =>
        (b['date'] as String? ?? '')
            .compareTo(a['date'] as String? ?? ''));
    return docs.first;
  });
});
