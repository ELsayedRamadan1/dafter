// filepath: d:\dafter\lib\models\sale_entry.dart
import 'package:hive/hive.dart';

part 'sale_entry.g.dart';

@HiveType(typeId: 0)
class SaleEntry extends HiveObject {
  @HiveField(0)
  int id;

  @HiveField(1)
  String productName;

  @HiveField(2)
  double quantity;

  @HiveField(3)
  double sellingPrice;

  @HiveField(4)
  double costPrice;

  @HiveField(5)
  DateTime date;

  SaleEntry({
    required this.id,
    required this.productName,
    required this.quantity,
    required this.sellingPrice,
    required this.costPrice,
    required this.date,
  });

  double get profit => (sellingPrice - costPrice) * quantity;
}

