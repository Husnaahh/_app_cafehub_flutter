import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  // Save logged-in user email
  static Future<void> login(String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('current_user', email);
  }

  // Logout user
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    String? email = prefs.getString('current_user');
    if (email != null) {
      // Delete user-specific Hive boxes
      if (await Hive.isBoxOpen('cart_$email')) {
        await Hive.box('cart_$email').clear();
        await Hive.deleteBoxFromDisk('cart_$email');
      }
      if (await Hive.isBoxOpen('orders')) {
        var box = Hive.box('orders');
        final userOrders = box.values
            .where((order) => order.userId == email)
            .toList();
        for (var order in userOrders) {
          await order.delete();
        }
      }

      // Remove user prefs
      await prefs.remove('current_user');
      await prefs.remove('profile_name');
      await prefs.remove('profile_image');
      await prefs.remove('email');
      await prefs.remove('address');
    }
  }

  // Check if a user is logged in
  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('current_user') != null;
  }

  static Future<String?> currentUser() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('current_user');
  }
}
