import 'package:hive/hive.dart';

part 'order_item.g.dart';

@HiveType(typeId: 2)
class OrderItem extends HiveObject {
  @HiveField(0)
  String userId;

  @HiveField(1)
  String name;

  @HiveField(2)
  double price;

  @HiveField(3)
  int quantity;

  @HiveField(4)
  String imageUrl;

  @HiveField(5)
  String status;

  @HiveField(6)
  DateTime dateTime;

  OrderItem({
    required this.userId,
    required this.name,
    required this.price,
    required this.quantity,
    required this.imageUrl,
    required this.status,
    required this.dateTime,
  });
}
