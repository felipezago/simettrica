import 'package:simettrica/core/error/failures.dart';
import 'package:simettrica/core/types/result.dart';
import 'package:simettrica/domain/repositories/crud_repository.dart';

/// Abstract base implementation for CRUD repositories
/// Provides common validation and error handling patterns
abstract class BaseCrudRepository<T> implements CrudRepository<T> {
  @override
  Future<Result<T>> createOrUpdate(T entity) async {
    try {
      // Validate before saving
      final validationResult = await validate(entity);
      if (validationResult.isFailure) {
        return Result.failure(validationResult.failure!);
      }

      // Delegate to concrete implementation
      return await performCreateOrUpdate(entity);
    } catch (e) {
      return Result.failure(UnexpectedFailure('Failed to create or update entity: $e'));
    }
  }

  @override
  Future<Result<void>> delete(String id) async {
    try {
      if (id.trim().isEmpty) {
        return Result.failure(const ValidationFailure('ID cannot be empty'));
      }

      return await performDelete(id);
    } catch (e) {
      return Result.failure(UnexpectedFailure('Failed to delete entity: $e'));
    }
  }

  @override
  Future<Result<List<T>>> getAll() async {
    try {
      return await performGetAll();
    } catch (e) {
      return Result.failure(UnexpectedFailure('Failed to get entities: $e'));
    }
  }

  @override
  Future<Result<T?>> getById(String id) async {
    try {
      if (id.trim().isEmpty) {
        return Result.failure(const ValidationFailure('ID cannot be empty'));
      }

      return await performGetById(id);
    } catch (e) {
      return Result.failure(UnexpectedFailure('Failed to get entity by ID: $e'));
    }
  }

  /// Abstract methods for concrete implementations
  Future<Result<T>> performCreateOrUpdate(T entity);
  Future<Result<void>> performDelete(String id);
  Future<Result<List<T>>> performGetAll();
  Future<Result<T?>> performGetById(String id);
}