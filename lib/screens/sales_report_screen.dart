import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/order_provider.dart';
import '../providers/expense_provider.dart';
import '../services/sales_report_service.dart';
import '../services/settings_service.dart';

class SalesReportScreen extends StatefulWidget {
  const SalesReportScreen({super.key});

  @override
  State<SalesReportScreen> createState() => _SalesReportScreenState();
}

class _SalesReportScreenState extends State<SalesReportScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<OrderProvider>(context, listen: false).loadOrders();
      Provider.of<ExpenseProvider>(context, listen: false).loadExpenses();
    });
  }

  @override
  Widget build(BuildContext context) {
    final orderProvider = Provider.of<OrderProvider>(context);
    final expenseProvider = Provider.of<ExpenseProvider>(context);
    final settingsService = Provider.of<SettingsService>(context, listen: false);

    final salesReportService = SalesReportService(
      orderProvider: orderProvider,
      expenseProvider: expenseProvider,
      settingsService: settingsService,
    );

    final totalSales = orderProvider.orders
        .fold(0.0, (sum, order) => sum + order.totalAmount);
    final totalExpenses = expenseProvider.expenses
        .fold(0.0, (sum, expense) => sum + expense.amount);
    final netProfit = totalSales - totalExpenses;

    final bestSelling = orderProvider.bestSellingItem;
    final salesBreakdown = orderProvider.itemSalesBreakdown;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sales Report'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () => salesReportService.shareReport(),
            tooltip: 'Export Report',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          Row(
            children: [
              Expanded(
                child: _buildSummaryCard(
                  'Total Sales',
                  '\$${totalSales.toStringAsFixed(2)}',
                  Icons.trending_up,
                  Colors.green,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildSummaryCard(
                  'Total Expenses',
                  '\$${totalExpenses.toStringAsFixed(2)}',
                  Icons.trending_down,
                  Colors.red,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildSummaryCard(
            'Net Profit',
            '\$${netProfit.toStringAsFixed(2)}',
            Icons.attach_money,
            Colors.blue,
          ),
          const SizedBox(height: 24),
          if (bestSelling != null)
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Best Selling Item',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Icon(Icons.star, color: Colors.amber, size: 28),
                        const SizedBox(width: 10),
                        Text(
                          '${bestSelling.key} (Sold: ${bestSelling.value['quantity']})',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 24),
          Text(
            'Item Sales Breakdown',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 10),
          if (salesBreakdown.isEmpty)
            const Center(child: Text('No sales data available.'))
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: salesBreakdown.length,
              itemBuilder: (context, index) {
                final item = salesBreakdown.entries.elementAt(index);
                final itemName = item.key;
                final itemData = item.value;
                final quantity = itemData['quantity'];
                final revenue = itemData['revenue'];

                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  child: ListTile(
                    leading: const Icon(Icons.fastfood, color: Colors.deepPurple),
                    title: Text(itemName, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('Revenue: \$${revenue.toStringAsFixed(2)}'),
                    trailing: Text(
                      'Sold: $quantity',
                      style: const TextStyle(fontSize: 16, color: Colors.black54),
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(
      String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                Icon(icon, color: color, size: 28),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
  }
}
