import 'package:simettrica/core/types/result.dart';
import 'package:simettrica/domain/entities/customer_entity.dart';
import 'package:simettrica/domain/repositories/crud_repository.dart';

/// Customer repository interface extending the generic CRUD repository
/// Adds customer-specific operations while maintaining clean architecture
abstract class CustomerRepository extends CrudRepository<CustomerEntity> {
  /// Check if phone number is already used by another customer
  Future<Result<bool>> isPhoneNumberUsed(String phone, {String? excludeCustomerId});

  /// Search customers by name
  Future<Result<List<CustomerEntity>>> searchByName(String name);

  /// Get customers created in date range
  Future<Result<List<CustomerEntity>>> getCustomersInDateRange(DateTime start, DateTime end);
}