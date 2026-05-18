class UserModel {
  final String id;
  final String phone;
  final String name;
  final String email;
  final String photoURL;
  final String createdAt;

  const UserModel({
    required this.id,
    required this.phone,
    required this.name,
    required this.email,
    required this.photoURL,
    required this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? json['_id'] ?? '',
      phone: json['phone'] ?? '',
      name: json['fullName'] ?? json['name'] ?? '',
      email: json['email'] ?? '',
      photoURL: json['profileImage'] ?? json['photoURL'] ?? '',
      createdAt: json['createdAt'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'phone': phone,
        'name': name,
        'email': email,
        'photoURL': photoURL,
        'createdAt': createdAt,
      };
}
