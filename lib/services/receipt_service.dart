import 'dart:io';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import '../models/order.dart';
import '../services/settings_service.dart';

class ReceiptService {
  final SettingsService settingsService;

  ReceiptService(this.settingsService);

  Future<void> printReceipt(OrderModel order) async {
    final pdf = await _generatePdf(order);
    await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdf.save());
  }

  Future<void> shareReceipt(OrderModel order) async {
    final pdf = await _generatePdf(order);
    final output = await getTemporaryDirectory();
    final file = File("${output.path}/receipt_${order.id}.pdf");
    await file.writeAsBytes(await pdf.save());
    await Share.shareXFiles([
      XFile(file.path)
    ], subject: 'Your receipt from ${settingsService.settings['cafeName']}');
  }

  Future<pw.Document> _generatePdf(OrderModel order) async {
    final pdf = pw.Document();
    final settings = settingsService.settings;

    pdf.addPage(
      pw.Page(
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(settings['cafeName'] ?? 'Cafe Name', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 24)),
              pw.Text(settings['cafeAddress'] ?? 'Cafe Address'),
              pw.SizedBox(height: 20),
              pw.Text('Order ID: ${order.id}'),
              pw.Text('Date: ${order.createdAt}'),
              if (order.customerName != null && order.customerName != 'Walk-in') ...[
                pw.Text('Customer: ${order.customerName}'),
                if (order.customerContact != null)
                  pw.Text('Contact: ${order.customerContact}'),
              ],
              pw.Divider(),
              pw.Table.fromTextArray(
                context: context,
                data: <List<String>>[
                  ['Item', 'Qty', 'Price', 'Total'],
                  ...order.items.map((item) => [
                        item.name,
                        item.quantity.toString(),
                        item.price.toStringAsFixed(2),
                        (item.price * item.quantity).toStringAsFixed(2),
                      ])
                ],
              ),
              pw.Divider(),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.end,
                children: [
                  pw.Text('Total: ', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                  pw.Text('\$${order.totalAmount.toStringAsFixed(2)}'),
                ],
              ),
              pw.SizedBox(height: 20),
              pw.Text('Thank you for your visit!'),
            ],
          );
        },
      ),
    );

    return pdf;
  }
}
