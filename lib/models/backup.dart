import 'package:json_annotation/json_annotation.dart';
import 'customer.dart';
import 'order.dart';
import 'audit_log.dart';

part 'backup.g.dart';

@JsonSerializable()
class Backup {
  @JsonKey(name: 'spec_version')
  final String specVersion;

  final String app;

  @JsonKey(name: 'device_id')
  final String deviceId;

  @JsonKey(name: 'created_at')
  final DateTime createdAt;

  final String notes;

  @JsonKey(name: 'checksum_sha256')
  final String checksumSha256;

  final List<Customer> customers;

  final List<Order> orders;

  @JsonKey(name: 'audit_log')
  final List<AuditLog> auditLog;

  Backup({
    required this.specVersion,
    required this.app,
    required this.deviceId,
    required this.createdAt,
    required this.notes,
    required this.checksumSha256,
    required this.customers,
    required this.orders,
    required this.auditLog,
  });

  factory Backup.fromJson(Map<String, dynamic> json) => _$BackupFromJson(json);
  Map<String, dynamic> toJson() => _$BackupToJson(this);

  static Backup create({
    required String deviceId,
    required String notes,
    required String checksum,
    required List<Customer> customers,
    required List<Order> orders,
    required List<AuditLog> auditLog,
  }) {
    return Backup(
      specVersion: '1.0',
      app: 'Customer Management System',
      deviceId: deviceId,
      createdAt: DateTime.now(),
      notes: notes,
      checksumSha256: checksum,
      customers: customers,
      orders: orders,
      auditLog: auditLog,
    );
  }
}
