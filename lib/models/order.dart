import 'dart:convert';
import 'menu_item.dart';

class OrderModel {
  int? id;
  String? customerName;
  String? customerContact;
  List<MenuItemModel> items;
  double totalAmount;
  bool isPaid;
  DateTime createdAt;

  OrderModel({
    this.id,
    this.customerName,
    this.customerContact,
    required this.items,
    required this.totalAmount,
    this.isPaid = true, // Default to paid
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'customerName': customerName,
      'customerContact': customerContact,
      'items': jsonEncode(items.map((item) => item.toMap()).toList()),
      'totalAmount': totalAmount,
      'isPaid': isPaid ? 1 : 0,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory OrderModel.fromMap(Map<String, dynamic> map) {
    return OrderModel(
      id: map['id'],
      customerName: map['customerName'],
      customerContact: map['customerContact'],
      items: (jsonDecode(map['items']) as List)
          .map((item) => MenuItemModel.fromMap(item))
          .toList(),
      totalAmount: map['totalAmount'],
      isPaid: map['isPaid'] == 1,
      createdAt: DateTime.parse(map['createdAt']),
    );
  }

  OrderModel copyWith({
    int? id,
    String? customerName,
    String? customerContact,
    List<MenuItemModel>? items,
    double? totalAmount,
    bool? isPaid,
    DateTime? createdAt,
  }) {
    return OrderModel(
      id: id ?? this.id,
      customerName: customerName ?? this.customerName,
      customerContact: customerContact ?? this.customerContact,
      items: items ?? this.items,
      totalAmount: totalAmount ?? this.totalAmount,
      isPaid: isPaid ?? this.isPaid,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
