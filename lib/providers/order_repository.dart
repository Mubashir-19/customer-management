import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../models/order.dart';
import '../models/audit_log.dart';
import '../services/database_service.dart';
import 'customer_provider.dart';
import 'order_provider.dart';

const uuid = Uuid();

// Provider for order operations
final orderRepositoryProvider = Provider<OrderRepository>((ref) {
  return OrderRepository(ref);
});

class OrderRepository {
  final Ref _ref;
  
  OrderRepository(this._ref);
  
  DatabaseService get _database => _ref.read(databaseServiceProvider);
  
  Future<void> createOrder(Order order) async {
    // Generate unique ID if not provided
    if (order.orderId.isEmpty) {
      final dateStr = DateFormat('yyyyMMdd').format(order.date);
      final sessionStr = order.session;
      final customerIdShort = order.customerId.split('_').last.substring(0, 4);
      order.orderId = 'order_${dateStr}_${customerIdShort}_$sessionStr';
    }
    
    order.createdAt = DateTime.now();
    order.editedAt = DateTime.now();
    order.updateTotal(); // Calculate total amount
    
    await _database.saveOrder(order);
    
    // Log audit
    final auditLog = AuditLog.create(
      logId: 'log_${uuid.v4().substring(0, 8)}',
      entityType: 'order',
      entityId: order.orderId,
      action: 'create',
      newValue: order.toJson().toString(),
      description: 'Order created for ${order.customerId}',
    );
    await _database.saveAuditLog(auditLog);
    
    // Refresh the orders lists
    _ref.invalidate(ordersProvider);
    _ref.invalidate(todayOrdersProvider);
    _ref.invalidate(todayStatsProvider);
  }
  
  Future<void> updateOrder(Order order) async {
    final oldOrder = await _database.getOrder(order.orderId);
    
    order.editedAt = DateTime.now();
    order.updateTotal(); // Recalculate total amount
    await _database.saveOrder(order);
    
    // Log audit
    final auditLog = AuditLog.create(
      logId: 'log_${uuid.v4().substring(0, 8)}',
      entityType: 'order',
      entityId: order.orderId,
      action: 'update',
      previousValue: oldOrder?.toJson().toString(),
      newValue: order.toJson().toString(),
      description: 'Order updated for ${order.customerId}',
    );
    await _database.saveAuditLog(auditLog);
    
    // Refresh the orders lists
    _ref.invalidate(ordersProvider);
    _ref.invalidate(todayOrdersProvider);
    _ref.invalidate(todayStatsProvider);
  }
  
  Future<void> deleteOrder(String orderId) async {
    final order = await _database.getOrder(orderId);
    if (order == null) return;
    
    await _database.deleteOrder(orderId);
    
    // Log audit
    final auditLog = AuditLog.create(
      logId: 'log_${uuid.v4().substring(0, 8)}',
      entityType: 'order',
      entityId: orderId,
      action: 'delete',
      previousValue: order.toJson().toString(),
      description: 'Order deleted for ${order.customerId}',
    );
    await _database.saveAuditLog(auditLog);
    
    // Refresh the orders lists
    _ref.invalidate(ordersProvider);
    _ref.invalidate(todayOrdersProvider);
    _ref.invalidate(todayStatsProvider);
  }
  
  Future<Order?> getOrder(String orderId) async {
    return await _database.getOrder(orderId);
  }
  
  Future<List<Order>> getOrdersByCustomer(String customerId) async {
    return await _database.getOrdersByCustomer(customerId);
  }
  
  Future<List<Order>> getOrdersByDate(DateTime date) async {
    return await _database.getOrdersByDate(date);
  }
  
  Future<Map<String, dynamic>> getDailyStats(DateTime date) async {
    return await _database.getDailyStats(date);
  }
}