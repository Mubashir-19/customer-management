import 'package:isar/isar.dart';
import 'package:json_annotation/json_annotation.dart';
import 'order.dart';

part 'label.g.dart';

@JsonSerializable()
@Collection()
class Label {
  Id id = Isar.autoIncrement;

  @Index(unique: true)
  late String labelId;

  late String name; // e.g., Daily Customer

  // Schedule: days of week and time in minutes
  @JsonKey(name: 'daily_days_of_week')
  List<int> dailyDaysOfWeek = const [1, 2, 3, 4, 5, 6, 7];

  @JsonKey(name: 'daily_time_minutes')
  int dailyTimeMinutes = 11 * 60;

  // Default extras for automation
  @JsonKey(name: 'default_extras')
  List<OrderExtra> defaultExtras = const [];

  @JsonKey(name: 'created_at')
  late DateTime createdAt;

  @JsonKey(name: 'updated_at')
  late DateTime updatedAt;

  Label({
    required this.labelId,
    required this.name,
    this.dailyDaysOfWeek = const [1, 2, 3, 4, 5, 6, 7],
    this.dailyTimeMinutes = 660,
    this.defaultExtras = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  factory Label.fromJson(Map<String, dynamic> json) => _$LabelFromJson(json);
  Map<String, dynamic> toJson() => _$LabelToJson(this);
}
