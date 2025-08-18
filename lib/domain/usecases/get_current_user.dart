import 'package:simettrica/core/types/result.dart';
import 'package:simettrica/core/types/usecase.dart';
import 'package:simettrica/domain/entities/user_entity.dart';
import 'package:simettrica/domain/repositories/user_repository.dart';

/// Use case for getting current authenticated user
class GetCurrentUser implements NoParamsUseCase<UserEntity?> {
  final UserRepository userRepository;

  const GetCurrentUser(this.userRepository);

  @override
  Future<Result<UserEntity?>> call() async {
    return await userRepository.getCurrentUser();
  }
}