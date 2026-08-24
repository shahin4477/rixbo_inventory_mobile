import 'package:hive/hive.dart';

part 'account_delete_model.g.dart';

/// A queued account-deletion request. Mirrors the offline-first pattern used
/// for password changes: when the device is offline the request is stored
/// here with [syncStatus] == 'pending' and pushed to the server once
/// connectivity returns (see [ProfileProvider.syncPending]).
@HiveType(typeId: 57)
class AccountDeleteEntity extends HiveObject {
  @HiveField(0)
  String password;

  @HiveField(1)
  bool isSynced;

  @HiveField(2)
  String syncStatus; // 'pending' | 'synced' | 'failed'

  @HiveField(3)
  String? failureReason;

  @HiveField(4)
  String createdAt;

  AccountDeleteEntity({
    required this.password,
    this.isSynced = false,
    this.syncStatus = 'pending',
    this.failureReason,
    required this.createdAt,
  });
}
