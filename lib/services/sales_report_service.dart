import 'dart:io';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../providers/order_provider.dart';
import '../providers/expense_provider.dart';
import '../services/settings_service.dart';

class SalesReportService {
  final OrderProvider orderProvider;
  final ExpenseProvider expenseProvider;
  final SettingsService settingsService;

  SalesReportService({
    required this.orderProvider,
    required this.expenseProvider,
    required this.settingsService,
  });

  Future<void> shareReport() async {
    final pdf = await _generatePdf();
    final output = await getTemporaryDirectory();
    final file = File("${output.path}/sales_report.pdf");
    await file.writeAsBytes(await pdf.save());
    await OpenFile.open(file.path);
  }

  Future<pw.Document> _generatePdf() async {
    final pdf = pw.Document();
    final settings = settingsService.settings;

    final totalSales = orderProvider.orders
        .fold(0.0, (sum, order) => sum + order.totalAmount);
    final totalExpenses = expenseProvider.expenses
        .fold(0.0, (sum, expense) => sum + expense.amount);
    final netProfit = totalSales - totalExpenses;

    final bestSelling = orderProvider.bestSellingItem;
    final salesBreakdown = orderProvider.itemSalesBreakdown;

    pdf.addPage(
      pw.MultiPage(
        build: (pw.Context context) => [
          pw.Text(settings['cafeName'] ?? 'Cafe Name', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 24)),
          pw.Text(settings['cafeAddress'] ?? 'Cafe Address'),
          pw.SizedBox(height: 20),
          pw.Text('Sales Report', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 20)),
          pw.Divider(),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text('Total Sales:'),
              pw.Text('\$${totalSales.toStringAsFixed(2)}'),
            ],
          ),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text('Total Expenses:'),
              pw.Text('\$${totalExpenses.toStringAsFixed(2)}'),
            ],
          ),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text('Net Profit:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.Text('\$${netProfit.toStringAsFixed(2)}', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            ],
          ),
          pw.Divider(),
          if (bestSelling != null)
            pw.Row(
              children: [
                pw.Text('Best Selling Item: ', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                pw.Text('${bestSelling.key} (Sold: ${bestSelling.value})'),
              ],
            ),
          pw.SizedBox(height: 20),
          pw.Text('Item Sales Breakdown', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 16)),
          pw.Table.fromTextArray(
            context: context,
            data: <List<String>>[
              ['Item', 'Quantity Sold'],
              ...salesBreakdown.entries.map((entry) => [entry.key, entry.value.toString()])
            ],
          ),
        ],
      ),
    );

    return pdf;
  }
}
