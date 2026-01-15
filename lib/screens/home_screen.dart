import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import 'settings_screen.dart';
import 'menu_editor_screen.dart';
import 'sales_report_screen.dart';
import 'expenses_screen.dart';
import 'take_order_screen.dart';
import 'order_history_screen.dart'; // Import the order history screen

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tewari Say Cheese'),
        actions: [
          IconButton(
            icon: Icon(themeProvider.themeMode == ThemeMode.dark
                ? Icons.light_mode
                : Icons.dark_mode),
            onPressed: () => themeProvider.toggleTheme(),
            tooltip: 'Toggle Theme',
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SettingsScreen(),
                ),
              );
            },
            tooltip: 'Settings',
          ),
        ],
      ),
      body: GridView.count(
        crossAxisCount: 2,
        padding: const EdgeInsets.all(16.0),
        mainAxisSpacing: 16.0,
        crossAxisSpacing: 16.0,
        children: [
          _buildDashboardCard(
            context,
            icon: Icons.shopping_cart,
            label: 'Take Order',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const TakeOrderScreen()),
              );
            },
          ),
          _buildDashboardCard(
            context,
            icon: Icons.edit,
            label: 'Menu Editor',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const MenuEditorScreen()),
              );
            },
          ),
          _buildDashboardCard(
            context,
            icon: Icons.bar_chart,
            label: 'Sales Report',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SalesReportScreen()),
              );
            },
          ),
          _buildDashboardCard(
            context,
            icon: Icons.money_off,
            label: 'Record Expense',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ExpensesScreen()),
              );
            },
          ),
          _buildDashboardCard(
            context,
            icon: Icons.history,
            label: 'Order History',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const OrderHistoryScreen()),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDashboardCard(BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 50, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 16),
            Text(
              label,
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
