class ProfileData {
  final int id;
  final String name;
  final String email;
  final String? phone;
  final String? address;
  final String? photo;
  final bool emailVerified;

  const ProfileData({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.address,
    this.photo,
    required this.emailVerified,
  });

  factory ProfileData.fromJson(Map<String, dynamic> json) => ProfileData(
    id: json['id'] as int,
    name: json['name'] as String? ?? '',
    email: json['email'] as String? ?? '',
    phone: json['phone'] as String?,
    address: json['address'] as String?,
    photo: json['photo'] as String?,
    emailVerified: json['email_verified'] as bool? ?? false,
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'email': email,
    if (phone != null && phone!.isNotEmpty) 'phone': phone,
    if (address != null && address!.isNotEmpty) 'address': address,
  };

  ProfileData copyWith({
    String? name,
    String? email,
    String? phone,
    String? address,
  }) => ProfileData(
    id: id,
    name: name ?? this.name,
    email: email ?? this.email,
    phone: phone ?? this.phone,
    address: address ?? this.address,
    photo: photo,
    emailVerified: emailVerified,
  );
}
