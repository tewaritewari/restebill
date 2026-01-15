import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/order.dart';
import '../services/receipt_service.dart';
import '../services/settings_service.dart';

class ReceiptScreen extends StatelessWidget {
  final OrderModel order;

  const ReceiptScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final settingsService = Provider.of<SettingsService>(context);
    final receiptService = ReceiptService(settingsService);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Receipt'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              settingsService.settings['cafeName'] ?? 'Cafe Name',
              style: Theme.of(context).textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
            Text(
              settingsService.settings['cafeAddress'] ?? 'Cafe Address',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            Text('Order ID: ${order.id}'),
            Text('Date: ${order.createdAt}'),
            if (order.customerName != null && order.customerName != 'Walk-in') ...[
              Text('Customer: ${order.customerName}'),
              if (order.customerContact != null)
                Text('Contact: ${order.customerContact}'),
            ],
            const Divider(),
            DataTable(
              columns: const [
                DataColumn(label: Text('Item')),
                DataColumn(label: Text('Qty'), numeric: true),
                DataColumn(label: Text('Price'), numeric: true),
                DataColumn(label: Text('Total'), numeric: true),
              ],
              rows: order.items.map((item) {
                return DataRow(
                  cells: [
                    DataCell(Text(item.name)),
                    DataCell(Text(item.quantity.toString())),
                    DataCell(Text(item.price.toStringAsFixed(2))),
                    DataCell(Text((item.price * item.quantity).toStringAsFixed(2))),
                  ],
                );
              }).toList(),
            ),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  'Total: ',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                Text(
                  '\$${order.totalAmount.toStringAsFixed(2)}',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Text(
              'Thank you for your visit!',
              textAlign: TextAlign.center,
            ),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: () => receiptService.printReceipt(order),
                  icon: const Icon(Icons.print),
                  label: const Text('Print'),
                ),
                ElevatedButton.icon(
                  onPressed: () => receiptService.shareReceipt(order),
                  icon: const Icon(Icons.share),
                  label: const Text('Share'),
                ),
              ],
            ),
            const SizedBox(height: 16),
             Center(
              child: TextButton(
                onPressed: () {
                   Navigator.of(context).popUntil((route) => route.isFirst);
                },
                child: const Text('Done'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
