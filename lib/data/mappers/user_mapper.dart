import 'package:simettrica/domain/entities/user_entity.dart';
import 'package:simettrica/domain/entities/symmetry_settings_entity.dart';
import 'package:simettrica/data/model/user.dart';
import 'package:simettrica/data/model/symmetry_settings.dart';
import 'package:simettrica/domain/value_objects/user_permission.dart';
import 'package:simettrica/core/enums/permission.dart';
import 'package:simettrica/core/enums/line_direction.dart';
import 'package:flutter/material.dart';

/// Mapper between domain entities and data models
class UserMapper {
  /// Convert domain entity to data model
  static UserProfile toModel(UserEntity entity) {
    return UserProfile(
      uid: entity.uid,
      name: entity.name,
      email: entity.email,
      profilePicture: entity.profilePicture,
      preferredLang: _localeFromString(entity.preferredLanguage),
      preferredTheme: _themeModeFromString(entity.preferredTheme),
      permission: _permissionToModel(entity.permission),
      indicationCode: entity.indicationCode,
      symmetrySettings: SymmetrySettingsMapper.toModel(entity.symmetrySettings),
    );
  }

  /// Convert data model to domain entity
  static UserEntity toEntity(UserProfile model) {
    return UserEntity(
      uid: model.uid,
      name: model.name,
      email: model.email,
      profilePicture: model.profilePicture,
      preferredLanguage: _localeToString(model.preferredLang),
      preferredTheme: model.preferredTheme.name,
      permission: _permissionToEntity(model.permission),
      indicationCode: model.indicationCode,
      symmetrySettings: SymmetrySettingsMapper.toEntity(model.symmetrySettings),
      lastUsedDate: model.lastUsedDate,
    );
  }

  static Locale _localeFromString(String localeString) {
    final parts = localeString.split('_');
    if (parts.length == 2) {
      return Locale(parts[0], parts[1]);
    }
    return const Locale('pt', 'BR');
  }

  static String _localeToString(Locale locale) {
    return '${locale.languageCode}_${locale.countryCode ?? ''}';
  }

  static ThemeMode _themeModeFromString(String themeString) {
    switch (themeString) {
      case 'dark':
        return ThemeMode.dark;
      case 'light':
        return ThemeMode.light;
      case 'system':
        return ThemeMode.system;
      default:
        return ThemeMode.light;
    }
  }

  static Permission _permissionToModel(UserPermission permission) {
    switch (permission) {
      case UserPermission.regular:
        return Permission.regular;
      case UserPermission.ambassador:
        return Permission.ambassador;
      case UserPermission.admin:
        return Permission.admin;
    }
  }

  static UserPermission _permissionToEntity(Permission permission) {
    switch (permission) {
      case Permission.regular:
        return UserPermission.regular;
      case Permission.ambassador:
        return UserPermission.ambassador;
      case Permission.admin:
        return UserPermission.admin;
    }
  }
}

/// Mapper for symmetry settings
class SymmetrySettingsMapper {
  static SymmetrySettings toModel(SymmetrySettingsEntity entity) {
    return SymmetrySettings(
      lineDirection: _lineDirectionToModel(entity.lineDirection),
      showLines: entity.showLines,
      freezeImage: entity.freezeImage,
      lineThickness: entity.lineThickness,
    );
  }

  static SymmetrySettingsEntity toEntity(SymmetrySettings model) {
    return SymmetrySettingsEntity(
      lineDirection: _lineDirectionToEntity(model.lineDirection),
      showLines: model.showLines,
      freezeImage: model.freezeImage,
      lineThickness: model.lineThickness,
    );
  }

  static LineDirection _lineDirectionToModel(LineDirectionEntity entity) {
    switch (entity) {
      case LineDirectionEntity.vertical:
        return LineDirection.vertical;
      case LineDirectionEntity.horizontal:
        return LineDirection.horizontal;
    }
  }

  static LineDirectionEntity _lineDirectionToEntity(LineDirection model) {
    switch (model) {
      case LineDirection.vertical:
        return LineDirectionEntity.vertical;
      case LineDirection.horizontal:
        return LineDirectionEntity.horizontal;
    }
  }
}