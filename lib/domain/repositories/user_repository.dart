import 'package:simettrica/core/types/result.dart';
import 'package:simettrica/domain/entities/user_entity.dart';
import 'package:simettrica/domain/entities/symmetry_settings_entity.dart';

/// Repository interface for user operations
/// This defines the contract that data layer must implement
abstract class UserRepository {
  /// Register a new user
  Future<Result<UserEntity>> registerUser({
    required String email,
    required String name,
    required String password,
    required String preferredLanguage,
    String? indicationCode,
  });

  /// Login user with credentials
  Future<Result<UserEntity>> loginUser({
    required String email,
    required String password,
  });

  /// Get current authenticated user
  Future<Result<UserEntity?>> getCurrentUser();

  /// Update user profile
  Future<Result<UserEntity>> updateUser(UserEntity user);

  /// Change user email
  Future<Result<void>> changeUserEmail({
    required String email,
    required String password,
  });

  /// Delete current user
  Future<Result<void>> deleteCurrentUser({
    required String password,
  });

  /// Send password reset email
  Future<Result<void>> resetPassword({
    required String email,
  });

  /// Sign out current user
  Future<Result<void>> signOut();

  /// Check if account exists with email
  Future<Result<bool>> accountExists(String email);

  /// Save symmetry settings for user
  Future<Result<void>> saveSymmetrySettings(SymmetrySettingsEntity settings);

  /// Get available devices for user
  Future<Result<List<String>>> getAvailableDevices();

  /// Save current device for user
  Future<Result<void>> saveCurrentDevice();
}