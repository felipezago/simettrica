import 'package:flutter/material.dart';
import 'package:simettrica/core/di/dependency_injection.dart';
import 'package:simettrica/core/providers/base_provider.dart';
import 'package:simettrica/core/enums/loading_state.dart';
import 'package:simettrica/domain/entities/user_entity.dart';
import 'package:simettrica/domain/usecases/login_user.dart';
import 'package:simettrica/domain/usecases/register_user.dart';
import 'package:simettrica/domain/usecases/get_current_user.dart';

/// Clean Architecture UserProvider that uses use cases instead of services
/// This isolates the presentation layer from data layer dependencies
class CleanUserProvider extends BaseProvider {
  // Use cases (injected via DI)
  final LoginUser _loginUser = di.loginUser;
  final RegisterUser _registerUser = di.registerUser;
  final GetCurrentUser _getCurrentUser = di.getCurrentUser;

  UserEntity? _user;
  UserEntity? get user => _user;

  bool get isAuthenticated => _user != null;

  /// Login user with credentials
  Future<String?> login({
    required String email,
    required String password,
  }) async {
    setLoadingState(LoadingState.loading);
    
    final result = await _loginUser(LoginUserParams(
      email: email,
      password: password,
    ));

    setLoadingState(LoadingState.loaded);

    return result.fold(
      (failure) {
        _user = null;
        return failure.message;
      },
      (user) {
        _user = user;
        return null; // null means success
      },
    );
  }

  /// Register new user
  Future<String?> register({
    required String email,
    required String name,
    required String password,
    required String preferredLanguage,
    String? indicationCode,
  }) async {
    setLoadingState(LoadingState.loading);
    
    final result = await _registerUser(RegisterUserParams(
      email: email,
      name: name,
      password: password,
      preferredLanguage: preferredLanguage,
      indicationCode: indicationCode,
    ));

    setLoadingState(LoadingState.loaded);

    return result.fold(
      (failure) {
        _user = null;
        return failure.message;
      },
      (user) {
        _user = user;
        return null; // null means success
      },
    );
  }

  /// Get current authenticated user
  Future<void> refreshUser() async {
    setLoadingState(LoadingState.loading);
    
    final result = await _getCurrentUser();

    result.fold(
      (failure) {
        _user = null;
        debugPrint('Failed to get current user: ${failure.message}');
      },
      (user) {
        _user = user;
      },
    );

    setLoadingState(LoadingState.loaded);
  }

  /// Initialize user data
  Future<void> initializeUserData() async {
    await refreshUser();
    // Additional initialization logic can be added here
    // For example, loading user preferences, permissions, etc.
  }

  /// Clear user data (for logout)
  void clearUser() {
    _user = null;
    notifyListeners();
  }

  /// Reset provider state
  void reset() {
    _user = null;
    setLoadingState(LoadingState.initial);
  }
}