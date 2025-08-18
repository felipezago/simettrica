import 'package:simettrica/core/types/result.dart';

/// Base class for all use cases
/// Enforces single responsibility and consistent error handling
abstract class UseCase<Type, Params> {
  Future<Result<Type>> call(Params params);
}

/// Use case that doesn't require parameters
abstract class NoParamsUseCase<Type> {
  Future<Result<Type>> call();
}