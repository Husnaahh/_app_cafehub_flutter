import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/order_item.dart';
import 'orders_page.dart';
import 'home_page.dart';

class CoffeeDetailPage extends StatelessWidget {
  final Coffee coffee;

  const CoffeeDetailPage({super.key, required this.coffee});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(coffee.name),
        backgroundColor: Colors.brown,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.asset(
                coffee.image,
                height: 220,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              coffee.name,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "₹${coffee.price}",
              style: const TextStyle(
                fontSize: 18,
                color: Colors.brown,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              coffee.description,
              style: const TextStyle(fontSize: 15),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.brown,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () => _orderNow(context),
                child: const Text(
                  "Order Now",
                  style: TextStyle(fontSize: 19, color: Colors.white),
                ),
              ),
            ),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.brown),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () => _viewOrders(context),
                child: const Text(
                  "View Orders",
                  style: TextStyle(fontSize: 18, color: Colors.brown),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }


  Future<void> _orderNow(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('current_user');

    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No user logged in')),
      );
      return;
    }

    final boxName = 'orders_$userId';

    Box<OrderItem> ordersBox;
    if (!Hive.isBoxOpen(boxName)) {
      ordersBox = await Hive.openBox<OrderItem>(boxName);
    } else {
      ordersBox = Hive.box<OrderItem>(boxName);
    }

    await ordersBox.add(
      OrderItem(
        userId: userId,
        name: coffee.name,
        price: coffee.price,
        quantity: 1,
        imageUrl: coffee.image,
        dateTime: DateTime.now(),
        status: 'Pending',
      ),
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => OrdersPage(userId: userId),
      ),
    );
  }

  Future<void> _viewOrders(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('current_user');

    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No user logged in')),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => OrdersPage(userId: userId),
      ),
    );
  }

}

