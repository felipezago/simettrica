# Clean Architecture Implementation Guide

## Overview
This document explains how the clean architecture refactoring solves the original violations in the simettrica project and provides guidance for future development.

## Original Violations Fixed

### 1. Missing Domain Layer ✅
**Before:** Business logic scattered across services and providers
**After:** Centralized in `lib/domain/` with:
- `entities/` - Pure business objects without framework dependencies
- `repositories/` - Interfaces defining data contracts
- `usecases/` - Business logic encapsulation
- `value_objects/` - Domain-specific types

### 2. Framework Dependencies in Domain ✅
**Before:** `UserProfile` imported Firebase `DocumentSnapshot`
**After:** `UserEntity` is pure Dart with no external dependencies

### 3. Direct Service Dependencies ✅
**Before:** Providers directly instantiated services
```dart
final UserService _userService = UserService();
```
**After:** Dependency injection with interfaces
```dart
final LoginUser _loginUser = di.loginUser;
```

### 4. Mixed Concerns ✅
**Before:** Validation, business logic, and data access mixed together
**After:** Clear separation:
- **Use Cases**: Business logic and validation
- **Repositories**: Data access contracts
- **Services**: Framework-specific implementations

### 5. Error Handling ✅
**Before:** String-based error returns
**After:** Type-safe `Result<T>` pattern with specific `Failure` types

## Architecture Layers

### Domain Layer (`lib/domain/`)
**Purpose:** Contains business logic and rules, no dependencies on external frameworks.

**Components:**
- **Entities**: Core business objects (`UserEntity`, `CustomerEntity`)
- **Value Objects**: Domain-specific types (`UserPermission`)
- **Repositories**: Interfaces for data access
- **Use Cases**: Business operations (`LoginUser`, `CreateCustomer`)

**Rules:**
- No imports from `flutter`, `firebase`, or other frameworks
- Pure Dart code only
- Contains business rules and validation

### Data Layer (`lib/data/`)
**Purpose:** Implements domain contracts using specific technologies.

**Components:**
- **Repositories**: Concrete implementations of domain interfaces
- **Mappers**: Convert between domain entities and data models
- **Models**: Framework-specific data structures (existing)
- **Services**: External API integrations (existing, wrapped)

**Rules:**
- Implements domain repository interfaces
- Handles framework-specific concerns
- Translates between domain and infrastructure

### Presentation Layer (`lib/presentation/`)
**Purpose:** UI components and state management.

**Components:**
- **Providers**: State management using use cases
- **Pages**: UI screens (existing, to be migrated)
- **Widgets**: Reusable UI components (existing)

**Rules:**
- Depends only on domain layer (use cases)
- No direct dependency on data layer or services
- UI-specific logic only

### Core Layer (`lib/core/`)
**Purpose:** Shared utilities and infrastructure.

**Components:**
- **DI**: Dependency injection container
- **Error**: Failure types and error handling
- **Types**: Common types (`Result<T>`, `UseCase`)
- **Utils**: Shared utilities (existing)

## Key Patterns Implemented

### 1. Result Pattern
Replaces nullable returns and exceptions with type-safe results:
```dart
// Before
Future<String?> login(email, password); // null = success, string = error

// After  
Future<Result<UserEntity>> login(email, password); // Success(user) or Error(failure)
```

### 2. Use Case Pattern
Encapsulates business operations:
```dart
class LoginUser implements UseCase<UserEntity, LoginUserParams> {
  Future<Result<UserEntity>> call(LoginUserParams params) async {
    // Validation
    if (params.email.isEmpty) return ValidationFailure('Email required');
    
    // Business logic
    return await userRepository.loginUser(email: params.email, password: params.password);
  }
}
```

### 3. Repository Pattern
Abstracts data access:
```dart
// Domain (interface)
abstract class UserRepository {
  Future<Result<UserEntity>> loginUser({required String email, required String password});
}

// Data (implementation)
class UserRepositoryImpl implements UserRepository {
  Future<Result<UserEntity>> loginUser(...) async {
    // Firebase-specific implementation
  }
}
```

### 4. Dependency Injection
Manages object creation and dependencies:
```dart
// Setup
final DependencyInjection di = DependencyInjection();

// Usage
final LoginUser loginUser = di.loginUser;
```

## Migration Strategy

### Gradual Migration Approach
The refactoring uses a gradual migration strategy to maintain compatibility:

1. **Phase 1** ✅: Create domain layer and core infrastructure
2. **Phase 2** ✅: Add clean architecture to existing providers with fallbacks
3. **Phase 3** (Next): Complete migration of all providers
4. **Phase 4** (Next): Remove legacy services

### Backward Compatibility
The current implementation maintains backward compatibility by:
- Keeping existing services and models
- Adding clean architecture alongside legacy code
- Using mappers to convert between old and new types
- Providing fallback mechanisms

## Benefits Achieved

### 1. Testability
Domain logic can be tested without Firebase/Flutter dependencies:
```dart
test('LoginUser should validate email', () async {
  final mockRepo = MockUserRepository();
  final loginUser = LoginUser(mockRepo);
  
  final result = await loginUser(LoginUserParams(email: '', password: 'pass'));
  
  expect(result.isFailure, true);
  expect(result.failure, isA<ValidationFailure>());
});
```

### 2. Maintainability
Clear separation of concerns makes code easier to understand and modify.

### 3. Scalability
New features can be added by creating new use cases and entities.

### 4. Framework Independence
Business logic is not tied to Flutter or Firebase and can be reused.

## Usage Examples

### Using Clean Architecture in Providers
```dart
class CleanUserProvider extends BaseProvider {
  final LoginUser _loginUser = di.loginUser;
  
  Future<String?> login(String email, String password) async {
    final result = await _loginUser(LoginUserParams(email: email, password: password));
    
    return result.fold(
      (failure) => failure.message,  // Error case
      (user) {
        _user = UserMapper.toModel(user);
        return null;  // Success case
      },
    );
  }
}
```

### Creating New Use Cases
```dart
class UpdateUserProfile implements UseCase<UserEntity, UpdateUserProfileParams> {
  final UserRepository userRepository;
  
  const UpdateUserProfile(this.userRepository);
  
  @override
  Future<Result<UserEntity>> call(UpdateUserProfileParams params) async {
    // Business validation
    if (params.name.trim().isEmpty) {
      return Result.failure(const ValidationFailure('Name cannot be empty'));
    }
    
    // Update entity
    final updatedUser = params.user.copyWith(name: params.name.trim());
    
    // Save through repository
    return await userRepository.updateUser(updatedUser);
  }
}
```

## Next Steps

1. **Complete User Operations**: Migrate remaining UserProvider methods
2. **Customer Migration**: Apply same patterns to CustomerProvider
3. **Service Layer**: Create clean interfaces for remaining services
4. **Testing**: Add unit tests for domain layer
5. **Documentation**: Update API documentation

## Conclusion

The clean architecture implementation successfully addresses all original violations while maintaining backward compatibility. The codebase now follows SOLID principles, has clear separation of concerns, and provides a foundation for maintainable, testable, and scalable development.