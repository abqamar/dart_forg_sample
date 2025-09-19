import 'package:json_annotation/json_annotation.dart';
import 'package:mongo_dart/mongo_dart.dart';

part 'user_model.g.dart';

@JsonSerializable()
class User {
  @JsonKey(name: '_id', toJson: _objectIdToString, fromJson: _stringToObjectId)
  final String? id;
  final String fullName;
  final String email;
  final String username;
  final String password;
  final String phoneNumber;
  final DateTime createdAt;
  final DateTime updatedAt;

  User({
    this.id,
    required this.fullName,
    required this.email,
    required this.username,
    required this.password,
    required this.phoneNumber,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);

  Map<String, dynamic> toJson() => _$UserToJson(this);

  User copyWith({
    String? id,
    String? fullName,
    String? email,
    String? username,
    String? password,
    String? phoneNumber,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return User(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      username: username ?? this.username,
      password: password ?? this.password,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // Helper methods for ObjectId conversion
  static String? _objectIdToString(ObjectId? id) => id?.toHexString();
  static ObjectId? _stringToObjectId(dynamic id) {
    if (id == null) return null;
    if (id is ObjectId) return id;
    if (id is String) return ObjectId.parse(id);
    throw Exception('Invalid ID type: ${id.runtimeType}');
  }
}