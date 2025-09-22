import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'dart:io';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import '../models/customer.dart';
import '../providers/order_provider.dart';
import '../providers/customer_repository.dart';

class CustomerDetailScreen extends ConsumerStatefulWidget {
  final Customer customer;
  const CustomerDetailScreen({super.key, required this.customer});

  @override
  ConsumerState<CustomerDetailScreen> createState() =>
      _CustomerDetailScreenState();
}

class _CustomerDetailScreenState extends ConsumerState<CustomerDetailScreen> {
  late DateTime _month;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _month = DateTime(now.year, now.month, 1);
  }

  @override
  Widget build(BuildContext context) {
    final ordersAsync = ref.watch(
      ordersByCustomerProvider(widget.customer.customerId),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.customer.name),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: ordersAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Error: $e')),
        data: (orders) {
          final monthOrders = orders
              .where(
                (o) =>
                    o.date.year == _month.year && o.date.month == _month.month,
              )
              .toList();
          final totalTillToday = orders
              .where((o) => !o.date.isAfter(DateTime.now()))
              .fold<double>(0, (s, o) => s + o.totalAmount);
          final totalThisMonth = monthOrders.fold<double>(
            0,
            (s, o) => s + o.totalAmount,
          );

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.chevron_left),
                      label: const Text('Prev Month'),
                      onPressed: () => setState(() {
                        _month = DateTime(_month.year, _month.month - 1, 1);
                      }),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    DateFormat('MMMM yyyy').format(_month),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.chevron_right),
                      label: const Text('Next Month'),
                      onPressed: () => setState(() {
                        _month = DateTime(_month.year, _month.month + 1, 1);
                      }),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total till today: PKR ${totalTillToday.toStringAsFixed(0)}',
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'This month: PKR ${totalThisMonth.toStringAsFixed(0)}',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.ios_share),
                  label: const Text('Export'),
                  onPressed: _showExportDialog,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Labels & Schedule',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              _LabelsScheduleEditor(customer: widget.customer),
              const SizedBox(height: 12),
              Text('Orders', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              if (monthOrders.isEmpty) const Text('No orders this month'),
              for (final o in monthOrders)
                ListTile(
                  title: Text('PKR ${o.totalAmount.toStringAsFixed(0)}'),
                  subtitle: Text(
                    '${DateFormat('MMM dd').format(o.date)} • ${o.quantityLiters.toStringAsFixed(1)}L • ${o.session}',
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  void _showExportDialog() {
    showDialog(
      context: context,
      builder: (context) {
        String format = 'pdf';
        String action = 'download';
        return StatefulBuilder(
          builder: (context, setState) => AlertDialog(
            title: const Text('Export'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => setState(() => format = 'pdf'),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: format == 'pdf'
                              ? Colors.blue.shade50
                              : null,
                        ),
                        child: const Text('PDF'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => setState(() => format = 'png'),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: format == 'png'
                              ? Colors.blue.shade50
                              : null,
                        ),
                        child: const Text('PNG'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => setState(() => action = 'download'),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: action == 'download'
                              ? Colors.green.shade50
                              : null,
                        ),
                        child: const Text('Download'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => setState(() => action = 'whatsapp'),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: action == 'whatsapp'
                              ? Colors.green.shade50
                              : null,
                        ),
                        child: const Text('WhatsApp'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  _exportWith(format: format, action: action);
                },
                child: const Text('Continue'),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _exportWith({
    required String format,
    required String action,
  }) async {
    try {
      final customer = widget.customer;
      final orders = await ref.read(
        ordersByCustomerProvider(customer.customerId).future,
      );

      final now = DateTime.now();
      final month = DateTime(_month.year, _month.month, 1);
      final monthOrders =
          orders
              .where(
                (o) => o.date.year == month.year && o.date.month == month.month,
              )
              .toList()
            ..sort((a, b) => a.date.compareTo(b.date));

      final pdfBytes = await _buildCustomerPdf(
        customerName: customer.name,
        customerPhone: customer.phone,
        customerAddress: customer.address,
        month: month,
        orders: monthOrders,
      );

      final String basename =
          '${_safeFileName(customer.name)}-${DateFormat('yyyy-MM').format(month)}';
      if (format == 'pdf') {
        if (action == 'download') {
          final saved = await _saveToAppDocuments(
            bytes: pdfBytes,
            filename: '$basename.pdf',
          );
          if (!mounted) return;
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Saved PDF: ${saved.path}')));
        } else {
          final temp = await _saveToTemp(
            bytes: pdfBytes,
            filename: '$basename.pdf',
          );
          await Share.shareXFiles(
            [XFile(temp.path)],
            text: '${customer.name} • ${DateFormat('MMMM yyyy').format(month)}',
          );
        }
      } else {
        // Generate PNG from first page of PDF
        final pngBytes = await _pdfToPng(pdfBytes);
        if (action == 'download') {
          final saved = await _saveToAppDocuments(
            bytes: pngBytes,
            filename: '$basename.png',
          );
          if (!mounted) return;
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Saved PNG: ${saved.path}')));
        } else {
          final temp = await _saveToTemp(
            bytes: pngBytes,
            filename: '$basename.png',
          );
          await Share.shareXFiles(
            [XFile(temp.path)],
            text: '${customer.name} • ${DateFormat('MMMM yyyy').format(month)}',
          );
        }
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Export failed: $e')));
    }
  }

  Future<Uint8List> _buildCustomerPdf({
    required String customerName,
    String? customerPhone,
    String? customerAddress,
    required DateTime month,
    required List<dynamic> orders, // Order
  }) async {
    final doc = pw.Document();
    final currency = NumberFormat.currency(
      locale: 'en_PK',
      symbol: 'PKR ',
      decimalDigits: 0,
    );

    double totalTillMonthEnd = 0;
    for (final o in orders) {
      totalTillMonthEnd += o.totalAmount;
    }

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(24),
        build: (context) {
          return [
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'Customer Statement',
                      style: pw.TextStyle(
                        fontSize: 20,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      customerName,
                      style: const pw.TextStyle(fontSize: 14),
                    ),
                    if (customerPhone != null && customerPhone.isNotEmpty)
                      pw.Text(
                        'Phone: $customerPhone',
                        style: const pw.TextStyle(fontSize: 12),
                      ),
                    if (customerAddress != null && customerAddress.isNotEmpty)
                      pw.Text(
                        'Address: $customerAddress',
                        style: const pw.TextStyle(fontSize: 12),
                      ),
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text(
                      DateFormat('MMMM yyyy').format(month),
                      style: const pw.TextStyle(fontSize: 14),
                    ),
                    pw.Text(
                      DateFormat('dd MMM yyyy, HH:mm').format(DateTime.now()),
                      style: const pw.TextStyle(fontSize: 10),
                    ),
                  ],
                ),
              ],
            ),
            pw.SizedBox(height: 16),
            pw.Container(height: 1, color: PdfColors.grey300),
            pw.SizedBox(height: 12),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'Total this month:',
                  style: pw.TextStyle(
                    fontSize: 12,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Text(
                  currency.format(totalTillMonthEnd),
                  style: pw.TextStyle(
                    fontSize: 12,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ],
            ),
            pw.SizedBox(height: 12),
            _ordersTable(orders, currency),
            pw.SizedBox(height: 16),
            pw.Text('Generated by Customer Management System'),
          ];
        },
      ),
    );

    return doc.save();
  }

  pw.Widget _ordersTable(List<dynamic> orders, NumberFormat currency) {
    final headers = ['Date', 'Session', 'Qty (L)', 'Unit', 'Extras', 'Total'];
    final data = orders.map((o) {
      final extrasStr = (o.extras.isEmpty)
          ? '-'
          : o.extras
                .map(
                  (e) =>
                      '${e.name} x${e.quantity} (${currency.format(e.price)})',
                )
                .join(', ');
      return [
        DateFormat('dd MMM').format(o.date),
        o.session,
        o.quantityLiters.toStringAsFixed(1),
        currency.format(o.unitPrice),
        extrasStr,
        currency.format(o.totalAmount),
      ];
    }).toList();

    return pw.Table.fromTextArray(
      headers: headers,
      data: data,
      headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
      headerDecoration: const pw.BoxDecoration(color: PdfColors.grey200),
      cellAlignment: pw.Alignment.centerLeft,
      columnWidths: {
        0: const pw.FlexColumnWidth(1.1),
        1: const pw.FlexColumnWidth(1.0),
        2: const pw.FlexColumnWidth(0.9),
        3: const pw.FlexColumnWidth(1.0),
        4: const pw.FlexColumnWidth(2.0),
        5: const pw.FlexColumnWidth(1.1),
      },
      cellStyle: const pw.TextStyle(fontSize: 10),
      headerAlignments: {
        for (var i = 0; i < headers.length; i++) i: pw.Alignment.centerLeft,
      },
    );
  }

  Future<File> _saveToAppDocuments({
    required Uint8List bytes,
    required String filename,
  }) async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$filename');
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }

  Future<File> _saveToTemp({
    required Uint8List bytes,
    required String filename,
  }) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$filename');
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }

  Future<Uint8List> _pdfToPng(Uint8List pdfBytes) async {
    final raster = await Printing.raster(pdfBytes, pages: const [0], dpi: 144);
    final page = await raster.first;
    final png = await page.toPng();
    return png;
  }

  String _safeFileName(String input) {
    final sanitized = input.replaceAll(RegExp(r'[^A-Za-z0-9._-]+'), '_');
    return sanitized.isEmpty ? 'export' : sanitized;
  }
}

class _LabelsScheduleEditor extends ConsumerStatefulWidget {
  final Customer customer;
  const _LabelsScheduleEditor({required this.customer});

  @override
  ConsumerState<_LabelsScheduleEditor> createState() =>
      _LabelsScheduleEditorState();
}

class _LabelsScheduleEditorState extends ConsumerState<_LabelsScheduleEditor> {
  late List<String> _labels;
  late TimeOfDay _dailyTime;
  late List<int> _dailyDays;

  @override
  void initState() {
    super.initState();
    _labels = List.from(widget.customer.labels);
    _dailyTime = TimeOfDay(
      hour: widget.customer.dailyTimeMinutes ~/ 60,
      minute: widget.customer.dailyTimeMinutes % 60,
    );
    _dailyDays = List.from(widget.customer.dailyDaysOfWeek);
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
                ActionChip(
                  label: const Text('Add Label'),
                  avatar: const Icon(Icons.add, size: 18),
                  onPressed: () async {
                    String val = '';
                    final res = await showDialog<String?>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Add Label'),
                        content: TextField(
                          onChanged: (v) => val = v,
                          decoration: const InputDecoration(
                            hintText: 'Enter label',
                          ),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, null),
                            child: const Text('Cancel'),
                          ),
                          ElevatedButton(
                            onPressed: () => Navigator.pop(context, val.trim()),
                            child: const Text('Add'),
                          ),
                        ],
                      ),
                    );
                    if (res != null && res.isNotEmpty) {
                      setState(() {
                        if (!_labels.contains(res)) _labels.add(res);
                      });
                    }
                  },
                ),
                for (final l in _labels.where((l) => l != 'Daily Customer'))
                  InputChip(
                    label: Text(l),
                    onDeleted: () => setState(() => _labels.remove(l)),
                  ),
              ],
            ),
            const SizedBox(height: 12),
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
                      if (picked != null) setState(() => _dailyTime = picked);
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
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.save),
                label: const Text('Save'),
                onPressed: () async {
                  final repo = ref.read(customerRepositoryProvider);
                  final updated = widget.customer.copyWith(
                    labels: List.from(_labels),
                    dailyTimeMinutes: _dailyTime.hour * 60 + _dailyTime.minute,
                    dailyDaysOfWeek: (List<int>.from(_dailyDays)..sort()),
                  );
                  await repo.updateCustomer(updated);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Customer updated')),
                    );
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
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
}
