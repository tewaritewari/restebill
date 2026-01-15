import 'package:cafe_pos/screens/receipt_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';
import '../models/order.dart';
import '../providers/order_provider.dart';
import '../services/settings_service.dart';
import 'dart:developer' as developer;

class QrCodeScreen extends StatelessWidget {
  const QrCodeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    final settings = Provider.of<SettingsService>(context).settings;

    final upiString = 'upi://pay?pa=${settings['upiId']}&pn=${settings['cafeName']}&am=${orderProvider.totalAmount.toStringAsFixed(2)}&cu=INR&tn=Order';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan to Pay'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Total: \$${orderProvider.totalAmount.toStringAsFixed(2)}',
              style: Theme.of(context).textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            Center(
              child: QrImageView(
                data: upiString,
                version: QrVersions.auto,
                size: 250.0,
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              icon: const Icon(Icons.share),
              label: const Text('Share Payment Details'),
              onPressed: () {
                Share.share(
                  'Please pay \$${orderProvider.totalAmount.toStringAsFixed(2)} for your order. UPI: ${settings['upiId']}',
                  subject: 'Payment for your order at ${settings['cafeName']}',
                );
              },
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () async {
                developer.log('Payment Complete button pressed.', name: 'QrCodeScreen');
                try {
                  if (orderProvider.cart.isEmpty) {
                    developer.log('Cart is empty, cannot proceed.', name: 'QrCodeScreen', level: 900);
                    if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Your cart is empty. Cannot complete payment.')),
                        );
                    }
                    return;
                  }

                  developer.log('Cart contents: ${orderProvider.cart}', name: 'QrCodeScreen');
                  developer.log('Adding order...', name: 'QrCodeScreen');
                  final OrderModel newOrder = await orderProvider.addOrder();
                  developer.log('Order added successfully: ${newOrder.id}', name: 'QrCodeScreen');

                  if (context.mounted) {
                    developer.log('Navigating to ReceiptScreen...', name: 'QrCodeScreen');
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder: (context) => ReceiptScreen(order: newOrder),
                      ),
                    );
                  } else {
                    developer.log('Context is not mounted, cannot navigate.', name: 'QrCodeScreen', level: 1000);
                  }
                } catch (e, s) {
                  developer.log(
                    'An error occurred during payment completion.',
                    name: 'my_app.payment',
                    level: 1000, // SEVERE
                    error: e,
                    stackTrace: s,
                  );
                   if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('An error occurred: $e')),
                      );
                   }
                }
              },
              child: const Text('Payment Complete'),
            ),
          ],
        ),
      ),
    );
  }
}
