// lib/features/orders/providers/order_provider.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../models/order_model.dart';

// ── Cart ──────────────────────────────────────────────────────────────────────
final cartProvider =
    StateNotifierProvider<CartNotifier, List<OrderItem>>(
        (ref) => CartNotifier());

class CartNotifier extends StateNotifier<List<OrderItem>> {
  CartNotifier() : super([]);

  void addItem(OrderItem item) {
    final idx = state
        .indexWhere((i) => i.productId == item.productId);
    if (idx >= 0) {
      state = [
        for (int i = 0; i < state.length; i++)
          if (i == idx)
            OrderItem(
              productId:   state[i].productId,
              productName: state[i].productName,
              quantity:    state[i].quantity + item.quantity,
              unit:        state[i].unit,
              grossWeight: state[i].grossWeight,
              netWeight:   state[i].netWeight,
            )
          else
            state[i]
      ];
    } else {
      state = [...state, item];
    }
  }

  void removeItem(String productId) {
    state = state
        .where((i) => i.productId != productId)
        .toList();
  }

  void updateQuantity(String productId, double qty) {
    if (qty <= 0) {
      removeItem(productId);
      return;
    }
    state = [
      for (final item in state)
        if (item.productId == productId)
          OrderItem(
            productId:   item.productId,
            productName: item.productName,
            quantity:    qty,
            unit:        item.unit,
            grossWeight: item.grossWeight,
            netWeight:   item.netWeight,
          )
        else
          item
    ];
  }

  void clear() => state = [];

  double get totalGrams =>
      state.fold(0, (sum, i) => sum + i.quantity);
}

// ── Order history ─────────────────────────────────────────────────────────────
final orderHistoryProvider =
    StreamProvider<List<OrderModel>>((ref) {
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (uid == null) return const Stream.empty();

  return FirebaseFirestore.instance
      .collection('orders')
      .where('userId', isEqualTo: uid)
      .snapshots()
      .map((snap) {
    final orders = snap.docs
        .map((d) => OrderModel.fromMap(d.data(), d.id))
        .toList();
    orders.sort(
        (a, b) => b.createdAt.compareTo(a.createdAt));
    return orders;
  });
});

// ── Place order state ─────────────────────────────────────────────────────────
class PlaceOrderState {
  final bool isLoading;
  final String? error;
  final String? orderId;

  const PlaceOrderState({
    this.isLoading = false,
    this.error,
    this.orderId,
  });

  PlaceOrderState copyWith({
    bool? isLoading,
    String? error,
    String? orderId,
  }) =>
      PlaceOrderState(
        isLoading: isLoading ?? this.isLoading,
        error:     error,
        orderId:   orderId ?? this.orderId,
      );
}

final placeOrderProvider = StateNotifierProvider<
    PlaceOrderNotifier,
    PlaceOrderState>((ref) => PlaceOrderNotifier(ref));

class PlaceOrderNotifier
    extends StateNotifier<PlaceOrderState> {
  PlaceOrderNotifier(this._ref)
      : super(const PlaceOrderState());

  final Ref _ref;
  final _firestore = FirebaseFirestore.instance;

  Future<String?> placeOrder({
    required String userName,
    required String userPhone,
    required String deliveryAddress,
    required List<OrderItem> items,
    String? notes,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      state = state.copyWith(
          isLoading: false, error: 'Not logged in.');
      return null;
    }

    if (items.isEmpty) {
      state = state.copyWith(
          isLoading: false,
          error: 'No items in order.');
      return null;
    }

    try {
      final orderId =
          const Uuid().v4().substring(0, 8).toUpperCase();

      final orderData = <String, dynamic>{
        'orderId':         orderId,
        'userId':          uid,
        'userName':        userName,
        'userPhone':       userPhone,
        'deliveryAddress': deliveryAddress,
        'items': items.map((i) => i.toMap()).toList(),
        'status':    OrderModel.statusPending,
        'notes':     notes ?? '',
        'createdAt': FieldValue.serverTimestamp(),
      };

      debugPrint('Placing order: $orderId');

      await _firestore
          .collection('orders')
          .doc(orderId)
          .set(orderData);

      debugPrint('Order placed: $orderId');

      _ref.read(cartProvider.notifier).clear();
      state =
          state.copyWith(isLoading: false, orderId: orderId);
      return orderId;
    } catch (e) {
      debugPrint('placeOrder error: $e');
      state =
          state.copyWith(isLoading: false, error: e.toString());
      return null;
    }
  }

  void reset() => state = const PlaceOrderState();
}
