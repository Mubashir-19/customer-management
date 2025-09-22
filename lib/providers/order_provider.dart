import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/order.dart';
import 'customer_provider.dart';

// Provider for all orders
final ordersProvider = FutureProvider<List<Order>>((ref) async {
  final database = ref.read(databaseServiceProvider);
  return await database.getAllOrders();
});

// Provider for orders by date
final ordersByDateProvider = FutureProvider.family<List<Order>, DateTime>((
  ref,
  date,
) async {
  final database = ref.read(databaseServiceProvider);
  return await database.getOrdersByDate(date);
});

// Provider for today's orders
final todayOrdersProvider = FutureProvider<List<Order>>((ref) async {
  final today = DateTime.now();
  return await ref.watch(ordersByDateProvider(today).future);
});

// Provider for today's statistics
final todayStatsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final database = ref.read(databaseServiceProvider);
  final today = DateTime.now();
  return await database.getDailyStats(today);
});

// Provider for orders by customer
final ordersByCustomerProvider = FutureProvider.family<List<Order>, String>((
  ref,
  customerId,
) async {
  final database = ref.read(databaseServiceProvider);
  return await database.getOrdersByCustomer(customerId);
});

// Provider for selected date
final selectedDateProvider = StateProvider<DateTime>((ref) => DateTime.now());

// Provider for orders for selected date
final selectedDateOrdersProvider = FutureProvider<List<Order>>((ref) async {
  final selectedDate = ref.watch(selectedDateProvider);
  return await ref.watch(ordersByDateProvider(selectedDate).future);
});
