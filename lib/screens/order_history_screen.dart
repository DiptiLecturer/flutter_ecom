
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/order_provider.dart';
import '../models/order.dart';

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  State<OrderHistoryScreen> createState() =>
      _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OrderProvider>().loadOrders();
    });
  }

  String formatDate(String date) {
    final parsed = DateTime.parse(date);

    return '${parsed.day}/${parsed.month}/${parsed.year} '
        '${parsed.hour}:${parsed.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {

    final provider = context.watch<OrderProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Order History'),
      ),

      body: provider.isLoading
          ? const Center(
        child: CircularProgressIndicator(),
      )
          : provider.orders.isEmpty
          ? const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.shopping_bag_outlined,
              size: 80,
              color: Colors.grey,
            ),
            SizedBox(height: 15),
            Text(
              'No orders found!',
              style: TextStyle(fontSize: 18),
            ),
          ],
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(15),

        itemCount: provider.orders.length,

        itemBuilder: (context, index) {

          final order = provider.orders[index];

          return OrderCard(
            order: order,
            date: formatDate(order.orderDate),
          );
        },
      ),
    );
  }
}

class OrderCard extends StatelessWidget {

  final Order order;
  final String date;

  const OrderCard({
    super.key,
    required this.order,
    required this.date,
  });

  @override
  Widget build(BuildContext context) {

    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 15),

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),

      child: Padding(
        padding: const EdgeInsets.all(15),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Order #${order.id}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                  ),
                ),

                const Chip(
                  label: Text('Successful'),
                  backgroundColor: Color(0xFFDCFCE7),
                ),
              ],
            ),

            const Divider(),

            Text('Date: $date'),

            const SizedBox(height: 5),

            Text('Payment: ${order.paymentMethod}'),

            const SizedBox(height: 5),

            Text('Phone: ${order.phone}'),

            const SizedBox(height: 5),

            Text('Total Items: ${order.totalQuantity}'),

            const SizedBox(height: 10),

            Text(
              'Total: \$${order.totalAmount.toStringAsFixed(2)}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 19,
                color: Colors.green,
              ),
            ),

            const SizedBox(height: 10),

            SizedBox(
              width: double.infinity,

              child: OutlinedButton(
                onPressed: () {
                  showOrderDetails(context, order);
                },

                child: const Text('View Order Details'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void showOrderDetails(
      BuildContext context,
      Order order,
      ) {

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,

      builder: (context) {

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),

            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [

                Text(
                  'Order #${order.id} Details',
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 15),

                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: order.items.length,

                    itemBuilder: (context, index) {

                      final item = order.items[index];

                      return ListTile(
                        leading: Image.network(
                          item['image'],
                          width: 50,
                          height: 50,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) =>
                          const Icon(Icons.image),
                        ),

                        title: Text(
                          item['title'],
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),

                        subtitle: Text(
                          'Quantity: ${item['quantity']}',
                        ),

                        trailing: Text(
                          '\$${((item['price'] as num) * (item['quantity'] as int)).toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const Divider(),

                Text(
                  'Total: \$${order.totalAmount.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),

                const SizedBox(height: 15),
              ],
            ),
          ),
        );
      },
    );
  }
}
