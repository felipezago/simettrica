import 'package:simettrica/core/types/result.dart';

/// Generic repository interface for CRUD operations
/// Follows clean architecture principles without framework dependencies
abstract class CrudRepository<T> {
  /// Get all entities
  Future<Result<List<T>>> getAll();

  /// Get entity by ID
  Future<Result<T?>> getById(String id);

  /// Create or update entity
  Future<Result<T>> createOrUpdate(T entity);

  /// Delete entity by ID
  Future<Result<void>> delete(String id);

  /// Validate entity data
  Future<Result<void>> validate(T entity);
}