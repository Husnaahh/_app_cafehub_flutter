import 'dart:io';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/order_item.dart';
import 'cart_page.dart';
import 'home_page.dart';
import 'login_page.dart';
import 'orders_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String? _imagePath;

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _addressController = TextEditingController();

  String? currentUser;
  Box<OrderItem>? ordersBox;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    currentUser = prefs.getString('current_user');

    if (currentUser == null) return;

    if (!Hive.isBoxOpen('orders_$currentUser')) {
      ordersBox = await Hive.openBox<OrderItem>('orders_$currentUser');
    } else {
      ordersBox = Hive.box<OrderItem>('orders_$currentUser');
    }

    setState(() {
      _imagePath = prefs.getString('profile_image_$currentUser');
      _nameController.text =
          prefs.getString('profile_name_$currentUser') ?? 'User';
      _emailController.text =
          prefs.getString('profile_email_$currentUser') ?? currentUser!;
      _addressController.text =
          prefs.getString('profile_address_$currentUser') ?? '';
    });
  }

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: source);

    if (pickedFile != null && currentUser != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('profile_image_$currentUser', pickedFile.path);

      setState(() {
        _imagePath = pickedFile.path;
      });
    }
  }

  void _showImagePicker() {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Camera'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo),
              title: const Text('Gallery'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveProfile() async {
    if (currentUser == null) return;

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('profile_name_$currentUser', _nameController.text);
    await prefs.setString('profile_email_$currentUser', _emailController.text);
    await prefs.setString(
        'profile_address_$currentUser', _addressController.text);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile updated successfully')),
    );
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    String? userEmail = prefs.getString('current_user');

    if (userEmail != null) {
      await Hive.deleteBoxFromDisk('cart_$userEmail');
    }

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
          (_) => false,
    );
  }

  Widget _orderHistory() {
    if (ordersBox == null || ordersBox!.isEmpty) {
      return const Text("No orders yet ☕");
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: ordersBox!.length,
      itemBuilder: (context, index) {
        final order = ordersBox!.getAt(index)!;
        return Card(
          child: ListTile(
            leading: Image.asset(order.imageUrl,
                width: 40, height: 40, fit: BoxFit.cover),
            title: Text(order.name),
            subtitle: Text(
              "₹${order.price}\n${order.status}\n${order.dateTime}",
            ),
            isThreeLine: true,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF4EC),
      appBar: AppBar(
        title: const Text('My Profile'),
        backgroundColor: Colors.brown,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Center(
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 60,
                    backgroundColor: Colors.brown.shade200,
                    backgroundImage:
                    _imagePath != null ? FileImage(File(_imagePath!)) : null,
                    child: _imagePath == null
                        ? const Icon(Icons.person,
                        size: 60, color: Colors.white)
                        : null,
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: GestureDetector(
                      onTap: _showImagePicker,
                      child: CircleAvatar(
                        radius: 18,
                        backgroundColor: Colors.brown,
                        child: const Icon(Icons.camera_alt,
                            size: 18, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Name', filled: true),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: _emailController,
              readOnly: true,
              decoration: const InputDecoration(labelText: 'Email', filled: true),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: _addressController,
              maxLines: 2,
              decoration:
              const InputDecoration(labelText: 'Address', filled: true),
            ),

            const SizedBox(height: 25),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.brown,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: _saveProfile,
                child: const Text(
                  'Save Profile',
                  style: TextStyle(color: Colors.white, fontSize: 18),
                ),
              ),
            ),

            const SizedBox(height: 30),

            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "My Orders",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),

            const SizedBox(height: 10),

            _orderHistory(),

            const SizedBox(height: 30),

            TextButton.icon(
              onPressed: _logout,
              icon: const Icon(Icons.logout, color: Colors.red),
              label: const Text('Logout',
                  style: TextStyle(color: Colors.red)),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 3,
        selectedItemColor: Colors.brown,
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          if (index == 0) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const HomePage()),
            );
          } else if (index == 1) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                  builder: (_) => OrdersPage(userId: currentUser ?? "")),
            );
          } else if (index == 2) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const CartPage()),
            );
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.receipt), label: ""),
          BottomNavigationBarItem(
              icon: Icon(Icons.shopping_cart), label: "Cart"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Account"),
        ],
      ),
    );
  }
}
