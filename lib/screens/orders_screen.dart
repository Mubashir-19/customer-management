import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../providers/order_provider.dart';
import '../providers/customer_provider.dart';
import '../providers/order_repository.dart';
import '../widgets/order_card.dart';
import 'add_edit_order_screen.dart';

class OrdersScreen extends ConsumerStatefulWidget {
  const OrdersScreen({super.key});

  @override
  ConsumerState<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends ConsumerState<OrdersScreen> {
  DateTime _selectedDate = DateTime.now();
  String? _selectedCustomerId;
  String _selectedSession = 'all';
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final ordersAsync = ref.watch(ordersByDateProvider(_selectedDate));
    final customersAsync = ref.watch(customersProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(''),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        toolbarHeight: 8,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterDialog,
            tooltip: 'Filter',
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter bar
          Container(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: InkWell(
                    onTap: _selectDate,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey[300]!),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.calendar_today, size: 16),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              DateFormat('MMM dd, yyyy').format(_selectedDate),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _selectedSession,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      isDense: true,
                    ),
                    items: const [
                      DropdownMenuItem(value: 'all', child: Text('All')),
                      DropdownMenuItem(
                        value: 'morning',
                        child: Text('Morning'),
                      ),
                      DropdownMenuItem(
                        value: 'evening',
                        child: Text('Evening'),
                      ),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _selectedSession = value!;
                      });
                    },
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search orders (customer, notes, extras)',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              onChanged: (v) => setState(() => _searchQuery = v.trim()),
            ),
          ),

          // Orders list
          Expanded(
            child: ordersAsync.when(
              data: (orders) {
                return customersAsync.when(
                  data: (customers) {
                    final customerMap = {
                      for (final c in customers) c.customerId: c.name,
                    };

                    // Filter orders based on selected criteria
                    final filteredOrders = orders.where((order) {
                      final sessionMatch =
                          _selectedSession == 'all' ||
                          order.session.toLowerCase() == _selectedSession;
                      final customerMatch =
                          _selectedCustomerId == null ||
                          order.customerId == _selectedCustomerId;
                      final search = _searchQuery.toLowerCase();
                      final customerName =
                          customerMap[order.customerId]?.toLowerCase() ?? '';
                      final notes = (order.notes ?? '').toLowerCase();
                      final extrasText = order.extras
                          .map((e) => '${e.name} ${e.quantity} ${e.price}')
                          .join(' ') // lightweight join
                          .toLowerCase();
                      final searchMatch =
                          search.isEmpty ||
                          customerName.contains(search) ||
                          notes.contains(search) ||
                          extrasText.contains(search);
                      return sessionMatch && customerMatch && searchMatch;
                    }).toList();

                    // Sort by session and customer name
                    filteredOrders.sort((a, b) {
                      final sessionOrder = {'morning': 0, 'evening': 1};
                      final sessionA =
                          sessionOrder[a.session.toLowerCase()] ?? 2;
                      final sessionB =
                          sessionOrder[b.session.toLowerCase()] ?? 2;
                      if (sessionA != sessionB) {
                        return sessionA.compareTo(sessionB);
                      }
                      final nameA = customerMap[a.customerId] ?? a.customerId;
                      final nameB = customerMap[b.customerId] ?? b.customerId;
                      return nameA.toLowerCase().compareTo(nameB.toLowerCase());
                    });

                    if (filteredOrders.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.receipt_long,
                              size: 64,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No orders found',
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(color: Colors.grey[600]),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Tap + to add the first order',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: Colors.grey[500]),
                            ),
                          ],
                        ),
                      );
                    }

                    return ListView.builder(
                      itemCount: filteredOrders.length,
                      itemBuilder: (context, index) {
                        final order = filteredOrders[index];
                        final customerName =
                            customerMap[order.customerId] ?? order.customerId;
                        return OrderCard(
                          order: order,
                          customerName: customerName,
                          onTap: () => _viewOrderDetails(order, customerName),
                          onEdit: () => _editOrder(order),
                          onDelete: () => _deleteOrder(order),
                        );
                      },
                    );
                  },
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (e, st) =>
                      Center(child: Text('Error loading customers: $e')),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error, size: 64, color: Colors.red),
                    const SizedBox(height: 16),
                    Text('Error loading orders: $error'),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () =>
                          ref.refresh(ordersByDateProvider(_selectedDate)),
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
        onPressed: _addNewOrder,
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<void> _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );

    if (date != null) {
      setState(() {
        _selectedDate = date;
      });
    }
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filter Orders'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('All Customers'),
              leading: Radio<String?>(
                value: null,
                groupValue: _selectedCustomerId,
                onChanged: (value) {
                  setState(() {
                    _selectedCustomerId = value;
                  });
                  Navigator.pop(context);
                },
              ),
            ),
            // Add customer filter options here
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                _selectedCustomerId = null;
                _selectedSession = 'all';
                _selectedDate = DateTime.now();
              });
              Navigator.pop(context);
            },
            child: const Text('Clear'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _addNewOrder() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddEditOrderScreen()),
    );
  }

  void _editOrder(order) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => AddEditOrderScreen(order: order)),
    );
  }

  void _viewOrderDetails(order, String customerName) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(customerName),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.calendar_today, size: 16),
                const SizedBox(width: 6),
                Text(DateFormat('MMM dd, yyyy').format(order.date)),
                const SizedBox(width: 12),
                const Icon(Icons.wb_sunny, size: 16),
                const SizedBox(width: 6),
                Text(order.session.toUpperCase()),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.local_drink, size: 16),
                const SizedBox(width: 6),
                Text('${order.quantityLiters.toStringAsFixed(1)} L'),
                const SizedBox(width: 12),
                const Icon(Icons.currency_rupee, size: 16),
                const SizedBox(width: 6),
                Text('PKR ${order.unitPrice.toStringAsFixed(0)}/L'),
                const Spacer(),
                Text(
                  'PKR ${order.totalAmount.toStringAsFixed(0)}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.green[700],
                  ),
                ),
              ],
            ),
            if (order.extras.isNotEmpty) ...[
              const SizedBox(height: 8),
              const Text(
                'Extras',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              ...order.extras.map(
                (e) => Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(child: Text(e.name)),
                    Text('${e.quantity} × PKR ${e.price.toStringAsFixed(0)}'),
                    const SizedBox(width: 8),
                    Text('PKR ${e.totalPrice.toStringAsFixed(0)}'),
                  ],
                ),
              ),
            ],
            if (order.notes != null && order.notes!.isNotEmpty) ...[
              const SizedBox(height: 8),
              const Text(
                'Notes',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(order.notes!),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              _editOrder(order);
            },
            icon: const Icon(Icons.edit),
            label: const Text('Edit'),
          ),
        ],
      ),
    );
  }

  void _deleteOrder(order) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Order'),
        content: const Text(
          'Are you sure you want to delete this order? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                final repo = ref.read(orderRepositoryProvider);
                await repo.deleteOrder(order.orderId);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Order deleted successfully')),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error deleting order: $e')),
                  );
                }
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
