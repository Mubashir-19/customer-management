import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../models/order.dart';
import '../models/customer.dart';
import '../providers/customer_provider.dart';
import '../providers/order_repository.dart';
import '../providers/customer_repository.dart';

class AddEditOrderScreen extends ConsumerStatefulWidget {
  final Order? order; // null for add, non-null for edit
  final String? preselectedCustomerId;

  const AddEditOrderScreen({super.key, this.order, this.preselectedCustomerId});

  @override
  ConsumerState<AddEditOrderScreen> createState() => _AddEditOrderScreenState();
}

class _AddEditOrderScreenState extends ConsumerState<AddEditOrderScreen> {
  final _formKey = GlobalKey<FormState>();
  final _quantityController = TextEditingController();
  final _unitPriceController = TextEditingController();
  final _notesController = TextEditingController();

  Customer? _selectedCustomer;
  DateTime _selectedDate = DateTime.now();
  String _selectedSession = 'morning';
  List<OrderExtra> _extras = [];
  bool _isLoading = false;

  final List<String> _sessions = ['morning', 'evening'];

  @override
  void initState() {
    super.initState();
    if (widget.order != null) {
      _selectedDate = widget.order!.date;
      _selectedSession = widget.order!.session;
      _quantityController.text = widget.order!.quantityLiters.toString();
      _unitPriceController.text = widget.order!.unitPrice.toString();
      _notesController.text = widget.order!.notes ?? '';
      _extras = List.from(widget.order!.extras);
    }
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _unitPriceController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.order != null;
    final customersAsync = ref.watch(customersProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Order' : 'Add Order'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          if (_isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            )
          else
            TextButton(
              onPressed: _saveOrder,
              child: Text(
                'SAVE',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: customersAsync.when(
          data: (customers) => _buildForm(customers),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) =>
              Center(child: Text('Error loading customers: $error')),
        ),
      ),
    );
  }

  Widget _buildForm(List<Customer> customers) {
    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        DropdownButtonFormField<Customer>(
          value: _selectedCustomer,
          decoration: const InputDecoration(
            labelText: 'Customer *',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.person),
          ),
          isExpanded: true,
          items: customers.map((customer) {
            return DropdownMenuItem(
              value: customer,
              child: Text(
                '${customer.name} ${customer.phone ?? ''}',
                overflow: TextOverflow.ellipsis,
              ),
            );
          }).toList(),
          onChanged: (customer) {
            setState(() {
              _selectedCustomer = customer;
              if (customer != null && _unitPriceController.text.isEmpty) {
                _unitPriceController.text = customer.defaultPricePerLiter
                    .toString();
              }
            });
          },
          validator: (value) {
            if (value == null) {
              return 'Please select a customer';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),

        // Date and Session
        Row(
          children: [
            Expanded(
              flex: 2,
              child: InkWell(
                onTap: _selectDate,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Date',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.calendar_today),
                  ),
                  child: Text(DateFormat('MMM dd, yyyy').format(_selectedDate)),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: DropdownButtonFormField<String>(
                value: _selectedSession,
                decoration: const InputDecoration(
                  labelText: 'Session',
                  border: OutlineInputBorder(),
                ),
                isExpanded: true,
                items: _sessions.map((session) {
                  return DropdownMenuItem(
                    value: session,
                    child: Text(
                      session.toUpperCase(),
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }).toList(),
                onChanged: (session) {
                  setState(() {
                    _selectedSession = session!;
                  });
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Quantity and Unit Price
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _quantityController,
                decoration: const InputDecoration(
                  labelText: 'Quantity (Liters) *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.local_drink),
                  suffixText: 'L',
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter quantity';
                  }
                  final quantity = double.tryParse(value);
                  if (quantity == null || quantity <= 0) {
                    return 'Please enter a valid quantity';
                  }
                  return null;
                },
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: TextFormField(
                controller: _unitPriceController,
                decoration: const InputDecoration(
                  labelText: 'Unit Price (PKR) *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.currency_rupee),
                  suffixText: '/L',
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter unit price';
                  }
                  final price = double.tryParse(value);
                  if (price == null || price <= 0) {
                    return 'Please enter a valid price';
                  }
                  return null;
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),

        // Extras Section
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              'Extras',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            TextButton.icon(
              onPressed: _addExtra,
              icon: const Icon(Icons.add),
              label: const Text('Add Extra'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ..._extras.asMap().entries.map((entry) {
          final index = entry.key;
          final extra = entry.value;
          return _buildExtraCard(extra, index);
        }),
        const SizedBox(height: 24),

        // Notes
        TextFormField(
          controller: _notesController,
          decoration: const InputDecoration(
            labelText: 'Notes',
            hintText: 'Additional notes about this order',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.note),
            alignLabelWithHint: true,
          ),
          maxLines: 3,
        ),
        const SizedBox(height: 24),

        // Total Preview
        _buildTotalPreview(),
      ],
    );
  }

  Widget _buildExtraCard(OrderExtra extra, int index) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isTight = constraints.maxWidth < 320;
            if (isTight) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          extra.name,
                          style: Theme.of(context).textTheme.titleSmall,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          setState(() {
                            _extras.removeAt(index);
                          });
                        },
                        icon: const Icon(Icons.delete, color: Colors.red),
                        iconSize: 20,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${extra.quantity} × PKR ${extra.price.toStringAsFixed(0)}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      Text(
                        'PKR ${extra.totalPrice.toStringAsFixed(0)}',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.green[600],
                        ),
                      ),
                    ],
                  ),
                ],
              );
            }
            return Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Text(
                    extra.name,
                    style: Theme.of(context).textTheme.titleSmall,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Expanded(
                  child: Text(
                    '${extra.quantity} × PKR ${extra.price.toStringAsFixed(0)}',
                    style: Theme.of(context).textTheme.bodyMedium,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  'PKR ${extra.totalPrice.toStringAsFixed(0)}',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.green[600],
                  ),
                ),
                IconButton(
                  onPressed: () {
                    setState(() {
                      _extras.removeAt(index);
                    });
                  },
                  icon: const Icon(Icons.delete, color: Colors.red),
                  iconSize: 20,
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildTotalPreview() {
    final quantity = double.tryParse(_quantityController.text) ?? 0;
    final unitPrice = double.tryParse(_unitPriceController.text) ?? 0;
    final milkTotal = quantity * unitPrice;
    final extrasTotal = _extras.fold(
      0.0,
      (sum, extra) => sum + extra.totalPrice,
    );
    final grandTotal = milkTotal + extrasTotal;

    return Card(
      color: Theme.of(context).colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Milk Total:'),
                Text('PKR ${milkTotal.toStringAsFixed(0)}'),
              ],
            ),
            if (extrasTotal > 0) ...[
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Extras Total:'),
                  Text('PKR ${extrasTotal.toStringAsFixed(0)}'),
                ],
              ),
            ],
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Grand Total:',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'PKR ${grandTotal.toStringAsFixed(0)}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.green[600],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 7)),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _addExtra() {
    showDialog(
      context: context,
      builder: (context) => _ExtraDialog(
        onAdd: (extra, saveAsDefault) async {
          setState(() {
            _extras.add(extra);
          });
          if (saveAsDefault && _selectedCustomer != null) {
            final repo = ref.read(customerRepositoryProvider);
            final cust = _selectedCustomer!;
            final updated = cust.copyWith(
              defaultExtras: _mergeDefaultExtra(cust.defaultExtras, extra),
              updatedAt: DateTime.now(),
            );
            await repo.updateCustomer(updated);
            setState(() {
              _selectedCustomer = updated;
            });
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Saved as default extra')),
              );
            }
          }
        },
      ),
    );
  }

  List<OrderExtra> _mergeDefaultExtra(List<OrderExtra> existing, OrderExtra e) {
    final list = List<OrderExtra>.from(existing);
    final idx = list.indexWhere(
      (x) => x.name.toLowerCase() == e.name.toLowerCase(),
    );
    if (idx >= 0) {
      list[idx] = OrderExtra.create(
        name: e.name,
        quantity: e.quantity,
        price: e.price,
      );
    } else {
      list.add(
        OrderExtra.create(name: e.name, quantity: e.quantity, price: e.price),
      );
    }
    return list;
  }

  Future<void> _saveOrder() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCustomer == null) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final order = Order(
        orderId: widget.order?.orderId ?? '',
        customerId: _selectedCustomer!.customerId,
        date: _selectedDate,
        session: _selectedSession,
        quantityLiters: double.parse(_quantityController.text),
        unitPrice: double.parse(_unitPriceController.text),
        extras: _extras,
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
        editedAt: DateTime.now(),
        createdAt: widget.order?.createdAt ?? DateTime.now(),
      );

      if (widget.order != null) {
        order.id = widget.order!.id;
      }

      final repository = ref.read(orderRepositoryProvider);

      if (widget.order == null) {
        await repository.createOrder(order);
      } else {
        await repository.updateOrder(order);
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.order == null
                  ? 'Order added successfully'
                  : 'Order updated successfully',
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving order: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}

class _ExtraDialog extends StatefulWidget {
  final Function(OrderExtra, bool saveAsDefault) onAdd;

  const _ExtraDialog({required this.onAdd});

  @override
  State<_ExtraDialog> createState() => _ExtraDialogState();
}

class _ExtraDialogState extends State<_ExtraDialog> {
  final _nameController = TextEditingController();
  final _quantityController = TextEditingController();
  final _priceController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _saveAsDefault = false;

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Extra Item'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Item Name *',
                hintText: 'e.g., Yogurt, Butter',
              ),
              textCapitalization: TextCapitalization.words,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter item name';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _quantityController,
                    decoration: const InputDecoration(labelText: 'Quantity *'),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Required';
                      }
                      final qty = int.tryParse(value);
                      if (qty == null || qty <= 0) {
                        return 'Invalid';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: _priceController,
                    decoration: const InputDecoration(
                      labelText: 'Price (PKR) *',
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Required';
                      }
                      final price = double.tryParse(value);
                      if (price == null || price <= 0) {
                        return 'Invalid';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _saveAsDefault,
              onChanged: (v) => setState(() => _saveAsDefault = v ?? false),
              title: const Text('Save as default for this customer'),
              controlAffinity: ListTileControlAffinity.leading,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              final extra = OrderExtra.create(
                name: _nameController.text.trim(),
                quantity: int.parse(_quantityController.text),
                price: double.parse(_priceController.text),
              );
              widget.onAdd(extra, _saveAsDefault);
              Navigator.pop(context);
            }
          },
          child: const Text('Add'),
        ),
      ],
    );
  }
}
