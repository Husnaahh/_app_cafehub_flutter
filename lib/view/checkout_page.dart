import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/cart_item.dart';
import '../models/order_item.dart';
import 'home_page.dart';
import 'cart_page.dart';
import 'profile_page.dart';
import 'payment_page.dart';
import 'orders_page.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  Box<CartItem>? cartBox;
  String userId = '';
  final double deliveryFee = 20;

  @override
  void initState() {
    super.initState();
    loadCart();
  }

  Future<void> loadCart() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getString('current_user');
    if (id == null) return;

    userId = id;

    if (!Hive.isBoxOpen('cart_$userId')) {
      cartBox = await Hive.openBox<CartItem>('cart_$userId');
    } else {
      cartBox = Hive.box<CartItem>('cart_$userId');
    }

    setState(() {});
  }

  double get subtotal {
    if (cartBox == null) return 0;
    return cartBox!.values.fold(
      0,
          (sum, item) => sum + (item.price * item.quantity),
    );
  }

  void _onNavTap(int index) {
    if (index == 0) {
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => const HomePage()));
    } else if (index == 1) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => OrdersPage(userId: userId)),
      );
    } else if (index == 2) {
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => const CartPage()));
    } else if (index == 3) {
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => const ProfilePage()));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (cartBox == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xffFAF6F3),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.check_box_outlined, color: Colors.brown),
            SizedBox(width: 8),
            Text(
              "Checkout",
              style: TextStyle(color: Colors.brown, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
      body: cartBox!.isEmpty
          ? const Center(child: Text("Cart is empty ☕"))
          : Padding(
        padding: const EdgeInsets.only(bottom: 120),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ...cartBox!.values.map(_orderItem).toList(),
            const Divider(),
            _priceRow("Subtotal", subtotal),
            _priceRow("Delivery Fee", deliveryFee),
            const Divider(),
            _priceRow("Total", subtotal + deliveryFee, isTotal: true),
          ],
        ),
      ),
      bottomSheet: cartBox!.isEmpty
          ? null
          : Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8)],
        ),
        child: SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.brown,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30)),
            ),
            onPressed: () {
              if (cartBox == null || cartBox!.isEmpty) return;

              // Navigate to PaymentPage with cart items
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PaymentPage(
                    orderedItems: cartBox!.values.toList(),
                    userId: userId,
                  ),
                ),
              );
            },
            child: const Text(
              "Place Order",
              style: TextStyle(fontSize: 18, color: Colors.white),
            ),
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 1,
        selectedItemColor: Colors.brown,
        unselectedItemColor: Colors.grey,
        onTap: _onNavTap,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.receipt), label: ""),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_cart), label: "Cart"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Account"),
        ],
      ),
    );
  }

  Widget _orderItem(CartItem item) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        leading:
        Image.asset(item.image, width: 50, height: 50, fit: BoxFit.cover),
        title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text("₹${item.price} × ${item.quantity}"),
        trailing: Text("₹${item.price * item.quantity}",
            style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _priceRow(String label, double amount, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(
                  fontSize: isTotal ? 16 : 14,
                  fontWeight: isTotal ? FontWeight.bold : FontWeight.normal)),
          Text("₹${amount.toStringAsFixed(0)}",
              style: TextStyle(
                  fontSize: isTotal ? 16 : 14,
                  fontWeight: isTotal ? FontWeight.bold : FontWeight.normal)),
        ],
      ),
    );
  }
}
