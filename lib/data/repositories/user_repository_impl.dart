import 'dart:async';
import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:simettrica/core/error/failures.dart';
import 'package:simettrica/core/types/result.dart';
import 'package:simettrica/domain/entities/user_entity.dart';
import 'package:simettrica/domain/entities/symmetry_settings_entity.dart';
import 'package:simettrica/domain/repositories/user_repository.dart';
import 'package:simettrica/data/services/user_service.dart';
import 'package:simettrica/data/mappers/user_mapper.dart';
import 'package:simettrica/core/exceptions/firebase_error_handler.dart';

/// Implementation of UserRepository using Firebase services
/// This isolates Firebase dependencies from the domain layer
class UserRepositoryImpl implements UserRepository {
  final UserService _userService;

  const UserRepositoryImpl(this._userService);

  @override
  Future<Result<UserEntity>> registerUser({
    required String email,
    required String name,
    required String password,
    required String preferredLanguage,
    String? indicationCode,
  }) async {
    try {
      final localeFromString = _getLocaleFromString(preferredLanguage);
      
      final errorMessage = await _userService.registerUser(
        email: email,
        name: name,
        password: password,
        preferredLang: localeFromString,
        indicationCode: indicationCode,
      );

      if (errorMessage != null) {
        return Result.failure(_mapStringErrorToFailure(errorMessage));
      }

      // Get the newly created user
      final userResult = await getCurrentUser();
      if (userResult.isFailure || userResult.value == null) {
        return Result.failure(const UnexpectedFailure('Failed to retrieve created user'));
      }

      return Result.success(userResult.value!);
    } catch (e) {
      return Result.failure(UnexpectedFailure(e.toString()));
    }
  }

  @override
  Future<Result<UserEntity>> loginUser({
    required String email,
    required String password,
  }) async {
    try {
      final errorMessage = await _userService.loginUser(
        email: email,
        password: password,
      );

      if (errorMessage != null) {
        return Result.failure(_mapStringErrorToFailure(errorMessage));
      }

      // Get the logged-in user
      final userResult = await getCurrentUser();
      if (userResult.isFailure || userResult.value == null) {
        return Result.failure(const UnexpectedFailure('Failed to retrieve logged-in user'));
      }

      return Result.success(userResult.value!);
    } catch (e) {
      return Result.failure(UnexpectedFailure(e.toString()));
    }
  }

  @override
  Future<Result<UserEntity?>> getCurrentUser() async {
    try {
      if (_userService.currentUser == null) {
        return Result.success(null);
      }

      final userProfile = await _userService.getUserDetails();
      final userEntity = UserMapper.toEntity(userProfile);
      return Result.success(userEntity);
    } catch (e) {
      return Result.failure(UnexpectedFailure(e.toString()));
    }
  }

  @override
  Future<Result<UserEntity>> updateUser(UserEntity user) async {
    try {
      final userProfile = UserMapper.toModel(user);
      final errorMessage = await _userService.updateUser(userProfile);

      if (errorMessage != null) {
        return Result.failure(_mapStringErrorToFailure(errorMessage));
      }

      return Result.success(user);
    } catch (e) {
      return Result.failure(UnexpectedFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> changeUserEmail({
    required String email,
    required String password,
  }) async {
    try {
      final errorMessage = await _userService.changeUserEmail(
        email: email,
        password: password,
      );

      if (errorMessage != null) {
        return Result.failure(_mapStringErrorToFailure(errorMessage));
      }

      return Result.success(null);
    } catch (e) {
      return Result.failure(UnexpectedFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> deleteCurrentUser({
    required String password,
  }) async {
    try {
      final errorMessage = await _userService.deleteCurrentUser(password: password);

      if (errorMessage != null) {
        return Result.failure(_mapStringErrorToFailure(errorMessage));
      }

      return Result.success(null);
    } catch (e) {
      return Result.failure(UnexpectedFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> resetPassword({
    required String email,
  }) async {
    try {
      final errorMessage = await _userService.resetPassword(email: email);

      if (errorMessage != null) {
        return Result.failure(_mapStringErrorToFailure(errorMessage));
      }

      return Result.success(null);
    } catch (e) {
      return Result.failure(UnexpectedFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> signOut() async {
    try {
      await _userService.signOut();
      return Result.success(null);
    } catch (e) {
      return Result.failure(UnexpectedFailure(e.toString()));
    }
  }

  @override
  Future<Result<bool>> accountExists(String email) async {
    try {
      final exists = await _userService.accountExists(email);
      return Result.success(exists);
    } catch (e) {
      return Result.failure(UnexpectedFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> saveSymmetrySettings(SymmetrySettingsEntity settings) async {
    try {
      final settingsModel = SymmetrySettingsMapper.toModel(settings);
      await _userService.saveSymmetrySettings(settingsModel);
      return Result.success(null);
    } catch (e) {
      return Result.failure(UnexpectedFailure(e.toString()));
    }
  }

  @override
  Future<Result<List<String>>> getAvailableDevices() async {
    try {
      final devices = await _userService.getAvailableDevices();
      final deviceIds = devices.map((device) => device.uid!).toList();
      return Result.success(deviceIds);
    } catch (e) {
      return Result.failure(UnexpectedFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> saveCurrentDevice() async {
    try {
      await _userService.saveDevice();
      return Result.success(null);
    } catch (e) {
      return Result.failure(UnexpectedFailure(e.toString()));
    }
  }

  /// Helper method to map string errors to appropriate Failure types
  Failure _mapStringErrorToFailure(String errorMessage) {
    final lowerCaseError = errorMessage.toLowerCase();
    
    if (lowerCaseError.contains('conexão') || lowerCaseError.contains('internet') || lowerCaseError.contains('network')) {
      return NetworkFailure(errorMessage);
    } else if (lowerCaseError.contains('autenticado') || lowerCaseError.contains('auth') || lowerCaseError.contains('login')) {
      return AuthenticationFailure(errorMessage);
    } else if (lowerCaseError.contains('permissão') || lowerCaseError.contains('permission')) {
      return AuthorizationFailure(errorMessage);
    } else if (lowerCaseError.contains('server') || lowerCaseError.contains('firebase')) {
      return ServerFailure(errorMessage);
    } else {
      return ValidationFailure(errorMessage);
    }
  }

  /// Helper method to convert string locale to Locale object
  Locale _getLocaleFromString(String localeString) {
    final parts = localeString.split('_');
    if (parts.length == 2) {
      return Locale(parts[0], parts[1]);
    }
    return const Locale('pt', 'BR');
  }
}