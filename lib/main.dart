import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'models/cart_item.dart';
import 'models/order_item.dart';
import 'models/user_model.dart';
import 'view/splash_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  if (!Hive.isAdapterRegistered(1)) {
    Hive.registerAdapter(UserModelAdapter());
  }

  if (!Hive.isAdapterRegistered(2)) {
    Hive.registerAdapter(CartItemAdapter());
  }

  if (!Hive.isAdapterRegistered(3)) {
    Hive.registerAdapter(OrderItemAdapter());
  }

  await Hive.openBox<UserModel>('users');
  await Hive.openBox<CartItem>('cart');
  await Hive.openBox<OrderItem>('orders');

  runApp(MyApp());
}


class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Cafe Hub',
      home: SplashPage(),
    );
  }
}

