import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

class HiveService {
  static const String userBoxName = 'users';

  static Future<void> addUser(UserModel user) async {
    final box = await Hive.openBox<UserModel>(userBoxName);
    await box.put(user.email, user);
  }

  static Future<UserModel?> getUser(String email) async {
    final box = await Hive.openBox<UserModel>(userBoxName);
    return box.get(email);
  }

  static Future<Box<T>> openUserBox<T>(String baseBoxName) async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('current_user');

    if (userId == null) {
      throw Exception('No logged in user');
    }

    final boxName = '${baseBoxName}_$userId';
    return await Hive.openBox<T>(boxName);
  }
}
