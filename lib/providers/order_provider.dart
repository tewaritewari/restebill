import 'package:flutter/material.dart';
import '../models/order.dart';
import '../models/menu_item.dart';
import '../services/database_helper.dart';

class OrderProvider with ChangeNotifier {
  List<OrderModel> _orders = [];
  final Map<int, MenuItemModel> _cart = {};
  String? _customerName;
  String? _customerContact;

  List<OrderModel> get orders => _orders;
  Map<int, MenuItemModel> get cart => _cart;
  String? get customerName => _customerName;
  String? get customerContact => _customerContact;

  Future<void> loadOrders() async {
    final db = await DatabaseHelper().database;
    final data = await db.query('orders');
    _orders = data.map((row) => OrderModel.fromMap(row)).toList();
    notifyListeners();
  }

  void setCustomerDetails(String name, String contact) {
    _customerName = name;
    _customerContact = contact;
    notifyListeners();
  }

  void addItem(MenuItemModel item) {
    if (item.id == null) return;
    if (_cart.containsKey(item.id)) {
      increaseItem(item.id!);
    } else {
      _cart.putIfAbsent(
        item.id!,
        () => MenuItemModel(
          id: item.id,
          name: item.name,
          price: item.price,
          gst: item.gst,
          image: item.image,
          quantity: 1,
        ),
      );
    }
    notifyListeners();
  }

  void increaseItem(int itemId) {
    _cart.update(
      itemId,
      (existingCartItem) => MenuItemModel(
        id: existingCartItem.id,
        name: existingCartItem.name,
        price: existingCartItem.price,
        gst: existingCartItem.gst,
        image: existingCartItem.image,
        quantity: existingCartItem.quantity + 1,
      ),
    );
    notifyListeners();
  }

  void decreaseItem(int itemId) {
    if (_cart.containsKey(itemId) && _cart[itemId]!.quantity > 1) {
      _cart.update(
        itemId,
        (existingCartItem) => MenuItemModel(
          id: existingCartItem.id,
          name: existingCartItem.name,
          price: existingCartItem.price,
          gst: existingCartItem.gst,
          image: existingCartItem.image,
          quantity: existingCartItem.quantity - 1,
        ),
      );
    } else {
      removeItem(itemId);
    }
    notifyListeners();
  }

  void removeItem(int itemId) {
    _cart.remove(itemId);
    notifyListeners();
  }

  void clearCart() {
    _cart.clear();
    notifyListeners();
  }

  double get totalAmount {
    var total = 0.0;
    _cart.forEach((key, cartItem) {
      total += cartItem.price * cartItem.quantity;
    });
    return total;
  }

  Future<OrderModel> addOrder() async {
    final order = OrderModel(
      items: _cart.values.toList(),
      totalAmount: totalAmount,
      isPaid: true,
      customerName: _customerName ?? 'Walk-in',
      customerContact: _customerContact,
      createdAt: DateTime.now(),
    );
    final db = await DatabaseHelper().database;
    final id = await db.insert('orders', order.toMap());
    final newOrder = order.copyWith(id: id);
    _cart.clear();
    _customerName = null;
    _customerContact = null;
    loadOrders();
    notifyListeners();
    return newOrder;
  }

  Map<String, Map<String, dynamic>> get itemSalesBreakdown {
    final Map<String, Map<String, dynamic>> sales = {};
    for (var order in _orders) {
      for (var item in order.items) {
        if (sales.containsKey(item.name)) {
          sales[item.name]!['quantity'] += item.quantity;
          sales[item.name]!['revenue'] += item.price * item.quantity;
        } else {
          sales[item.name] = {
            'quantity': item.quantity,
            'revenue': item.price * item.quantity,
          };
        }
      }
    }
    return sales;
  }

  MapEntry<String, Map<String, dynamic>>? get bestSellingItem {
    final sales = itemSalesBreakdown;
    if (sales.isEmpty) {
      return null;
    }
    return sales.entries.reduce((a, b) => a.value['quantity'] > b.value['quantity'] ? a : b);
  }
}
