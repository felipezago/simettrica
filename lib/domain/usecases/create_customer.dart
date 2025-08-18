import 'package:simettrica/core/error/failures.dart';
import 'package:simettrica/core/types/result.dart';
import 'package:simettrica/core/types/usecase.dart';
import 'package:simettrica/domain/entities/customer_entity.dart';
import 'package:simettrica/domain/repositories/customer_repository.dart';

/// Use case for creating a new customer
/// Contains business logic and validation rules
class CreateCustomer implements UseCase<CustomerEntity, CreateCustomerParams> {
  final CustomerRepository customerRepository;

  const CreateCustomer(this.customerRepository);

  @override
  Future<Result<CustomerEntity>> call(CreateCustomerParams params) async {
    // Business validation
    if (params.name.trim().isEmpty) {
      return Result.failure(const ValidationFailure('Customer name cannot be empty'));
    }

    if (params.phone.trim().isEmpty) {
      return Result.failure(const ValidationFailure('Customer phone cannot be empty'));
    }

    if (!_isValidEmail(params.email) && params.email.trim().isNotEmpty) {
      return Result.failure(const ValidationFailure('Invalid email format'));
    }

    // Check for duplicate phone number
    if (params.phone.trim().isNotEmpty) {
      final phoneCheckResult = await customerRepository.isPhoneNumberUsed(params.phone);
      if (phoneCheckResult.isFailure) {
        return Result.failure(phoneCheckResult.failure!);
      }
      
      if (phoneCheckResult.value == true) {
        return Result.failure(const ValidationFailure('Phone number is already used by another customer'));
      }
    }

    // Create customer entity
    final now = DateTime.now();
    final customer = CustomerEntity(
      name: params.name.trim(),
      phone: params.phone.trim(),
      email: params.email.trim(),
      birthDate: params.birthDate,
      notes: params.notes?.trim(),
      createdAt: now,
      updatedAt: now,
    );

    // Delegate to repository
    return await customerRepository.createOrUpdate(customer);
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }
}

class CreateCustomerParams {
  final String name;
  final String phone;
  final String email;
  final DateTime? birthDate;
  final String? notes;

  const CreateCustomerParams({
    required this.name,
    required this.phone,
    required this.email,
    this.birthDate,
    this.notes,
  });

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CreateCustomerParams &&
        other.name == name &&
        other.phone == phone &&
        other.email == email &&
        other.birthDate == birthDate &&
        other.notes == notes;
  }

  @override
  int get hashCode {
    return name.hashCode ^
        phone.hashCode ^
        email.hashCode ^
        birthDate.hashCode ^
        notes.hashCode;
  }
}