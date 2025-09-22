import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/customer_provider.dart';
import '../providers/order_provider.dart';
import '../widgets/quick_actions.dart';
import '../providers/item_repository.dart';
import '../providers/label_repository.dart';
import '../models/item.dart';
import '../models/label.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Today's summary removed

    return Scaffold(
      appBar: AppBar(
        title: const Text(''),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        toolbarHeight: 8,
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(todayStatsProvider);
          ref.invalidate(customersProvider);
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Today's Summary removed
              const SizedBox(height: 8),
              Text(
                'Quick Actions',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              const QuickActions(),
              const SizedBox(height: 24),
              Text(
                'Setup',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              _CreateMilkItemCard(),
              const SizedBox(height: 12),
              _CreateDailyLabelCard(),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // Navigate to add order screen
        },
        icon: const Icon(Icons.add),
        label: const Text('New Order'),
      ),
    );
  }
}

class _CreateMilkItemCard extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            const Icon(Icons.local_drink),
            const SizedBox(width: 12),
            const Expanded(child: Text('Create Item: Milk (PKR 220/L)')),
            ElevatedButton(
              onPressed: () async {
                final item = Item(
                  itemId: '',
                  name: 'Milk',
                  unitPrice: 220,
                  unit: 'L',
                  createdAt: DateTime.now(),
                  updatedAt: DateTime.now(),
                );
                await ref.read(itemRepositoryProvider).createItem(item);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Milk item created')),
                  );
                }
              },
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );
  }
}

class _CreateDailyLabelCard extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            const Icon(Icons.label),
            const SizedBox(width: 12),
            const Expanded(
              child: Text('Create Label: Daily Customer (11:00, all days)'),
            ),
            ElevatedButton(
              onPressed: () async {
                final label = Label(
                  labelId: '',
                  name: 'Daily Customer',
                  dailyDaysOfWeek: const [1, 2, 3, 4, 5, 6, 7],
                  dailyTimeMinutes: 11 * 60,
                  defaultExtras: const [],
                  createdAt: DateTime.now(),
                  updatedAt: DateTime.now(),
                );
                await ref.read(labelRepositoryProvider).createLabel(label);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Label created')),
                  );
                }
              },
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );
  }
}
