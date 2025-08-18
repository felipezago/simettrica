import 'package:simettrica/core/error/failures.dart';
import 'package:simettrica/core/types/result.dart';
import 'package:simettrica/core/types/usecase.dart';
import 'package:simettrica/domain/entities/user_entity.dart';
import 'package:simettrica/domain/repositories/user_repository.dart';

/// Use case for user registration
/// Contains the business logic for creating a new user account
class RegisterUser implements UseCase<UserEntity, RegisterUserParams> {
  final UserRepository userRepository;

  const RegisterUser(this.userRepository);

  @override
  Future<Result<UserEntity>> call(RegisterUserParams params) async {
    // Business logic: validate parameters before calling repository
    if (params.email.trim().isEmpty) {
      return Result.failure(const ValidationFailure('Email cannot be empty'));
    }

    if (params.name.trim().isEmpty) {
      return Result.failure(const ValidationFailure('Name cannot be empty'));
    }

    if (params.password.trim().isEmpty) {
      return Result.failure(const ValidationFailure('Password cannot be empty'));
    }

    if (!_isValidEmail(params.email)) {
      return Result.failure(const ValidationFailure('Invalid email format'));
    }

    if (!_isValidPassword(params.password)) {
      return Result.failure(const ValidationFailure('Password must be at least 6 characters'));
    }

    // Check if account already exists
    final accountExistsResult = await userRepository.accountExists(params.email.trim().toLowerCase());
    if (accountExistsResult.isFailure) {
      return Result.failure(accountExistsResult.failure!);
    }

    if (accountExistsResult.value == true) {
      return Result.failure(const ValidationFailure('Account already exists with this email'));
    }

    // Delegate to repository for data operations
    return await userRepository.registerUser(
      email: params.email.trim().toLowerCase(),
      name: params.name.trim(),
      password: params.password,
      preferredLanguage: params.preferredLanguage,
      indicationCode: params.indicationCode,
    );
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  bool _isValidPassword(String password) {
    return password.length >= 6;
  }
}

class RegisterUserParams {
  final String email;
  final String name;
  final String password;
  final String preferredLanguage;
  final String? indicationCode;

  const RegisterUserParams({
    required this.email,
    required this.name,
    required this.password,
    required this.preferredLanguage,
    this.indicationCode,
  });

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RegisterUserParams &&
        other.email == email &&
        other.name == name &&
        other.password == password &&
        other.preferredLanguage == preferredLanguage &&
        other.indicationCode == indicationCode;
  }

  @override
  int get hashCode {
    return email.hashCode ^
        name.hashCode ^
        password.hashCode ^
        preferredLanguage.hashCode ^
        indicationCode.hashCode;
  }
}