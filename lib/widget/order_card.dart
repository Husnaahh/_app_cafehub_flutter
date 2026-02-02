import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/order_item.dart';

class OrderCard extends StatelessWidget {
  final OrderItem order;

  const OrderCard({Key? key, required this.order}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Set status color
    Color statusColor;
    if (order.status == 'Delivered') {
      statusColor = Colors.green;
    } else if (order.status == 'Out For Delivery') {
      statusColor = Colors.orange;
    } else {
      statusColor = Colors.amber;
    }

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      elevation: 3,
      child: ListTile(
        contentPadding: const EdgeInsets.all(8),
        leading: order.imageUrl.isNotEmpty
            ? Image.network(
          order.imageUrl,
          width: 60,
          height: 60,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) =>
          const Icon(Icons.image, size: 60),
        )
            : const Icon(Icons.image, size: 60),
        title: Text(
          order.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('₹${order.price.toStringAsFixed(2)}'),
            Text('Qty: ${order.quantity}'),
            Text(DateFormat('dd MMM yyyy, hh:mm a').format(order.dateTime)),
          ],
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: statusColor,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            order.status,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}
