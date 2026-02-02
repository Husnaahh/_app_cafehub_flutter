import 'package:app_cafehub/view/profile_page.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/cart_item.dart';
import '../models/order_item.dart';
import 'cart_page.dart';
import 'coffee_detail_page.dart' show CoffeeDetailPage;
import 'orders_page.dart';

Future<Box<CartItem>> getCurrentUserCart() async {
  final prefs = await SharedPreferences.getInstance();
  String? userId = prefs.getString('current_user');

  if (userId == null) {
    throw Exception('No user logged in');
  }

  return await Hive.openBox<CartItem>('cart_$userId');
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String selectedCategory = 'All';
  String searchQuery = '';

  final Map<String, List<Coffee>> coffeeData = {
    "Cappuccino": [
      Coffee(
        name: "Cappuccino Cinnamon",
        price: 120.0,
        image: "assets/images/cappuccino1.jpeg",
        description: "Rich espresso blended with steamed milk and cinnamon flavor. Perfect balance of sweetness and strong coffee taste.",
      ),
      Coffee(
        name: "Cappuccino Vanilla",
        price: 110.0,
        image: "assets/images/vanilla.jpeg",
        description: "A perfect blend of rich espresso, steamed milk, and velvety foam, lightly sweetened with natural vanilla syrup.",
      ),
      Coffee(
        name: "Cappuccino Almond",
        price: 100.0,
        image: "assets/images/almond.jpeg",
        description: "A smooth espresso-based delight, blended with steamed milk and topped with creamy almond syrup. Nutty, aromatic, and lightly sweet – perfect for a cozy coffee break.",
      ),
      Coffee(
        name: "Cappuccino Caramel",
        price: 130.0,
        image: "assets/images/caramel.jpeg",
        description: "A rich espresso layered with steamed milk and topped with velvety caramel syrup, creating a sweet, smooth, and indulgent coffee experience. Perfect for anyone who loves a touch of sweetness in their cup.",
      ),
      Coffee(
          name: "Cappuccino Classic",
          price: 90.0,
          image: "assets/images/classic.jpeg",
          description: "The timeless coffee favorite – rich espresso perfectly balanced with steamed milk and a light frothy top. Smooth, bold, and comforting, it’s the perfect start to your day or a cozy afternoon pick-me-up.."
      ),
      Coffee(
          name: "Cappuccino Double Shot",
          price: 200.0,
          image: "assets/images/double shot.jpeg",
          description: "A bold twist on the classic – double espresso shots combined with steamed milk and frothy foam. Stronger, richer, and packed with caffeine, perfect for coffee lovers who need that extra kick."
      ),
      Coffee(
          name: "Cappuccino Iced",
          price: 140.0,
          image: "assets/images/iced.jpeg",
          description: "A refreshing take on the classic cappuccino – chilled espresso poured over ice, combined with cold milk and a light frothy top. Smooth, cool, and invigorating, perfect for hot days or a refreshing coffee break."
      ),
      Coffee(
          name: "Cappuccino Pumpkin Spice",
          price: 190.0,
          image: "assets/images/pumpkin spice.jpeg",
          description: "A seasonal favorite – rich espresso blended with steamed milk and infused with warm pumpkin spice syrup (cinnamon, nutmeg, and cloves). Cozy, aromatic, and perfect for autumn vibes or a comforting treat anytime."
      ),
    ],

    "Latte": [
      Coffee(
          name: "Caramel Latte",
          price: 150.0,
          image: "assets/images/caramel latte.jpeg",
          description: "Smooth espresso combined with steamed milk, topped with rich caramel syrup for a creamy, sweet, and comforting coffee experience. Perfect for cozy mornings or an afternoon indulgence."
      ),
      Coffee(
          name: "Vanilla Latte",
          price: 55.0,
          image: "assets/images/vanilla latte.jpeg",
          description: "Rich espresso combined with steamed milk and lightly sweet vanilla syrup, creating a smooth, creamy, and comforting drink. Perfect for a cozy coffee break or a sweet treat."
      ),
      Coffee(
          name: "Signature Latte",
          price: 90.0,
          image: "assets/images/Signature latte.jpeg",
          description: "A house-special blend of rich espresso and steamed milk, crafted to perfection for a smooth, creamy, and perfectly balanced coffee. A timeless favorite for any coffee lover."
      ),
      Coffee(
          name: "Red Velvet Creamy Latte",
          price: 130.0,
          image: "assets/images/Red velvet creamy latte.jpeg",
          description: "A decadent espresso latte infused with red velvet flavor, steamed milk, and topped with velvety foam. Smooth, creamy, and slightly sweet – a luxurious treat for coffee and dessert lovers alike."
      ),
      Coffee(
          name: "Hazelnut Latte",
          price: 145.0,
          image: "assets/images/Hazelnut latte.jpeg",
          description: "A rich espresso blended with steamed milk and hazelnut syrup, creating a smooth, nutty, and indulgent coffee experience. Perfect for coffee lovers who enjoy a subtle nutty sweetness."
      ),
      Coffee(
          name: "Golden Turmeric Latte",
          price: 130.0,
          image: "assets/images/caramel latte.jpeg",
          description: "A soothing, golden-hued latte made with steamed milk and turmeric spice blend, lightly sweetened for a warm, earthy, and antioxidant-rich drink. Perfect for wellness-focused coffee lovers."
      ),
      Coffee(
          name: "Creamy bliss Latte",
          price: 200.0,
          image: "assets/images/Creamy bliss latte.jpeg",
          description: "A rich and indulgent espresso latte with steamed milk, topped with a luscious layer of creamy foam. Smooth, velvety, and perfectly balanced, it’s the ultimate comfort coffee for any time of day."
      ),
      Coffee(
          name: "Cinnamon Latte",
          price: 120.0,
          image: "assets/images/cinnamon latte.jpeg",
          description: "Rich espresso blended with steamed milk and luscious chocolate syrup, creating a smooth, creamy, and indulgent drink. Perfect for chocolate lovers looking for a cozy, sweet coffee treat."
      ),
      Coffee(
          name: "Chocolate Latte",
          price: 110.0,
          image: "assets/images/chocolate latte.jpeg",
          description: "Rich espresso blended with steamed milk and luscious chocolate syrup, creating a smooth, creamy, and indulgent drink. Perfect for chocolate lovers looking for a cozy, sweet coffee treat."
      ),
      Coffee(
          name: "Caramel Dolce Latte",
          price: 155.0,
          image: "assets/images/Caramel Dolce latte.jpeg",
          description: "A luxurious twist on the classic latte – rich espresso blended with steamed milk and topped with sweet, buttery caramel dolce syrup. Smooth, creamy, and indulgent, perfect for a cozy treat or afternoon delight."
      ),
    ],
    "Americano": [
      Coffee(
          name: "Americano Classic",
          price: 135.0,
          image: "assets/images/classic Americano.jpeg",
          description: "A timeless favorite – smooth espresso diluted with hot water for a bold, clean coffee taste. Perfect for purists who love strong, simple coffee."
      ),
      Coffee(
          name: "Chocolate Americano",
          price: 90.0,
          image: "assets/images/chocolate americano.jpeg",
          description: "Classic Americano with a touch of chocolate syrup for a smooth, slightly sweet, and comforting coffee experience. Perfect for chocolate and coffee lovers alike."
      ),
      Coffee(
          name: "Hazelnut and Chocolate",
          price: 140.0,
          image: "assets/images/Hazelnut and chocolate.jpeg",
          description: "A bold espresso Americano lightly sweetened with hazelnut and chocolate syrup. Smooth, nutty, and indulgent – perfect for dessert coffee lovers."
      ),
      Coffee(
          name: "Spiced Americano",
          price: 100.0,
          image: "assets/images/Spiced americano.jpeg",
          description: "Classic Americano infused with a blend of warming spices like cinnamon, nutmeg, and clove. Smooth, aromatic, and perfect for cozy vibes."
      ),
      Coffee(
          name: "Long Black Americano",
          price: 120.0,
          image: "assets/images/long black americano.jpeg",
          description: "Double espresso poured over hot water for a strong, aromatic coffee with a slightly richer crema than a regular Americano."
      ),
      Coffee(
          name: "Iced Americano",
          price: 140.0,
          image: "assets/images/Iced americano.jpeg",
          description: "Refreshing and bold – espresso poured over ice with cold water. Smooth, chilled, and perfect for hot days or a cool coffee pick-me-up."
      ),
      Coffee(
          name: "Hot Americano",
          price: 110.0,
          image: "assets/images/Hot Americano.jpeg",
          description: "A simple, bold espresso diluted with hot water for a warming, aromatic coffee. Classic and comforting for mornings or any chilly day."
      ),
      Coffee(
          name: "Honey Vanilla Americano",
          price: 140.0,
          image: "assets/images/Honey vanilla americano.jpeg",
          description: "A sweet and aromatic twist on the classic Americano, lightly infused with honey and vanilla syrup. Smooth, slightly sweet, and comforting."
      ),
    ],
    "Cold Brew": [
      Coffee(
          name: "Cold Brew Vanilla",
          price: 75.0,
          image: "assets/images/Vanilla sweet cream cold brew.jpeg",
          description: "Classic cold brew coffee lightly sweetened with vanilla syrup, smooth, refreshing, and aromatic – perfect for any iced coffee lover."
      ),
      Coffee(
          name: "Salted caramel cold brew",
          price: 80.0,
          image: "assets/images/Salted caramel cold brew.jpeg",
          description: "Smooth cold brew coffee with salted caramel syrup, creating a sweet, slightly salty, and indulgent refreshment."
      ),
      Coffee(
          name: "Mint chocolate cold brew",
          price: 90.0,
          image: "assets/images/Mint chocolate.jpeg",
          description: "Refreshing cold brew coffee infused with mint and chocolate, creating a cool, aromatic, and indulgent iced drink. Perfect for dessert or hot days."
      ),
      Coffee(
          name: "Irish cream cold brew",
          price: 135.0,
          image: "assets/images/Irish cream.jpeg",
          description: "Smooth cold brew coffee with irish cream syrup, creating a rich, slightly sweet, and aromatic iced coffee. Perfect for a sophisticated treat."
      ),
      Coffee(
          name: "Iced vanilla cold brew",
          price: 150.0,
          image: "assets/images/Iced vanilla cold brew.jpeg",
          description: "Classic cold brew coffee with vanilla syrup, lightly sweetened and refreshing. Smooth, creamy, and aromatic – ideal for hot days."
      ),
      Coffee(
          name: "Coconut caramel cold brew",
          price: 100.0,
          image: "assets/images/Coconut caramel cold brew.jpeg",
          description: "Smooth cold brew coffee infused with coconut and caramel syrup for a tropical, creamy, and slightly sweet refreshment."
      ),
      Coffee(
          name: "Chocolate cream cold brew",
          price: 155.0,
          image: "assets/images/Chocolate cream cold brew.jpeg",
          description: "Rich cold brew coffee topped with creamy chocolate foam, creating a smooth, indulgent, and refreshing coffee experience. Perfect for chocolate lovers."
      ),
      Coffee(
          name: "Brown sugar cinnamon Cold Brew",
          price: 150.0,
          image: "assets/images/Brown sugar cinnamon.jpeg",
          description: "Smooth cold brew coffee lightly sweetened with brown sugar and a hint of cinnamon. Refreshing, mildly sweet, and aromatic – perfect for a cozy iced coffee treat."
      ),
    ],
    "Mocha": [
      Coffee(
          name: "Mocha Iced Coffee",
          price: 120.0,
          image: "assets/images/Mocha iced coffee.jpeg",
          description: "Classic iced coffee with chocolate syrup, smooth and sweet, served over ice. Perfect for chocolate and coffee lovers seeking a refreshing iced treat."
      ),
      Coffee(
          name: "Mocha Iced Americano",
          price: 130.0,
          image: "assets/images/Mocha Iced Americano.jpeg",
          description: "Espresso with cold water and chocolate syrup, served over ice. Refreshing, smooth, and slightly sweet – perfect for chocolate lovers who want a lighter iced coffee."
      ),
      Coffee(
          name: "Mocha Caramel Iced Coffee",
          price: 110.0,
          image: "assets/images/mocha caramel iced coffee.jpeg",
          description: "Cold espresso mocha combined with milk and caramel syrup, smooth, sweet, and slightly indulgent – perfect for an afternoon pick-me-up."
      ),
      Coffee(
          name: "Iced mocha frappe",
          price: 100.0,
          image: "assets/images/Iced mocha frappe.jpeg",
          description: "Blended iced mocha with espresso, milk, and chocolate, topped with frothy foam. Sweet, creamy, and indulgent – like a dessert in a cup."
      ),
      Coffee(
          name: "Iced mocha",
          price: 90.0,
          image: "assets/images/Iced mocha.jpeg",
          description: "Chilled espresso with cold milk and chocolate syrup, creating a refreshing, creamy, and sweet iced mocha. Perfect for hot days."
      ),
      Coffee(
          name: "Hot mocha",
          price: 75.0,
          image: "assets/images/Hot mocha.jpeg",
          description: "Classic espresso with steamed milk and chocolate syrup, served hot. Smooth, creamy, and comforting – perfect for cozy moments."
      ),
      Coffee(
          name: "Double chocolate mocha",
          price: 130.0,
          image: "assets/images/Double chocolate mocha.jpeg",
          description: "A decadent espresso-based mocha with double chocolate syrup, rich, creamy, and indulgent – perfect for serious chocolate lovers."
      ),
      Coffee(
          name: "Black forest mocha delight",
          price: 125.0,
          image: "assets/images/black forest mocha delight.jpeg",
          description: "Rich espresso blended with chocolate syrup and topped with a hint of cherry flavor, creating a sweet, indulgent, and aromatic mocha treat. Perfect for dessert lovers."
      ),
    ],
    "Affogato": [
      Coffee(
          name: "Affogato Biscof",
          price: 110.0,
          image: "assets/images/Biscoff affogatto.jpeg",
          description: "Creamy vanilla ice cream “drowned” with hot espresso and topped with Biscoff cookie crumbs. Sweet, indulgent, and perfectly balanced for dessert coffee lovers."
      ),
      Coffee(
          name: "Affogato Classic",
          price: 100.0,
          image: "assets/images/Classic affogatto.jpeg",
          description: "The timeless Italian dessert – rich espresso poured over creamy vanilla ice cream. Simple, bold, and indulgent."
      ),
      Coffee(
          name: "Affogato Vanilla",
          price: 70.0,
          image: "assets/images/Mocha Iced Americano.jpeg",
          description: "Creamy vanilla ice cream paired with hot espresso. Sweet, smooth, and comforting – a perfect balance of coffee and ice cream."
      ),
      Coffee(
          name: "Affogato With Salted Mso Caramel",
          price: 170.0,
          image: "assets/images/Moka pot affogatto with salted miso caramel.jpeg",
          description: "A decadent twist – vanilla ice cream with hot espresso, finished with salted miso caramel sauce. Sweet, salty, and umami-rich – a unique indulgence."
      ),
      Coffee(
          name: "Affogato italian",
          price: 140.0,
          image: "assets/images/italian affogatto.jpeg",
          description: "A traditional Italian affogato – creamy vanilla ice cream topped with hot espresso, sometimes garnished with chocolate shavings or biscotti. Classic and indulgent."
      ),
      Coffee(
          name: "Affogato Hazelnut",
          price: 130.0,
          image: "assets/images/Hazelnut affogatto.jpeg",
          description: "Vanilla ice cream topped with hot espresso and a hint of hazelnut syrup. Smooth, nutty, and indulgent – perfect for nutty coffee lovers."
      ),
      Coffee(
          name: "Affogato Hot Chocolatet",
          price: 150.0,
          image: "assets/images/Hot chocolate.jpeg",
          description: "Vanilla ice cream with hot espresso poured over rich hot chocolate. Sweet, indulgent, and perfect for chocolate and coffee lovers alike."
      ),
      Coffee(
          name: "Affogato Vodka",
          price: 170.0,
          image: "assets/images/vodka affogatto.jpeg",
          description: "A luxurious adult twist – vanilla ice cream “drowned” in espresso with a shot of vodka. Bold, smooth, and indulgent."
      ),
    ],
  };

  void addToCart(Coffee coffee) async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('current_user');

    Box<CartItem> box;
    if (Hive.isBoxOpen('cart_$userId')) {
      box = Hive.box<CartItem>('cart_$userId');
    } else {
      box = await Hive.openBox<CartItem>('cart_$userId');
    }

    final existingItem = box.values.firstWhere(
          (item) => item.name == coffee.name,
      orElse: () => CartItem(name: '', price: 0, image: '', quantity: 0),
    );

    if (existingItem.name.isNotEmpty) {
      existingItem.quantity += 1;
      existingItem.save();
    } else {
      box.add(CartItem(
        name: coffee.name,
        price: coffee.price,
        image: coffee.image,
        quantity: 1,
      ));
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${coffee.name} added to cart')),
    );
  }

  void orderNow(Coffee coffee,) async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('userId') ?? 'default';

    Box<OrderItem> ordersBox;
    if (Hive.isBoxOpen('orders')) {
      ordersBox = Hive.box<OrderItem>('orders');
    } else {
      ordersBox = await Hive.openBox<OrderItem>('orders');
    }

    final orderItem = OrderItem(
      name: coffee.name,
      price: coffee.price,
      imageUrl: coffee.image,
      quantity: 1,
      dateTime: DateTime.now(),
      status: 'Pending',
      userId: userId,
    );

    await ordersBox.add(orderItem);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${coffee.name} ordered successfully!')),
    );
  }


  @override
  Widget build(BuildContext context) {
    List<String> categories = ['All', ...coffeeData.keys.toList()];

    List<String> displayCategories =
    selectedCategory == 'All'
        ? coffeeData.keys.toList()
        : [selectedCategory];

    return Scaffold(
      backgroundColor: const Color(0xFFFFF4EC),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        selectedItemColor: Colors.brown,
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          if (index == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CartPage()),
            );
          } else if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfilePage()),
            );
          }
        },

        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_cart), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: ''),
        ],
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Center(
                child: Text(
                  'CafeHub',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.brown,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              TextField(
                onChanged: (value) {
                  setState(() => searchQuery = value);
                },
                decoration: InputDecoration(
                  hintText: 'Search coffee',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: categories
                      .map((cat) => _categoryChip(cat))
                      .toList(),
                ),
              ),

              const SizedBox(height: 25),

              Column(
                children: displayCategories.map((cat) {
                  List<Coffee> coffees = coffeeData[cat]!
                      .where((c) =>
                      c.name
                          .toLowerCase()
                          .contains(searchQuery.toLowerCase()))
                      .toList();

                  if (coffees.isEmpty) return const SizedBox();

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        cat,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.brown,
                        ),
                      ),
                      const SizedBox(height: 15),
                      _coffeeGrid(coffees),
                      const SizedBox(height: 30),
                    ],
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _categoryChip(String text) {
    final selected = selectedCategory == text;
    return GestureDetector(
      onTap: () => setState(() => selectedCategory = text),
      child: Container(
        margin: const EdgeInsets.only(right: 10),
        child: Chip(
          label: Text(text),
          backgroundColor: selected ? Colors.brown : Colors.white,
          labelStyle: TextStyle(
            color: selected ? Colors.white : Colors.brown,
          ),
        ),
      ),
    );
  }

  Widget _coffeeGrid(List<Coffee> list) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: list.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 15,
        mainAxisSpacing: 15,
        childAspectRatio: 0.68,
      ),
      itemBuilder: (context, index) {
        return _coffeeCard(list[index]);
      },
    );
  }

  Widget _coffeeCard(Coffee coffee) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CoffeeDetailPage(coffee: coffee),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: Image.asset(
                  coffee.image,
                  fit: BoxFit.cover,
                  width: double.infinity,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              coffee.name,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            Text("₹${coffee.price.toStringAsFixed(1)}/-"),
            Align(
              alignment: Alignment.centerRight,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.shopping_cart_checkout_outlined,
                        color: Colors.brown),
                    onPressed: () => addToCart(coffee),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
class Coffee {
  final String name;
  final double price;
  final String image;
  final String description;

  Coffee({
    required this.name,
    required this.price,
    required this.image,
    required this.description,
  });
}
