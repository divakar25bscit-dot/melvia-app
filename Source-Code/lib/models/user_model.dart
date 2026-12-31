import 'dart:typed_data';

class UserModel {
  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.passwordHash,
    required this.salt,
    required this.createdAt,
    this.photoBytes,
  });

  final String id;
  final String name;
  final String email;
  final String passwordHash;
  final String salt;
  final DateTime createdAt;
  final Uint8List? photoBytes;

  UserModel copyWith({String? name, String? email, Uint8List? photoBytes}) {
    return UserModel(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      passwordHash: passwordHash,
      salt: salt,
      createdAt: createdAt,
      photoBytes: photoBytes ?? this.photoBytes,
    );
  }

  Map<String, Object> toMap() => {
    'id': id,
    'name': name,
    'email': email,
    'passwordHash': passwordHash,
    'salt': salt,
    'createdAt': createdAt.toIso8601String(),
    'photoBytes': ?photoBytes,
  };

  Map<String, Object?> toDatabaseMap() => {
    'id': id,
    'name': name,
    'email': email,
    'password_hash': passwordHash,
    'salt': salt,
    'created_at': createdAt.toIso8601String(),
    'photo_bytes': photoBytes,
  };

  factory UserModel.fromDatabaseMap(Map<String, Object?> map) {
    final photo = map['photo_bytes'];
    return UserModel(
      id: map['id']! as String,
      name: map['name']! as String,
      email: map['email']! as String,
      passwordHash: map['password_hash']! as String,
      salt: map['salt']! as String,
      createdAt: DateTime.parse(map['created_at']! as String),
      photoBytes: photo == null
          ? null
          : Uint8List.fromList(List<int>.from(photo as List)),
    );
  }

  factory UserModel.fromMap(Map<String, Object?> map) {
    return UserModel(
      id: map['id']! as String,
      name: map['name']! as String,
      email: map['email']! as String,
      passwordHash: map['passwordHash']! as String,
      salt: map['salt']! as String,
      createdAt: DateTime.parse(map['createdAt']! as String),
      photoBytes: map['photoBytes'] == null
          ? null
          : Uint8List.fromList(List<int>.from(map['photoBytes']! as List)),
    );
  }
}
