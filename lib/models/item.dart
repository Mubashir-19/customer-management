import 'package:isar/isar.dart';
import 'package:json_annotation/json_annotation.dart';

part 'item.g.dart';

@JsonSerializable()
@Collection()
class Item {
  Id id = Isar.autoIncrement;

  @Index(unique: true)
  late String itemId;

  late String name; // e.g., Milk
  late double unitPrice; // PKR per unit (e.g., per litre)
  String unit = 'L'; // default litres

  @JsonKey(name: 'created_at')
  late DateTime createdAt;

  @JsonKey(name: 'updated_at')
  late DateTime updatedAt;

  Item({
    required this.itemId,
    required this.name,
    required this.unitPrice,
    this.unit = 'L',
    required this.createdAt,
    required this.updatedAt,
  });

  factory Item.fromJson(Map<String, dynamic> json) => _$ItemFromJson(json);
  Map<String, dynamic> toJson() => _$ItemToJson(this);
}
