import 'package:equatable/equatable.dart';
import '../../auth/model/user_model.dart';

/// Patient profile record matching `public.profiles`.
class ProfileModel extends Equatable {
  const ProfileModel({
    required this.id,
    required this.email,
    this.firstName,
    this.lastName,
    this.fullName = '',
    this.phone,
    this.dateOfBirth,
    this.avatarUrl,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String email;
  final String? firstName;
  final String? lastName;
  final String fullName;
  final String? phone;
  final DateTime? dateOfBirth;
  final String? avatarUrl;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  String get displayName {
    if (fullName.trim().isNotEmpty) return fullName.trim();
    final joined = '${firstName ?? ''} ${lastName ?? ''}'.trim();
    if (joined.isNotEmpty) return joined;
    return email.isNotEmpty ? email.split('@').first : 'Mammo Care';
  }

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      id: json['id'] as String? ?? '',
      email: json['email'] as String? ?? '',
      firstName: json['first_name'] as String?,
      lastName: json['last_name'] as String?,
      fullName: json['full_name'] as String? ?? '',
      phone: json['phone'] as String?,
      dateOfBirth: json['date_of_birth'] != null
          ? DateTime.tryParse(json['date_of_birth'].toString())
          : null,
      avatarUrl: json['avatar_url'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'].toString())
          : null,
    );
  }

  factory ProfileModel.fromUserModel(UserModel user) {
    return ProfileModel(
      id: user.id,
      email: user.email,
      firstName: user.firstName,
      lastName: user.lastName,
      fullName: user.fullName ?? user.displayName,
      avatarUrl: user.avatarUrl,
      createdAt: user.createdAt,
    );
  }

  ProfileModel copyWith({
    String? id,
    String? email,
    String? firstName,
    String? lastName,
    String? fullName,
    String? phone,
    DateTime? dateOfBirth,
    bool clearDateOfBirth = false,
    String? avatarUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ProfileModel(
      id: id ?? this.id,
      email: email ?? this.email,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      dateOfBirth: clearDateOfBirth ? null : (dateOfBirth ?? this.dateOfBirth),
      avatarUrl: avatarUrl ?? this.avatarUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        email,
        firstName,
        lastName,
        fullName,
        phone,
        dateOfBirth,
        avatarUrl,
        createdAt,
        updatedAt,
      ];
}
