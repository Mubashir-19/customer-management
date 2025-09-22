import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/customer.dart';
import '../services/database_service.dart';

// Provider for database service
final databaseServiceProvider = Provider<DatabaseService>((ref) {
  return DatabaseService.instance;
});

// Provider for all customers
final customersProvider = FutureProvider<List<Customer>>((ref) async {
  final database = ref.read(databaseServiceProvider);
  return await database.getAllCustomers();
});

// Provider for customer search
final customerSearchProvider = StateProvider<String>((ref) => '');

// Provider for filtered customers based on search
final filteredCustomersProvider = FutureProvider<List<Customer>>((ref) async {
  final customers = await ref.watch(customersProvider.future);
  final searchQuery = ref.watch(customerSearchProvider);

  if (searchQuery.isEmpty) {
    return customers;
  }

  return customers.where((customer) {
    return customer.name.toLowerCase().contains(searchQuery.toLowerCase()) ||
        (customer.phone?.toLowerCase().contains(searchQuery.toLowerCase()) ??
            false);
  }).toList();
});

// Provider for customer count
final customerCountProvider = FutureProvider<int>((ref) async {
  final customers = await ref.watch(customersProvider.future);
  return customers.length;
});
