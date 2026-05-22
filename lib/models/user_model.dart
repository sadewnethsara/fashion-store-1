class UserModel {
  final String id;
  final String name;
  final String email;
  final String address;
  final String phone;
  final bool isAdmin;
  final String? photoUrl;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.address,
    required this.phone,
    this.isAdmin = false,
    this.photoUrl,
  });

  UserModel copyWith({
    String? name,
    String? address,
    String? phone,
    bool? isAdmin,
    String? photoUrl,
  }) {
    return UserModel(
      id: id,
      name: name ?? this.name,
      email: email,
      address: address ?? this.address,
      phone: phone ?? this.phone,
      isAdmin: isAdmin ?? this.isAdmin,
      photoUrl: photoUrl ?? this.photoUrl,
    );
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      address: json['address'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      isAdmin: json['isAdmin'] as bool? ?? false,
      photoUrl: json['photoUrl'] as String?,
    );
  }

  factory UserModel.fromFirestore(Map<String, dynamic> json, String id) {
    return UserModel(
      id: id,
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      address: json['address'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      isAdmin: json['isAdmin'] as bool? ?? false,
      photoUrl: json['photoUrl'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'address': address,
      'phone': phone,
      'isAdmin': isAdmin,
      'photoUrl': photoUrl,
    };
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'email': email,
      'address': address,
      'phone': phone,
      'isAdmin': isAdmin,
      if (photoUrl != null) 'photoUrl': photoUrl,
    };
  }
}
