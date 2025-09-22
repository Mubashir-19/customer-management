import 'package:isar/isar.dart';
import 'package:json_annotation/json_annotation.dart';

part 'audit_log.g.dart';

@JsonSerializable()
@Collection()
class AuditLog {
  Id id = Isar.autoIncrement;

  @Index(unique: true)
  late String logId;

  @JsonKey(name: 'entity_type')
  @Index()
  late String entityType; // customer, order

  @JsonKey(name: 'entity_id')
  @Index()
  late String entityId;

  late String action; // create, update, delete

  @JsonKey(name: 'previous_value')
  String? previousValue;

  @JsonKey(name: 'new_value')
  String? newValue;

  late String user;

  @Index()
  late DateTime timestamp;

  String? description;

  AuditLog({
    required this.logId,
    required this.entityType,
    required this.entityId,
    required this.action,
    this.previousValue,
    this.newValue,
    required this.user,
    required this.timestamp,
    this.description,
  });

  AuditLog.empty()
    : logId = '',
      entityType = '',
      entityId = '',
      action = '',
      user = 'user',
      timestamp = DateTime.now();

  factory AuditLog.fromJson(Map<String, dynamic> json) =>
      _$AuditLogFromJson(json);
  Map<String, dynamic> toJson() => _$AuditLogToJson(this);

  static AuditLog create({
    required String logId,
    required String entityType,
    required String entityId,
    required String action,
    String? previousValue,
    String? newValue,
    String user = 'user',
    String? description,
  }) {
    return AuditLog(
      logId: logId,
      entityType: entityType,
      entityId: entityId,
      action: action,
      previousValue: previousValue,
      newValue: newValue,
      user: user,
      timestamp: DateTime.now(),
      description: description,
    );
  }

  @override
  String toString() {
    return 'AuditLog(id: $logId, action: $action, entity: $entityType:$entityId)';
  }
}
