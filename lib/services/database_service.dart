import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import '../models/customer.dart';
import '../models/order.dart';
import '../models/audit_log.dart';
import '../models/item.dart';
import '../models/label.dart';

class DatabaseService {
  static DatabaseService? _instance;
  static Isar? _isar;

  DatabaseService._();

  static DatabaseService get instance {
    _instance ??= DatabaseService._();
    return _instance!;
  }

  Future<Isar> get database async {
    if (_isar != null) return _isar!;

    final dir = await getApplicationDocumentsDirectory();
    _isar = await Isar.open([
      CustomerSchema,
      OrderSchema,
      AuditLogSchema,
      ItemSchema,
      LabelSchema,
    ], directory: dir.path);

    return _isar!;
  }

  // Customer CRUD operations
  Future<List<Customer>> getAllCustomers() async {
    final isar = await database;
    return await isar.customers.where().findAll();
  }

  Future<Customer?> getCustomer(String customerId) async {
    final isar = await database;
    return await isar.customers
        .filter()
        .customerIdEqualTo(customerId)
        .findFirst();
  }

  Future<void> saveCustomer(Customer customer) async {
    final isar = await database;
    await isar.writeTxn(() async {
      await isar.customers.put(customer);
    });
  }

  Future<void> deleteCustomer(String customerId) async {
    final isar = await database;
    await isar.writeTxn(() async {
      await isar.customers.filter().customerIdEqualTo(customerId).deleteFirst();
    });
  }

  // Order CRUD operations
  Future<List<Order>> getAllOrders() async {
    final isar = await database;
    return await isar.orders.where().findAll();
  }

  Future<List<Order>> getOrdersByCustomer(String customerId) async {
    final isar = await database;
    return await isar.orders.filter().customerIdEqualTo(customerId).findAll();
  }

  Future<List<Order>> getOrdersByDate(DateTime date) async {
    final isar = await database;
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59);

    return await isar.orders
        .filter()
        .dateBetween(startOfDay, endOfDay)
        .findAll();
  }

  Future<List<Order>> getOrdersByDateRange(DateTime start, DateTime end) async {
    final isar = await database;
    return await isar.orders
        .filter()
        .dateBetween(start, end)
        .sortByDate()
        .findAll();
  }

  Future<Order?> getOrder(String orderId) async {
    final isar = await database;
    return await isar.orders.filter().orderIdEqualTo(orderId).findFirst();
  }

  Future<void> saveOrder(Order order) async {
    final isar = await database;
    await isar.writeTxn(() async {
      await isar.orders.put(order);
    });
  }

  Future<void> deleteOrder(String orderId) async {
    final isar = await database;
    await isar.writeTxn(() async {
      await isar.orders.filter().orderIdEqualTo(orderId).deleteFirst();
    });
  }

  // Audit Log operations
  Future<List<AuditLog>> getAllAuditLogs() async {
    final isar = await database;
    return await isar.auditLogs.where().sortByTimestampDesc().findAll();
  }

  Future<void> saveAuditLog(AuditLog auditLog) async {
    final isar = await database;
    await isar.writeTxn(() async {
      await isar.auditLogs.put(auditLog);
    });
  }

  Future<List<AuditLog>> getAuditLogsByEntity(
    String entityType,
    String entityId,
  ) async {
    final isar = await database;
    return await isar.auditLogs
        .filter()
        .entityTypeEqualTo(entityType)
        .and()
        .entityIdEqualTo(entityId)
        .sortByTimestampDesc()
        .findAll();
  }

  // Search operations
  Future<List<Customer>> searchCustomers(String query) async {
    final isar = await database;
    return await isar.customers
        .filter()
        .nameContains(query, caseSensitive: false)
        .or()
        .phoneContains(query, caseSensitive: false)
        .findAll();
  }

  // Statistics
  Future<Map<String, dynamic>> getDailyStats(DateTime date) async {
    final orders = await getOrdersByDate(date);

    double totalLiters = 0;
    double totalAmount = 0;
    int totalOrders = orders.length;

    for (final order in orders) {
      totalLiters += order.quantityLiters;
      totalAmount += order.totalAmount;
    }

    return {
      'totalLiters': totalLiters,
      'totalAmount': totalAmount,
      'totalOrders': totalOrders,
      'orders': orders,
    };
  }

  // Clear all data (for testing/reset)
  Future<void> clearAllData() async {
    final isar = await database;
    await isar.writeTxn(() async {
      await isar.customers.clear();
      await isar.orders.clear();
      await isar.auditLogs.clear();
    });
  }

  // Close database
  Future<void> close() async {
    if (_isar != null) {
      await _isar!.close();
      _isar = null;
      _instance = null;
    }
  }
}
