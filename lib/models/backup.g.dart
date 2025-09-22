// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'backup.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Backup _$BackupFromJson(Map<String, dynamic> json) => Backup(
      specVersion: json['spec_version'] as String,
      app: json['app'] as String,
      deviceId: json['device_id'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      notes: json['notes'] as String,
      checksumSha256: json['checksum_sha256'] as String,
      customers: (json['customers'] as List<dynamic>)
          .map((e) => Customer.fromJson(e as Map<String, dynamic>))
          .toList(),
      orders: (json['orders'] as List<dynamic>)
          .map((e) => Order.fromJson(e as Map<String, dynamic>))
          .toList(),
      auditLog: (json['audit_log'] as List<dynamic>)
          .map((e) => AuditLog.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$BackupToJson(Backup instance) => <String, dynamic>{
      'spec_version': instance.specVersion,
      'app': instance.app,
      'device_id': instance.deviceId,
      'created_at': instance.createdAt.toIso8601String(),
      'notes': instance.notes,
      'checksum_sha256': instance.checksumSha256,
      'customers': instance.customers,
      'orders': instance.orders,
      'audit_log': instance.auditLog,
    };
