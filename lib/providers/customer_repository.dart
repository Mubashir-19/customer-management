import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../models/customer.dart';
import '../models/audit_log.dart';
import '../services/database_service.dart';
import 'customer_provider.dart';

const uuid = Uuid();

// Provider for customer operations
final customerRepositoryProvider = Provider<CustomerRepository>((ref) {
  return CustomerRepository(ref);
});

class CustomerRepository {
  final Ref _ref;

  CustomerRepository(this._ref);

  DatabaseService get _database => _ref.read(databaseServiceProvider);

  Future<void> createCustomer(Customer customer) async {
    // Generate unique ID if not provided
    if (customer.customerId.isEmpty) {
      customer.customerId = 'cust_${uuid.v4().substring(0, 8)}';
    }

    customer.createdAt = DateTime.now();
    customer.updatedAt = DateTime.now();

    await _database.saveCustomer(customer);

    // Log audit
    final auditLog = AuditLog.create(
      logId: 'log_${uuid.v4().substring(0, 8)}',
      entityType: 'customer',
      entityId: customer.customerId,
      action: 'create',
      newValue: customer.toJson().toString(),
      description: 'Customer created: ${customer.name}',
    );
    await _database.saveAuditLog(auditLog);

    // Refresh the customers list
    _ref.invalidate(customersProvider);
  }

  Future<void> updateCustomer(Customer customer) async {
    final oldCustomer = await _database.getCustomer(customer.customerId);

    customer.updatedAt = DateTime.now();
    await _database.saveCustomer(customer);

    // Log audit
    final auditLog = AuditLog.create(
      logId: 'log_${uuid.v4().substring(0, 8)}',
      entityType: 'customer',
      entityId: customer.customerId,
      action: 'update',
      previousValue: oldCustomer?.toJson().toString(),
      newValue: customer.toJson().toString(),
      description: 'Customer updated: ${customer.name}',
    );
    await _database.saveAuditLog(auditLog);

    // Refresh the customers list
    _ref.invalidate(customersProvider);
  }

  Future<void> deleteCustomer(String customerId) async {
    final customer = await _database.getCustomer(customerId);
    if (customer == null) return;

    await _database.deleteCustomer(customerId);

    // Log audit
    final auditLog = AuditLog.create(
      logId: 'log_${uuid.v4().substring(0, 8)}',
      entityType: 'customer',
      entityId: customerId,
      action: 'delete',
      previousValue: customer.toJson().toString(),
      description: 'Customer deleted: ${customer.name}',
    );
    await _database.saveAuditLog(auditLog);

    // Refresh the customers list
    _ref.invalidate(customersProvider);
  }

  Future<Customer?> getCustomer(String customerId) async {
    return await _database.getCustomer(customerId);
  }

  Future<List<Customer>> searchCustomers(String query) async {
    return await _database.searchCustomers(query);
  }
}
