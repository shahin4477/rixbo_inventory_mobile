import 'package:hive/hive.dart';

part 'password_change_model.g.dart';

/// A queued password-change request. Mirrors the offline-first pattern used by
/// the category module: when the device is offline the request is stored here
/// with [syncStatus] == 'pending' and pushed to the server once connectivity
/// returns (see [ProfileProvider.syncPending]).
@HiveType(typeId: 46)
class PasswordChangeEntity extends HiveObject {
  @HiveField(0)
  String currentPassword;

  @HiveField(1)
  String newPassword;

  @HiveField(2)
  String passwordConfirmation;

  @HiveField(3)
  bool isSynced;

  @HiveField(4)
  String syncStatus; // 'pending' | 'synced' | 'failed'

  @HiveField(5)
  String? failureReason;

  @HiveField(6)
  String createdAt;

  PasswordChangeEntity({
    required this.currentPassword,
    required this.newPassword,
    required this.passwordConfirmation,
    this.isSynced = false,
    this.syncStatus = 'pending',
    this.failureReason,
    required this.createdAt,
  });
}
