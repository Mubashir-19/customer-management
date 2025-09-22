import 'package:isar/isar.dart';
import 'package:json_annotation/json_annotation.dart';
import 'order.dart';

part 'customer.g.dart';

@JsonSerializable()
@Collection()
class Customer {
  Id id = Isar.autoIncrement;

  @Index(unique: true)
  late String customerId;

  late String name;

  String? phone;

  String? address;

  @JsonKey(name: 'default_price_per_liter')
  late double defaultPricePerLiter;

  @JsonKey(name: 'preferred_sessions')
  List<String> preferredSessions = [];

  // User-defined labels (e.g., Daily Customer)
  @JsonKey(name: 'labels')
  List<String> labels = [];

  // Daily assignment preferences
  @JsonKey(name: 'daily_time_minutes')
  int dailyTimeMinutes = 11 * 60; // 11:00 AM default

  @JsonKey(name: 'daily_days_of_week')
  List<int> dailyDaysOfWeek = const [1, 2, 3, 4, 5, 6, 7]; // 1=Mon..7=Sun

  @JsonKey(name: 'default_item_name')
  String defaultItemName = 'Milk';

  // Default extras to include on automated orders
  @JsonKey(name: 'default_extras')
  List<OrderExtra> defaultExtras = [];

  String? notes;

  @JsonKey(name: 'created_at')
  late DateTime createdAt;

  @JsonKey(name: 'updated_at')
  late DateTime updatedAt;

  Customer({
    required this.customerId,
    required this.name,
    this.phone,
    this.address,
    required this.defaultPricePerLiter,
    this.preferredSessions = const [],
    this.labels = const [],
    this.dailyTimeMinutes = 660,
    this.dailyDaysOfWeek = const [1, 2, 3, 4, 5, 6, 7],
    this.defaultItemName = 'Milk',
    this.defaultExtras = const [],
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  Customer.empty()
    : customerId = '',
      name = '',
      defaultPricePerLiter = 0.0,
      labels = const ['Daily Customer'],
      dailyTimeMinutes = 660,
      dailyDaysOfWeek = const [1, 2, 3, 4, 5, 6, 7],
      defaultItemName = 'Milk',
      defaultExtras = const [],
      createdAt = DateTime.now(),
      updatedAt = DateTime.now();

  factory Customer.fromJson(Map<String, dynamic> json) =>
      _$CustomerFromJson(json);
  Map<String, dynamic> toJson() => _$CustomerToJson(this);

  Customer copyWith({
    String? customerId,
    String? name,
    String? phone,
    String? address,
    double? defaultPricePerLiter,
    List<String>? preferredSessions,
    List<String>? labels,
    int? dailyTimeMinutes,
    List<int>? dailyDaysOfWeek,
    String? defaultItemName,
    List<OrderExtra>? defaultExtras,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Customer(
      customerId: customerId ?? this.customerId,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      defaultPricePerLiter: defaultPricePerLiter ?? this.defaultPricePerLiter,
      preferredSessions: preferredSessions ?? this.preferredSessions,
      labels: labels ?? this.labels,
      dailyTimeMinutes: dailyTimeMinutes ?? this.dailyTimeMinutes,
      dailyDaysOfWeek: dailyDaysOfWeek ?? this.dailyDaysOfWeek,
      defaultItemName: defaultItemName ?? this.defaultItemName,
      defaultExtras: defaultExtras ?? this.defaultExtras,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    )..id = id;
  }

  @override
  String toString() {
    return 'Customer(id: $customerId, name: $name, phone: $phone)';
  }
}
