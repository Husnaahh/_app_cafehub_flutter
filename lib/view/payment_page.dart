import 'package:flutter/material.dart';
import '../models/cart_item.dart';
import 'order_confirmed_page.dart';

class PaymentPage extends StatefulWidget {
  final List<CartItem> orderedItems;
  final String userId;

  const PaymentPage({
    super.key,
    required this.orderedItems,
    required this.userId,
  });

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  String paymentMethod = 'COD';

  @override
  Widget build(BuildContext context) {
    double subtotal = widget.orderedItems.fold(
      0,
          (sum, item) => sum + (item.price * item.quantity),
    );
    double deliveryFee = 20;
    double total = subtotal + deliveryFee;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment'),
        backgroundColor: Colors.brown,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              "Select Payment Method",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ListTile(
              title: const Text('Cash on Delivery'),
              leading: Radio<String>(
                value: 'COD',
                groupValue: paymentMethod,
                onChanged: (val) {
                  setState(() {
                    paymentMethod = val!;
                  });
                },
              ),
            ),
            ListTile(
              title: const Text('Online Payment'),
              leading: Radio<String>(
                value: 'Online',
                groupValue: paymentMethod,
                onChanged: (val) {
                  setState(() {
                    paymentMethod = val!;
                  });
                },
              ),
            ),
            const Spacer(),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text("Subtotal: ₹${subtotal.toStringAsFixed(0)}"),
                Text("Delivery Fee: ₹${deliveryFee.toStringAsFixed(0)}"),
                Text(
                  "Total: ₹${total.toStringAsFixed(0)}",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.brown),
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => OrderConfirmedPage(
                          orderedItems: widget.orderedItems,
                        ),
                      ),
                    );
                  },
                  child: const Text("Pay Now", style: TextStyle(color: Colors.white),),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
