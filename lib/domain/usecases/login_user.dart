import 'package:simettrica/core/error/failures.dart';
import 'package:simettrica/core/types/result.dart';
import 'package:simettrica/core/types/usecase.dart';
import 'package:simettrica/domain/entities/user_entity.dart';
import 'package:simettrica/domain/repositories/user_repository.dart';

/// Use case for user login
/// Contains the business logic for authenticating a user
class LoginUser implements UseCase<UserEntity, LoginUserParams> {
  final UserRepository userRepository;

  const LoginUser(this.userRepository);

  @override
  Future<Result<UserEntity>> call(LoginUserParams params) async {
    // Business logic: validate parameters before calling repository
    if (params.email.trim().isEmpty) {
      return Result.failure(const ValidationFailure('Email cannot be empty'));
    }

    if (params.password.trim().isEmpty) {
      return Result.failure(const ValidationFailure('Password cannot be empty'));
    }

    if (!_isValidEmail(params.email)) {
      return Result.failure(const ValidationFailure('Invalid email format'));
    }

    // Delegate to repository for data operations
    return await userRepository.loginUser(
      email: params.email.trim().toLowerCase(),
      password: params.password,
    );
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }
}

class LoginUserParams {
  final String email;
  final String password;

  const LoginUserParams({
    required this.email,
    required this.password,
  });

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LoginUserParams &&
        other.email == email &&
        other.password == password;
  }

  @override
  int get hashCode => email.hashCode ^ password.hashCode;
}