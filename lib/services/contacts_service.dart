import 'package:flutter_contacts/flutter_contacts.dart' as fc;
import '../models/customer.dart';

class ContactsImportService {
  Future<bool> requestPermission() async {
    final granted = await fc.FlutterContacts.requestPermission(readonly: true);
    return granted;
  }

  Future<List<Customer>> fetchCustomersFromContacts({
    double defaultPricePerLiter = 0.0,
  }) async {
    final contacts = await fc.FlutterContacts.getContacts(withProperties: true);

    final List<Customer> customers = [];
    for (final c in contacts) {
      final name = c.displayName.trim();
      final parts = name
          .split(RegExp(r"\s+"))
          .where((p) => p.isNotEmpty)
          .toList();
      final hasTwoPartName =
          parts.length >= 2 && parts[0].length >= 2 && parts[1].length >= 2;
      final hasAlphabet = RegExp(r"[A-Za-z]").hasMatch(name);
      if (name.isEmpty || !hasTwoPartName || !hasAlphabet) continue;

      final phone = c.phones.isNotEmpty ? c.phones.first.number.trim() : null;
      if (phone == null || phone.isEmpty) continue;
      final address = c.addresses.isNotEmpty
          ? [
                  c.addresses.first.street,
                  c.addresses.first.city,
                  c.addresses.first.state,
                  c.addresses.first.country,
                ]
                .whereType<String>()
                .map((e) => e.trim())
                .where((e) => e.isNotEmpty)
                .join(', ')
          : null;

      final customer = Customer(
        customerId: '',
        name: name,
        phone: phone,
        address: address,
        defaultPricePerLiter: defaultPricePerLiter,
        preferredSessions: const [],
        labels: const ['Daily Customer'],
        dailyTimeMinutes: 11 * 60,
        dailyDaysOfWeek: const [1, 2, 3, 4, 5, 6, 7],
        defaultItemName: 'Milk',
        defaultExtras: const [],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      customers.add(customer);
    }
    return customers;
  }
}
