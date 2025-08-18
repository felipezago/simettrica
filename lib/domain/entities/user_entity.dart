import 'package:simettrica/domain/entities/symmetry_settings_entity.dart';
import 'package:simettrica/domain/value_objects/user_permission.dart';

/// Pure domain entity representing a user without any framework dependencies
class UserEntity {
  final String uid;
  final String? name;
  final String? email;
  final String? profilePicture;
  final String preferredLanguage;
  final String preferredTheme;
  final DateTime? lastUsedDate;
  final UserPermission permission;
  final String? indicationCode;
  final SymmetrySettingsEntity symmetrySettings;

  const UserEntity({
    required this.uid,
    required this.symmetrySettings,
    this.preferredLanguage = 'pt_BR',
    this.preferredTheme = 'light',
    this.permission = UserPermission.regular,
    this.lastUsedDate,
    this.name,
    this.email,
    this.profilePicture,
    this.indicationCode,
  });

  UserEntity copyWith({
    String? uid,
    String? email,
    String? name,
    String? profilePicture,
    String? preferredLanguage,
    String? preferredTheme,
    UserPermission? permission,
    String? indicationCode,
    SymmetrySettingsEntity? symmetrySettings,
    DateTime? lastUsedDate,
  }) {
    return UserEntity(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      name: name ?? this.name,
      profilePicture: profilePicture ?? this.profilePicture,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
      preferredTheme: preferredTheme ?? this.preferredTheme,
      permission: permission ?? this.permission,
      indicationCode: indicationCode ?? this.indicationCode,
      symmetrySettings: symmetrySettings ?? this.symmetrySettings,
      lastUsedDate: lastUsedDate ?? this.lastUsedDate,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserEntity &&
        other.uid == uid &&
        other.name == name &&
        other.email == email &&
        other.preferredLanguage == preferredLanguage &&
        other.preferredTheme == preferredTheme &&
        other.permission == permission &&
        other.indicationCode == indicationCode;
  }

  @override
  int get hashCode {
    return uid.hashCode ^
        name.hashCode ^
        email.hashCode ^
        preferredLanguage.hashCode ^
        preferredTheme.hashCode ^
        permission.hashCode ^
        indicationCode.hashCode;
  }
}