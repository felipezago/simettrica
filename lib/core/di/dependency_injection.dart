import 'package:simettrica/data/services/user_service.dart';
import 'package:simettrica/data/repositories/user_repository_impl.dart';
import 'package:simettrica/domain/repositories/user_repository.dart';
import 'package:simettrica/domain/usecases/login_user.dart';
import 'package:simettrica/domain/usecases/register_user.dart';
import 'package:simettrica/domain/usecases/get_current_user.dart';

/// Dependency injection container for clean architecture
/// Manages the creation and lifecycle of dependencies
class DependencyInjection {
  static final DependencyInjection _instance = DependencyInjection._internal();
  factory DependencyInjection() => _instance;
  DependencyInjection._internal();

  // Cache for singletons
  final Map<Type, dynamic> _singletons = {};

  /// Get singleton instance
  T getSingleton<T>(T Function() factory) {
    if (!_singletons.containsKey(T)) {
      _singletons[T] = factory();
    }
    return _singletons[T] as T;
  }

  /// Clear all singletons (useful for testing)
  void clearSingletons() {
    _singletons.clear();
  }

  // Services (Data Layer)
  UserService get userService => getSingleton(() => UserService());

  // Repositories (Data Layer)
  UserRepository get userRepository => getSingleton(() => UserRepositoryImpl(userService));

  // Use Cases (Domain Layer)
  LoginUser get loginUser => getSingleton(() => LoginUser(userRepository));
  RegisterUser get registerUser => getSingleton(() => RegisterUser(userRepository));
  GetCurrentUser get getCurrentUser => getSingleton(() => GetCurrentUser(userRepository));
}

/// Global instance for easy access
final DependencyInjection di = DependencyInjection();