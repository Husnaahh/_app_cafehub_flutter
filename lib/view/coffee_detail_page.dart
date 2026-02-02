import 'package:app_cafehub/view/payment_page.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/order_item.dart';
import '../models/cart_item.dart';
import 'cart_page.dart';
import 'order_confirmed_page.dart';

class CoffeeDetailPage extends StatelessWidget {
  final coffee;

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

                onPressed: () => _addToCart(context),
                child: const Text(
                  "Add to Cart",
                  style: TextStyle(fontSize: 19, color: Colors.white),
                ),
              ),
            ),

            const SizedBox(height: 8),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.brown),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () => _orderNow(context),
                child: const Text(
                  "Order Now",
                  style: TextStyle(fontSize: 18, color: Colors.brown),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _addToCart(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('current_user');

    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No user logged in')),
      );
      return;
    }

    final boxName = 'cart_$userId';

    Box<CartItem> cartBox;
    if (!Hive.isBoxOpen(boxName)) {
      cartBox = await Hive.openBox<CartItem>(boxName);
    } else {
      cartBox = Hive.box<CartItem>(boxName);
    }

    await cartBox.add(
      CartItem(
        name: coffee.name,
        price: coffee.price,
        quantity: 1,
        image: coffee.image,
      ),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Added to cart')),
    );

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CartPage()),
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

    final ordersBoxName = 'orders_$userId';
    Box<OrderItem> ordersBox;
    if (!Hive.isBoxOpen(ordersBoxName)) {
      ordersBox = await Hive.openBox<OrderItem>(ordersBoxName);
    } else {
      ordersBox = Hive.box<OrderItem>(ordersBoxName);
    }

    final order = OrderItem(
      userId: userId,
      name: coffee.name,
      price: coffee.price,
      quantity: 1,
      imageUrl: coffee.image,
      dateTime: DateTime.now(),
      status: 'Pending',
    );

    await ordersBox.add(order);

    final cartBoxName = 'cart_$userId';
    Box<CartItem> cartBox;
    if (!Hive.isBoxOpen(cartBoxName)) {
      cartBox = await Hive.openBox<CartItem>(cartBoxName);
    } else {
      cartBox = Hive.box<CartItem>(cartBoxName);
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PaymentPage(
          orderedItems: cartBox.values.toList(),
          userId: userId,
        ),
      ),
    );
  }
}