import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../models/order.dart';
import '../providers/customer_provider.dart';
import '../providers/order_repository.dart';

final automationServiceProvider = Provider<AutomationService>((ref) {
  return AutomationService(ref);
});

class AutomationService {
  final Ref _ref;
  AutomationService(this._ref);

  Future<void> ensureDailyOrdersForDate(DateTime date) async {
    final customers = await _ref.read(customersProvider.future);
    final orderRepo = _ref.read(orderRepositoryProvider);

    final weekday = date.weekday; // 1=Mon..7=Sun

    // Fetch existing orders for the day once
    final existing = await orderRepo.getOrdersByDate(date);
    final existingKeys = existing
        .map(
          (o) =>
              '${DateFormat('yyyyMMdd').format(o.date)}|${o.customerId}|${o.session.toLowerCase()}',
        )
        .toSet();

    for (final c in customers) {
      if (!c.labels.contains('Daily Customer')) continue;
      if (!c.dailyDaysOfWeek.contains(weekday)) continue;

      final targetDate = DateTime(
        date.year,
        date.month,
        date.day,
        c.dailyTimeMinutes ~/ 60,
        c.dailyTimeMinutes % 60,
      );

      final session = (c.preferredSessions.isNotEmpty)
          ? c.preferredSessions.first
          : (c.dailyTimeMinutes < (12 * 60) ? 'morning' : 'evening');

      final key =
          '${DateFormat('yyyyMMdd').format(targetDate)}|${c.customerId}|$session';
      if (existingKeys.contains(key)) continue;

      final order = Order(
        orderId: '',
        customerId: c.customerId,
        date: targetDate,
        session: session,
        quantityLiters: 1.0,
        unitPrice: c.defaultPricePerLiter,
        extras: List<OrderExtra>.from(c.defaultExtras),
        notes: 'Daily auto order',
        editedAt: DateTime.now(),
        createdAt: DateTime.now(),
      );

      await orderRepo.createOrder(order);
      existingKeys.add(key);
    }
  }
}
