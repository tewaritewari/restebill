import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/order_provider.dart';
import '../models/order.dart';

class AllOrdersScreen extends StatefulWidget {
  const AllOrdersScreen({super.key});

  @override
  AllOrdersScreenState createState() => AllOrdersScreenState();
}

class AllOrdersScreenState extends State<AllOrdersScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<OrderModel> _filteredOrders = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<OrderProvider>(context, listen: false).loadOrders().then((_) {
        setState(() {
          _filteredOrders = Provider.of<OrderProvider>(context, listen: false).orders;
        });
      });
    });
  }

  void _filterOrders(String query) {
    final orders = Provider.of<OrderProvider>(context, listen: false).orders;
    if (query.isEmpty) {
      setState(() {
        _filteredOrders = orders;
      });
    } else {
      setState(() {
        _filteredOrders = orders
            .where((order) =>
                order.customerName!.toLowerCase().contains(query.toLowerCase()))
            .toList();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('All Orders'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'Search by customer name',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.0),
                ),
              ),
              onChanged: _filterOrders,
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _filteredOrders.length,
              itemBuilder: (context, index) {
                final order = _filteredOrders[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                  child: ListTile(
                    title: Text('Order #${order.id}'),
                    subtitle: Text('Customer: ${order.customerName}\nTotal: ₹${order.totalAmount.toStringAsFixed(2)}'),
                    trailing: Text(order.isPaid ? 'Paid' : 'Unpaid', style: TextStyle(color: order.isPaid ? Colors.green : Colors.red)),
                    onTap: () {
                      // TODO: Implement order details screen
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
