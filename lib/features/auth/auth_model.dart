import 'package:hive/hive.dart';

part 'auth_model.g.dart';

@HiveType(typeId: 1)
class EmployeeEntity extends HiveObject {
  @HiveField(0)
  int? id;

  @HiveField(1)
  String? name;

  @HiveField(2)
  String? email;

  @HiveField(3)
  String? role;

  @HiveField(4)
  bool isSynced;

  @HiveField(5)
  String? phone;

  EmployeeEntity({
    this.id,
    this.name,
    this.email,
    this.role,
    this.isSynced = true,
    this.phone,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'role': role,
        'phone': phone,
      };

  factory EmployeeEntity.fromJson(Map<String, dynamic> json) {
    return EmployeeEntity(
      id: json['id'],
      name: json['name'] ?? json['full_name'],
      email: json['email'],
      role: json['role'] ?? json['role_name'],
      phone: json['phone'],
      isSynced: true,
    );
  }
}

class LoginResponse {
  final String accessToken;
  final String? tokenType;
  final UserData? user;

  LoginResponse({
    required this.accessToken,
    this.tokenType,
    this.user,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      accessToken: json['access_token'] ?? json['token'] ?? '',
      tokenType: json['token_type'],
      user: json['user'] != null ? UserData.fromJson(json['user']) : null,
    );
  }
}

class UserData {
  final int? id;
  final String? name;
  final String? email;
  final String? role;
  final int? roleId;

  UserData({
    this.id,
    this.name,
    this.email,
    this.role,
    this.roleId,
  });

  factory UserData.fromJson(Map<String, dynamic> json) {
    final roleData = json['role'] is Map ? json['role'] as Map<String, dynamic> : null;
    return UserData(
      id: json['id'],
      name: json['name'] ?? json['full_name'],
      email: json['email'],
      role: roleData?['name'] ?? (json['role'] is String ? json['role'] as String : null) ?? json['role_name'],
      roleId: roleData?['id'] ?? json['role_id'],
    );
  }
}
