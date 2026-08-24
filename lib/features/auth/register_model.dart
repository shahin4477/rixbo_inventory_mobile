import 'package:hive/hive.dart';

part 'register_model.g.dart';

@HiveType(typeId: 50)
class RegisterEntity extends HiveObject {
  @HiveField(0)
  int? id;

  @HiveField(1)
  String? name;

  @HiveField(2)
  String? email;

  @HiveField(3)
  String? password;

  @HiveField(4)
  String? passwordConfirmation;

  @HiveField(5)
  bool isSynced;

  @HiveField(6)
  String syncStatus;

  @HiveField(7)
  String? accessToken;

  RegisterEntity({
    this.id,
    this.name,
    this.email,
    this.password,
    this.passwordConfirmation,
    this.isSynced = false,
    this.syncStatus = 'pending_register',
    this.accessToken,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': passwordConfirmation,
      };

  factory RegisterEntity.fromJson(Map<String, dynamic> json) {
    return RegisterEntity(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      isSynced: true,
      syncStatus: 'synced',
    );
  }
}
