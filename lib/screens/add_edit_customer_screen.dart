import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/customer.dart';
import '../providers/customer_repository.dart';

class AddEditCustomerScreen extends ConsumerStatefulWidget {
  final Customer? customer; // null for add, non-null for edit

  const AddEditCustomerScreen({super.key, this.customer});

  @override
  ConsumerState<AddEditCustomerScreen> createState() =>
      _AddEditCustomerScreenState();
}

class _AddEditCustomerScreenState extends ConsumerState<AddEditCustomerScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _defaultPriceController = TextEditingController();
  final _notesController = TextEditingController();

  List<String> _selectedSessions = [];
  List<String> _labels = [];
  TimeOfDay _dailyTime = const TimeOfDay(hour: 11, minute: 0);
  List<int> _dailyDays = [1, 2, 3, 4, 5, 6, 7];
  bool _isLoading = false;

  final List<String> _availableSessions = ['morning', 'evening'];

  @override
  void initState() {
    super.initState();
    if (widget.customer != null) {
      _nameController.text = widget.customer!.name;
      _phoneController.text = widget.customer!.phone ?? '';
      _addressController.text = widget.customer!.address ?? '';
      _defaultPriceController.text = widget.customer!.defaultPricePerLiter
          .toString();
      _notesController.text = widget.customer!.notes ?? '';
      _selectedSessions = List.from(widget.customer!.preferredSessions);
      _labels = List.from(widget.customer!.labels);
      _dailyTime = TimeOfDay(
        hour: widget.customer!.dailyTimeMinutes ~/ 60,
        minute: widget.customer!.dailyTimeMinutes % 60,
      );
      _dailyDays = List.from(widget.customer!.dailyDaysOfWeek);
    }
    if (_labels.isEmpty) {
      _labels = ['Daily Customer'];
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _defaultPriceController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.customer != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Customer' : 'Add Customer'),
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
              onPressed: _saveCustomer,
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
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Customer Name *',
                hintText: 'Enter customer name',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
              textCapitalization: TextCapitalization.words,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter customer name';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _phoneController,
              decoration: const InputDecoration(
                labelText: 'Phone Number',
                hintText: 'Enter phone number',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.phone),
              ),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _addressController,
              decoration: const InputDecoration(
                labelText: 'Address',
                hintText: 'Enter customer address',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.location_on),
              ),
              textCapitalization: TextCapitalization.words,
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _defaultPriceController,
              decoration: const InputDecoration(
                labelText: 'Default Price per Liter (PKR) *',
                hintText: 'Enter default price',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.currency_rupee),
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter default price';
                }
                final price = double.tryParse(value);
                if (price == null || price <= 0) {
                  return 'Please enter a valid price';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),
            Text(
              'Preferred Sessions',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: _availableSessions.map((session) {
                final isSelected = _selectedSessions.contains(session);
                return FilterChip(
                  label: Text(session.toUpperCase()),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        _selectedSessions.add(session);
                      } else {
                        _selectedSessions.remove(session);
                      }
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            Text(
              'Labels',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                FilterChip(
                  label: const Text('Daily Customer'),
                  selected: _labels.contains('Daily Customer'),
                  onSelected: (sel) {
                    setState(() {
                      if (sel) {
                        if (!_labels.contains('Daily Customer')) {
                          _labels.add('Daily Customer');
                        }
                      } else {
                        _labels.remove('Daily Customer');
                      }
                    });
                  },
                ),
                // Add custom label button
                ActionChip(
                  label: const Text('Add Label'),
                  avatar: const Icon(Icons.add, size: 18),
                  onPressed: () async {
                    final label = await _promptForLabel();
                    if (label != null && label.trim().isNotEmpty) {
                      setState(() {
                        if (!_labels.contains(label.trim())) {
                          _labels.add(label.trim());
                        }
                      });
                    }
                  },
                ),
                for (final l in _labels.where((l) => l != 'Daily Customer'))
                  InputChip(
                    label: Text(l),
                    onDeleted: () {
                      setState(() => _labels.remove(l));
                    },
                  ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              'Daily Schedule',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.access_time),
                    label: Text(_dailyTime.format(context)),
                    onPressed: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: _dailyTime,
                      );
                      if (picked != null) {
                        setState(() => _dailyTime = picked);
                      }
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final d in [1, 2, 3, 4, 5, 6, 7])
                  FilterChip(
                    label: Text(_weekdayLabel(d)),
                    selected: _dailyDays.contains(d),
                    onSelected: (sel) {
                      setState(() {
                        if (sel) {
                          if (!_dailyDays.contains(d)) _dailyDays.add(d);
                        } else {
                          _dailyDays.remove(d);
                        }
                      });
                    },
                  ),
              ],
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Notes',
                hintText: 'Additional notes about customer',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.note),
                alignLabelWithHint: true,
              ),
              maxLines: 3,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveCustomer() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final customer = Customer(
        customerId: widget.customer?.customerId ?? '',
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim().isEmpty
            ? null
            : _phoneController.text.trim(),
        address: _addressController.text.trim().isEmpty
            ? null
            : _addressController.text.trim(),
        defaultPricePerLiter: double.parse(_defaultPriceController.text),
        preferredSessions: _selectedSessions,
        labels: _labels,
        dailyTimeMinutes: _dailyTime.hour * 60 + _dailyTime.minute,
        dailyDaysOfWeek: (List<int>.from(_dailyDays)..sort()),
        defaultItemName: 'Milk',
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
        createdAt: widget.customer?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
      );

      if (widget.customer != null) {
        customer.id = widget.customer!.id;
      }

      final repository = ref.read(customerRepositoryProvider);

      if (widget.customer == null) {
        await repository.createCustomer(customer);
      } else {
        await repository.updateCustomer(customer);
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.customer == null
                  ? 'Customer added successfully'
                  : 'Customer updated successfully',
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving customer: $e'),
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

  Future<String?> _promptForLabel() async {
    String input = '';
    return showDialog<String?>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Label'),
        content: TextField(
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Enter label'),
          onChanged: (v) => input = v,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, null),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, input.trim()),
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}

String _weekdayLabel(int d) {
  switch (d) {
    case 1:
      return 'Mon';
    case 2:
      return 'Tue';
    case 3:
      return 'Wed';
    case 4:
      return 'Thu';
    case 5:
      return 'Fri';
    case 6:
      return 'Sat';
    case 7:
      return 'Sun';
    default:
      return '$d';
  }
}
