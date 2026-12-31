class UserModel {
  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.passwordHash,
    required this.salt,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String email;
  final String passwordHash;
  final String salt;
  final DateTime createdAt;

  Map<String, Object> toMap() => {
        'id': id,
        'name': name,
        'email': email,
        'passwordHash': passwordHash,
        'salt': salt,
        'createdAt': createdAt.toIso8601String(),
      };

  factory UserModel.fromMap(Map<String, Object?> map) {
    return UserModel(
      id: map['id']! as String,
      name: map['name']! as String,
      email: map['email']! as String,
      passwordHash: map['passwordHash']! as String,
      salt: map['salt']! as String,
      createdAt: DateTime.parse(map['createdAt']! as String),
    );
  }
}
