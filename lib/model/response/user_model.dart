class UserModel {
  final String id;
  final String email;
  final String fullname;
  final String? profilePics;
  final String provider;
  final bool enable30Day;
  final String createdAt;

  const UserModel({
    required this.id,
    required this.email,
    required this.fullname,
    this.profilePics,
    this.provider = 'local',
    this.enable30Day = false,
    required this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['_id'] ?? json['id'] ?? '',
      email: json['email'] ?? '',
      fullname: json['fullname'] ?? json['fullName'] ?? '',
      profilePics: json['profilePics'],
      provider: json['provider'] ?? 'local',
      enable30Day: json['enable30Day'] ?? false,
      createdAt: json['createdAt'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        '_id': id,
        'email': email,
        'fullname': fullname,
        'profilePics': profilePics,
        'provider': provider,
        'enable30Day': enable30Day,
        'createdAt': createdAt,
      };
}
