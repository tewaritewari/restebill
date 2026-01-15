import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/order.dart';
import '../services/receipt_service.dart';
import '../services/settings_service.dart';

class OrderDetailsScreen extends StatelessWidget {
  final OrderModel order;

  const OrderDetailsScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final settingsService = Provider.of<SettingsService>(context, listen: false);
    final receiptService = ReceiptService(settingsService);

    return Scaffold(
      appBar: AppBar(
        title: Text('Order #${order.id}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.print),
            onPressed: () => receiptService.printReceipt(order),
          ),
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () => receiptService.shareReceipt(order),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          Text('Date: ${order.createdAt}'),
          Text('Customer: ${order.customerName}'),
          const Divider(),
          ...order.items.map(
            (item) => ListTile(
              title: Text(item.name),
              subtitle: Text('Qty: ${item.quantity}'),
              trailing: Text('\$${(item.price * item.quantity).toStringAsFixed(2)}'),
            ),
          ),
          const Divider(),
          ListTile(
            title: const Text('Total', style: TextStyle(fontWeight: FontWeight.bold)),
            trailing: Text('\$${order.totalAmount.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
