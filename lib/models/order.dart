import 'package:isar/isar.dart';
import 'package:json_annotation/json_annotation.dart';

part 'order.g.dart';

@JsonSerializable()
@embedded
class OrderExtra {
  late String name;
  late int quantity;
  late double price;

  OrderExtra({this.name = '', this.quantity = 0, this.price = 0.0});

  OrderExtra.empty() : name = '', quantity = 0, price = 0.0;

  OrderExtra.create({
    required String name,
    required int quantity,
    required double price,
  }) : name = name,
       quantity = quantity,
       price = price;

  factory OrderExtra.fromJson(Map<String, dynamic> json) =>
      _$OrderExtraFromJson(json);
  Map<String, dynamic> toJson() => _$OrderExtraToJson(this);

  double get totalPrice => quantity * price;
}

@JsonSerializable()
@Collection()
class Order {
  Id id = Isar.autoIncrement;

  @Index(unique: true)
  late String orderId;

  @JsonKey(name: 'customer_id')
  @Index()
  late String customerId;

  @Index()
  late DateTime date;

  late String session; // morning, evening

  @JsonKey(name: 'quantity_liters')
  late double quantityLiters;

  @JsonKey(name: 'unit_price')
  late double unitPrice;

  List<OrderExtra> extras = [];

  @JsonKey(name: 'total_amount')
  late double totalAmount;

  String status = 'billed'; // billed, paid, cancelled

  String? notes;

  @JsonKey(name: 'edited_by')
  String editedBy = 'user';

  @JsonKey(name: 'edited_at')
  late DateTime editedAt;

  @JsonKey(name: 'created_at')
  late DateTime createdAt;

  Order({
    required this.orderId,
    required this.customerId,
    required this.date,
    required this.session,
    required this.quantityLiters,
    required this.unitPrice,
    this.extras = const [],
    this.notes,
    this.status = 'billed',
    this.editedBy = 'user',
    required this.editedAt,
    required this.createdAt,
  }) {
    _calculateTotal();
  }

  Order.empty()
    : orderId = '',
      customerId = '',
      date = DateTime.now(),
      session = 'morning',
      quantityLiters = 0.0,
      unitPrice = 0.0,
      totalAmount = 0.0,
      editedAt = DateTime.now(),
      createdAt = DateTime.now();

  factory Order.fromJson(Map<String, dynamic> json) => _$OrderFromJson(json);
  Map<String, dynamic> toJson() => _$OrderToJson(this);

  void _calculateTotal() {
    double extrasTotal = extras.fold(
      0.0,
      (sum, extra) => sum + extra.totalPrice,
    );
    totalAmount = (quantityLiters * unitPrice) + extrasTotal;
  }

  void updateTotal() {
    _calculateTotal();
  }

  Order copyWith({
    String? orderId,
    String? customerId,
    DateTime? date,
    String? session,
    double? quantityLiters,
    double? unitPrice,
    List<OrderExtra>? extras,
    String? notes,
    String? status,
    String? editedBy,
    DateTime? editedAt,
    DateTime? createdAt,
  }) {
    final order = Order(
      orderId: orderId ?? this.orderId,
      customerId: customerId ?? this.customerId,
      date: date ?? this.date,
      session: session ?? this.session,
      quantityLiters: quantityLiters ?? this.quantityLiters,
      unitPrice: unitPrice ?? this.unitPrice,
      extras: extras ?? this.extras,
      notes: notes ?? this.notes,
      status: status ?? this.status,
      editedBy: editedBy ?? this.editedBy,
      editedAt: editedAt ?? this.editedAt,
      createdAt: createdAt ?? this.createdAt,
    )..id = id;
    return order;
  }

  @override
  String toString() {
    return 'Order(id: $orderId, customer: $customerId, date: $date, quantity: $quantityLiters L)';
  }
}
