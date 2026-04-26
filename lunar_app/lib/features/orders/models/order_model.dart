// lib/features/orders/models/order_model.dart

import 'package:cloud_firestore/cloud_firestore.dart';

class OrderItem {
  final String productId;
  final String productName;
  final double quantity;
  final String unit;
  final String grossWeight;
  final String netWeight;

  const OrderItem({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.unit,
    this.grossWeight = '',
    this.netWeight   = '',
  });

  Map<String, dynamic> toMap() => {
        'productId':   productId,
        'productName': productName,
        'quantity':    quantity,
        'unit':        unit,
        'grossWeight': grossWeight,
        'netWeight':   netWeight,
      };

  factory OrderItem.fromMap(Map<String, dynamic> map) =>
      OrderItem(
        productId:   map['productId']   as String? ?? '',
        productName: map['productName'] as String? ?? '',
        quantity:    (map['quantity']   as num?)?.toDouble() ?? 0,
        unit:        map['unit']        as String? ?? 'gram',
        grossWeight: map['grossWeight'] as String? ?? '',
        netWeight:   map['netWeight']   as String? ?? '',
      );
}

class OrderModel {
  final String id;
  final String userId;
  final String userName;
  final String userPhone;
  final String deliveryAddress;
  final List<OrderItem> items;
  final String status;
  final String notes;
  final DateTime createdAt;

  const OrderModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userPhone,
    required this.deliveryAddress,
    required this.items,
    required this.status,
    this.notes = '',
    required this.createdAt,
  });

  static const String statusPending    = 'pending';
  static const String statusConfirmed  = 'confirmed';
  static const String statusProcessing = 'processing';
  static const String statusDelivered  = 'delivered';
  static const String statusCancelled  = 'cancelled';

  // Total grams across all items
  double get totalGrams =>
      items.fold(0, (sum, i) => sum + i.quantity);

  Map<String, dynamic> toMap() => {
        'userId':          userId,
        'userName':        userName,
        'userPhone':       userPhone,
        'deliveryAddress': deliveryAddress,
        'items':           items.map((i) => i.toMap()).toList(),
        'status':          status,
        'notes':           notes,
        'createdAt':       FieldValue.serverTimestamp(),
      };

  factory OrderModel.fromMap(
          Map<String, dynamic> map, String docId) =>
      OrderModel(
        id:              docId,
        userId:          map['userId']          as String? ?? '',
        userName:        map['userName']         as String? ?? '',
        userPhone:       map['userPhone']        as String? ?? '',
        deliveryAddress: map['deliveryAddress']  as String? ?? '',
        items: (map['items'] as List? ?? [])
            .map((i) =>
                OrderItem.fromMap(i as Map<String, dynamic>))
            .toList(),
        status: map['status'] as String? ??
            OrderModel.statusPending,
        notes:     map['notes']     as String? ?? '',
        createdAt: map['createdAt'] is Timestamp
            ? (map['createdAt'] as Timestamp).toDate()
            : DateTime.now(),
      );
}
