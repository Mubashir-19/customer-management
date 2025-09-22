import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/customer_provider.dart';
import '../providers/customer_repository.dart';
import '../widgets/customer_card.dart';
import 'add_edit_customer_screen.dart';
import '../services/contacts_service.dart';
import '../services/automation_service.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:convert' as dart_convert;
import 'customer_detail_screen.dart';

class CustomersScreen extends ConsumerStatefulWidget {
  const CustomersScreen({super.key});

  @override
  ConsumerState<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends ConsumerState<CustomersScreen> {
  final TextEditingController _searchController = TextEditingController();
  final _contactsService = ContactsImportService();
  final _storage = const FlutterSecureStorage();
  List<String> _orderIds = [];
  String _sortMode = 'name_asc'; // name_asc | name_desc
  String _filterSession = 'all'; // all | morning | evening
  DateTime? _automationLastRunDay;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadOrderIds(List customers) async {
    final saved = await _storage.read(key: 'customer_order_ids');
    if (saved != null && saved.isNotEmpty) {
      setState(() {
        _orderIds = List<String>.from(
          (saved.startsWith('['))
              ? (List.castFrom<dynamic, String>(
                  (dart_convert.jsonDecode(saved) as List<dynamic>),
                ))
              : saved.split(','),
        );
      });
    } else {
      // Initialize order with current order of customers by created time/name
      setState(() {
        _orderIds = customers
            .map<String>((c) => (c as dynamic).customerId as String)
            .toList();
      });
      await _saveOrderIds();
    }
  }

  Future<void> _saveOrderIds() async {
    await _storage.write(
      key: 'customer_order_ids',
      value: dart_convert.jsonEncode(_orderIds),
    );
  }

  Future<void> _reorderCustomers(
    List ordered,
    int oldIndex,
    int newIndex,
  ) async {
    if (newIndex > oldIndex) newIndex -= 1;
    final item = ordered.removeAt(oldIndex);
    ordered.insert(newIndex, item);
    setState(() {
      _orderIds = ordered
          .map<String>((c) => (c as dynamic).customerId as String)
          .toList();
    });
    await _saveOrderIds();
  }

  Future<void> _importFromContacts() async {
    final granted = await _contactsService.requestPermission();
    if (!granted) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Contacts permission denied')),
        );
      }
      return;
    }

    final defaultPrice = await _askDefaultPricePerLiter();
    if (defaultPrice == null) return;

    final newCustomers = await _contactsService.fetchCustomersFromContacts(
      defaultPricePerLiter: defaultPrice,
    );

    // Filter duplicates against existing customers by phone
    final existing = await ref.read(customersProvider.future);
    final existingPhones = existing
        .map((c) => (c.phone ?? '').replaceAll(RegExp(r"\s+"), ''))
        .where((p) => p.isNotEmpty)
        .toSet();
    final toCreate = newCustomers.where((c) {
      final phone = (c.phone ?? '').replaceAll(RegExp(r"\s+"), '');
      return phone.isEmpty || !existingPhones.contains(phone);
    }).toList();

    if (toCreate.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No new contacts to import')),
        );
      }
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Import Contacts'),
        content: Text('Import ${toCreate.length} contacts as customers?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Import'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    final repo = ref.read(customerRepositoryProvider);
    int created = 0;
    for (final c in toCreate) {
      try {
        await repo.createCustomer(c);
        created++;
      } catch (_) {
        // ignore individual failures
      }
    }

    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Imported $created customers')));
    }

    // Ensure daily automation runs after importing contacts
    try {
      await ref
          .read(automationServiceProvider)
          .ensureDailyOrdersForDate(DateTime.now());
    } catch (_) {}
  }

  Future<double?> _askDefaultPricePerLiter() async {
    String valueStr = '0';
    return await showDialog<double?>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Default Price per Liter'),
        content: TextField(
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            hintText: 'Enter default price (PKR)',
          ),
          onChanged: (v) => valueStr = v,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, null),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final v = double.tryParse(valueStr.trim());
              Navigator.pop(context, v);
            },
            child: const Text('Continue'),
          ),
        ],
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    // Defer until first frame to have providers ready
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeRunAutomation());
  }

  Future<void> _maybeRunAutomation() async {
    final today = DateTime.now();
    final dayKey = DateTime(today.year, today.month, today.day);
    if (_automationLastRunDay == dayKey) return;
    try {
      await ref
          .read(automationServiceProvider)
          .ensureDailyOrdersForDate(dayKey);
      setState(() => _automationLastRunDay = dayKey);
    } catch (_) {
      // ignore
    }
  }

  @override
  Widget build(BuildContext context) {
    final customersAsync = ref.watch(filteredCustomersProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(''),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        toolbarHeight: 8,
        elevation: 0,
        actions: [
          PopupMenuButton<String>(
            tooltip: 'Sort & Filter',
            icon: const Icon(Icons.sort),
            onSelected: (value) {
              setState(() {
                if (value.startsWith('sort:')) {
                  _sortMode = value.substring(5);
                } else if (value.startsWith('filter:')) {
                  _filterSession = value.substring(7);
                }
              });
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'sort:name_asc',
                child: Text('Sort: Name A → Z'),
              ),
              const PopupMenuItem(
                value: 'sort:name_desc',
                child: Text('Sort: Name Z → A'),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem(
                value: 'filter:all',
                child: Text('Filter: All Sessions'),
              ),
              const PopupMenuItem(
                value: 'filter:morning',
                child: Text('Filter: Morning'),
              ),
              const PopupMenuItem(
                value: 'filter:evening',
                child: Text('Filter: Evening'),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'Search customers',
                hintText: 'Enter name or phone number',
                prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  tooltip: 'Import from contacts',
                  icon: const Icon(Icons.contacts),
                  onPressed: _importFromContacts,
                ),
              ),
              onChanged: (value) {
                ref.read(customerSearchProvider.notifier).state = value;
              },
            ),
          ),
          Expanded(
            child: customersAsync.when(
              data: (customers) {
                // Trigger automation once when data arrives
                WidgetsBinding.instance.addPostFrameCallback((_) async {
                  try {
                    await ref
                        .read(automationServiceProvider)
                        .ensureDailyOrdersForDate(DateTime.now());
                  } catch (_) {}
                });

                if (customers.isEmpty) {
                  return _buildEmptyState();
                }

                // Apply persisted order if present
                final ordered = [...customers];
                if (_orderIds.isEmpty) {
                  _loadOrderIds(customers);
                } else {
                  ordered.sort((a, b) {
                    final ia = _orderIds.indexOf(a.customerId);
                    final ib = _orderIds.indexOf(b.customerId);
                    return (ia == -1 ? 1 << 20 : ia).compareTo(
                      ib == -1 ? 1 << 20 : ib,
                    );
                  });
                }

                // Apply filter by preferred session (if any)
                final filtered = ordered.where((c) {
                  if (_filterSession == 'all') return true;
                  return c.preferredSessions
                      .map((s) => s.toLowerCase())
                      .contains(_filterSession);
                }).toList();

                // Apply sort mode
                filtered.sort((a, b) {
                  final comp = a.name.toLowerCase().compareTo(
                    b.name.toLowerCase(),
                  );
                  return _sortMode == 'name_asc' ? comp : -comp;
                });

                return RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(customersProvider);
                    await ref
                        .read(automationServiceProvider)
                        .ensureDailyOrdersForDate(DateTime.now());
                  },
                  child: ReorderableListView.builder(
                    onReorder: (oldIndex, newIndex) =>
                        _reorderCustomers(filtered, oldIndex, newIndex),
                    buildDefaultDragHandles: true,
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final customer = filtered[index];
                      return KeyedSubtree(
                        key: ValueKey(customer.customerId),
                        child: CustomerCard(
                          customer: customer,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    CustomerDetailScreen(customer: customer),
                              ),
                            );
                          },
                          onEdit: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    AddEditCustomerScreen(customer: customer),
                              ),
                            );
                          },
                          onDelete: () {
                            _showDeleteConfirmation(
                              customer.customerId,
                              customer.name,
                            );
                          },
                        ),
                      );
                    },
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error, size: 48, color: Colors.red),
                    const SizedBox(height: 16),
                    Text('Error loading customers: $error'),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        ref.invalidate(customersProvider);
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddEditCustomerScreen(),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildEmptyState() {
    final searchQuery = ref.watch(customerSearchProvider);

    if (searchQuery.isNotEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'No customers found',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            SizedBox(height: 8),
            Text(
              'Try a different search term',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.people, size: 64, color: Colors.grey),
          SizedBox(height: 16),
          Text(
            'No customers yet',
            style: TextStyle(fontSize: 18, color: Colors.grey),
          ),
          SizedBox(height: 8),
          Text(
            'Tap + to add your first customer',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(String customerId, String customerName) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Customer'),
          content: Text('Are you sure you want to delete "$customerName"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                try {
                  await ref
                      .read(customerRepositoryProvider)
                      .deleteCustomer(customerId);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Customer deleted successfully'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Error deleting customer: $e'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }
}
