import 'package:flutter/cupertino.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:simettrica/core/enums/permission.dart';
import 'package:simettrica/core/providers/base_provider.dart';
import 'package:simettrica/core/tools/misc.dart';
import 'package:simettrica/data/model/symmetry_settings.dart';
import 'package:simettrica/data/model/user.dart';
import 'package:simettrica/data/model/user_device.dart';
import 'package:simettrica/data/services/analytics_service.dart';
import 'package:simettrica/data/services/guest_auto_signin_suppression_store.dart';
import 'package:simettrica/data/services/remote_config_service.dart';
import 'package:simettrica/data/services/usage_limit_by_install_service.dart';
import 'package:simettrica/data/services/user_service.dart';
import 'package:simettrica/core/enums/loading_state.dart';

class UserProvider extends BaseProvider {
  UserProfile? _user;
  int _qtyUsed = 0;
  int _effectiveMaxUsage = 0;
  bool _isPremium = false;
  List<UserDevice> _availableDevices = [];
  final UserService _userService = UserService();
  final UsageLimitByInstallService _usageService = UsageLimitByInstallService();

  UserProfile? get user => _user;
  bool get isRegularUser =>
      (user?.permission ?? Permission.regular) == Permission.regular;
  int get qtyUsed => _qtyUsed;
  int get maxUsage => _effectiveMaxUsage > 0
      ? _effectiveMaxUsage
      : RemoteConfigService.maxUsageLimit;
  int get remainingAttempts => maxUsage - qtyUsed;
  List<UserDevice> get availableDevices => _availableDevices;
  bool get isPremium => _isPremium;
  bool get isAnonymous => _userService.currentUser?.isAnonymous ?? true;
  bool get emailVerified => _userService.currentUser?.emailVerified ?? false;

  Future<void> refreshUser() async {
    setLoadingState(LoadingState.loading);

    try {
      if (_userService.currentUser == null) {
        _user = null;
        setLoadingState(LoadingState.loaded);
        return;
      }

      // For anonymous users avoid the Firestore round-trip so the UI never
      // gets stuck on the skeleton animation after logout + re-sign-in.
      if (_userService.currentUser!.isAnonymous) {
        _user = UserProfile(
          uid: _userService.currentUser!.uid,
          name: null,
          email: '',
          preferredLang: const Locale('pt', 'BR'),
          symmetrySettings: SymmetrySettings.empty(),
          isAnonymous: true,
        );
        setLoadingState(LoadingState.loaded);
        return;
      }

      _user = await _userService.getUserDetails();
    } catch (e) {
      debugPrint("Erro geral ao atualizar usuário: $e");

      if (_userService.currentUser != null) {
        _user = UserProfile(
          uid: _userService.currentUser!.uid,
          name: _userService.currentUser!.displayName,
          email: _userService.currentUser!.email ?? "",
          preferredLang: Locale('pt', 'BR'),
          symmetrySettings: SymmetrySettings(),
          isAnonymous: _userService.currentUser!.isAnonymous,
        );
      } else {
        _user = null;
      }
    } finally {
      setLoadingState(LoadingState.loaded);
    }
  }

  Future<void> initalizeUserData() async {
    // Only reset if we don't have a valid authenticated user loaded
    // (avoids clearing data that was just loaded during login)
    final bool needsRefresh = _user == null || _user!.isAnonymous;

    if (needsRefresh) {
      reset();
      await refreshUser();
    }

    if (user != null) {
      await Future.wait([
        checkUserPermission(),
        refreshEffectiveMaxUsage(),
        getQtyUsed(),
        fetchAvailableDevices(),
      ]);
    }
  }

  Future<void> refreshEffectiveMaxUsage() async {
    try {
      _effectiveMaxUsage = await _usageService.effectiveMaxUsageLimit();
    } catch (_) {
      _effectiveMaxUsage = RemoteConfigService.maxUsageLimit;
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
      await refreshUser();
    }

    setLoadingState(LoadingState.loaded);
    return response;
  }

  Future<String?> loginAnonymously() async {
    setLoadingState(LoadingState.loading);
    String? response;

    try {
      await _userService.loginAnonymously();
      await refreshUser();
    } catch (e) {
      debugPrint("Erro ao fazer login anônimo: $e");
      response = "Erro ao entrar como convidado. Tente novamente.";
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
      // Suppress auto guest sign-in so the next open goes to LoginPage
      // instead of silently creating a new anonymous account.
      await GuestAutoSigninSuppressionStore().suppress();

      await Future.delayed(const Duration(milliseconds: 200));
    } catch (e) {
      reset();
    } finally {
      setLoadingState(LoadingState.loaded);
    }
  }

  Future<void> getQtyUsed() async {
    setLoadingState(LoadingState.loading);
    await refreshEffectiveMaxUsage();
    _qtyUsed = await _usageService.getUsageCount();
    setLoadingState(LoadingState.loaded);
  }

  /// Grants the one-time +1-usage reward for verifying email.
  /// Safe to call multiple times — the service is idempotent.
  Future<void> grantEmailVerificationBonus() async {
    try {
      await _usageService.grantEmailVerificationBonus();
      _qtyUsed = await _usageService.getUsageCount();
      notifyListeners();
    } catch (_) {
      // Best-effort — never block UX.
    }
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
    await AnalyticsService.setUserProperties(isPremium: _isPremium);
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
      await setCurrentDevice();
    }
  }

  void reset() {
    _user = null;
    notifyListeners();
  }
}
