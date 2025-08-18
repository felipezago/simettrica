import 'package:flutter/cupertino.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:simettrica/core/enums/permission.dart';
import 'package:simettrica/core/providers/base_provider.dart';
import 'package:simettrica/core/tools/misc.dart';
import 'package:simettrica/data/model/symmetry_settings.dart';
import 'package:simettrica/data/model/user.dart';
import 'package:simettrica/data/model/user_device.dart';
import 'package:simettrica/data/services/analytics_service.dart';
import 'package:simettrica/data/services/daily_usage_service.dart';
import 'package:simettrica/data/services/user_service.dart';
import 'package:simettrica/core/enums/loading_state.dart';
// Clean Architecture imports for gradual migration
import 'package:simettrica/core/di/dependency_injection.dart';
import 'package:simettrica/domain/usecases/get_current_user.dart';
import 'package:simettrica/data/mappers/user_mapper.dart';

class UserProvider extends BaseProvider {
  UserProfile? _user;
  int _qtyUsed = 0;
  bool _isPremium = false;
  List<UserDevice> _availableDevices = [];
  final UserService _userService = UserService();
  final DailyUsageService _usageService = DailyUsageService();
  
  // Clean Architecture: Add use case for gradual migration
  final GetCurrentUser _getCurrentUser = di.getCurrentUser;

  UserProfile? get user => _user;
  bool get isRegularUser => user?.permission == Permission.regular;
  int get qtyUsed => _qtyUsed;
  int get maxUsage => _usageService.maxUsageLimit;
  int get remainingAttempts => _usageService.maxUsageLimit - qtyUsed;
  List<UserDevice> get availableDevices => _availableDevices;
  bool get isPremium => _isPremium;

  Future<void> refreshUser() async {
    setLoadingState(LoadingState.loading);

    try {
      // Clean Architecture: Try to use use case first
      final result = await _getCurrentUser();
      
      result.fold(
        (failure) {
          // Fallback to legacy service on failure
          debugPrint("Clean architecture failed, falling back to legacy: ${failure.message}");
          _refreshUserLegacy();
        },
        (userEntity) {
          if (userEntity != null) {
            // Convert domain entity to data model for backward compatibility
            _user = UserMapper.toModel(userEntity);
          } else {
            _user = null;
          }
        },
      );
    } catch (e) {
      debugPrint("Error in clean architecture, using legacy: $e");
      await _refreshUserLegacy();
    } finally {
      setLoadingState(LoadingState.loaded);
    }
  }

  /// Legacy refresh method as fallback
  Future<void> _refreshUserLegacy() async {
    try {
      if (_userService.currentUser == null) {
        _user = null;
        return;
      }

      _user = await _userService.getUserDetails();
    } catch (e) {
      debugPrint("Erro geral ao atualizar usuário: $e");

      if (_userService.currentUser != null) {
        _user = UserProfile(
          uid: _userService.currentUser!.uid,
          name: _userService.currentUser!.displayName ?? "Usuário",
          email: _userService.currentUser!.email ?? "",
          preferredLang: Locale('pt', 'BR'),
          symmetrySettings: SymmetrySettings(),
        );
      } else {
        _user = null;
      }
    }
  }

  Future<void> initalizeUserData() async {
    reset();

    await refreshUser();

    if (user != null) {
      await Future.wait([
        checkUserPermission(),
        getQtyUsed(),
        fetchAvailableDevices(),
      ]);
    }
  }

  Future<String?> register({
    required String email,
    required String name,
    required String password,
    required Locale preferredLang,
    String? indicationCode,
  }) async {
    setLoadingState(LoadingState.loading);
    String? response = await _userService.registerUser(
      email: email,
      name: name,
      password: password,
      preferredLang: preferredLang,
      indicationCode: indicationCode,
    );
    setLoadingState(LoadingState.loaded);
    return response;
  }

  Future<String?> login({
    required String email,
    required String password,
  }) async {
    setLoadingState(LoadingState.loading);
    String? response = await _userService.loginUser(
      email: email,
      password: password,
    );

    if (response == null) {
      if (user != null && user!.email != email) {
        update(user!.copyWith(email: email));
      }
    }

    setLoadingState(LoadingState.loaded);
    return response;
  }

  Future<String?> update(UserProfile profile) async {
    setLoadingState(LoadingState.loading);
    String? response = await _userService.updateUser(profile);

    await _userService.currentUser!.reload();

    setLoadingState(LoadingState.loaded);
    return response;
  }

  Future<String?> updateEmail({
    required String email,
    required String password,
  }) async {
    setLoadingState(LoadingState.loading);
    String? response = await _userService.changeUserEmail(
      email: email,
      password: password,
    );

    if (user != null) {
      await _userService.updateUser(user!.copyWith(email: email));
    }

    setLoadingState(LoadingState.loaded);
    return response;
  }

  Future<String?> deleteCurrentUser({required String password}) async {
    setLoadingState(LoadingState.loading);
    String? response = await _userService.deleteCurrentUser(password: password);

    setLoadingState(LoadingState.loaded);
    return response;
  }

  Future<String?> resetPassword({required String email}) async {
    setLoadingState(LoadingState.loading);
    String? response = await _userService.resetPassword(email: email);

    setLoadingState(LoadingState.loaded);
    return response;
  }

  Future<void> signOut() async {
    setLoadingState(LoadingState.loading);

    try {
      reset();

      await _userService.signOut();

      await Future.delayed(const Duration(milliseconds: 200));
    } catch (e) {
      reset();
    } finally {
      setLoadingState(LoadingState.loaded);
    }
  }

  Future<void> getQtyUsed() async {
    setLoadingState(LoadingState.loading);
    _qtyUsed = await _usageService.getUsageCount();
    setLoadingState(LoadingState.loaded);
  }

  Future<void> updateQty(int amount) async {
    setLoadingState(LoadingState.loading);
    _qtyUsed = await _usageService.updateUsage(amount: amount);
    setLoadingState(LoadingState.loaded);
  }

  Future<bool> isRewarded() async {
    return await _usageService.isRewarded();
  }

  Future<bool> canUse() async {
    return !isRegularUser || await _usageService.canUse();
  }

  void setRewarded() {
    _usageService.setRewarded();
    notifyListeners();
  }

  Future<void> fetchAvailableDevices() async {
    setLoadingState(LoadingState.loading);
    _availableDevices = await _userService.getAvailableDevices();
    setLoadingState(LoadingState.loaded);
  }

  Future<void> setCurrentDevice() async {
    setLoadingState(LoadingState.loading);
    await _userService.saveDevice();
    setLoadingState(LoadingState.loaded);
  }

  Future<void> checkUserPermission() async {
    await Purchases.invalidateCustomerInfoCache();
    final CustomerInfo customerInfo = await Purchases.getCustomerInfo();
    _isPremium = !isRegularUser || customerInfo.entitlements.active.isNotEmpty;
    await AnalyticsService.setUserProperties(
      isPremium: _isPremium,
    );
  }

  Future<void> saveSymmetrySettings(SymmetrySettings settings) async {
    setLoadingState(LoadingState.loading);
    await _userService.saveSymmetrySettings(settings);
    setLoadingState(LoadingState.loaded);
  }

  Future<void> configureDevice() async {
    await fetchAvailableDevices();

    final String? deviceId = await getDeviceId();
    final bool isDeviceAllowed =
        availableDevices.any((device) => device.uid == deviceId);
    if (!isDeviceAllowed) {
      // TODO: allow only one device?
      await setCurrentDevice();
    }
  }

  void reset() {
    _user = null;
    notifyListeners();
  }
}
